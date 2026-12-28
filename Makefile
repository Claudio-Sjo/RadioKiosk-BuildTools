.PHONY: help install remove test check clean distclean

# Color codes for output
RED := \033[0;31m
GREEN := \033[0;32m
YELLOW := \033[1;33m
BLUE := \033[0;34m
NC := \033[0m # No Color

# Project paths
SCRIPT_DIR := scripts
BUILD_SCRIPT := $(SCRIPT_DIR)/phase1-build.sh
PROJECT_ROOT := $(shell pwd)
INSTALL_PREFIX ?= /usr/local

# Default target
.DEFAULT_GOAL := help

##############################################################################
# HELP
##############################################################################

help:
	@echo ""
	@echo "$(BLUE)RadioKiosk Phase 1 Build System$(NC)"
	@echo "=================================="
	@echo ""
	@echo "$(YELLOW)Usage:$(NC) make [TARGET]"
	@echo ""
	@echo "$(YELLOW)Targets:$(NC)"
	@echo "  $(GREEN)help$(NC)      - Show this help message (default)"
	@echo "  $(GREEN)test$(NC)      - Check dependencies and show what to install"
	@echo "  $(GREEN)check$(NC)     - Alias for 'test'"
	@echo "  $(GREEN)install$(NC)   - Build and install Phase 1 packages"
	@echo "  $(GREEN)remove$(NC)    - Remove all Phase 1 installations"
	@echo "  $(GREEN)clean$(NC)     - Remove build artifacts (keep sources)"
	@echo "  $(GREEN)distclean$(NC) - Remove everything (sources, builds, logs)"
	@echo ""
	@echo "$(YELLOW)Examples:$(NC)"
	@echo "  make test              # Check what needs to be installed"
	@echo "  make install           # Build and install everything"
	@echo "  make remove            # Remove all installations"
	@echo "  make clean             # Clean build artifacts"
	@echo ""
	@echo "$(YELLOW)Environment variables:$(NC)"
	@echo "  INSTALL_PREFIX=/usr/local (default)"
	@echo ""
	@echo "$(YELLOW)Documentation:$(NC)"
	@echo "  README.md              - Project overview"
	@echo "  QUICK_REFERENCE.md     - Quick command reference"
	@echo "  CLEAN_REBUILD_GUIDE.md - Clean rebuild instructions"
	@echo ""

##############################################################################
# TEST / CHECK - Verify dependencies without installing
##############################################################################

test: check

check:
	@echo "$(BLUE)Checking Phase 1 Build System dependencies...$(NC)"
	@echo ""
	
	@# Check if build script exists
	@if [ ! -f "$(BUILD_SCRIPT)" ]; then \
		echo "$(RED)✗ Build script not found: $(BUILD_SCRIPT)$(NC)"; \
		exit 1; \
	fi
	@echo "$(GREEN)✓ Build script found$(NC)"
	
	@# Check required tools
	@echo ""
	@echo "Checking required tools:"
	@command -v git >/dev/null 2>&1 && echo "  $(GREEN)✓ git$(NC)" || echo "  $(RED)✗ git$(NC)"
	@command -v cmake >/dev/null 2>&1 && echo "  $(GREEN)✓ cmake$(NC)" || echo "  $(RED)✗ cmake$(NC)"
	@command -v make >/dev/null 2>&1 && echo "  $(GREEN)✓ make$(NC)" || echo "  $(RED)✗ make$(NC)"
	@command -v gcc >/dev/null 2>&1 && echo "  $(GREEN)✓ gcc$(NC)" || echo "  $(RED)✗ gcc$(NC)"
	@command -v python3 >/dev/null 2>&1 && echo "  $(GREEN)✓ python3$(NC)" || echo "  $(RED)✗ python3$(NC)"
	@command -v pip >/dev/null 2>&1 && echo "  $(GREEN)✓ pip$(NC)" || echo "  $(RED)✗ pip$(NC)"
	
	@# Check installation targets
	@echo ""
	@echo "Installation targets:"
	@if [ -d "$(INSTALL_PREFIX)/bin" ]; then \
		echo "  $(GREEN)✓ $(INSTALL_PREFIX)/bin exists$(NC)"; \
	else \
		echo "  $(YELLOW)! $(INSTALL_PREFIX)/bin doesn't exist (will be created)$(NC)"; \
	fi
	
	@if [ -d "$(INSTALL_PREFIX)/lib" ]; then \
		echo "  $(GREEN)✓ $(INSTALL_PREFIX)/lib exists$(NC)"; \
	else \
		echo "  $(YELLOW)! $(INSTALL_PREFIX)/lib doesn't exist (will be created)$(NC)"; \
	fi
	
	@# Check current installations
	@echo ""
	@echo "Current Phase 1 installations:"
	@if [ -f "$(INSTALL_PREFIX)/bin/rtl_433" ]; then \
		echo "  $(GREEN)✓ rtl_433 installed$(NC)"; \
	else \
		echo "  $(YELLOW)! rtl_433 not installed$(NC)"; \
	fi
	@if [ -f "$(INSTALL_PREFIX)/bin/dump1090" ]; then \
		echo "  $(GREEN)✓ dump1090 installed$(NC)"; \
	else \
		echo "  $(YELLOW)! dump1090 not installed$(NC)"; \
	fi
	@if [ -f "$(INSTALL_PREFIX)/bin/ffmpeg" ]; then \
		echo "  $(GREEN)✓ ffmpeg installed$(NC)"; \
	else \
		echo "  $(YELLOW)! ffmpeg not installed$(NC)"; \
	fi
	@if [ -f "$(INSTALL_PREFIX)/lib/librtlsdr.so" ]; then \
		echo "  $(GREEN)✓ rtl-sdr library installed$(NC)"; \
	else \
		echo "  $(YELLOW)! rtl-sdr library not installed$(NC)"; \
	fi
	
	@echo ""
	@echo "$(BLUE)Dependency check complete$(NC)"
	@echo ""
	@echo "$(YELLOW)Next steps:$(NC)"
	@echo "  To build and install Phase 1 packages:"
	@echo "    $(GREEN)make install$(NC)"
	@echo ""
	@echo "  To remove all Phase 1 installations:"
	@echo "    $(GREEN)make remove$(NC)"
	@echo ""

##############################################################################
# INSTALL - Build and install all packages
##############################################################################

install:
	@echo "$(BLUE)RadioKiosk Phase 1 Installation$(NC)"
	@echo "=================================="
	@echo ""
	@echo "This will:"
	@echo "  1. Check system dependencies"
	@echo "  2. Download source code"
	@echo "  3. Build rtl-sdr, ffmpeg, rtl-433, dump1090-fa"
	@echo "  4. Install to $(INSTALL_PREFIX)"
	@echo "  5. Update Python packages"
	@echo ""
	@echo "Estimated time: 70-90 minutes"
	@echo "Disk space needed: ~1 GB"
	@echo ""
	@if [ -f "$(BUILD_SCRIPT)" ]; then \
		bash $(BUILD_SCRIPT); \
	else \
		echo "$(RED)Error: Build script not found: $(BUILD_SCRIPT)$(NC)"; \
		exit 1; \
	fi

##############################################################################
# REMOVE - Remove all Phase 1 installations
##############################################################################

remove:
	@echo "$(BLUE)RadioKiosk Phase 1 Removal$(NC)"
	@echo "============================"
	@echo ""
	@if [ -f "$(BUILD_SCRIPT)" ]; then \
		bash $(BUILD_SCRIPT) --remove; \
	else \
		echo "$(RED)Error: Build script not found: $(BUILD_SCRIPT)$(NC)"; \
		exit 1; \
	fi

##############################################################################
# CLEAN - Remove build artifacts (keep sources)
##############################################################################

clean:
	@echo "$(BLUE)Cleaning build artifacts...$(NC)"
	@echo ""
	@if [ -d "build" ]; then \
		echo "Removing build/"; \
		rm -rf build; \
		echo "$(GREEN)✓ Build directory removed$(NC)"; \
	else \
		echo "$(YELLOW)! build/ directory not found$(NC)"; \
	fi
	@echo ""
	@echo "$(GREEN)Clean complete$(NC)"
	@echo "Sources in sources/ are preserved"
	@echo ""

##############################################################################
# DISTCLEAN - Remove everything (complete cleanup)
##############################################################################

distclean: clean
	@echo "$(BLUE)Complete cleanup (distclean)...$(NC)"
	@echo ""
	@if [ -d "sources" ]; then \
		echo "Removing sources/"; \
		rm -rf sources; \
		echo "$(GREEN)✓ Sources directory removed$(NC)"; \
	else \
		echo "$(YELLOW)! sources/ directory not found$(NC)"; \
	fi
	@if [ -d "logs" ]; then \
		echo "Removing logs/"; \
		rm -rf logs; \
		echo "$(GREEN)✓ Logs directory removed$(NC)"; \
	else \
		echo "$(YELLOW)! logs/ directory not found$(NC)"; \
	fi
	@if [ -f "setup-env.sh" ]; then \
		echo "Removing setup-env.sh"; \
		rm -f setup-env.sh; \
		echo "$(GREEN)✓ setup-env.sh removed$(NC)"; \
	fi
	@if [ -f "rollback.sh" ]; then \
		echo "Removing rollback.sh"; \
		rm -f rollback.sh; \
		echo "$(GREEN)✓ rollback.sh removed$(NC)"; \
	fi
	@echo ""
	@echo "$(GREEN)Distclean complete$(NC)"
	@echo "Phase 1 build system is clean"
	@echo ""
	@echo "$(YELLOW)To perform a full reset including installed packages:$(NC)"
	@echo "  make remove && make distclean"
	@echo ""

##############################################################################
# PRINT INFO
##############################################################################

.PHONY: info
info:
	@echo "$(BLUE)Phase 1 Build System Info$(NC)"
	@echo "=========================="
	@echo ""
	@echo "Project root: $(PROJECT_ROOT)"
	@echo "Install prefix: $(INSTALL_PREFIX)"
	@echo "Build script: $(BUILD_SCRIPT)"
	@echo ""
	@echo "Directories:"
	@echo "  - scripts/: Build scripts"
	@echo "  - sources/: Downloaded source code"
	@echo "  - build/: Build artifacts"
	@echo "  - logs/: Build logs"
	@echo ""
	@echo "Documentation files:"
	@ls -1 *.md *.txt 2>/dev/null | sed 's/^/  - /'
	@echo ""

##############################################################################
# VERIFY - Verify installations after build
##############################################################################

.PHONY: verify
verify:
	@echo "$(BLUE)Verifying Phase 1 installations...$(NC)"
	@echo ""
	@echo "Checking binaries:"
	@if [ -f "$(INSTALL_PREFIX)/bin/rtl_433" ]; then \
		echo "  $(GREEN)✓$(NC) rtl_433 at $(INSTALL_PREFIX)/bin/rtl_433"; \
		$(INSTALL_PREFIX)/bin/rtl_433 -V 2>&1 | head -1; \
	else \
		echo "  $(RED)✗$(NC) rtl_433 not found"; \
	fi
	@if [ -f "$(INSTALL_PREFIX)/bin/dump1090" ]; then \
		echo "  $(GREEN)✓$(NC) dump1090 at $(INSTALL_PREFIX)/bin/dump1090"; \
		$(INSTALL_PREFIX)/bin/dump1090 --help 2>&1 | head -1; \
	else \
		echo "  $(RED)✗$(NC) dump1090 not found"; \
	fi
	@if [ -f "$(INSTALL_PREFIX)/bin/ffmpeg" ]; then \
		echo "  $(GREEN)✓$(NC) ffmpeg at $(INSTALL_PREFIX)/bin/ffmpeg"; \
		$(INSTALL_PREFIX)/bin/ffmpeg -version 2>&1 | head -1; \
	else \
		echo "  $(RED)✗$(NC) ffmpeg not found"; \
	fi
	@echo ""
	@echo "Checking libraries:"
	@if [ -f "$(INSTALL_PREFIX)/lib/librtlsdr.so" ]; then \
		echo "  $(GREEN)✓$(NC) librtlsdr.so found"; \
	else \
		echo "  $(RED)✗$(NC) librtlsdr.so not found"; \
	fi
	@if ls $(INSTALL_PREFIX)/lib/libavcodec.so* >/dev/null 2>&1; then \
		echo "  $(GREEN)✓$(NC) ffmpeg libraries found"; \
	else \
		echo "  $(RED)✗$(NC) ffmpeg libraries not found"; \
	fi
	@echo ""
	@echo "Checking Python packages:"
	@python3 -c "import sgp4, aiohttp, numpy; print('  $(GREEN)✓$(NC) All Python packages installed')" 2>/dev/null || \
		echo "  $(RED)✗$(NC) Some Python packages missing"
	@echo ""
