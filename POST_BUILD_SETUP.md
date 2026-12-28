# Post-Build Setup Instructions

## Overview

After running `make install`, you need to perform a couple of setup steps to get everything working properly.

## Issue

After build completes, running ffmpeg shows:
```
/usr/local/bin/ffmpeg: error while loading shared libraries: libavdevice.so.61: cannot open shared object file: No such file or directory
```

This is **not** an installation error - the libraries ARE installed correctly. It's just a path configuration issue.

## Solution: 2 Simple Steps

### Step 1: Register Libraries with System (One-Time)

```bash
sudo ldconfig
```

This updates the system's library cache so it knows where to find the ffmpeg libraries.

**Result:** After this, ffmpeg and all other binaries work without any additional setup.

### Step 2: Load Environment for Current Session (Always)

```bash
source setup-env.sh
```

This sets up PATH and LD_LIBRARY_PATH for your current shell session.

**Result:** All RadioKiosk Phase 1 packages are ready to use.

## Full Recommended Workflow

```bash
# After 'make install' completes:

# 1. Register libraries (one-time, requires sudo)
sudo ldconfig

# 2. Load environment (every new shell)
source setup-env.sh

# 3. Verify everything works
make verify

# 4. Test the packages
/usr/local/bin/ffmpeg -version
/usr/local/bin/rtl_433 -V
/usr/local/bin/dump1090 --help
```

## Permanent Setup (Optional)

To make the environment load automatically every time you open a shell:

**Add to your `.bashrc` or `.bash_profile`:**

```bash
# RadioKiosk Phase 1 environment
if [ -f /home/iw0fbb/git/RadioKiosk-BuildTools/setup-env.sh ]; then
    source /home/iw0fbb/git/RadioKiosk-BuildTools/setup-env.sh
fi
```

Then:
```bash
source ~/.bashrc
```

## What Gets Set Up

The `setup-env.sh` script automatically sets:

```bash
export PATH="/usr/local/bin:$PATH"
export LD_LIBRARY_PATH="/usr/local/lib:/usr/local/lib/x86_64-linux-gnu:$LD_LIBRARY_PATH"
export PKG_CONFIG_PATH="/usr/local/lib/pkgconfig:$PKG_CONFIG_PATH"
```

This makes:
- Binaries findable in PATH
- Shared libraries findable by the dynamic linker
- Package configuration findable by build tools

## Verification

After setup, verify everything:

```bash
make verify
```

Expected output:
```
Verifying Phase 1 installations...

Checking binaries:
  ✓ rtl_433 at /usr/local/bin/rtl_433
  ✓ dump1090 at /usr/local/bin/dump1090
  ✓ ffmpeg at /usr/local/bin/ffmpeg

Checking libraries:
  ✓ librtlsdr.so found
  ✓ ffmpeg libraries found

Checking Python packages:
  ✓ All Python packages installed
```

## Troubleshooting

### "ffmpeg: command not found"
Make sure PATH is set:
```bash
source setup-env.sh
echo $PATH | grep /usr/local/bin
```

### "libavdevice.so.61: cannot open shared object file"
Make sure LD_LIBRARY_PATH is set:
```bash
source setup-env.sh
echo $LD_LIBRARY_PATH | grep /usr/local/lib
```

### "sudo: command not found"
If you don't have sudo, just use:
```bash
source setup-env.sh
```
This works without sudo registration.

## What Was Installed

By location:

**Binaries:**
- `/usr/local/bin/rtl_433` - Radio sensor decoder
- `/usr/local/bin/dump1090` - Aircraft tracking
- `/usr/local/bin/ffmpeg` - Media encoder
- `/usr/local/bin/view1090` - Interactive viewer (optional)

**Libraries:**
- `/usr/local/lib/librtlsdr.so*` - RTL-SDR library
- `/usr/local/lib/libav*.so*` - FFmpeg libraries

**Headers:**
- `/usr/local/include/rtl-sdr/` - RTL-SDR headers
- `/usr/local/include/libav*/` - FFmpeg headers

**Python packages:**
- sgp4 - Satellite tracking
- aiohttp - Web server
- numpy - Numerics

## Testing RadioKiosk with New Libraries

After setup:

```bash
cd /home/iw0fbb/git/RadioKiosk
source .venv/bin/activate
source /home/iw0fbb/git/RadioKiosk-BuildTools/setup-env.sh
python3 -m radiokiosk
```

## Summary

| Task | Command |
|------|---------|
| Register libraries (one-time) | `sudo ldconfig` |
| Load environment (per shell) | `source setup-env.sh` |
| Verify setup | `make verify` |
| Auto-load on login | Add to `.bashrc` |

That's it! After these two steps, everything works.

---

**Next Steps:**
1. Run `sudo ldconfig`
2. Run `source setup-env.sh`
3. Run `make verify`
4. Use the packages!
