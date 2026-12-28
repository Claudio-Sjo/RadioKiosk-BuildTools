# Clean Rebuild Guide

## Overview

The Phase 1 build script now supports a `--remove` flag that completely cleans up all installations, builds, and source code. This allows you to start fresh with a clean system state.

## Quick Start

### Remove everything and start fresh:
```bash
# Clean up all Phase 1 installations
./scripts/phase1-build.sh --remove

# Then run the build fresh
./scripts/phase1-build.sh
```

### View help:
```bash
./scripts/phase1-build.sh --help
```

## What --remove Does

The `--remove` flag cleans up:

### Installed Binaries
- `/usr/local/bin/rtl_433`
- `/usr/local/bin/dump1090`
- `/usr/local/bin/ffmpeg`
- `/usr/local/bin/ffprobe`

### Installed Libraries
All shared libraries (`.so*`):
- `librtlsdr.so*`
- `libavcodec.so*`, `libavdevice.so*`, `libavfilter.so*`, `libavformat.so*`, `libavutil.so*`
- `libswresample.so*`, `libswscale.so*`

All static libraries (`.a`):
- `libavcodec.a`, `libavdevice.a`, `libavfilter.a`, `libavformat.a`, `libavutil.a`
- `libswresample.a`, `libswscale.a`

### Installed Headers
All include directories:
- `/usr/local/include/libavcodec`
- `/usr/local/include/libavdevice`
- `/usr/local/include/libavfilter`
- `/usr/local/include/libavformat`
- `/usr/local/include/libavutil`
- `/usr/local/include/libswresample`
- `/usr/local/include/libswscale`
- `/usr/local/include/rtl-sdr`

### Build Artifacts
Entire build directory:
- `/home/iw0fbb/git/RadioKiosk-BuildTools/build/`

### Source Code
Entire sources directory:
- `/home/iw0fbb/git/RadioKiosk-BuildTools/sources/`

### Logs and Reports
- Existing logs and reports (new empty logs directory created)

## Workflow for Testing

If you're iterating on the build process and want to test from a clean state each time:

```bash
# 1. Remove everything
./scripts/phase1-build.sh --remove

# 2. Start fresh build
./scripts/phase1-build.sh

# Answer "y" to confirm builds and optional cleanup of old RaspiOS packages
```

## What --remove Does NOT Do

The `--remove` flag does **not** remove:
- System dependencies installed by apt-get (libusb-1.0-0-dev, etc.)
- Python packages installed via pip (sgp4, aiohttp, numpy)
- The RadioKiosk application itself
- Any user configuration files

This is intentional - system dependencies and Python packages don't interfere with rebuilding the C libraries, and removing them would require more complex dependency tracking.

## Manual Cleanup (if needed)

If you want to also remove system dependencies:
```bash
# Remove ffmpeg build dependencies
sudo apt-get remove -y libx264-dev libx265-dev libvpx-dev libmp3lame-dev libopus-dev

# Remove rtl-sdr dependencies
sudo apt-get remove -y libusb-1.0-0-dev

# Remove rtl-433 dependencies
sudo apt-get remove -y libsoapysdr-dev

# Remove dump1090-fa dependencies
sudo apt-get remove -y libncurses-dev librtlsdr-dev
```

If you want to remove Python packages:
```bash
pip uninstall -y sgp4 aiohttp numpy
```

## Verification After Removal

After running `--remove`, verify the system is clean:

```bash
# Should show no Phase 1 binaries
ls -la /usr/local/bin/rtl_433 /usr/local/bin/dump1090 /usr/local/bin/ffmpeg 2>&1 | grep -v "No such file"

# Should show no Phase 1 libraries
ls -la /usr/local/lib/librtlsdr.so* /usr/local/lib/libavcodec.so* 2>&1 | grep -v "No such file"

# Should show empty build/source directories
ls -la /home/iw0fbb/git/RadioKiosk-BuildTools/build/
ls -la /home/iw0fbb/git/RadioKiosk-BuildTools/sources/
```

All commands should show "No such file or directory" or empty directories.

## Troubleshooting

### If removal fails due to permissions:
The script uses `sudo` for removal. If it fails, ensure:
1. You can run `sudo` commands
2. Your user is in the sudoers group: `sudo -l`

### If some files remain after removal:
Some system-installed libraries might be in the same directories. Check:
```bash
# See what ffmpeg-related files exist
dpkg -L libavcodec58 | grep "\.so" 2>/dev/null || echo "Not installed via apt"

# See what rtl-sdr files exist
dpkg -L librtlsdr0 2>/dev/null || echo "Not installed via apt"
```

If system packages are installed, you may want to remove them too using `apt-get remove`.

## Notes

- The `--remove` flag asks for confirmation before proceeding
- All removal operations are logged to `logs/phase1-build.log`
- Build artifacts are removed immediately without sudo
- Installed files require sudo to remove (they're in `/usr/local`)
- Sources and build directories are owned by the current user, so they're removed without sudo
