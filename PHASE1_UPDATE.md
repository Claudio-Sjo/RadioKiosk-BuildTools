# Phase 1 Build System Update

**Date**: December 28, 2024

## Changes Made

### 1. Fixed ffmpeg Configuration
**Problem**: ffmpeg was built with `--disable-programs` flag, preventing the ffmpeg binary from being created. Additionally, shared libraries were not enabled.

**Solution**: 
- Removed `--disable-programs` flag
- Added `--enable-shared` flag
- Added `--disable-static` flag to prefer shared libraries

**File**: `scripts/phase1-build.sh` (lines for `build_ffmpeg()`)

### 2. Added --remove Flag
**Purpose**: Allows users to completely clean up all Phase 1 installations and build artifacts for a fresh start.

**Usage**:
```bash
./scripts/phase1-build.sh --remove
```

**What it removes**:
- All Phase 1 binaries from `/usr/local/bin`
- All Phase 1 libraries (shared and static) from `/usr/local/lib`
- All Phase 1 headers from `/usr/local/include`
- Build directory: `/home/iw0fbb/git/RadioKiosk-BuildTools/build/`
- Sources directory: `/home/iw0fbb/git/RadioKiosk-BuildTools/sources/`
- Logs and reports

**Safety**: The script asks for confirmation before proceeding. No files are removed without user approval.

### 3. Added --help Flag
Displays usage information.

**Usage**:
```bash
./scripts/phase1-build.sh --help
```

### 4. New Documentation
- **CLEAN_REBUILD_GUIDE.md**: Complete guide on using the `--remove` flag and rebuilding from scratch
- **PHASE1_UPDATE.md**: This file - summary of changes

## Current System State

### Installed Components
- ✅ rtl-sdr v2.0.3 (libraries installed)
- ⚠️ ffmpeg 7.1 (static libraries only - needs rebuild with `--enable-shared`)
- ❌ rtl-433 (not yet built)
- ❌ dump1090-fa (not yet built)

### Available Directories
- Build: 2.1 MB (from previous build attempts)
- Sources: 636 MB (rtl-sdr, ffmpeg, rtl-433, dump1090-fa cloned)

## Recommended Workflow

For testing the build system with a clean state:

```bash
# Step 1: Clean everything
./scripts/phase1-build.sh --remove

# Step 2: Run fresh build
./scripts/phase1-build.sh

# Step 3: Answer prompts
# - Continue with Phase 1 build? y
# - Check for and clean up old packages? y (if desired)
```

## Next Steps

1. **Test ffmpeg rebuild** with the new `--enable-shared` flag:
   - Option A: Run full build: `./scripts/phase1-build.sh`
   - Option B: Run ffmpeg-only rebuild: `./scripts/rebuild-ffmpeg.sh` (if still available)

2. **Verify ffmpeg output**:
   ```bash
   ls -la /usr/local/lib/libavcodec.so*
   /usr/local/bin/ffmpeg -version
   ```

3. **Continue with rtl-433 and dump1090-fa** builds if ffmpeg succeeds

4. **Run full test suite** after all packages build successfully

## Files Modified

- `scripts/phase1-build.sh`:
  - Added `--remove` flag handling in main()
  - Added `remove_phase1()` function (95 lines)
  - Added `usage()` function (20 lines)
  - Updated ffmpeg configure flags to enable shared libraries
  - Updated argument parsing in main()

## Files Created

- `scripts/rebuild-ffmpeg.sh` - Standalone ffmpeg rebuild script (for reference)
- `CLEAN_REBUILD_GUIDE.md` - Comprehensive guide on clean rebuild process
- `PHASE1_UPDATE.md` - This file

## Technical Details

### ffmpeg Build Configuration Changes
```bash
# Before (incomplete):
./configure \
    --prefix="$INSTALL_PREFIX" \
    --enable-gpl \
    --enable-libx264 \
    --enable-libx265 \
    --enable-libvpx \
    --enable-libmp3lame \
    --enable-libopus \
    --disable-doc \
    2>&1 | tail -20

# After (complete):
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
```

### Remove Function Coverage
The `remove_phase1()` function removes:

**Binaries**:
- rtl_433, dump1090, ffmpeg, ffprobe

**Shared Libraries**:
- librtlsdr.so*, libavcodec.so*, libavdevice.so*, libavfilter.so*, libavformat.so*
- libavutil.so*, libswresample.so*, libswscale.so*

**Static Libraries**:
- libavcodec.a, libavdevice.a, libavfilter.a, libavformat.a
- libavutil.a, libswresample.a, libswscale.a

**Headers**:
- rtl-sdr headers, all ffmpeg library headers (libavcodec, libavdevice, etc.)

**Directories**:
- Build: `$PROJECT_ROOT/build/`
- Sources: `$PROJECT_ROOT/sources/`
- Logs: `$PROJECT_ROOT/logs/` (empty logs directory recreated)

## Testing the Changes

```bash
# 1. Show help
./scripts/phase1-build.sh --help

# 2. Check current state
du -sh /home/iw0fbb/git/RadioKiosk-BuildTools/{build,sources}

# 3. Run fresh build (no removal)
./scripts/phase1-build.sh
# Answer "y" to Continue with Phase 1 build

# 4. After build, clean everything
./scripts/phase1-build.sh --remove
# Answer "y" to Continue removal

# 5. Verify clean state
ls /usr/local/bin/rtl_433 2>&1  # Should show "No such file"
du -sh /home/iw0fbb/git/RadioKiosk-BuildTools/sources  # Should show minimal
```

## Safety Notes

- All system dependencies remain after `--remove` (they don't interfere)
- Python packages remain after `--remove` (they don't conflict with C libraries)
- The RadioKiosk application is not affected by `--remove`
- Removal requires sudo only for files in `/usr/local` (which is correct)
- Build/source directories are removed without sudo (user-owned)
- Logs are reset, not permanently deleted
