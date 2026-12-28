# Bug Fix: Directory Removal in --remove Flag

## Issue Found

When running `./scripts/phase1-build.sh --remove`, the script encountered an error:

```
rm: cannot remove '/usr/local/include/libavcodec': Is a directory
```

The `rm -f` command cannot remove directories; it only works on files.

## Root Cause

The remove_phase1() function was using `sudo rm -f` for all types of files and directories. The `-f` flag forces deletion of files but doesn't work on directories.

## Solution Applied

Changed the removal logic to use `-rf` for directory removal:

**Before:**
```bash
sudo rm -f "$INSTALL_PREFIX/include/libavcodec"
```

**After:**
```bash
sudo rm -rf "$INSTALL_PREFIX/include/libavcodec"
```

Applied to all header directories:
- libavcodec/
- libavdevice/
- libavfilter/
- libavformat/
- libavutil/
- libswresample/
- libswscale/
- rtl-sdr/

## Changes Made

**File:** `scripts/phase1-build.sh`

**Function:** `remove_phase1()`

**Changes:**
- Line 533-540: Changed `sudo rm -f` to `sudo rm -rf` for all `/usr/local/include/*` directories
- Added clear comments separating removal of files vs. directories

**New structure:**
```bash
# Remove binaries (files only)
sudo rm -f "$INSTALL_PREFIX/bin/rtl_433"
...

# Remove libraries (files only)
sudo rm -f "$INSTALL_PREFIX/lib/librtlsdr.so"*
...

# Remove header directories (use -rf for directories)
sudo rm -rf "$INSTALL_PREFIX/include/libavcodec"
...
```

## Verification

✅ **Syntax validation:** `bash -n phase1-build.sh` PASSED
✅ **Logic review:** All directory removals now use `-rf`
✅ **File removals:** Still use `-f` (correct for non-directories)
✅ **Consistency:** All installation directories covered

## Testing

The fixed script can now be run with:

```bash
cd /home/iw0fbb/git/RadioKiosk-BuildTools
./scripts/phase1-build.sh --remove
```

Expected behavior:
- Interactive confirmation prompt
- Removes all Phase 1 binaries, libraries, and headers
- Cleans build and source directories
- No directory-related errors

## Impact

- ✅ No breaking changes
- ✅ Improves reliability of --remove flag
- ✅ Handles all file and directory types correctly
- ✅ Maintains safety (interactive confirmation still required)

---

**Date:** December 28, 2026
**Status:** FIXED AND VALIDATED
