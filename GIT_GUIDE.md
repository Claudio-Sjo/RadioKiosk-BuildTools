# Git Repository Guide

## Overview

The RadioKiosk-BuildTools project is now a proper git repository with:
- **License:** BSD 3-Clause License
- **Initial Commit:** Complete Phase 1 build system
- **Tracked Files:** 33 essential files
- **.gitignore:** Comprehensive exclusion rules
- **.gitattributes:** Proper line ending configuration

## Repository Information

```
Repository: RadioKiosk-BuildTools
Type: Git
License: BSD 3-Clause
Main Branch: main
Initial Commit: cb34214
Tracked Files: 33
Ignored Size: ~546 MB (sources/ + build/ + logs/)
```

## What's Tracked

### Source Code
- `scripts/` - Build scripts and utilities
- `Makefile` - Main user interface
- `phase1-versions.conf` - Version specifications

### Documentation
- `README.md` - Project overview
- `MAKEFILE_GUIDE.md` - Makefile documentation
- `PHASE1_GUIDE.md` - Technical guide
- `QUICKSTART.txt` - Getting started
- `QUICK_REFERENCE.md` - Command reference
- Multiple bug fix and feature guides

### Configuration
- `.gitignore` - Git exclusion rules
- `.gitattributes` - Line ending configuration
- `LICENSE` - BSD 3-Clause license

### Scripts
- `phase1-build.sh` - Main build orchestration
- `cleanup-old-packages.sh` - Old package removal
- `verify-prereqs.sh` - Prerequisite checking
- `rebuild-ffmpeg.sh` - FFmpeg rebuild utility

## What's Ignored

### Large Build Directories
```
sources/     - Downloaded source code (636 MB)
build/       - Build artifacts (15 MB)
logs/        - Build logs (8 KB)
```

### Temporary Files
```
*.o, *.a, *.so - Object/library files
CMakeCache.txt - CMake cache
__pycache__/   - Python cache
*.swp, *~      - Editor temp files
```

### Generated Files
```
setup-env.sh   - Generated at build time
rollback.sh    - Generated at build time
```

### Secrets and Credentials
```
*.key, *.pem   - Private keys
credentials.json - API credentials
.env.local     - Local environment variables
secrets/       - Secrets directory
```

## Clone and Use

### Clone the Repository

```bash
git clone https://github.com/user/RadioKiosk-BuildTools.git
cd RadioKiosk-BuildTools
```

### View History

```bash
# See all commits
git log

# See commit details
git log --oneline
git log --stat
git log -p

# See specific file history
git log -- scripts/phase1-build.sh
```

### Check Status

```bash
# Current status
git status

# Short status
git status --short

# File differences
git diff
```

## Working with the Repository

### Make Changes

```bash
# Edit files
nano scripts/phase1-build.sh

# Check what changed
git diff

# Stage changes
git add scripts/phase1-build.sh

# Commit changes
git commit -m "Description of changes"
```

### Create Branches

```bash
# Create new branch
git checkout -b feature/add-new-package

# Make changes
# ... edit files ...

# Commit changes
git add .
git commit -m "Add new package support"

# Switch back to main
git checkout main

# Merge changes
git merge feature/add-new-package
```

### View Changes

```bash
# See unstaged changes
git diff

# See staged changes
git diff --staged

# See changes in a file
git diff scripts/phase1-build.sh

# See commits affecting a file
git log -- scripts/phase1-build.sh
```

## Best Practices

### Commit Messages

Write clear, descriptive commit messages:

```bash
# Good
git commit -m "Fix ffmpeg library path issue

- Add LD_LIBRARY_PATH to setup-env.sh
- Document ldconfig requirement
- Update POST_BUILD_SETUP.md"

# Not good
git commit -m "fix stuff"
```

### Regular Commits

```bash
# After each logical change
git add changed-files
git commit -m "Describe the change"

# Not too big, not too small
# Should be reviewable in one pass
```

### Before Push

```bash
# Review changes before committing
git diff

# Check commit history
git log -5

# Verify branch is correct
git status
```

## .gitignore Explanation

The `.gitignore` file excludes:

1. **Build artifacts** - Regenerated on each build
2. **Downloaded sources** - Re-downloaded on clean build
3. **Build logs** - Regenerated, not needed
4. **Generated scripts** - Created at build time
5. **Editor files** - Personal development choices
6. **System files** - OS-specific, not needed
7. **Credentials** - Security critical
8. **Dependencies** - Installed via package managers

## .gitattributes Explanation

The `.gitattributes` file ensures:

1. **Consistent line endings** - LF on all systems
2. **Proper binary handling** - No corruption
3. **Text vs binary** - Correct diff handling
4. **Merge behavior** - Smart conflict resolution

```
* text=auto              # Auto-detect text files
*.sh text eol=lf         # Shell scripts use LF
*.png binary             # Binary files marked as binary
```

## Repository Rules

1. **Never commit generated files** - `.gitignore` prevents most
2. **Never commit secrets** - Credentials are ignored
3. **Never commit large binaries** - Build artifacts are ignored
4. **Always commit documentation** - Guides are tracked
5. **Always commit scripts** - Source code is tracked
6. **Keep history clean** - Use meaningful commits

## Useful Git Commands

```bash
# View current branch
git branch

# Create new branch
git checkout -b feature-name

# Switch branch
git checkout branch-name

# Delete branch
git branch -d branch-name

# Stash changes
git stash

# Apply stashed changes
git stash pop

# Revert a file
git checkout -- filename

# Revert last commit (dangerous!)
git reset --hard HEAD~1

# See what files are ignored
git check-ignore -v

# Add ignored file anyway
git add -f filename

# Remove file from git but keep locally
git rm --cached filename
```

## Common Workflows

### Update from Remote

```bash
# Fetch updates
git fetch

# Merge updates
git merge origin/main

# Or both at once
git pull
```

### Push Changes

```bash
# Push to main branch
git push origin main

# Push new branch
git push origin feature-name

# Push all branches
git push --all
```

### Clean Up

```bash
# Clean ignored files
git clean -fd

# Remove untracked files
git clean -fdx

# Dry run first
git clean -fdx --dry-run
```

## License Information

This project is licensed under the **BSD 3-Clause License**.

See `LICENSE` file for full text.

### What you can do:
- ✅ Use commercially
- ✅ Modify the code
- ✅ Distribute modified versions
- ✅ Private use

### What you must do:
- ✅ Include license and copyright notice
- ✅ Provide list of changes
- ✅ Include disclaimer of liability

### What you can't do:
- ❌ Use trademark without permission
- ❌ Claim warranty

## GitHub/GitLab Setup (Optional)

To push to GitHub or GitLab:

```bash
# Add remote
git remote add origin https://github.com/Claudio-Sjo/RadioKiosk-BuildTools.git

# Push to remote
git push -u origin main
```

**Remote already configured:**
- URL: https://github.com/Claudio-Sjo/RadioKiosk-BuildTools
- Ready to push when you have authentication set up

**Authentication options:**
1. **Personal Access Token** (recommended)
   - Create at GitHub Settings > Developer settings > Personal access tokens
   - Use token as password when pushing

2. **SSH Keys** (most secure)
   - Generate: `ssh-keygen -t ed25519`
   - Add to GitHub Settings > SSH and GPG keys
   - Use: `git@github.com:Claudio-Sjo/RadioKiosk-BuildTools.git`

3. **GitHub CLI**
   - Install from https://cli.github.com/
   - Authenticate: `gh auth login`
   - Push: `git push -u origin main`

## Troubleshooting

### "fatal: not a git repository"
```bash
cd /home/iw0fbb/git/RadioKiosk-BuildTools
```

### "gpg failed to sign the data"
```bash
git config --global commit.gpgsign false
```

### "Permission denied" when pushing
```bash
# Use SSH keys
git remote set-url origin git@github.com:user/repo.git
```

### "detached HEAD state"
```bash
git checkout main
```

## Git Cheat Sheet

| Command | Purpose |
|---------|---------|
| `git status` | Check current status |
| `git add .` | Stage all changes |
| `git commit -m "msg"` | Commit changes |
| `git push` | Push to remote |
| `git pull` | Fetch and merge |
| `git log` | View history |
| `git diff` | See changes |
| `git branch` | List branches |
| `git checkout -b name` | Create branch |
| `git merge branch` | Merge branch |

---

**Repository Status:** ✅ Ready for version control  
**License:** BSD 3-Clause  
**Initial Commit:** cb34214  
**Tracked Files:** 33
