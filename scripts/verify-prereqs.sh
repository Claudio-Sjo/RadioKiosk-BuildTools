#!/bin/bash
################################################################################
# Verify Phase 1 Prerequisites
# 
# Checks if all system dependencies are available before starting the build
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
echo "RadioKiosk Phase 1 - Prerequisites Verification"
echo "================================================"
echo ""

failed=0

# Check tools
info "Checking required build tools..."
for tool in git cmake make gcc g++ pkg-config; do
    if command -v "$tool" &> /dev/null; then
        version=$($tool --version 2>&1 | head -1)
        pass "$tool: $version"
    else
        fail "$tool: NOT FOUND"
        ((failed++))
    fi
done

echo ""
info "Checking system development packages..."

# Check for key development files
dev_files=(
    "/usr/include/usb.h:libusb headers"
    "/usr/include/zlib.h:zlib headers"
    "/usr/include/openssl/ssl.h:OpenSSL headers"
    "/usr/include/ncurses.h:ncurses headers"
)

for file_check in "${dev_files[@]}"; do
    file="${file_check%:*}"
    name="${file_check#*:}"
    if [ -f "$file" ]; then
        pass "$name"
    else
        fail "$name: NOT FOUND"
        ((failed++))
    fi
done

echo ""
info "Checking disk space..."
disk_free=$(df /home | awk 'NR==2 {print $4}')
if [ "$disk_free" -gt 10485760 ]; then # 10GB in KB
    pass "Disk space: $(( disk_free / 1024 / 1024 ))GB free (sufficient)"
else
    fail "Disk space: Only $(( disk_free / 1024 / 1024 ))GB free (need at least 10GB)"
    ((failed++))
fi

echo ""
info "Checking Python..."
if command -v python3 &> /dev/null; then
    py_version=$(python3 --version 2>&1)
    pass "Python: $py_version"
    
    # Check pip
    if command -v pip &> /dev/null; then
        pass "pip: installed"
    else
        fail "pip: NOT FOUND (required for Python packages)"
        ((failed++))
    fi
else
    fail "Python3: NOT FOUND"
    ((failed++))
fi

echo ""
info "Checking git repositories..."
if [ -d "/home/iw0fbb/git/RadioKiosk" ]; then
    pass "RadioKiosk project found"
else
    fail "RadioKiosk project not found at /home/iw0fbb/git/RadioKiosk"
    ((failed++))
fi

echo ""
info "Checking network connectivity..."
if ping -c 1 github.com &> /dev/null; then
    pass "GitHub reachable"
else
    warn "GitHub may not be reachable (network issue?)"
fi

echo ""
info "Checking for sudo access (will not prompt for password)..."
if sudo -n true 2>/dev/null; then
    pass "Passwordless sudo available"
else
    warn "sudo will require password (you will be prompted during build)"
fi

echo ""
echo "================================================"
if [ $failed -eq 0 ]; then
    pass "All prerequisites satisfied!"
    echo ""
    echo "You can now run:"
    echo "  bash /home/iw0fbb/git/RadioKiosk-BuildTools/scripts/phase1-build.sh"
    echo ""
    exit 0
else
    fail "Missing $failed prerequisite(s)"
    echo ""
    echo "To install missing packages:"
    echo "  sudo apt-get update"
    echo "  sudo apt-get install build-essential cmake git pkg-config libusb-1.0-0-dev"
    echo "  sudo apt-get install zlib1g-dev libssl-dev libx264-dev libx265-dev libvpx-dev"
    echo "  sudo apt-get install libmp3lame-dev libopus-dev libncurses-dev libsoapysdr-dev"
    echo ""
    exit 1
fi
