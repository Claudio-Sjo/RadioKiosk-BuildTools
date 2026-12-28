# Package Cleanup Guide - Phase 1

Complete guide to identifying and removing old RaspiOS packages before building Phase 1.

## Why Clean Up Old Packages?

When you build Phase 1 and install to `/usr/local`, the system might still have old versions installed to `/usr` from RaspiOS Bookworm:

```
/usr/bin/rtl_433          ← Old version (22.11)
/usr/lib/librtlsdr.so     ← Old version (0.6.0)
/usr/local/bin/rtl_433    ← New version (25.12) ← We want this!
/usr/local/lib/librtlsdr.so ← New version (2.0.3) ← We want this!
```

Your system's PATH and LD_LIBRARY_PATH will find `/usr/local` first (usually), but to be safe, it's better to remove the old system versions entirely.

## Automatic Cleanup

The easiest way is to let Phase 1 handle it:

```bash
bash scripts/phase1-build.sh
```

During startup, it will ask:
```
Check for and clean up old system packages? (y/N)
```

Answer `y` to automatically:
1. Scan for old RaspiOS packages
2. List what will be removed
3. Ask for confirmation
4. Remove packages safely
5. Auto-remove unused dependencies

## Manual Cleanup

If you prefer to do it manually or need more control:

```bash
bash scripts/cleanup-old-packages.sh
```

This standalone script:
- Checks for all old packages
- Shows versions and descriptions
- Asks for confirmation
- Removes each package individually
- Reports any issues

## What Gets Removed?

### Core Radio Packages

**rtl-sdr (System Package 0.6.0)**
```bash
sudo apt-get remove -y rtl-sdr librtlsdr0 librtlsdr-dev
```
- Removes: `/usr/bin/rtl_*`, `/usr/lib/librtlsdr.*`
- Replaced by: Phase 1 rtl-sdr v2.0.3 to `/usr/local`

**ffmpeg (System Package 5.1.9)**
```bash
sudo apt-get remove -y ffmpeg
```
- Removes: `/usr/bin/ffmpeg`, `/usr/lib/libav*.so*`
- Replaced by: Phase 1 ffmpeg 7.1 to `/usr/local`

**rtl-433 (System Package 22.11)**
```bash
sudo apt-get remove -y rtl-433
```
- Removes: `/usr/bin/rtl_433`
- Replaced by: Phase 1 rtl-433 25.12 to `/usr/local`

**dump1090-mutability (System Package 1.15 from 2018)**
```bash
sudo apt-get remove -y dump1090-mutability
```
- Removes: `/usr/bin/dump1090-mutability` or similar
- Replaced by: Phase 1 dump1090-fa v11.1 to `/usr/local`

### Optional Radio Packages

These are only installed if you used `install.sh --ham`:

**rtl-ais (AIS decoder)**
```bash
sudo apt-get remove -y rtl-ais
```

**readsb (Alternative to dump1090)**
```bash
sudo apt-get remove -y readsb
```

**direwolf (APRS)**
```bash
sudo apt-get remove -y direwolf
```

## Full Manual Cleanup

If you want to do everything manually:

```bash
# Check what's installed
dpkg -l | grep -E "rtl-sdr|rtl-433|dump1090|ffmpeg|direwolf|rtl-ais|readsb"

# Remove all radio packages
sudo apt-get remove -y rtl-sdr librtlsdr0 librtlsdr-dev ffmpeg rtl-433 dump1090-mutability

# Optional: remove hobby packages
sudo apt-get remove -y rtl-ais readsb direwolf

# Clean up unused dependencies
sudo apt-get autoremove -y

# Verify removal
dpkg -l | grep -E "rtl-sdr|rtl-433|dump1090|ffmpeg" || echo "All removed!"
```

## Checking Before Cleanup

Before removing packages, you can see exactly what will be affected:

```bash
# Show all installed radio-related packages
dpkg -l | grep -E "rtl-sdr|rtl-433|dump1090|ffmpeg|direwolf|rtl-ais|readsb"

# Show specific package details
dpkg -l | grep rtl-sdr
apt show rtl-sdr

# Show what depends on a package (before removing)
apt-cache depends rtl-sdr
```

## After Cleanup

After removing old packages, verify:

```bash
# Should show nothing or only development files
dpkg -l | grep -E "rtl-sdr|rtl-433|dump1090|ffmpeg"

# Check binaries are gone from /usr
which rtl_433         # Should show nothing or /usr/local/bin/rtl_433
which dump1090        # Should show nothing or /usr/local/bin/dump1090
```

## PATH and Library Priority

Even if you don't remove old packages, the new ones take priority:

```bash
# After Phase 1 build, load environment
source setup-env.sh

# This adds /usr/local/bin first in PATH
echo $PATH          # /usr/local/bin:... 

# Check which binary is used
which rtl_433       # Should show /usr/local/bin/rtl_433

# Check which library is loaded
ldd /usr/local/bin/rtl_433 | grep librtlsdr
# Should show /usr/local/lib/librtlsdr.so.0 (new version)
```

## Reverting Cleanup

If you accidentally remove packages and need them back:

```bash
# Reinstall from RaspiOS repositories
sudo apt-get install rtl-sdr ffmpeg rtl-433 dump1090-mutability
```

However, after Phase 1 build, you won't need the old versions since you have newer ones in `/usr/local`.

## Recommended Workflow

```bash
# 1. Check what's installed
dpkg -l | grep -E "rtl-sdr|rtl-433|dump1090|ffmpeg"

# 2. Run cleanup (automatic or manual)
bash scripts/cleanup-old-packages.sh
# OR during build: bash scripts/phase1-build.sh (choose yes)

# 3. Verify cleanup
dpkg -l | grep -E "rtl-sdr|rtl-433|dump1090|ffmpeg" || echo "Clean!"

# 4. Build Phase 1
bash scripts/phase1-build.sh

# 5. Load environment
source setup-env.sh

# 6. Verify new versions are used
rtl_433 -V          # Should show 25.12
dump1090 --version  # Should show V11.1
```

## Conflict Resolution

If you encounter conflicts during removal:

```bash
# If a package can't be removed due to dependencies
sudo apt-get remove -y --allow-unauthenticated rtl-sdr

# Force removal if necessary (not recommended)
sudo dpkg --remove --force-all rtl-sdr

# Clean up broken dependencies
sudo apt-get autoremove -y
sudo apt-get autoclean -y
```

## System State After Cleanup

After cleanup but before Phase 1 build:

```
/usr/bin/              (old radio binaries removed)
/usr/lib/              (old radio libraries removed)
/usr/local/            (empty, waiting for Phase 1)
```

After Phase 1 build:

```
/usr/bin/              (clean, no conflicts)
/usr/lib/              (clean, no conflicts)
/usr/local/bin/
  ├── rtl_433          ← NEW 25.12
  └── dump1090         ← NEW 11.1

/usr/local/lib/
  ├── librtlsdr.so.*   ← NEW 2.0.3
  ├── libavcodec.so.*  ← NEW 7.1
  └── ...              ← Other FFmpeg libs
```

## Documentation

- **PACKAGE_CLEANUP_GUIDE.md** - This file (what packages get removed)
- **cleanup-old-packages.sh** - Automatic cleanup script
- **phase1-build.sh** - Calls cleanup script during build (optional)
- **rollback.sh** - Removes Phase 1 installations

## Support

For issues with package removal:

1. Check what's installed:
   ```bash
   dpkg -l | grep -E "package-name"
   ```

2. Run the cleanup script to see what it would remove:
   ```bash
   bash scripts/cleanup-old-packages.sh
   ```

3. If cleanup fails, check the logs:
   ```bash
   apt-get install -f      # Fix broken dependencies
   sudo apt-get autoremove # Clean up unused
   ```

4. Then retry:
   ```bash
   bash scripts/cleanup-old-packages.sh
   ```

---

**TL;DR**: Run `bash scripts/cleanup-old-packages.sh` before Phase 1 build to remove old RaspiOS versions. Or answer `y` when phase1-build.sh asks about cleanup. This prevents conflicts and ensures new versions from `/usr/local` are used.
