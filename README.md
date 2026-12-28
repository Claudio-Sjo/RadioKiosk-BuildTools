# RadioKiosk Build Tools - Phase 1

Modern compilation and installation of RTL-SDR and radio packages for RadioKiosk.

## Overview

This project builds and installs current versions of radio-related packages that are significantly outdated in standard Debian/RaspiOS repositories:

- **rtl-sdr v2.0.3** (from 0.6.0 - 5+ major versions behind)
- **ffmpeg 7.x** (from 5.1.9 - 1-2 minor versions behind)
- **rtl-433 v25.12** (from 22.11 - 3+ minor versions behind)
- **dump1090-fa v11.1** (from 1.15/2018 - 6+ years behind)

Plus modern Python packages:
- **sgp4 2.27** (satellite tracking)
- **aiohttp 3.14.5+** (web server)
- **numpy 2.x** (numerics)

## Directory Structure

```
RadioKiosk-BuildTools/
├── Makefile                  ← Main interface (use this!)
├── scripts/
│   ├── phase1-build.sh       ← Build script (called by Makefile)
│   ├── verify-install.sh     ← Verification script
│   └── cleanup.sh            ← Cleanup script
├── sources/
│   ├── rtl-sdr/              ← Source code (cloned during build)
│   ├── ffmpeg/               ← Source code (cloned during build)
│   ├── rtl-433/              ← Source code (cloned during build)
│   └── dump1090-fa/          ← Source code (cloned during build)
├── build/
│   ├── rtl-sdr/              ← Build artifacts
│   ├── ffmpeg/               ← Build artifacts
│   ├── rtl-433/              ← Build artifacts
│   └── (dump1090-fa builds in source)
├── logs/
│   ├── phase1-build.log      ← Build log
│   └── phase1-report.txt     ← Summary report
├── install/                  ← (placeholder)
├── setup-env.sh              ← Generated: environment setup
├── rollback.sh               ← Generated: uninstall script
├── MAKEFILE_GUIDE.md         ← Makefile documentation
├── README.md                 ← This file
├── QUICK_REFERENCE.md        ← Command reference
└── (other documentation files)
```

## Quick Start

### Using the Makefile (Recommended)

The Makefile provides a user-friendly interface:

```bash
# Check dependencies and show what to install
make test

# Build and install all packages
make install

# Remove all installations
make remove

# Verify everything is working
make verify
```

See `MAKEFILE_GUIDE.md` for detailed Makefile documentation.

### Using the Build Script Directly

Alternatively, you can call the script directly:

```bash
./scripts/phase1-build.sh              # Interactive build
./scripts/phase1-build.sh --help       # Show help
./scripts/phase1-build.sh --remove     # Remove installations
```

### Full Workflow

#### 1. Check Dependencies

```bash
make test
```

This checks for all required tools and shows current installation status.

#### 2. Build and Install

```bash
make install
```

The build process will:
- Check for required system dependencies (install with sudo)
- Fetch source code from GitHub
- Build each package with cmake/make
- Install to `/usr/local` with sudo
- Run verification tests
- Generate a rollback script for cleanup

#### 3. Verify Installation

```bash
make verify
```

#### 4. Load Environment

After successful build, add the new packages to your PATH:

```bash
source setup-env.sh
```

#### Clean Rebuild

To remove everything and start fresh:

```bash
# 1. Remove all installations
make remove

# 2. Build fresh
make install
```

This removes:
- All Phase 1 binaries and libraries from `/usr/local`
- Build artifacts in `build/`
- Source code in `sources/`
- Logs and reports

See `QUICK_REFERENCE.md` and `CLEAN_REBUILD_GUIDE.md` for details.

### 2. Load the Environment

After successful build, add the new packages to your PATH:

```bash
source /home/iw0fbb/git/RadioKiosk-BuildTools/setup-env.sh
```

### 3. Verify Installations

```bash
# Check versions
rtl_433 -V
dump1090 --version

# Test Python packages
python3 -c "import sgp4, aiohttp, numpy; print('All OK')"

# Test RadioKiosk
cd /home/iw0fbb/git/RadioKiosk
source .venv/bin/activate
python3 -m radiokiosk
```

## What Gets Installed

All packages go to `/usr/local`:

```
/usr/local/bin/
  ├── rtl_433          ← Radio sensor decoder
  └── dump1090         ← Aircraft ADS-B receiver

/usr/local/lib/
  ├── librtlsdr.so*    ← RTL-SDR library v2.0.3
  ├── libavcodec.so*   ← FFmpeg codec library
  ├── libavformat.so*  ← FFmpeg format library
  └── ...

/usr/local/include/
  ├── rtl-sdr.h
  ├── libavcodec/
  └── ...

Python site-packages/
  ├── sgp4/
  ├── aiohttp/
  └── numpy/
```

## Build Time Estimates

| Package | Time | Notes |
|---------|------|-------|
| rtl-sdr | ~5 min | Lightweight |
| ffmpeg | ~40-60 min | Largest, many codecs |
| rtl-433 | ~10 min | Depends on rtl-sdr |
| dump1090-fa | ~5 min | Lightweight |
| Python packages | ~5 min | Via pip |
| **Total** | **~70-90 min** | With -j$(nproc) |

## Troubleshooting

### Build fails: "command not found: cmake"

```bash
sudo apt-get install cmake build-essential git pkg-config
```

### ffmpeg build takes too long

The script uses parallel jobs via `-j$(nproc)`. On a VM:
```bash
JOBS=2 bash scripts/phase1-build.sh  # Limit parallel jobs
```

### "Permission denied" errors

The script uses `sudo` for installation only. If prompted for sudo password frequently, check that your user is in the sudoers group:
```bash
groups $USER | grep sudo
```

### Installation conflicts with system packages

The build installs to `/usr/local`, which takes precedence over `/usr`. If the system package is still used:

```bash
# Check which binary is active
which rtl_433
which dump1090

# Update LD_LIBRARY_PATH
source setup-env.sh
export LD_LIBRARY_PATH=/usr/local/lib:$LD_LIBRARY_PATH
```

## Rollback

If you need to remove Phase 1 installations:

```bash
bash /home/iw0fbb/git/RadioKiosk-BuildTools/rollback.sh
```

Or manually:
```bash
sudo rm -f /usr/local/lib/librtlsdr.so*
sudo rm -f /usr/local/lib/libav*.so*
sudo rm -f /usr/local/bin/rtl_433
sudo rm -f /usr/local/bin/dump1090
pip uninstall -y sgp4 aiohttp numpy
```

## Testing on This VM

This machine (Linux VM, no display, no USB):
- ✅ Can build and compile all packages
- ✅ Can verify binaries exist and are executable
- ✅ Can test library loading
- ✅ Can test RadioKiosk integration via API
- ❌ Cannot test actual radio reception (no RTL dongle)
- ❌ Cannot test audio output (VM audio flaky)

For full validation, deploy to actual Raspberry Pi with RTL-SDR hardware.

## Next: Phase 2

After successful Phase 1, Phase 2 adds optional hobby features:
- **rtl-ais** - Ship/vessel tracking
- **readsb** - Modern ADS-B alternative
- **welle-io** - DAB+ receiver
- **direwolf** - APRS
- **sdrpp** - Expert SDR features

See Phase 2 script when ready.

## Documentation

- **Build log**: `logs/phase1-build.log`
- **Summary report**: `logs/phase1-report.txt`
- **This file**: `README.md`

## Support

For issues:
1. Check `logs/phase1-build.log` for build errors
2. Review `logs/phase1-report.txt` for installed versions
3. Run verification tests from "Quick Start" section
4. Use rollback script to clean up and retry

---

**Version**: Phase 1 (2024)  
**Target**: RaspiOS Bookworm 64-bit / Debian Bookworm  
**Install Prefix**: `/usr/local`  
**Maintainer**: RadioKiosk Project
