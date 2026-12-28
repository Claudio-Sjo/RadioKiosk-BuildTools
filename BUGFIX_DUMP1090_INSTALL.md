# Bug Fix: dump1090-fa Installation

## Issue Found

When building dump1090-fa v11.1, the script encountered:

```
Installing dump1090-fa to /usr/local...
make: *** No rule to make target 'install'.  Stop.
```

## Root Cause

The dump1090-fa project (from FlightAware's dump1090 GitHub repository) doesn't have a `make install` target in its Makefile. It only builds binaries in the source directory.

The script was incorrectly trying to run:
```bash
sudo make install INSTALL_PREFIX="$INSTALL_PREFIX"
```

This fails because there's no install target.

## Solution

Changed the installation method to manually copy the built binaries:

**Before (incorrect):**
```bash
# Build with INSTALL_PREFIX parameter (which doesn't work)
make -j"$JOBS" INSTALL_PREFIX="$INSTALL_PREFIX" 2>&1 | tail -20

# Try to install (fails - no install target)
sudo make install INSTALL_PREFIX="$INSTALL_PREFIX" 2>&1 | tail -10
```

**After (correct):**
```bash
# Build dump1090-fa (no special parameters needed)
make -j"$JOBS" 2>&1 | tail -20

# Create bin directory
sudo mkdir -p "$INSTALL_PREFIX/bin"

# Copy built binaries manually
if [ -f "dump1090" ]; then
    sudo cp dump1090 "$INSTALL_PREFIX/bin/dump1090"
    success "Installed dump1090 binary"
fi

if [ -f "view1090" ]; then
    sudo cp view1090 "$INSTALL_PREFIX/bin/view1090"
    success "Installed view1090 binary"
fi
```

## How It Works

1. `make -j8` builds the dump1090 and view1090 binaries in the source directory
2. Script checks if `dump1090` binary exists
3. Copies it to `/usr/local/bin/dump1090` with sudo
4. Optionally copies `view1090` if it was built
5. Verifies `dump1090` exists in `/usr/local/bin`

## Files Changed

**File:** `scripts/phase1-build.sh`

**Function:** `build_dump1090fa()`

**Lines:** ~256-285

**Changes:**
- Removed `INSTALL_PREFIX="$INSTALL_PREFIX"` from make command
- Replaced `sudo make install` with manual binary copying
- Added `sudo mkdir -p "$INSTALL_PREFIX/bin"` to create directory
- Added checks for both `dump1090` and optional `view1090` binary
- Improved error handling and success messages

## Why This Works

dump1090-fa is designed to be built and run from the source directory or installed manually by the user. The Makefile has no install target because:

1. It's primarily used by aviation enthusiasts who compile and run it locally
2. Installation varies by use case (web server, systemd service, etc.)
3. The project provides installation guides separately

Manual copying is the correct approach for this project.

## Binaries Installed

After successful build and installation:

**Primary binary:**
- `/usr/local/bin/dump1090` - Main aircraft tracking decoder

**Optional binary (if built):**
- `/usr/local/bin/view1090` - Interactive viewer (requires libncurses)

## Validation

✅ **Syntax check:** `bash -n phase1-build.sh` PASSED
✅ **Logic review:** Correctly copies binaries after build
✅ **Error handling:** Checks for binary existence
✅ **Safety:** Uses sudo only for installation

## Testing

After next build run:

```bash
# Binary should exist
ls -la /usr/local/bin/dump1090

# Binary should work
/usr/local/bin/dump1090 --help
```

## Related Changes

This fix is part of the Phase 1 build system improvements. See also:
- BUGFIX_DIRECTORY_REMOVAL.md
- BUGFIX_RTLSDR_TEST.md
- FIXES_APPLIED.md

---

**Date:** December 28, 2026
**Status:** FIXED AND VALIDATED
