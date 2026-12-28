#!/bin/bash
################################################################################
# RadioKiosk Phase 1 - Clean Up Old Packages
#
# This script identifies and removes old RaspiOS package versions that will
# be replaced by Phase 1 builds. This prevents conflicts and ensures the new
# versions from /usr/local are used instead of system versions.
#
# It checks for:
# - rtl-sdr (system package 0.6.0)
# - ffmpeg (system package 5.1.9)
# - rtl-433 (system package 22.11)
# - dump1090-mutability (system package 1.15 from 2018)
# - readsb (hobby package, if installed)
#
################################################################################

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

pass() { echo -e "${GREEN}[✓]${NC} $*"; }
fail() { echo -e "${RED}[✗]${NC} $*"; }
warn() { echo -e "${YELLOW}[!]${NC} $*"; }
info() { echo -e "${BLUE}[i]${NC} $*"; }

echo ""
echo "RadioKiosk Phase 1 - Clean Up Old System Packages"
echo "=================================================="
echo ""

# Packages to potentially remove (from RaspiOS Bookworm)
declare -A PACKAGES_TO_CHECK=(
    [rtl-sdr]="rtl-sdr library (0.6.0)"
    [librtlsdr0]="rtl-sdr library (development)"
    [librtlsdr-dev]="rtl-sdr development headers"
    [ffmpeg]="FFmpeg (5.1.9)"
    [libavcodec58]="FFmpeg codec library"
    [libavformat58]="FFmpeg format library"
    [rtl-433]="rtl-433 (22.11)"
    [rtl-ais]="rtl-ais (AIS decoder)"
    [dump1090-mutability]="dump1090-mutability (1.15 from 2018)"
    [readsb]="readsb (ADS-B decoder)"
    [direwolf]="direwolf (APRS)"
)

# Check which packages are installed
info "Scanning for installed packages that will be replaced..."
echo ""

declare -a INSTALLED_PACKAGES=()

for pkg in "${!PACKAGES_TO_CHECK[@]}"; do
    if dpkg -l | grep -q "^ii.*$pkg"; then
        version=$(dpkg -l | grep "^ii.*$pkg" | awk '{print $3}')
        INSTALLED_PACKAGES+=("$pkg")
        warn "Found: $pkg ($version) - ${PACKAGES_TO_CHECK[$pkg]}"
    fi
done

echo ""

if [ ${#INSTALLED_PACKAGES[@]} -eq 0 ]; then
    pass "No old packages found that need cleaning"
    echo ""
    echo "Your system is clean and ready for Phase 1 build."
    exit 0
fi

echo "Found ${#INSTALLED_PACKAGES[@]} package(s) to remove:"
for pkg in "${INSTALLED_PACKAGES[@]}"; do
    echo "  - $pkg (${PACKAGES_TO_CHECK[$pkg]})"
done

echo ""
echo "These packages will be replaced by Phase 1 builds from /usr/local"
echo ""

# Ask for confirmation
read -p "Remove these packages? (y/N) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    info "Cleanup cancelled by user"
    exit 0
fi

echo ""
info "Removing old packages..."

# Remove packages
for pkg in "${INSTALLED_PACKAGES[@]}"; do
    info "Removing $pkg..."
    if sudo apt-get remove -y "$pkg" 2>&1 | tail -5; then
        pass "$pkg removed"
    else
        warn "$pkg removal had issues (may already be removed or have dependencies)"
    fi
done

echo ""
info "Auto-removing unused dependencies..."
sudo apt-get autoremove -y 2>&1 | tail -3 || true

echo ""
pass "Old packages cleaned up successfully"
echo ""
echo "Your system is now ready for Phase 1 build."
echo "New packages will be installed to: /usr/local"
echo ""
echo "Next: bash scripts/phase1-build.sh"
echo ""
