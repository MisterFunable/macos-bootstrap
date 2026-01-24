.PHONY: help install install-enhanced install-modular test verify clean

# Default target
help:
	@echo "macOS Bootstrap - Makefile"
	@echo ""
	@echo "Available targets:"
	@echo "  make install              - Run enhanced version (full setup)"
	@echo "  make install-minimal      - Run enhanced version (minimal setup)"
	@echo "  make install-modular      - Run modular version (full setup)"
	@echo "  make preferences          - Apply macOS preferences only"
	@echo "  make verify               - Verify configuration"
	@echo "  make test                 - Test scripts for syntax errors"
	@echo "  make list-modules         - List available modular modules"
	@echo "  make clean                - Clean up temporary files"
	@echo ""
	@echo "Modular targets:"
	@echo "  make homebrew             - Install Homebrew"
	@echo "  make zsh                  - Setup Zsh"
	@echo "  make developer            - Configure developer settings"
	@echo "  make security             - Configure security settings"
	@echo "  make asdf                 - Install ASDF and languages"
	@echo ""
	@echo "Example workflows:"
	@echo "  make install              # Full enhanced setup"
	@echo "  make install-modular      # Full modular setup"
	@echo "  make homebrew zsh         # Install specific modules"

# Enhanced version targets
install:
	@echo "Running enhanced bootstrap..."
	./bootstrap.sh

install-minimal:
	@echo "Running minimal bootstrap..."
	./bootstrap.sh --minimal

install-no-docker:
	@echo "Running bootstrap without Docker..."
	./bootstrap.sh --no-docker

install-no-asdf:
	@echo "Running bootstrap without ASDF..."
	./bootstrap.sh --no-asdf

preferences:
	@echo "Applying macOS preferences..."
	./macos-preferences.sh

preferences-minimal:
	@echo "Applying minimal preferences..."
	./macos-preferences.sh --minimal

# Modular version targets
install-modular:
	@echo "Running modular bootstrap..."
	cd modular && ./bootstrap-modular.sh

list-modules:
	@echo "Available modules:"
	@cd modular && ./bootstrap-modular.sh --list

# Individual module targets
xcode-cli:
	@cd modular && ./bootstrap-modular.sh xcode-cli

homebrew:
	@cd modular && ./bootstrap-modular.sh homebrew

zsh:
	@cd modular && ./bootstrap-modular.sh zsh

keyboard:
	@cd modular && ./bootstrap-modular.sh keyboard

dock:
	@cd modular && ./bootstrap-modular.sh dock

finder:
	@cd modular && ./bootstrap-modular.sh finder

spotlight:
	@cd modular && ./bootstrap-modular.sh spotlight

developer:
	@cd modular && ./bootstrap-modular.sh developer

security:
	@cd modular && ./bootstrap-modular.sh security

asdf:
	@cd modular && ./bootstrap-modular.sh asdf

git:
	@cd modular && ./bootstrap-modular.sh git

docker:
	@cd modular && ./bootstrap-modular.sh docker

# Verification targets
verify:
	@echo "Verifying configuration..."
	@echo ""
	@echo "=== Homebrew ==="
	@command -v brew >/dev/null && echo "✅ Homebrew installed" || echo "❌ Homebrew not found"
	@echo ""
	@echo "=== Shell ==="
	@command -v zsh >/dev/null && echo "✅ Zsh installed" || echo "❌ Zsh not found"
	@[ -d "$$HOME/.oh-my-zsh" ] && echo "✅ Oh My Zsh installed" || echo "❌ Oh My Zsh not found"
	@echo ""
	@echo "=== Version Managers ==="
	@command -v asdf >/dev/null && echo "✅ ASDF installed" || echo "❌ ASDF not found"
	@echo ""
	@echo "=== Dock Configuration ==="
	@defaults read com.apple.dock persistent-others | grep -q Downloads && echo "✅ Downloads folder in Dock" || echo "❌ Downloads folder not in Dock"
	@echo ""
	@echo "=== Finder Configuration ==="
	@defaults read com.apple.finder AppleShowAllFiles | grep -q 1 && echo "✅ Hidden files shown" || echo "❌ Hidden files not shown"
	@defaults read NSGlobalDomain AppleShowAllExtensions | grep -q 1 && echo "✅ File extensions shown" || echo "❌ File extensions not shown"
	@echo ""
	@echo "=== Security ==="
	@sudo /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate | grep -q enabled && echo "✅ Firewall enabled" || echo "❌ Firewall disabled"
	@spctl --status | grep -q enabled && echo "✅ Gatekeeper enabled" || echo "❌ Gatekeeper disabled"

# Testing targets
test:
	@echo "Testing scripts for syntax errors..."
	@bash -n bootstrap.sh && echo "✅ bootstrap.sh syntax OK" || echo "❌ bootstrap.sh has syntax errors"
	@bash -n macos-preferences.sh && echo "✅ macos-preferences.sh syntax OK" || echo "❌ macos-preferences.sh has syntax errors"
	@bash -n modular/bootstrap-modular.sh && echo "✅ bootstrap-modular.sh syntax OK" || echo "❌ bootstrap-modular.sh has syntax errors"
	@for module in modular/modules/*.sh; do \
		bash -n "$$module" && echo "✅ $$(basename $$module) syntax OK" || echo "❌ $$(basename $$module) has syntax errors"; \
	done

# Cleanup targets
clean:
	@echo "Cleaning up temporary files..."
	@find . -name ".DS_Store" -delete
	@find . -name "*.log" -delete
	@find . -name "*~" -delete
	@find . -name "*.bak" -delete
	@echo "✅ Cleanup complete"

# Development targets
check-modules:
	@echo "Checking module executability..."
	@for module in modular/modules/*.sh; do \
		[ -x "$$module" ] && echo "✅ $$(basename $$module) is executable" || echo "❌ $$(basename $$module) is not executable"; \
	done

fix-permissions:
	@echo "Fixing script permissions..."
	@chmod +x bootstrap.sh macos-preferences.sh
	@chmod +x modular/bootstrap-modular.sh
	@chmod +x modular/modules/*.sh
	@echo "✅ Permissions fixed"

# Quick workflows
dev-setup: homebrew zsh asdf developer
	@echo "✅ Development environment setup complete"

system-preferences: keyboard dock finder spotlight security
	@echo "✅ System preferences configured"

minimal-setup: homebrew zsh developer
	@echo "✅ Minimal setup complete"
