# RadioKiosk Build Tools - Files Overview

## Summary

The build system is now complete with clean rebuild support. This document lists all available files and their purposes.

## Executable Scripts

### Main Build Scripts

#### `scripts/phase1-build.sh` ⭐ PRIMARY
The main build orchestration script. Build everything or use flags for specific actions.

**Usage:**
```bash
./scripts/phase1-build.sh                 # Interactive build
./scripts/phase1-build.sh --help          # Show help
./scripts/phase1-build.sh --remove        # Remove all Phase 1 installations
```

**What it does:**
- Checks system dependencies (installs with sudo)
- Fetches source code from GitHub
- Builds rtl-sdr v2.0.3, ffmpeg 7.x, rtl-433 v25.12, dump1090-fa v11.1
- Updates Python packages (sgp4, aiohttp, numpy)
- Runs verification tests
- Generates environment setup and rollback scripts
- Creates build report

**Features:**
- NEW: `--remove` flag for complete cleanup
- NEW: `--help` flag for usage info
- Interactive prompts for confirmation
- Comprehensive logging to `logs/phase1-build.log`
- Color-coded output

---

#### `scripts/cleanup-old-packages.sh` 
Detects and removes outdated RaspiOS packages that conflict with Phase 1 installations.

**Usage:**
```bash
bash scripts/cleanup-old-packages.sh
```

**What it removes:**
- Old rtl-sdr (v0.6.0 and system packages)
- Old ffmpeg (v5.1.9)
- Old rtl-433 (v22.11)
- Old dump1090 variants (mutability, etc.)
- Optional: rtl-ais, readsb, direwolf

**Called by:** phase1-build.sh (optional, prompted)

---

#### `scripts/rebuild-ffmpeg.sh` (Reference)
Standalone ffmpeg rebuild script. Useful for testing ffmpeg-only changes.

**Usage:**
```bash
bash scripts/rebuild-ffmpeg.sh
```

**Purpose:** Rebuilds ffmpeg with the latest configuration after the shared library fixes were applied.

---

## Documentation Files

### Quick Reference (START HERE)

#### `README.md` 
Main project README with quick start guide and overview.

**Contains:**
- Project overview
- Directory structure
- Quick start instructions (updated with --remove flag)
- What gets installed
- Build time estimates
- Troubleshooting

**Start here for:** General project info and getting started

---

#### `QUICKSTART.txt`
Fast getting-started guide for impatient users.

**Contains:**
- Minimal steps to run the build
- Basic verification
- Common issues and fixes

---

#### `QUICK_REFERENCE.md` ✨ NEW
Fast command reference for --remove flag and common workflows.

**Contains:**
- Command examples
- Recommended workflow
- What --remove cleans up
- Expected output
- Verification commands
- Common issues with solutions

**Best for:** Quick lookup of commands and workflows

---

### Detailed Guides

#### `PHASE1_GUIDE.md`
Complete technical guide to the Phase 1 build system.

**Contains:**
- Detailed architecture explanation
- Each package: version, source, purpose, build method
- Installation targets
- Build procedure walkthrough
- Testing procedure
- Troubleshooting
- Integration with RadioKiosk

**Best for:** Understanding how everything works

---

#### `CLEAN_REBUILD_GUIDE.md` ✨ NEW
Detailed guide to using the --remove flag and rebuilding from scratch.

**Contains:**
- What --remove does and doesn't do
- Step-by-step clean rebuild workflow
- What to expect at each step
- How to verify removal was successful
- Manual cleanup options
- Troubleshooting

**Best for:** Learning to use the new --remove feature

---

#### `PHASE1_UPDATE.md` ✨ NEW
Technical documentation of recent changes and improvements.

**Contains:**
- Changes made (--remove flag, --help flag, ffmpeg fixes)
- Current system state
- Recommended workflow
- Technical details of implementation
- Files modified/created
- Testing instructions

**Best for:** Understanding what changed and why

---

#### `USAGE_SUMMARY.txt` ✨ NEW
Summary of the new --remove feature and usage examples.

**Contains:**
- Feature overview
- Usage examples
- What gets removed
- What doesn't get removed
- Recommended workflow
- Troubleshooting
- Current system state

**Best for:** Quick overview of new features

---

### Reference Documentation

#### `PACKAGE_CLEANUP_GUIDE.md`
Guide to the old package cleanup functionality.

**Contains:**
- What old packages conflict with Phase 1
- Detection logic
- Removal options
- Safety considerations

---

#### `BUILD_SUMMARY.md`
Summary of the entire build system architecture and design.

**Contains:**
- Build system overview
- Directory structure
- Package information
- Installation targets
- Build sequence

---

#### `WORK_SUMMARY.md`
Summary of work done and decisions made during development.

**Contains:**
- Project history
- Key decisions
- Architecture choices
- Testing summary

---

#### `TEST_RESULTS.md`
Results from the test suite.

**Contains:**
- Test list
- Pass/fail status
- Test output
- Coverage summary

---

#### `INDEX.md`
Index of all documentation files with descriptions.

**Contains:**
- Complete file listing
- Purpose of each file
- Cross-references

---

### Configuration Files

#### `phase1-versions.conf`
Version pins for all packages.

**Contains:**
- rtl-sdr: v2.0.3
- ffmpeg: n7.1
- rtl-433: 25.12
- dump1090-fa: v11.1
- Python: sgp4==2.27, aiohttp>=3.14.5, numpy>=2.0

---

## Generated Files (After Build)

These files are created when you run the build script:

### `setup-env.sh`
Environment setup script that adds Phase 1 packages to PATH and LD_LIBRARY_PATH.

**Usage:**
```bash
source setup-env.sh
```

**Sets:**
- `PATH` - adds `/usr/local/bin`
- `LD_LIBRARY_PATH` - adds `/usr/local/lib`

---

### `rollback.sh`
Uninstall script for removing Phase 1 packages manually.

**Usage:**
```bash
bash rollback.sh
```

**Note:** Use `./scripts/phase1-build.sh --remove` instead (more comprehensive).

---

## Directory Structure

```
RadioKiosk-BuildTools/
│
├── 📋 Documentation (this level)
│   ├── README.md                      ← Start here
│   ├── QUICKSTART.txt                 ← Fast start
│   ├── QUICK_REFERENCE.md ✨ NEW      ← Command reference
│   ├── CLEAN_REBUILD_GUIDE.md ✨ NEW  ← Clean rebuild walkthrough
│   ├── PHASE1_UPDATE.md ✨ NEW        ← What changed
│   ├── USAGE_SUMMARY.txt ✨ NEW       ← Feature overview
│   ├── PHASE1_GUIDE.md                ← Technical guide
│   ├── PACKAGE_CLEANUP_GUIDE.md       ← Cleanup guide
│   ├── BUILD_SUMMARY.md               ← Build architecture
│   ├── WORK_SUMMARY.md                ← Development summary
│   ├── TEST_RESULTS.md                ← Test results
│   ├── INDEX.md                       ← File index
│   ├── FILES_OVERVIEW.md              ← This file
│   └── phase1-versions.conf           ← Version pins
│
├── 📁 scripts/
│   ├── phase1-build.sh ⭐             ← Main build script
│   ├── cleanup-old-packages.sh        ← Old package cleanup
│   └── rebuild-ffmpeg.sh              ← ffmpeg rebuild (reference)
│
├── 📁 sources/                         ← Cloned source code
│   ├── rtl-sdr/                       ← v2.0.3
│   ├── ffmpeg/                        ← n7.1
│   ├── rtl-433/                       ← v25.12
│   └── dump1090-fa/                   ← v11.1
│
├── 📁 build/                          ← Build artifacts
│   ├── rtl-sdr/                       ← CMake build
│   ├── ffmpeg/                        ← Autotools build
│   ├── rtl-433/                       ← CMake build
│   └── (dump1090-fa builds in source)
│
├── 📁 logs/                           ← Build logs
│   ├── phase1-build.log               ← Full build log
│   └── phase1-report.txt              ← Summary report
│
└── 📁 install/                        ← (Placeholder for install scripts)
```

## Usage Decision Tree

**Choose based on your need:**

```
Need to run a build?
├─ Yes, fresh start
│  └─ → Run: ./scripts/phase1-build.sh
│
├─ Yes, but clean everything first
│  └─ → Run: ./scripts/phase1-build.sh --remove
│      Then: ./scripts/phase1-build.sh
│
├─ Show me the help
│  └─ → Run: ./scripts/phase1-build.sh --help
│
└─ No, just want to understand
   ├─ Quick overview?
   │  └─ → Read: README.md, QUICKSTART.txt
   │
   ├─ How do I use --remove?
   │  └─ → Read: QUICK_REFERENCE.md, CLEAN_REBUILD_GUIDE.md
   │
   ├─ How does it all work?
   │  └─ → Read: PHASE1_GUIDE.md, BUILD_SUMMARY.md
   │
   └─ What's new in this version?
      └─ → Read: PHASE1_UPDATE.md, USAGE_SUMMARY.txt
```

## File Count and Organization

**Documentation:** 11 files
**Scripts:** 3 files  
**Configuration:** 1 file
**Generated:** 2 files (after build)
**Source directories:** 4 repositories
**Build directories:** 3 (rtl-sdr, ffmpeg, rtl-433; dump1090 in source)

**Total documentation size:** ~3-4 MB
**Total source size:** 636 MB
**Total build size:** 2-3 MB (varies by package)

## Getting Help

| Need | File to Read |
|------|-------------|
| Get started quickly | QUICKSTART.txt |
| Run the build | README.md |
| Use --remove flag | QUICK_REFERENCE.md, CLEAN_REBUILD_GUIDE.md |
| Understand everything | PHASE1_GUIDE.md |
| See what changed | PHASE1_UPDATE.md |
| Troubleshoot issues | PHASE1_GUIDE.md (Troubleshooting section) |
| Check test results | TEST_RESULTS.md |
| Find specific file | INDEX.md, FILES_OVERVIEW.md (this file) |

## Notes

- All documentation is in Markdown (.md) or plain text (.txt) format
- Scripts are bash shell scripts (.sh)
- Run scripts from the project root directory
- All commands shown use relative paths
- Read permissions OK; execute with `bash script.sh` or `./script.sh`

---

**Last updated:** December 28, 2024  
**Version:** Phase 1 Build System v1.5 (with --remove support)
