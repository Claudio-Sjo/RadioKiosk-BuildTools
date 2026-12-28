# RadioKiosk Phase 1 Build Tools - File Index

Complete reference to all files and their purposes.

## Documentation Files

### Quick Start
- **BUILD_SUMMARY.md** - High-level overview and quick start guide
- **PHASE1_GUIDE.md** - Detailed step-by-step build instructions (START HERE)
- **README.md** - Project structure and architecture
- **INDEX.md** - This file

### Configuration
- **phase1-versions.conf** - Package versions and build configuration

## Script Files

### Main Build Script
- **scripts/phase1-build.sh** (15 KB, executable)
  - Complete Phase 1 build orchestration
  - Handles: dependency installation, source fetching, building, testing
  - Creates: setup-env.sh, rollback.sh, logs/

### Support Scripts
- **scripts/verify-prereqs.sh** (4 KB, executable)
  - Checks for all prerequisites before build
  - Verifies: tools, development packages, disk space, network
  - Exit code 0 = ready, 1 = missing prerequisites

## Directory Structure

### Source Code (populated on build)
```
sources/
├── rtl-sdr/              ← Cloned from osmocom/rtl-sdr v2.0.3
├── ffmpeg/               ← Cloned from FFmpeg/FFmpeg n7.1
├── rtl-433/              ← Cloned from merbanan/rtl_433 25.12
└── dump1090-fa/          ← Cloned from flightaware/dump1090 v11.1
```

### Build Artifacts (created during build)
```
build/
├── rtl-sdr/              ← cmake build directory (cleaned after install)
├── ffmpeg/               ← autotools build directory (cleaned after install)
├── rtl-433/              ← cmake build directory (cleaned after install)
└── (dump1090-fa builds in source directory)
```

### Output Logs
```
logs/
├── phase1-build.log      ← Full detailed build log (created on run)
└── phase1-report.txt     ← Summary report (created on run)
```

### Generated Files (created on successful build)
```
./
├── setup-env.sh          ← Environment setup script (bash script)
└── rollback.sh           ← Uninstall script (bash script)
```

## How to Use This Project

### For First-Time Users

1. **Read BUILD_SUMMARY.md** (5 min)
   - Get overview of what gets built
   - Understand build time/disk requirements

2. **Read PHASE1_GUIDE.md** (10 min)
   - Step-by-step walkthrough
   - Troubleshooting section
   - Testing procedures

3. **Run verify-prereqs.sh** (1 min)
   ```bash
   bash scripts/verify-prereqs.sh
   ```
   - See if system is ready
   - Get instructions for any missing packages

4. **Run phase1-build.sh** (70-90 min)
   ```bash
   bash scripts/phase1-build.sh
   ```
   - Build and install everything
   - Generate setup and rollback scripts

### For Regular Use

**Before starting:**
```bash
bash scripts/verify-prereqs.sh
```

**To build:**
```bash
bash scripts/phase1-build.sh
```

**After build, to load environment:**
```bash
source setup-env.sh
```

**To rollback if needed:**
```bash
bash rollback.sh
```

## File Descriptions

### phase1-build.sh (Main Build Script)

**Size**: 15 KB  
**Purpose**: Orchestrates complete Phase 1 build  
**What it does**:
1. Checks prerequisites
2. Installs system dependencies (sudo)
3. Updates Python packages (pip)
4. Fetches source from GitHub (git clone)
5. Builds rtl-sdr v2.0.3 (cmake)
6. Builds ffmpeg 7.1 (autotools)
7. Builds rtl-433 25.12 (cmake)
8. Builds dump1090-fa v11.1 (make)
9. Runs verification tests
10. Generates setup and rollback scripts
11. Creates summary report

**How to run**:
```bash
bash phase1-build.sh
```

**Output**:
- Real-time colored output during build
- Full log to: logs/phase1-build.log
- Summary to: logs/phase1-report.txt
- Scripts: setup-env.sh, rollback.sh

**Time**: 70-90 minutes

### verify-prereqs.sh (Prerequisite Checker)

**Size**: 4 KB  
**Purpose**: Verify system readiness before build  
**What it checks**:
- Build tools: git, cmake, make, gcc, g++, pkg-config
- Development packages: libusb, zlib, openssl, ncurses, etc.
- Disk space: At least 10GB free
- Python: python3, pip
- Network: Can reach GitHub

**How to run**:
```bash
bash scripts/verify-prereqs.sh
```

**Output**:
- Detailed checklist with ✓ or ✗ for each item
- Exit code 0 = all ready, 1 = missing items
- Instructions if missing packages

**Time**: < 1 minute

### README.md (Project Overview)

**Size**: 6 KB  
**Purpose**: Project structure and architecture  
**Contents**:
- Overview of what's being built
- Directory structure explanation
- Build time estimates
- Troubleshooting tips
- Rollback instructions
- Testing notes

**When to read**: When you want to understand the project structure

### PHASE1_GUIDE.md (Step-by-Step Guide)

**Size**: 10 KB  
**Purpose**: Detailed walkthrough for the entire build process  
**Contents**:
- Step 0: Pre-build verification
- Step 1: Run the build
- Step 2: Understand output
- Step 3: Verify installation
- Step 4: Test RadioKiosk
- Step 5: What's been installed
- Troubleshooting section
- Rollback instructions
- Next steps for Phase 2

**When to read**: Before running the build (START HERE)

### BUILD_SUMMARY.md (Executive Summary)

**Size**: 8 KB  
**Purpose**: High-level overview for quick understanding  
**Contents**:
- What you have (file listing)
- Quick start (3 commands)
- What gets built (table)
- Build specifications
- Files created after build
- Testing capabilities on VM
- Build time and disk requirements
- Success indicators

**When to read**: When you want a quick overview

### phase1-versions.conf (Configuration)

**Size**: 4 KB  
**Purpose**: Package versions and build settings  
**Contents**:
- Exact version numbers for each package
- Git repository URLs
- Build flags for each package
- Changelog
- Minimum dependency versions

**When to edit**: If you want to use different versions

### setup-env.sh (Generated on Build)

**Size**: < 1 KB  
**Purpose**: Add new packages to PATH and LD_LIBRARY_PATH  
**What it does**:
```bash
export PATH=/usr/local/bin:$PATH
export LD_LIBRARY_PATH=/usr/local/lib:$INSTALL_PREFIX/lib/x86_64-linux-gnu:$LD_LIBRARY_PATH
export PKG_CONFIG_PATH=/usr/local/lib/pkgconfig:$PKG_CONFIG_PATH
```

**How to use**:
```bash
source setup-env.sh
```

**When to use**: After build, before testing

### rollback.sh (Generated on Build)

**Size**: < 1 KB  
**Purpose**: Uninstall Phase 1 packages  
**What it removes**:
- All binaries from /usr/local/bin
- All libraries from /usr/local/lib
- Python packages via pip

**How to use**:
```bash
bash rollback.sh
```

**When to use**: If build failed or you want to redo it

### logs/phase1-build.log (Created on Build)

**Size**: Variable (10-50 KB)  
**Purpose**: Full detailed build log  
**Contents**:
- Timestamps for each step
- Full compiler output
- Error messages (if any)
- Installation output
- Test results

**Where to find**: logs/phase1-build.log  
**How to view**:
```bash
cat logs/phase1-build.log           # View all
tail -f logs/phase1-build.log       # Watch in real-time during build
grep ERROR logs/phase1-build.log    # Find errors
```

### logs/phase1-report.txt (Created on Build)

**Size**: < 10 KB  
**Purpose**: Summary of what was installed  
**Contents**:
- Build date and settings
- Installed package locations
- Installed package versions
- Next steps
- Troubleshooting info
- File locations

**Where to find**: logs/phase1-report.txt  
**How to view**:
```bash
cat logs/phase1-report.txt
```

## Package Information

### rtl-sdr
- **Source**: https://github.com/osmocom/rtl-sdr.git (branch: v2.0.3)
- **Build**: cmake
- **Install**: /usr/local/lib/librtlsdr.so, /usr/local/include/rtl-sdr.h
- **Size**: ~100 MB source
- **Time**: ~5 minutes

### ffmpeg
- **Source**: https://github.com/FFmpeg/FFmpeg.git (branch: n7.1)
- **Build**: autotools (configure + make)
- **Install**: /usr/local/lib/libav*.so*, /usr/local/bin/ffmpeg
- **Size**: ~200 MB source
- **Time**: ~40-60 minutes (longest)
- **Flags**: --enable-gpl, --enable-libx264, --enable-libx265, etc.

### rtl-433
- **Source**: https://github.com/merbanan/rtl_433.git (branch: 25.12)
- **Build**: cmake
- **Install**: /usr/local/bin/rtl_433
- **Size**: ~50 MB source
- **Time**: ~10 minutes
- **Dependencies**: librtlsdr (from rtl-sdr)

### dump1090-fa
- **Source**: https://github.com/flightaware/dump1090.git (branch: v11.1)
- **Build**: make
- **Install**: /usr/local/bin/dump1090
- **Size**: ~30 MB source
- **Time**: ~5 minutes
- **Dependencies**: librtlsdr

## Common Commands Reference

**Check if prerequisites are met:**
```bash
bash scripts/verify-prereqs.sh
```

**Run the full Phase 1 build:**
```bash
bash scripts/phase1-build.sh
```

**Limit parallel jobs (slower build, less memory):**
```bash
JOBS=2 bash scripts/phase1-build.sh
```

**Load environment after build:**
```bash
source setup-env.sh
```

**Check installed versions:**
```bash
source setup-env.sh
rtl_433 -V
dump1090 --version
python3 -c "import sgp4; print(sgp4.__version__)"
```

**View build log in real-time:**
```bash
tail -f logs/phase1-build.log
```

**Uninstall Phase 1:**
```bash
bash rollback.sh
```

**Clean up source/build (keep install):**
```bash
rm -rf sources/* build/*
```

**Complete rollback + cleanup:**
```bash
bash rollback.sh
rm -rf sources/* build/* logs/*
```

## Troubleshooting Quick Reference

| Issue | Solution |
|-------|----------|
| "command not found: cmake" | `bash scripts/verify-prereqs.sh` will tell you what to install |
| ffmpeg build takes forever | Reduce jobs: `JOBS=2 bash scripts/phase1-build.sh` |
| "Permission denied" | Your user needs sudo access; check `groups $USER` |
| rtl-433 fails to compile | rtl-sdr may not have installed correctly; check /usr/local/lib |
| "disk full" | Free up space; need 10GB during peak build |
| Build succeeds but `rtl_433` not found | Run `source setup-env.sh` to add /usr/local/bin to PATH |

---

**Version**: Phase 1 Initial Release  
**Last Updated**: December 28, 2024  
**Status**: Ready for testing  
**Target Systems**: RaspiOS Bookworm 64-bit, Debian Bookworm, Ubuntu 22.04+
