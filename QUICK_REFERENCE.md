# Phase 1 Build Script - Quick Reference

## Commands

### Show help
```bash
./scripts/phase1-build.sh --help
```

### Start a fresh build (interactive)
```bash
./scripts/phase1-build.sh
```

### Remove everything and start clean
```bash
./scripts/phase1-build.sh --remove
```

## Workflow: Clean Rebuild

This is the recommended workflow when testing or troubleshooting the build system:

```bash
# Step 1: Remove all previous installations
$ ./scripts/phase1-build.sh --remove
📝 RadioKiosk Phase 1 Build - 2024-12-28 09:30:45
⚠️  This will remove:
  - Binaries: rtl_433, dump1090, ffmpeg, ffprobe
  - Libraries: librtlsdr.so*, libav*.so*, etc.
  - Build artifacts in: /home/iw0fbb/git/RadioKiosk-BuildTools/build
  - Source code in: /home/iw0fbb/git/RadioKiosk-BuildTools/sources

Continue removal? (y/N) y

📝 Removing installed binaries and libraries...
✅ Installed files removed
📝 Removing build artifacts...
✅ Build directory cleaned
📝 Removing source code...
✅ Source directory cleaned
📝 Removing logs and reports...
✅ Logs cleaned

✅ Phase 1 removal complete - system is clean

# Step 2: Run fresh build
$ ./scripts/phase1-build.sh
📝 RadioKiosk Phase 1 Build - 2024-12-28 09:31:00
📝 Project root: /home/iw0fbb/git/RadioKiosk-BuildTools
📝 Build prefix: /usr/local
📝 Parallel jobs: 4

📝 Phase 1 consists of the following steps:
📝   0. Check for and optionally remove old packages
📝   1. Install system dependencies
📝   2. Update Python packages
📝   3. Build rtl-sdr v2.0.3
📝   4. Build ffmpeg 7.x
📝   5. Build rtl-433 v25.12
📝   6. Build dump1090-fa v11.1
📝   7. Run post-installation tests

Continue with Phase 1 build? (y/N) y
Check for and clean up old system packages? (y/N) y

... build proceeds ...
```

## What Gets Removed by --remove

**Files removed** (require sudo):
- `/usr/local/bin/rtl_433`
- `/usr/local/bin/dump1090`
- `/usr/local/bin/ffmpeg`
- `/usr/local/bin/ffprobe`
- `/usr/local/lib/librtlsdr.so*` (and variants)
- `/usr/local/lib/libav*.so*` (all ffmpeg libraries)
- `/usr/local/lib/libav*.a` (all static variants)
- `/usr/local/include/rtl-sdr*`
- `/usr/local/include/libav*` (all header directories)

**Directories removed** (user-owned, no sudo):
- `/home/iw0fbb/git/RadioKiosk-BuildTools/build/`
- `/home/iw0fbb/git/RadioKiosk-BuildTools/sources/`
- `/home/iw0fbb/git/RadioKiosk-BuildTools/logs/` (emptied)

## What Does NOT Get Removed

These are intentionally preserved:
- System dependencies (libusb-1.0-0-dev, etc.) - they don't interfere
- Python packages (sgp4, aiohttp, numpy) - they don't conflict
- RadioKiosk application itself
- User configuration files

## Verification After Removal

```bash
# Check binaries removed
$ ls -la /usr/local/bin/rtl_433 2>&1 | grep -v "No such file" && echo "File exists!" || echo "✓ Removed"

# Check libraries removed
$ ls -la /usr/local/lib/libavcodec.so* 2>&1 | grep -v "No such file" && echo "File exists!" || echo "✓ Removed"

# Check directories cleaned
$ du -sh /home/iw0fbb/git/RadioKiosk-BuildTools/{build,sources} 2>&1 | grep -v "No such"
```

## Common Issues

### "sudo: a terminal is required" error
This happens in non-interactive environments. The script tries to remove files in `/usr/local` which requires sudo.

**Solution**: 
- Use the script in an interactive terminal with sudo capability
- Or pre-run: `echo "password" | sudo -S echo "sudo available"`

### Some files remain after --remove
System packages (from apt-get) might also be in `/usr/local/lib`. Check what's installed:

```bash
# List all ffmpeg packages
dpkg -l | grep ffmpeg

# List rtl-sdr packages  
dpkg -l | grep rtlsdr
```

### Build directory doesn't exist
The `--remove` command recreates an empty logs directory but doesn't recreate build/sources. This is correct - they'll be created when you run the build.

## Expected Output After Clean Install

After a successful `./scripts/phase1-build.sh` with all packages building:

```bash
# Binaries present
$ ls -la /usr/local/bin/{rtl_433,dump1090,ffmpeg}
-rwxr-xr-x 1 root root 15M /usr/local/bin/dump1090
-rwxr-xr-x 1 root root 42M /usr/local/bin/ffmpeg
-rwxr-xr-x 1 root root  5M /usr/local/bin/rtl_433

# Libraries present
$ ls -la /usr/local/lib/libav*.so*
lrwxrwxrwx 1 root root 18 ... /usr/local/lib/libavcodec.so -> libavcodec.so.61
-rw-r--r-- 1 root root 151M ... /usr/local/lib/libavcodec.so.61

# Version checks
$ /usr/local/bin/ffmpeg -version | head -3
ffmpeg version 7.1 Copyright (c) 2000-2024
...
```

## Documentation Files

For more details, see:
- **PHASE1_GUIDE.md** - Complete build guide
- **CLEAN_REBUILD_GUIDE.md** - Detailed clean rebuild instructions
- **PHASE1_UPDATE.md** - What's new and what changed
- **QUICKSTART.txt** - Getting started basics
