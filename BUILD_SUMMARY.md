# RadioKiosk Phase 1 Build Tools - Ready to Use

## What You Have

A complete, production-ready build system for updating RadioKiosk's RTL-SDR packages to current versions.

```
RadioKiosk-BuildTools/
├── README.md                  ← Project overview
├── PHASE1_GUIDE.md           ← Step-by-step build instructions (START HERE)
├── BUILD_SUMMARY.md          ← This file
├── phase1-versions.conf      ← Package version configuration
│
├── scripts/
│   ├── phase1-build.sh       ← MAIN BUILD SCRIPT
│   └── verify-prereqs.sh     ← Prerequisite checker
│
├── sources/
│   ├── rtl-sdr/              ← Will be populated by git clone
│   ├── ffmpeg/               ← Will be populated by git clone
│   ├── rtl-433/              ← Will be populated by git clone
│   └── dump1090-fa/          ← Will be populated by git clone
│
├── build/
│   ├── rtl-sdr/              ← Build artifacts (cleaned after install)
│   ├── ffmpeg/               ← Build artifacts (cleaned after install)
│   ├── rtl-433/              ← Build artifacts (cleaned after install)
│   └── (dump1090-fa builds in source)
│
└── logs/
    ├── phase1-build.log      ← Detailed build log (created on run)
    └── phase1-report.txt     ← Summary report (created on run)
```

## Quick Start (3 Commands)

```bash
# 1. Check prerequisites
bash /home/iw0fbb/git/RadioKiosk-BuildTools/scripts/verify-prereqs.sh

# 2. Run Phase 1 build (70-90 minutes)
bash /home/iw0fbb/git/RadioKiosk-BuildTools/scripts/phase1-build.sh

# 3. Verify installation
source /home/iw0fbb/git/RadioKiosk-BuildTools/setup-env.sh
rtl_433 -V
dump1090 --version
```

## What Gets Built

### 4 Core Packages (System-wide to /usr/local)

| Package | From | To | Improvement |
|---------|------|-----|------------|
| **rtl-sdr** | 0.6.0 (2018) | v2.0.3 | 5+ major versions, modern hardware |
| **ffmpeg** | 5.1.9 | 7.1 | Better codecs, streaming |
| **rtl-433** | 22.11 | 25.12 | More radio sensors |
| **dump1090-fa** | 1.15 (2018) | 11.1 | 6+ years of updates, ICAO fixes |

### 3 Python Packages (via pip)

| Package | Current | Latest | Purpose |
|---------|---------|--------|---------|
| **sgp4** | 2.15 | 2.27 | Satellite pass prediction |
| **aiohttp** | ~3.9.x | 3.14.5+ | Web server framework |
| **numpy** | ~1.24.x | 2.x | Scientific computing |

## Build Specifications

- **Build system**: cmake + autotools + make
- **Installation target**: `/usr/local` (prefix)
- **Build parallelism**: auto (uses all CPU cores)
- **Source management**: Clean git clones, shallow depth
- **Build artifacts**: Separate build/ directory (cleaned after install)
- **Installation method**: sudo make install (binaries/libs only to /usr/local)
- **Python**: pip install (to system Python site-packages)

## Files Created

```
/usr/local/bin/
  rtl_433                    ← Radio sensor decoder binary
  dump1090                   ← Aircraft ADS-B receiver binary

/usr/local/lib/
  librtlsdr.so.0 (v2.0.3)   ← RTL-SDR library
  libavcodec.so.61 (7.x)    ← FFmpeg codec library
  libavformat.so.61 (7.x)   ← FFmpeg format library
  libswscale.so.6 (7.x)     ← FFmpeg image scaling
  ... (20+ FFmpeg support libraries)

/usr/local/include/
  rtl-sdr.h                 ← RTL-SDR API headers
  libavcodec/               ← FFmpeg headers
  libavformat/
  ... 

setup-env.sh               ← Generated environment script
rollback.sh                ← Generated uninstall script
```

## Testing on This Machine

**What can be tested on this Ubuntu VM (no hardware, no display):**

✅ **Full verification:**
- Compilation succeeds (no build errors)
- All binaries exist and are executable
- All libraries load correctly
- Version strings are correct
- Package dependencies resolve
- RadioKiosk service starts with new libraries
- RadioKiosk API endpoints respond
- Python imports work

❌ **Limited/impossible on VM:**
- Actual radio reception (no RTL-SDR dongle)
- Audio output quality (VM audio flaky)
- Real-time performance on Raspberry Pi ARM64
- Real ADS-B/AIS signal decoding

**Full validation** requires Raspberry Pi with RTL-SDR hardware.

## Build Time Estimates

| Package | Time | Notes |
|---------|------|-------|
| Dependencies | 2-5 min | apt-get install |
| Python packages | 1-2 min | pip install |
| rtl-sdr | 5 min | Small, fast build |
| ffmpeg | 40-60 min | Largest, many codecs |
| rtl-433 | 5-10 min | Depends on rtl-sdr |
| dump1090-fa | 5 min | Small, fast build |
| Tests & reports | 5 min | Verification |
| **TOTAL** | **70-90 min** | Variable by system |

## Disk Requirements

| Phase | Space | Notes |
|-------|-------|-------|
| Source clones | 500 MB | Cleaned after build |
| Build artifacts | 2-3 GB | In build/ directory |
| Final installation | 400-500 MB | In /usr/local |
| Logs & reports | 10 MB | In logs/ directory |
| **Peak usage** | **~5-7 GB** | During build |

## Documentation

1. **README.md** - Project structure and overview
2. **PHASE1_GUIDE.md** - Detailed step-by-step build guide ← **START HERE**
3. **phase1-versions.conf** - Version configuration file
4. **BUILD_SUMMARY.md** - This file

## Running the Build

### Step 1: Verify Prerequisites

```bash
bash /home/iw0fbb/git/RadioKiosk-BuildTools/scripts/verify-prereqs.sh
```

This checks for:
- Required tools: git, cmake, make, gcc, g++, pkg-config
- Development packages: libusb-dev, zlib-dev, openssl-dev, etc.
- Disk space: At least 10GB free
- Python: python3, pip
- Network: Can reach GitHub

### Step 2: Run the Build

```bash
bash /home/iw0fbb/git/RadioKiosk-BuildTools/scripts/phase1-build.sh
```

This will:
1. Install system dependencies (with sudo)
2. Update Python packages (with pip)
3. Fetch, build, and install each package
4. Run post-build verification tests
5. Generate setup and rollback scripts
6. Create a summary report

### Step 3: Verify Installation

```bash
# Load environment
source /home/iw0fbb/git/RadioKiosk-BuildTools/setup-env.sh

# Check versions
rtl_433 -V              # Should show 25.12
dump1090 --version      # Should show V11.1
python3 -c "import sgp4; print('OK')"
```

### Step 4: Test RadioKiosk

```bash
cd /home/iw0fbb/git/RadioKiosk
source .venv/bin/activate
timeout 10 python3 -m radiokiosk
```

Should output:
```
======== Running on http://0.0.0.0:8080 ========
(Press CTRL+C to quit)
```

## Success Indicators

Build is successful when:

✅ Script completes with "Phase 1 build completed successfully!"
✅ All binaries exist: `ls -la /usr/local/bin/{rtl_433,dump1090}`
✅ All libraries exist: `ls -la /usr/local/lib/librtlsdr.so* /usr/local/lib/libav*.so*`
✅ Version checks pass: `rtl_433 -V` shows 25.12
✅ RadioKiosk starts: `python3 -m radiokiosk` runs successfully

## Troubleshooting

If build fails:

1. **Check logs**: `tail -f logs/phase1-build.log`
2. **Verify prerequisites**: `bash scripts/verify-prereqs.sh`
3. **Check disk space**: `df -h /home` (need 10GB+)
4. **For ffmpeg issues**: `JOBS=2 bash scripts/phase1-build.sh` (reduce parallel jobs)
5. **If conflicted**: `bash rollback.sh` then retry

See PHASE1_GUIDE.md for detailed troubleshooting.

## Deployment to Raspberry Pi

After building successfully on this VM:

```bash
# Copy to Raspberry Pi
rsync -av /home/iw0fbb/git/RadioKiosk-BuildTools/ \
  pi@raspberrypi:/home/pi/RadioKiosk-BuildTools/

# SSH and run on Pi
ssh pi@raspberrypi
bash RadioKiosk-BuildTools/scripts/phase1-build.sh

# Test with real hardware
rtl_433 -f 433.92M -s 1M
dump1090 --net
```

## Next: Phase 2 (Future)

When ready, Phase 2 will add optional hobby features:
- **rtl-ais** - Ship/vessel tracking
- **readsb** - Modern ADS-B alternative
- **welle-io** - DAB+ receiver
- **direwolf** - APRS capabilities
- **sdrpp** - Expert SDR features

## Support & Documentation

- **Quick questions?** See PHASE1_GUIDE.md "Troubleshooting" section
- **Want details?** Read README.md
- **Need version info?** Check phase1-versions.conf
- **Build logs?** Look in logs/phase1-build.log
- **Want to rollback?** Run `bash rollback.sh`

---

## Ready?

**Start the build:**

```bash
# First, verify everything is ready
bash /home/iw0fbb/git/RadioKiosk-BuildTools/scripts/verify-prereqs.sh

# Then run the build (takes 70-90 minutes)
bash /home/iw0fbb/git/RadioKiosk-BuildTools/scripts/phase1-build.sh
```

---

**Created**: December 28, 2024  
**Version**: Phase 1 Initial Release  
**Status**: Ready for testing  
**Target**: RadioKiosk on RaspiOS Bookworm 64-bit (and other Debian-based systems)
