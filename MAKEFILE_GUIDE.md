# Makefile Guide - Phase 1 Build System

## Overview

The Makefile provides a user-friendly interface to the Phase 1 build system. It wraps the build script and provides convenient targets for common tasks.

## Quick Start

```bash
# Show help (default if no target specified)
make

# Check dependencies
make test

# Build and install
make install

# Remove installations
make remove
```

## Available Targets

### `make` or `make help`
Shows this help message with all available targets and usage examples.

```bash
make help
```

**Output:**
- Lists all available targets
- Shows usage examples
- Displays environment variables
- Links to documentation

### `make test` or `make check`
Checks system dependencies and shows current installation status without installing anything.

**What it checks:**
- Build script availability
- Required tools (git, cmake, make, gcc, python3, pip)
- Installation directories (/usr/local/bin, /usr/local/lib)
- Current Phase 1 installations
- Python packages

**Output example:**
```
Checking Phase 1 Build System dependencies...

✓ Build script found

Checking required tools:
  ✓ git
  ✓ cmake
  ✓ make
  ✓ gcc
  ✓ python3
  ✓ pip

Installation targets:
  ✓ /usr/local/bin exists
  ✓ /usr/local/lib exists

Current Phase 1 installations:
  ✓ rtl_433 installed
  ! dump1090 not installed
  ✓ ffmpeg installed
  ✓ rtl-sdr library installed
```

### `make install`
Builds and installs all Phase 1 packages.

**What it does:**
1. Calls `scripts/phase1-build.sh` with no arguments
2. Checks system dependencies
3. Downloads source code
4. Builds rtl-sdr, ffmpeg, rtl-433, dump1090-fa
5. Installs to /usr/local
6. Updates Python packages
7. Runs verification tests

**Time:** 70-90 minutes  
**Disk space:** ~1 GB

**Usage:**
```bash
make install
```

### `make remove`
Removes all Phase 1 installations completely.

**What it does:**
1. Calls `scripts/phase1-build.sh --remove`
2. Removes binaries from /usr/local/bin
3. Removes libraries from /usr/local/lib
4. Removes headers from /usr/local/include
5. Removes build artifacts
6. Removes source code
7. Resets logs directory

**Safety:** Requires interactive confirmation before proceeding

**Usage:**
```bash
make remove
```

### `make clean`
Removes build artifacts while preserving source code.

**What it removes:**
- `build/` directory (CMake/make artifacts)

**What it preserves:**
- `sources/` directory (downloaded source code)
- Installed binaries and libraries
- Logs and documentation

**Usage:**
```bash
make clean
```

**Use case:** Free up disk space without re-downloading sources

### `make distclean`
Complete cleanup - removes everything except the Makefile and documentation.

**What it removes:**
- `build/` directory
- `sources/` directory
- `logs/` directory
- `setup-env.sh`
- `rollback.sh`

**What it preserves:**
- Installed binaries and libraries
- All documentation files
- Makefile and scripts

**Usage:**
```bash
make distclean
```

**Use case:** Clean the build system completely before archiving or repurposing

**Combined workflow:**
```bash
# Remove everything including installed packages
make remove && make distclean
```

### `make verify`
Verifies that all Phase 1 packages are properly installed and working.

**What it checks:**
- Binary locations and functionality
- Library presence
- Python packages

**Output example:**
```
Verifying Phase 1 installations...

Checking binaries:
  ✓ rtl_433 at /usr/local/bin/rtl_433
rtl_433 version 25.12 branch  at 202512121350 inputs file rtl_tcp RTL-SDR SoapySDR with TLS
  ✓ dump1090 at /usr/local/bin/dump1090
  ✓ ffmpeg at /usr/local/bin/ffmpeg
ffmpeg version 7.1

Checking libraries:
  ✓ librtlsdr.so found
  ✓ ffmpeg libraries found

Checking Python packages:
  ✓ All Python packages installed
```

**Usage:**
```bash
make verify
```

**Use case:** After installation, verify everything is working

### `make info`
Shows system information about the build setup.

**What it displays:**
- Project root directory
- Install prefix
- Build script location
- Directory structure
- List of documentation files

**Usage:**
```bash
make info
```

## Environment Variables

### `INSTALL_PREFIX`
Specifies where to install Phase 1 packages.

**Default:** `/usr/local`

**Usage:**
```bash
# Install to custom location
make install INSTALL_PREFIX=/opt/radiokiosk

# Remove from custom location
make remove INSTALL_PREFIX=/opt/radiokiosk
```

**Note:** Most targets use the default `/usr/local`. Requires sudo for installation/removal.

## Common Workflows

### Initial Setup

```bash
# 1. Check dependencies first
make test

# 2. Install all packages
make install

# 3. Verify everything is working
make verify

# 4. Load environment
source setup-env.sh
```

### Clean Rebuild

```bash
# 1. Remove all installations
make remove

# 2. Clean build artifacts
make clean

# 3. Build fresh
make install

# 4. Verify
make verify
```

### Complete Reset

```bash
# 1. Remove installations
make remove

# 2. Remove all build artifacts and sources
make distclean

# 3. Build from scratch
make install
```

### Disk Space Management

```bash
# If sources already downloaded, free up build space
make clean          # Removes ~100-200 MB

# If you want to download sources again
make distclean       # Removes all (~700 MB)
```

## Makefile Structure

```makefile
.PHONY targets:
  - help
  - test / check
  - install
  - remove
  - clean
  - distclean
  - verify
  - info

Variables:
  - RED, GREEN, YELLOW, BLUE, NC (colors)
  - SCRIPT_DIR, BUILD_SCRIPT, PROJECT_ROOT, INSTALL_PREFIX
```

## Troubleshooting

### "make: command not found"
Install GNU make:
```bash
sudo apt-get install build-essential
```

### "Build script not found"
Ensure you're in the project root:
```bash
cd /home/iw0fbb/git/RadioKiosk-BuildTools
```

### Makefile targets not showing
The Makefile uses ANSI color codes. If colors don't display, it's just cosmetic:
```bash
# Still works, just without colors
make help
```

### Permission denied when removing
The `make remove` target requires sudo. It will prompt for password.

### Stuck in install
If the build seems stuck:
1. Check the log: `tail -f logs/phase1-build.log`
2. This is normal for ffmpeg (can take 30-60 minutes)
3. To stop: Press Ctrl+C (safe, can restart)

## Integration with Other Tools

### Git
The Makefile doesn't modify git config, so you can safely use it in a git repository.

### Docker
To use in a Docker build:
```dockerfile
RUN cd /path/to/RadioKiosk-BuildTools && make install
```

### CI/CD
To use in CI/CD pipelines:
```bash
make test                    # Check dependencies
make install INSTALL_PREFIX=/app/phase1
make verify                  # Verify installation
```

## Makefile vs Shell Script

**Use `make` when:**
- You want a standard interface
- You prefer discovery (tab completion with targets)
- You like color-coded output
- You want to check dependencies first

**Use shell script directly when:**
- You need more control over build process
- You want to pass custom arguments
- You need to integrate into existing scripts

**Both work:**
```bash
# These are equivalent:
make install
./scripts/phase1-build.sh

# These are equivalent:
make remove
./scripts/phase1-build.sh --remove

# These are equivalent:
make test
./scripts/verify-prereqs.sh (not provided, but conceptually similar)
```

## Examples

### Example 1: First Time Installation

```bash
$ cd /home/iw0fbb/git/RadioKiosk-BuildTools

$ make
# (shows help)

$ make test
# (checks dependencies)

$ make install
# (builds and installs)
# (takes 70-90 minutes)

$ make verify
# (checks everything works)

$ source setup-env.sh
# (load environment)
```

### Example 2: Troubleshooting

```bash
$ # Something went wrong during build
$ tail -f logs/phase1-build.log
$ # (read the error)

$ # Clean up and retry
$ make remove
$ make clean
$ make install
```

### Example 3: Disk Space Issues

```bash
$ # Check what's taking space
$ du -sh sources build logs

$ # Free up build artifacts (keep sources)
$ make clean

$ # Or, completely reset (re-downloads sources)
$ make distclean
$ make install
```

### Example 4: Multiple Systems

```bash
# System 1: Install to /usr/local
$ make install

# System 2: Install to custom location
$ make install INSTALL_PREFIX=/opt/radiokiosk

# System 2: Remove from custom location
$ make remove INSTALL_PREFIX=/opt/radiokiosk
```

## Tips & Tricks

1. **Tab completion:** Makefile targets work with bash tab completion:
   ```bash
   make [TAB]  # Lists all targets
   ```

2. **Quiet mode:** Redirect output if you only want the final result:
   ```bash
   make test > /dev/null 2>&1 && echo "Dependencies OK"
   ```

3. **Chained targets:**
   ```bash
   make remove && make distclean && make install
   ```

4. **Background building:**
   ```bash
   nohup make install &
   tail -f logs/phase1-build.log
   ```

5. **Check before installing:**
   Always run `make test` first to verify dependencies

## Documentation References

For more information, see:

- **README.md** - Project overview
- **QUICK_REFERENCE.md** - Command reference
- **CLEAN_REBUILD_GUIDE.md** - Clean rebuild instructions
- **PHASE1_GUIDE.md** - Technical details
- **BUGFIX_*.md** - Bug fix documentation

---

**Makefile Version:** 1.0  
**Date:** December 28, 2026  
**Status:** Production Ready
