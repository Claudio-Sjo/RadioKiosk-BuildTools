# FFmpeg Library Path Fix

## Issue

After `make install` completes, ffmpeg binary fails to run:

```
/usr/local/bin/ffmpeg: error while loading shared libraries: libavdevice.so.61: cannot open shared object file: No such file or directory
```

## Root Cause

The ffmpeg shared libraries were successfully compiled and installed to `/usr/local/lib`, but the system's library cache hasn't been updated to find them.

**Solution:** Run `ldconfig` to register the libraries.

## Quick Fix

Run this command to register the libraries:

```bash
sudo ldconfig
```

Then verify ffmpeg works:

```bash
/usr/local/bin/ffmpeg -version
```

## Why This Happens

1. ✓ Libraries installed: `/usr/local/lib/libav*.so*`
2. ✓ Configuration exists: `/etc/ld.so.conf.d/usr-local.conf`
3. ✗ Cache not updated: `ldconfig` hasn't been run

The `/etc/ld.so.conf.d/usr-local.conf` file already contains `/usr/local/lib`, so we just need to refresh the cache.

## Verification

After running `sudo ldconfig`:

```bash
# Should now show the libraries
ldconfig -p | grep libavdevice

# Output should show:
# libavdevice.so.61 (libc6,x86-64) => /usr/local/lib/libavdevice.so.61

# ffmpeg should work
/usr/local/bin/ffmpeg -version
```

## Workaround (Without sudo)

If you can't use sudo, you can set the library path explicitly:

```bash
# Add to your shell profile or use directly
export LD_LIBRARY_PATH=/usr/local/lib:/usr/local/lib/x86_64-linux-gnu:$LD_LIBRARY_PATH

# Then ffmpeg will work
/usr/local/bin/ffmpeg -version
```

Or add to `setup-env.sh`:

```bash
source setup-env.sh
# This now includes the library path
/usr/local/bin/ffmpeg -version
```

## Automatic Solution

To make this automatic, add to `setup-env.sh`:

```bash
export LD_LIBRARY_PATH="/usr/local/lib:/usr/local/lib/x86_64-linux-gnu:$LD_LIBRARY_PATH"
```

## Full Solution for Build Script

The build script should:

1. After installation, try to run `sudo ldconfig`
2. If that fails, add instructions to the user
3. Add LD_LIBRARY_PATH to setup-env.sh automatically

## Recommended Action

```bash
# 1. Register libraries (requires sudo once)
sudo ldconfig

# 2. Then verify
make verify

# 3. Everything should work
source setup-env.sh
/usr/local/bin/ffmpeg -version
```

## Why It Works

- `/etc/ld.so.conf.d/usr-local.conf` tells the system to look in `/usr/local/lib`
- `ldconfig` reads this config and updates `/etc/ld.so.cache`
- System can then find libraries in `/usr/local/lib`

## Related

- `/etc/ld.so.conf` - Main library search configuration
- `/etc/ld.so.conf.d/` - Directory for additional configurations
- `/etc/ld.so.cache` - Cache of library locations (updated by ldconfig)

## References

- `man ldconfig` - Manual for ldconfig
- `man ld.so` - Manual for dynamic linker
- `/etc/ld.so.conf` - System library configuration

---

**Solution:** Run `sudo ldconfig` after `make install` completes, then libraries will be found automatically.

**Workaround:** Source `setup-env.sh` to set LD_LIBRARY_PATH automatically.
