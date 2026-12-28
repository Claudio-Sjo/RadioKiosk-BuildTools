# RadioKiosk Phase 1 Build Guide

Complete guide to building and testing Phase 1 (essential packages) on this machine.

## Overview

**Goal**: Update 4 critical packages that are severely outdated in RaspiOS Bookworm:

1. **rtl-sdr** v0.6.0 → v2.0.3 (5+ major versions)
2. **ffmpeg** 5.1.9 → 7.x (better codec support)
3. **rtl-433** 22.11 → 25.12 (more radio sensors)
4. **dump1090-fa** 1.15 (2018) → 11.1 (6+ years)

**Time**: ~70-90 minutes (mostly compile time)  
**Disk required**: ~10GB  
**Installation**: `/usr/local`

---

## Step 0: Pre-Build Verification

Verify your system has all prerequisites:

```bash
bash /home/iw0fbb/git/RadioKiosk-BuildTools/scripts/verify-prereqs.sh
```

Expected output:
```
✓ git: installed
✓ cmake: installed
✓ libusb headers: found
... (all items should have ✓)
```

If any prerequisites are missing, the script will tell you what to install:
```bash
sudo apt-get install build-essential cmake git pkg-config ...
```

---

## Step 1: Run Phase 1 Build

```bash
cd /home/iw0fbb/git/RadioKiosk-BuildTools
bash scripts/phase1-build.sh
```

**What the script does:**

1. **Environment setup**
   - Verifies running as regular user (not root)
   - Creates log directories
   - Displays build plan

2. **System dependencies** (uses sudo)
   ```
   Installing: build-essential cmake git pkg-config libusb-1.0-0-dev ...
   ```

3. **Python packages** (via pip)
   ```
   Installing sgp4==2.27, aiohttp>=3.14.5, numpy>=2.0
   ```

4. **Build 4 packages** (each in its own phase):
   ```
   Fetching rtl-sdr v2.0.3... (clones from GitHub)
   Building rtl-sdr... (cmake + make)
   Installing rtl-sdr to /usr/local... (sudo)
   
   Fetching ffmpeg 7.1... (clones, ~40-60 min)
   Building ffmpeg... (configure + make)
   Installing ffmpeg... (sudo)
   
   [rtl-433 and dump1090-fa similar]
   ```

5. **Post-build tests**
   - Verifies libraries load
   - Tests binaries execute
   - Tests Python imports
   - Tests RadioKiosk integration

6. **Creates support scripts**
   - `setup-env.sh` - Add to PATH/LD_LIBRARY_PATH
   - `rollback.sh` - Uninstall if needed

7. **Generates report**
   - `logs/phase1-report.txt` - Summary of what was built

---

## Step 2: Understand the Output

During the build, you'll see:

```
[2024-12-28 09:37:00] RadioKiosk Phase 1 Build - ...
[2024-12-28 09:37:00] Project root: /home/iw0fbb/git/RadioKiosk-BuildTools
[2024-12-28 09:37:00] Build prefix: /usr/local
[2024-12-28 09:37:00] Parallel jobs: 8

[2024-12-28 09:37:05] Checking and installing system dependencies...
[2024-12-28 09:37:35] [✓] Dependencies installed

[2024-12-28 09:37:40] Updating Python packages via pip...
[2024-12-28 09:38:00] [✓] Python packages updated

[2024-12-28 09:38:05] Building rtl-sdr v2.0.3...
[2024-12-28 09:38:10] Fetching rtl-sdr (v2.0.3)...
[2024-12-28 09:38:15] [✓] rtl-sdr (v2.0.3) ready
[2024-12-28 09:38:15] Configuring rtl-sdr...
[2024-12-28 09:38:20] Compiling rtl-sdr (using 8 jobs)...
[2024-12-28 09:38:25] [✓] rtl-sdr v2.0.3 installed successfully

...
```

**Log files are saved** to:
- `logs/phase1-build.log` - Full build output
- `logs/phase1-report.txt` - Summary report

---

## Step 3: Verify Installation

After the build completes successfully, verify the installations:

```bash
# Source the new environment
source /home/iw0fbb/git/RadioKiosk-BuildTools/setup-env.sh

# Check versions
echo "=== rtl-sdr ==="
pkg-config --modversion librtlsdr

echo "=== ffmpeg ==="
ffmpeg -version | head -1

echo "=== rtl-433 ==="
rtl_433 -V

echo "=== dump1090-fa ==="
dump1090 --version

echo "=== Python packages ==="
python3 -c "import sgp4, aiohttp, numpy; print('sgp4, aiohttp, numpy OK')"
```

Expected output:
```
=== rtl-sdr ===
2.0.3

=== ffmpeg ===
ffmpeg version 7.1

=== rtl-433 ===
rtl_433 version 25.12

=== dump1090-fa ===
dump1090 V11.1

=== Python packages ===
sgp4, aiohttp, numpy OK
```

---

## Step 4: Test RadioKiosk Integration

```bash
cd /home/iw0fbb/git/RadioKiosk
source .venv/bin/activate

# Start RadioKiosk with a 10-second timeout
timeout 10 python3 -m radiokiosk || true
```

Expected output:
```
======== Running on http://0.0.0.0:8080 ========
(Press CTRL+C to quit)
```

This means RadioKiosk starts successfully with the new libraries!

---

## Step 5: What's Been Installed

All packages are now in `/usr/local`:

### Binaries
```
/usr/local/bin/
  rtl_433          ← Radio sensor decoder
  dump1090         ← Aircraft ADS-B receiver
```

### Libraries
```
/usr/local/lib/
  librtlsdr.so.0*          ← RTL-SDR library v2.0.3
  libavcodec.so.61*        ← FFmpeg codec library 7.x
  libavformat.so.61*       ← FFmpeg format library
  libswscale.so.6*         ← FFmpeg image scaling
  ... (20+ FFmpeg libraries)
```

### Headers
```
/usr/local/include/
  rtl-sdr.h               ← RTL-SDR API
  libavcodec/             ← FFmpeg headers
  libavformat/
  ... 
```

### Python
```
site-packages/
  sgp4/                   ← Satellite tracking (2.27)
  aiohttp/                ← Web framework (3.14.5+)
  numpy/                  ← Numerics (2.x)
```

---

## Troubleshooting

### "Build failed at ffmpeg" (most common)

FFmpeg is the largest package (~100MB source). Common issues:

**Issue**: `configure: command not found`
```
# Solution: Install autotools
sudo apt-get install automake autoconf libtool
```

**Issue**: Missing codec libraries
```
# Solution: Install all optional libraries
sudo apt-get install libx264-dev libx265-dev libvpx-dev libmp3lame-dev libopus-dev
```

**Issue**: Build takes forever or runs out of memory
```
# Solution: Reduce parallel jobs
JOBS=2 bash scripts/phase1-build.sh
```

### "rtl-433 build failed: requires librtlsdr"

This happens if rtl-sdr didn't install correctly. Check:
```bash
ls -la /usr/local/lib/librtlsdr.so*
pkg-config --cflags --libs librtlsdr
```

If missing, rebuild rtl-sdr only:
```bash
# Delete the rtl-433 build and retry full build
rm -rf /home/iw0fbb/git/RadioKiosk-BuildTools/build/rtl-433
bash scripts/phase1-build.sh
```

### "Permission denied" when installing

The build script uses `sudo` for install steps. Make sure your user is in the sudoers group:
```bash
groups $USER | grep sudo
```

If not:
```bash
sudo usermod -aG sudo $USER
# Then logout and login again
```

### "pkg-config not found" during build

FFmpeg or other tools looking for dependencies:
```bash
sudo apt-get install pkg-config
export PKG_CONFIG_PATH=/usr/local/lib/pkgconfig:$PKG_CONFIG_PATH
```

---

## Rollback (If Needed)

If something goes wrong and you need to remove Phase 1 installations:

```bash
bash /home/iw0fbb/git/RadioKiosk-BuildTools/rollback.sh
```

Or manually:
```bash
# Remove binaries
sudo rm -f /usr/local/bin/rtl_433 /usr/local/bin/dump1090

# Remove libraries
sudo rm -f /usr/local/lib/librtlsdr.so* /usr/local/lib/libav*.so*

# Remove Python packages
pip uninstall -y sgp4 aiohttp numpy

# Clean build artifacts (optional)
rm -rf /home/iw0fbb/git/RadioKiosk-BuildTools/build/*
rm -rf /home/iw0fbb/git/RadioKiosk-BuildTools/sources/*/
```

Then you can retry the build.

---

## Testing on This VM

**What CAN be tested:**
- ✅ Compilation succeeds (no build errors)
- ✅ Binaries exist and are executable
- ✅ Libraries load without errors
- ✅ Version strings match expected (rtl_433 -V, etc.)
- ✅ RadioKiosk service starts with new libraries
- ✅ RadioKiosk API endpoints respond (via curl)
- ✅ Python imports work (sgp4, aiohttp, numpy)

**What CANNOT be tested on this VM:**
- ❌ Actual radio reception (no RTL dongle)
- ❌ Audio output quality (VM audio flaky)
- ❌ Performance on Raspberry Pi (this is x86-64, Pi is ARM64)
- ❌ Real-time ADS-B/AIS decoding (no signals)

**For complete validation**: Deploy to Raspberry Pi with RTL-SDR hardware

---

## Next Steps

After Phase 1 succeeds:

### Option A: Deploy to Raspberry Pi
```bash
# Copy RadioKiosk-BuildTools to Raspberry Pi
rsync -av /home/iw0fbb/git/RadioKiosk-BuildTools/ pi@raspberrypi:/home/pi/RadioKiosk-BuildTools/

# SSH into Pi
ssh pi@raspberrypi

# Run Phase 1 there
bash RadioKiosk-BuildTools/scripts/phase1-build.sh

# Test with real hardware
rtl_433 -f 433.92M -s 1M
```

### Option B: Run Phase 2 (Optional Hobby Features)
When ready to add:
- **rtl-ais** - Ship tracking
- **readsb** - Modern ADS-B receiver
- **welle-io** - DAB+ receiver
- **direwolf** - APRS
- **sdrpp** - Expert SDR features

(Phase 2 script TBD)

---

## Monitoring Build Progress

In another terminal, you can watch the build:

```bash
# Watch build log in real-time
tail -f /home/iw0fbb/git/RadioKiosk-BuildTools/logs/phase1-build.log

# Check disk usage
watch -n 5 'du -sh /home/iw0fbb/git/RadioKiosk-BuildTools/build/*'

# Check process activity
top -p $(pgrep -f "make|cmake" | tr '\n' ',')
```

---

## Success Criteria

Phase 1 is **complete when**:

1. ✅ Script exits with "Phase 1 build completed successfully!"
2. ✅ All 4 binaries exist:
   ```bash
   ls -la /usr/local/bin/{rtl_433,dump1090}
   ```
3. ✅ All libraries exist:
   ```bash
   ls -la /usr/local/lib/librtlsdr.so* /usr/local/lib/libav*.so*
   ```
4. ✅ Version checks pass:
   ```bash
   source setup-env.sh
   rtl_433 -V | grep 25.12
   dump1090 --version | grep 11.1
   ```
5. ✅ RadioKiosk starts:
   ```bash
   timeout 5 python3 -m radiokiosk
   ```

---

## Support & Documentation

- **README.md** - Project overview and structure
- **phase1-versions.conf** - Version configuration
- **logs/phase1-build.log** - Full build log
- **logs/phase1-report.txt** - Summary report
- **setup-env.sh** - Environment configuration (auto-generated)
- **rollback.sh** - Uninstall script (auto-generated)

---

**Start the build:**

```bash
bash /home/iw0fbb/git/RadioKiosk-BuildTools/scripts/phase1-build.sh
```

**Estimated time**: 70-90 minutes  
**Disk usage**: ~5-7GB (temporary during build)
