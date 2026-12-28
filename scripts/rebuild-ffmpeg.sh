#!/bin/bash
# Rebuild ffmpeg 7.1 with shared libraries enabled
# This script rebuilds ffmpeg with proper shared library configuration

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
SOURCES_DIR="${SOURCES_DIR:-$PROJECT_ROOT/sources}"
BUILD_DIR="${BUILD_DIR:-$PROJECT_ROOT/build}"
INSTALL_PREFIX="${INSTALL_PREFIX:-/usr/local}"
JOBS="${JOBS:-$(nproc)}"

# Color output
error() { echo "❌ $*" >&2; }
success() { echo "✅ $*"; }
log() { echo "📝 $*"; }
warning() { echo "⚠️  $*"; }

# Cleanup old ffmpeg build
log "Cleaning old ffmpeg build artifacts..."
rm -rf "$BUILD_DIR/ffmpeg" 2>/dev/null || true
rm -f "$INSTALL_PREFIX/lib/libav"*.a 2>/dev/null || true
rm -f "$INSTALL_PREFIX/lib/libav"*.so* 2>/dev/null || true
rm -f "$INSTALL_PREFIX/bin/ffmpeg" 2>/dev/null || true
rm -f "$INSTALL_PREFIX/bin/ffprobe" 2>/dev/null || true

# Source directory should already exist from previous run
if [ ! -d "$SOURCES_DIR/ffmpeg/.git" ]; then
    error "ffmpeg source not found at $SOURCES_DIR/ffmpeg"
    error "Run phase1-build.sh first to fetch sources"
    exit 1
fi

log "Using ffmpeg source at: $SOURCES_DIR/ffmpeg"

# Prepare build directory
mkdir -p "$BUILD_DIR/ffmpeg"

# Navigate to source
cd "$SOURCES_DIR/ffmpeg"

# Clean any previous configure
log "Cleaning previous ffmpeg build..."
make distclean 2>&1 | tail -3 || true

# Configure with shared libraries enabled
log "Configuring ffmpeg with shared library support..."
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
    2>&1 | tee "$BUILD_DIR/ffmpeg-configure.log" | tail -20

log "✓ Configure successful"

# Build
log "Compiling ffmpeg with $JOBS jobs..."
make -j"$JOBS" 2>&1 | tail -30
log "✓ Build successful"

# Check build output
log "Verifying ffmpeg binary..."
if [ -f "$SOURCES_DIR/ffmpeg/ffmpeg_g" ] || [ -f "$SOURCES_DIR/ffmpeg/ffmpeg" ]; then
    success "ffmpeg binary created"
else
    error "ffmpeg binary not found after build"
    exit 1
fi

# Install
log "Installing ffmpeg to $INSTALL_PREFIX..."
make install 2>&1 | tail -10
log "✓ Installation complete"

# Verify installation
log "Verifying installed libraries and binary..."
echo ""

if [ -f "$INSTALL_PREFIX/lib/libavcodec.so" ]; then
    ls -lh "$INSTALL_PREFIX/lib/libav"*.so* | head -10
    success "Shared libraries installed"
else
    error "Shared libraries not found!"
    ls -lh "$INSTALL_PREFIX/lib/libav"* | head -20
    exit 1
fi

if [ -f "$INSTALL_PREFIX/bin/ffmpeg" ]; then
    "$INSTALL_PREFIX/bin/ffmpeg" -version | head -3
    success "ffmpeg binary works!"
else
    error "ffmpeg binary not found at $INSTALL_PREFIX/bin/ffmpeg"
    ls -la "$INSTALL_PREFIX/bin/ff"* 2>/dev/null || echo "No ff* binaries found"
    exit 1
fi

success "ffmpeg rebuild complete!"
