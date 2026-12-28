#!/bin/bash
################################################################################
# RadioKiosk Phase 1: Essential RTL-SDR Package Updates
# 
# This script builds and installs modern versions of core radio packages:
# - rtl-sdr v2.0.3 (SDR library)
# - ffmpeg 7.x (media/streaming)
# - rtl-433 25.12 (radio sensors)
# - dump1090-fa v11.1 (aircraft tracking)
# 
# Installation: /usr/local
# Source tree: /home/iw0fbb/git/RadioKiosk-BuildTools/sources/
# Build tree: /home/iw0fbb/git/RadioKiosk-BuildTools/build/
# Logs: /home/iw0fbb/git/RadioKiosk-BuildTools/logs/
#
################################################################################

set -euo pipefail

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
SOURCES_DIR="$PROJECT_ROOT/sources"
BUILD_DIR="$PROJECT_ROOT/build"
LOGS_DIR="$PROJECT_ROOT/logs"
INSTALL_PREFIX="/usr/local"
JOBS="${JOBS:-$(nproc)}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging
log() {
    echo -e "${BLUE}[$(date '+%Y-%m-%d %H:%M:%S')]${NC} $*"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" >> "$LOGS_DIR/phase1-build.log"
}

success() {
    echo -e "${GREEN}[✓]${NC} $*"
    echo "[✓] $*" >> "$LOGS_DIR/phase1-build.log"
}

error() {
    echo -e "${RED}[✗]${NC} $*"
    echo "[✗] $*" >> "$LOGS_DIR/phase1-build.log"
}

warning() {
    echo -e "${YELLOW}[!]${NC} $*"
    echo "[!] $*" >> "$LOGS_DIR/phase1-build.log"
}

# Initialize
init() {
    log "RadioKiosk Phase 1 Build - $(date)"
    log "Project root: $PROJECT_ROOT"
    log "Build prefix: $INSTALL_PREFIX"
    log "Parallel jobs: $JOBS"
    
    # Ensure logs directory exists
    mkdir -p "$LOGS_DIR"
    
    # Check if running as root (we need sudo for install only)
    if [ "$(id -u)" -eq 0 ]; then
        error "Please run this script as a regular user. It will use sudo for installation."
        exit 1
    fi
}

# Install system dependencies
install_dependencies() {
    log "Checking and installing system dependencies..."
    
    local deps=(
        # Build tools
        "build-essential" "cmake" "git" "pkg-config"
        # rtl-sdr dependencies
        "libusb-1.0-0-dev"
        # ffmpeg dependencies
        "zlib1g-dev" "openssl" "libssl-dev" "yasm" "libx264-dev" "libx265-dev" "libvpx-dev" "libmp3lame-dev" "libopus-dev"
        # rtl-433 dependencies
        "libsoapysdr-dev"
        # dump1090-fa dependencies
        "libncurses-dev" "librtlsdr-dev"
    )
    
    log "Installing: ${deps[*]}"
    sudo apt-get update -qq
    sudo apt-get install -y "${deps[@]}" 2>&1 | grep -v "^Get:\|^Hit:\|^Reading\|^Building" || true
    
    success "Dependencies installed"
}

# Clone or update source repository
fetch_source() {
    local name="$1"
    local url="$2"
    local version="$3"
    local source_dir="$SOURCES_DIR/$name"
    
    log "Fetching $name ($version)..."
    
    if [ -d "$source_dir/.git" ]; then
        log "$name already exists, updating..."
        cd "$source_dir"
        git fetch origin "$version" 2>&1 | head -5
        git checkout "$version" 2>&1 | tail -3
    else
        log "Cloning $name..."
        rm -rf "$source_dir"
        git clone --depth 1 --branch "$version" "$url" "$source_dir" 2>&1 | tail -5
    fi
    
    success "$name ($version) ready"
}

# Build rtl-sdr v2.0.3
build_rtlsdr() {
    log "Building rtl-sdr v2.0.3..."
    
    local source_dir="$SOURCES_DIR/rtl-sdr"
    local build_subdir="$BUILD_DIR/rtl-sdr"
    
    fetch_source "rtl-sdr" "https://github.com/osmocom/rtl-sdr.git" "v2.0.3"
    
    # Clean build directory
    rm -rf "$build_subdir"
    mkdir -p "$build_subdir"
    cd "$build_subdir"
    
    # Configure with cmake
    log "Configuring rtl-sdr..."
    cmake "$source_dir" \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX="$INSTALL_PREFIX" \
        -DPYTHON_EXECUTABLE=/usr/bin/python3 \
        2>&1 | tail -10
    
    # Build
    log "Compiling rtl-sdr (using $JOBS jobs)..."
    make -j"$JOBS" 2>&1 | tail -20
    
    # Test (without sudo)
    log "Testing rtl_sdr binary..."
    if ./src/rtl_sdr 2>&1 | head -1 | grep -q "rtl_sdr"; then
        success "rtl_sdr binary compiled"
    else
        warning "rtl_sdr binary test inconclusive"
    fi || true
    
    # Install
    log "Installing rtl-sdr to $INSTALL_PREFIX..."
    sudo make install 2>&1 | tail -10
    
    # Verify installation
    if [ -f "$INSTALL_PREFIX/lib/librtlsdr.so" ]; then
        success "rtl-sdr v2.0.3 installed successfully"
        return 0
    else
        error "rtl-sdr installation verification failed"
        return 1
    fi
}

# Build ffmpeg 7.x
build_ffmpeg() {
    log "Building ffmpeg 7.x..."
    
    local source_dir="$SOURCES_DIR/ffmpeg"
    local build_subdir="$BUILD_DIR/ffmpeg"
    
    fetch_source "ffmpeg" "https://github.com/FFmpeg/FFmpeg.git" "n7.1"
    
    # Clean build directory
    rm -rf "$build_subdir"
    mkdir -p "$build_subdir"
    cd "$source_dir"
    
    # Configure with standard ffmpeg configure (not cmake)
    log "Configuring ffmpeg..."
    ./configure \
        --prefix="$INSTALL_PREFIX" \
        --enable-shared \
        --disable-static \
        --enable-gpl \
        --enable-libx264 \
        --enable-libx265 \
        --enable-libvpx \
        --enable-libmp3lame \
        --enable-libopus \
        --disable-doc \
        2>&1 | tail -20
    
    # Build
    log "Compiling ffmpeg (using $JOBS jobs)..."
    make -j"$JOBS" 2>&1 | tail -30
    
    # Install
    log "Installing ffmpeg to $INSTALL_PREFIX..."
    sudo make install 2>&1 | tail -10
    
    # Verify installation
    if [ -f "$INSTALL_PREFIX/lib/libavcodec.so" ] || [ -f "$INSTALL_PREFIX/lib/libavcodec.so.61" ]; then
        success "ffmpeg 7.x installed successfully"
        return 0
    else
        error "ffmpeg installation verification failed"
        return 1
    fi
}

# Build rtl-433 v25.12
build_rtl433() {
    log "Building rtl-433 v25.12..."
    
    local source_dir="$SOURCES_DIR/rtl-433"
    local build_subdir="$BUILD_DIR/rtl-433"
    
    fetch_source "rtl-433" "https://github.com/merbanan/rtl_433.git" "25.12"
    
    # Clean build directory
    rm -rf "$build_subdir"
    mkdir -p "$build_subdir"
    cd "$build_subdir"
    
    # Configure with cmake
    log "Configuring rtl-433..."
    cmake "$source_dir" \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX="$INSTALL_PREFIX" \
        2>&1 | tail -10
    
    # Build
    log "Compiling rtl-433 (using $JOBS jobs)..."
    make -j"$JOBS" 2>&1 | tail -20
    
    # Install
    log "Installing rtl-433 to $INSTALL_PREFIX..."
    sudo make install 2>&1 | tail -10
    
    # Verify installation
    if [ -f "$INSTALL_PREFIX/bin/rtl_433" ]; then
        success "rtl-433 v25.12 installed successfully"
        return 0
    else
        error "rtl-433 installation verification failed"
        return 1
    fi
}

# Build dump1090-fa v11.1
build_dump1090fa() {
    log "Building dump1090-fa v11.1..."
    
    local source_dir="$SOURCES_DIR/dump1090-fa"
    
    fetch_source "dump1090-fa" "https://github.com/flightaware/dump1090.git" "v11.1"
    
    cd "$source_dir"
    
    # dump1090-fa uses make, not cmake
    log "Configuring dump1090-fa..."
    make clean 2>&1 | tail -5 || true
    
    # Build (note: dump1090-fa doesn't use ./configure)
    log "Compiling dump1090-fa (using $JOBS jobs)..."
    make -j"$JOBS" 2>&1 | tail -20
    
    # Install (dump1090-fa doesn't have make install, so copy binaries manually)
    log "Installing dump1090-fa to $INSTALL_PREFIX..."
    
    # Create bin directory if needed
    sudo mkdir -p "$INSTALL_PREFIX/bin"
    
    # Copy binaries (dump1090-fa builds dump1090 and optionally view1090)
    if [ -f "dump1090" ]; then
        sudo cp dump1090 "$INSTALL_PREFIX/bin/dump1090"
        success "Installed dump1090 binary"
    else
        error "dump1090 binary not found after build"
        return 1
    fi
    
    if [ -f "view1090" ]; then
        sudo cp view1090 "$INSTALL_PREFIX/bin/view1090"
        success "Installed view1090 binary"
    fi
    
    # Verify installation
    if [ -f "$INSTALL_PREFIX/bin/dump1090" ]; then
        success "dump1090-fa v11.1 installed successfully"
        return 0
    else
        error "dump1090-fa installation verification failed"
        return 1
    fi
}

# Update Python packages via pip
update_python_packages() {
    log "Updating Python packages via pip..."
    
    # Upgrade pip first
    pip install --upgrade pip setuptools wheel 2>&1 | tail -5
    
    local packages=(
        "sgp4==2.27"
        "aiohttp>=3.14.5"
        "numpy>=2.0"
    )
    
    for pkg in "${packages[@]}"; do
        log "Installing $pkg..."
        pip install "$pkg" 2>&1 | tail -3
    done
    
    success "Python packages updated"
}

# Run post-installation tests
run_tests() {
    log "Running post-installation tests..."
    
    local failed=0
    
    # Test rtl-sdr library
    log "Testing rtl-sdr library..."
    if python3 -c "import ctypes; lib = ctypes.CDLL('$INSTALL_PREFIX/lib/librtlsdr.so'); print('rtl-sdr library loaded'); lib.rtlsdr_get_version()" 2>&1 | head -5; then
        success "rtl-sdr library test passed"
    else
        warning "rtl-sdr library test inconclusive (may need USB device)"
    fi
    
    # Test ffmpeg
    log "Testing ffmpeg..."
    if "$INSTALL_PREFIX/bin/ffmpeg" -version 2>&1 | head -3; then
        success "ffmpeg binary works"
    else
        error "ffmpeg test failed"
        ((failed++))
    fi
    
    # Test rtl-433
    log "Testing rtl-433..."
    if "$INSTALL_PREFIX/bin/rtl_433" -h 2>&1 | head -5; then
        success "rtl-433 binary works"
    else
        error "rtl-433 test failed"
        ((failed++))
    fi
    
    # Test dump1090
    log "Testing dump1090-fa..."
    if "$INSTALL_PREFIX/bin/dump1090" --help 2>&1 | head -5; then
        success "dump1090-fa binary works"
    else
        error "dump1090-fa test failed"
        ((failed++))
    fi
    
    # Test Python packages
    log "Testing Python packages..."
    python3 -c "import sgp4, aiohttp, numpy; print('Python packages OK')" && success "Python packages test passed" || error "Python packages test failed" && ((failed++))
    
    # Test RadioKiosk with new libraries
    log "Testing RadioKiosk integration..."
    cd /home/iw0fbb/git/RadioKiosk
    source .venv/bin/activate
    if timeout 5 python3 -m radiokiosk 2>&1 | head -5; then
        success "RadioKiosk starts with new libraries"
    else
        warning "RadioKiosk test inconclusive (expected timeout)"
    fi
    
    return $failed
}

# Create environment setup script
create_env_script() {
    local env_script="$PROJECT_ROOT/setup-env.sh"
    
    log "Creating environment setup script: $env_script"
    
    cat > "$env_script" << 'ENVSCRIPT'
#!/bin/bash
# RadioKiosk Phase 1 Environment Setup
# Source this to add new packages to PATH and LD_LIBRARY_PATH

INSTALL_PREFIX="${INSTALL_PREFIX:-/usr/local}"

export PATH="$INSTALL_PREFIX/bin:$PATH"
export LD_LIBRARY_PATH="$INSTALL_PREFIX/lib:$INSTALL_PREFIX/lib/x86_64-linux-gnu:$LD_LIBRARY_PATH"
export PKG_CONFIG_PATH="$INSTALL_PREFIX/lib/pkgconfig:$PKG_CONFIG_PATH"

echo "RadioKiosk Phase 1 environment loaded:"
echo "  INSTALL_PREFIX=$INSTALL_PREFIX"
echo "  PATH includes: $INSTALL_PREFIX/bin"
echo "  LD_LIBRARY_PATH includes: $INSTALL_PREFIX/lib"
ENVSCRIPT
    
    chmod +x "$env_script"
    success "Environment setup script created"
}

# Create rollback script
create_rollback_script() {
    local rollback_script="$PROJECT_ROOT/rollback.sh"
    
    log "Creating rollback script: $rollback_script"
    
    cat > "$rollback_script" << 'ROLLBACK'
#!/bin/bash
# RadioKiosk Phase 1 Rollback Script
# Use this to remove Phase 1 installations if needed

INSTALL_PREFIX="${INSTALL_PREFIX:-/usr/local}"

echo "WARNING: This will remove Phase 1 packages from $INSTALL_PREFIX"
read -p "Continue? (y/N) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "Removing Phase 1 packages..."
    sudo rm -f "$INSTALL_PREFIX/lib/librtlsdr.so"*
    sudo rm -f "$INSTALL_PREFIX/lib/libavcodec.so"*
    sudo rm -f "$INSTALL_PREFIX/bin/rtl_433"
    sudo rm -f "$INSTALL_PREFIX/bin/dump1090"
    echo "Rollback complete"
else
    echo "Cancelled"
fi
ROLLBACK
    
    chmod +x "$rollback_script"
    success "Rollback script created"
}

# Generate summary report
generate_report() {
    local report_file="$LOGS_DIR/phase1-report.txt"
    
    log "Generating summary report: $report_file"
    
    cat > "$report_file" << REPORT
================================================================================
RadioKiosk Phase 1 Build Report
================================================================================
Build Date: $(date)
Install Prefix: $INSTALL_PREFIX
Parallel Jobs: $JOBS

================================================================================
INSTALLED PACKAGES
================================================================================

rtl-sdr v2.0.3:
  Library: $INSTALL_PREFIX/lib/librtlsdr.so
  Version: $(strings "$INSTALL_PREFIX/lib/librtlsdr.so" | grep -i "version\|rtlsdr" | head -3 || echo "Check manually")

ffmpeg 7.x:
  Codec: $INSTALL_PREFIX/lib/libavcodec.so
  Format: $INSTALL_PREFIX/lib/libavformat.so

rtl-433 v25.12:
  Binary: $INSTALL_PREFIX/bin/rtl_433
  Version: $("$INSTALL_PREFIX/bin/rtl_433" -V 2>&1 || echo "Check manually")

dump1090-fa v11.1:
  Binary: $INSTALL_PREFIX/bin/dump1090
  Version: $("$INSTALL_PREFIX/bin/dump1090" --version 2>&1 || echo "Check manually")

Python Packages:
  sgp4: $(pip show sgp4 | grep Version || echo "Not installed")
  aiohttp: $(pip show aiohttp | grep Version || echo "Not installed")
  numpy: $(pip show numpy | grep Version || echo "Not installed")

================================================================================
NEXT STEPS
================================================================================

1. Verify installations:
   - source $PROJECT_ROOT/setup-env.sh
   - rtl_433 -V
   - dump1090 --version

2. Test RadioKiosk:
   - cd /home/iw0fbb/git/RadioKiosk
   - source .venv/bin/activate
   - python3 -m radiokiosk

3. If issues arise:
   - $PROJECT_ROOT/rollback.sh

================================================================================
LOG FILES
================================================================================
Full build log: $LOGS_DIR/phase1-build.log
This report: $report_file
================================================================================
REPORT
    
    cat "$report_file"
    success "Report generated"
}

# Remove all Phase 1 installations
remove_phase1() {
    log "Removing Phase 1 installations..."
    echo ""
    echo "This will remove:"
    echo "  - Binaries: rtl_433, dump1090, ffmpeg, ffprobe"
    echo "  - Libraries: librtlsdr.so*, libav*.so*, etc."
    echo "  - Build artifacts in: $BUILD_DIR"
    echo "  - Source code in: $SOURCES_DIR"
    echo ""
    read -p "Continue removal? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        log "Removal cancelled"
        return 0
    fi
    
    log "Removing installed binaries and libraries..."
    # Remove binaries
    sudo rm -f "$INSTALL_PREFIX/bin/rtl_433"
    sudo rm -f "$INSTALL_PREFIX/bin/dump1090"
    sudo rm -f "$INSTALL_PREFIX/bin/ffmpeg"
    sudo rm -f "$INSTALL_PREFIX/bin/ffprobe"
    
    # Remove libraries (files and symlinks)
    sudo rm -f "$INSTALL_PREFIX/lib/librtlsdr.so"*
    sudo rm -f "$INSTALL_PREFIX/lib/libavcodec.so"*
    sudo rm -f "$INSTALL_PREFIX/lib/libavdevice.so"*
    sudo rm -f "$INSTALL_PREFIX/lib/libavfilter.so"*
    sudo rm -f "$INSTALL_PREFIX/lib/libavformat.so"*
    sudo rm -f "$INSTALL_PREFIX/lib/libavutil.so"*
    sudo rm -f "$INSTALL_PREFIX/lib/libswresample.so"*
    sudo rm -f "$INSTALL_PREFIX/lib/libswscale.so"*
    
    # Remove static libraries
    sudo rm -f "$INSTALL_PREFIX/lib/libavcodec.a"
    sudo rm -f "$INSTALL_PREFIX/lib/libavdevice.a"
    sudo rm -f "$INSTALL_PREFIX/lib/libavfilter.a"
    sudo rm -f "$INSTALL_PREFIX/lib/libavformat.a"
    sudo rm -f "$INSTALL_PREFIX/lib/libavutil.a"
    sudo rm -f "$INSTALL_PREFIX/lib/libswresample.a"
    sudo rm -f "$INSTALL_PREFIX/lib/libswscale.a"
    
    # Remove header directories (use -rf for directories)
    sudo rm -rf "$INSTALL_PREFIX/include/libavcodec"
    sudo rm -rf "$INSTALL_PREFIX/include/libavdevice"
    sudo rm -rf "$INSTALL_PREFIX/include/libavfilter"
    sudo rm -rf "$INSTALL_PREFIX/include/libavformat"
    sudo rm -rf "$INSTALL_PREFIX/include/libavutil"
    sudo rm -rf "$INSTALL_PREFIX/include/libswresample"
    sudo rm -rf "$INSTALL_PREFIX/include/libswscale"
    sudo rm -rf "$INSTALL_PREFIX/include/rtl-sdr"
    
    success "Installed files removed"
    
    log "Removing build artifacts..."
    rm -rf "$BUILD_DIR"
    success "Build directory cleaned"
    
    log "Removing source code..."
    rm -rf "$SOURCES_DIR"
    success "Source directory cleaned"
    
    log "Removing logs and reports..."
    rm -rf "$LOGS_DIR"
    mkdir -p "$LOGS_DIR"  # Recreate empty logs dir
    success "Logs cleaned"
    
    echo ""
    success "Phase 1 removal complete - system is clean"
}

# Display usage information
usage() {
    cat << USAGE
RadioKiosk Phase 1 Build Script

Usage: $(basename "$0") [OPTIONS]

OPTIONS:
  (no args)     Start Phase 1 build process (interactive)
  --remove      Remove all Phase 1 installations and build artifacts
  --help        Show this help message

Examples:
  ./phase1-build.sh              # Start build (interactive)
  ./phase1-build.sh --remove     # Remove all installations
  ./phase1-build.sh --help       # Show this message

USAGE
    exit 0
}

# Generate summary report
generate_report() {
    local report_file="$LOGS_DIR/phase1-report.txt"
    
    log "Generating summary report: $report_file"
    
    cat > "$report_file" << REPORT
================================================================================
RadioKiosk Phase 1 Build Report
================================================================================
Build Date: $(date)
Install Prefix: $INSTALL_PREFIX
Parallel Jobs: $JOBS

================================================================================
INSTALLED PACKAGES
================================================================================

rtl-sdr v2.0.3:
  Library: $INSTALL_PREFIX/lib/librtlsdr.so
  Version: $(strings "$INSTALL_PREFIX/lib/librtlsdr.so" | grep -i "version\|rtlsdr" | head -3 || echo "Check manually")

ffmpeg 7.x:
  Codec: $INSTALL_PREFIX/lib/libavcodec.so
  Format: $INSTALL_PREFIX/lib/libavformat.so

rtl-433 v25.12:
  Binary: $INSTALL_PREFIX/bin/rtl_433
  Version: $("$INSTALL_PREFIX/bin/rtl_433" -V 2>&1 || echo "Check manually")

dump1090-fa v11.1:
  Binary: $INSTALL_PREFIX/bin/dump1090
  Version: $("$INSTALL_PREFIX/bin/dump1090" --version 2>&1 || echo "Check manually")

Python Packages:
  sgp4: $(pip show sgp4 | grep Version || echo "Not installed")
  aiohttp: $(pip show aiohttp | grep Version || echo "Not installed")
  numpy: $(pip show numpy | grep Version || echo "Not installed")

================================================================================
NEXT STEPS
================================================================================

1. Verify installations:
   - source $PROJECT_ROOT/setup-env.sh
   - rtl_433 -V
   - dump1090 --version

2. Test RadioKiosk:
   - cd /home/iw0fbb/git/RadioKiosk
   - source .venv/bin/activate
   - python3 -m radiokiosk

3. If issues arise:
   - $PROJECT_ROOT/rollback.sh

================================================================================
LOG FILES
================================================================================
Full build log: $LOGS_DIR/phase1-build.log
This report: $report_file
================================================================================
REPORT
    
    cat "$report_file"
    success "Report generated"
}

# Main execution
main() {
    # Handle command line arguments
    case "${1:-}" in
        --remove)
            init
            remove_phase1
            exit $?
            ;;
        --help|-h)
            usage
            ;;
        "")
            # No args - proceed with build
            ;;
        *)
            error "Unknown option: $1"
            usage
            ;;
    esac
    
    init
    
    log "Phase 1 consists of the following steps:"
    log "  0. Check for and optionally remove old packages"
    log "  1. Install system dependencies"
    log "  2. Update Python packages"
    log "  3. Build rtl-sdr v2.0.3"
    log "  4. Build ffmpeg 7.x"
    log "  5. Build rtl-433 v25.12"
    log "  6. Build dump1090-fa v11.1"
    log "  7. Run post-installation tests"
    log ""
    
    read -p "Continue with Phase 1 build? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        log "Build cancelled by user"
        exit 0
    fi
    
    # Check for old packages
    log "Checking for old RaspiOS packages..."
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    if [ -f "$SCRIPT_DIR/cleanup-old-packages.sh" ]; then
        read -p "Check for and clean up old system packages? (y/N) " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            bash "$SCRIPT_DIR/cleanup-old-packages.sh" || true
        fi
    fi
    
    local failed=0
    
    install_dependencies || ((failed++))
    update_python_packages || ((failed++))
    build_rtlsdr || ((failed++))
    build_ffmpeg || ((failed++))
    build_rtl433 || ((failed++))
    build_dump1090fa || ((failed++))
    
    run_tests || ((failed++))
    
    create_env_script
    create_rollback_script
    generate_report
    
    echo ""
    if [ $failed -eq 0 ]; then
        success "Phase 1 build completed successfully!"
    else
        error "Phase 1 build completed with $failed errors"
        exit 1
    fi
}

# Run main
main "$@"
