# Architecture

This document describes the architecture and design decisions of the macOS Bootstrap project.

## Overview

This project provides two distinct approaches to macOS automation:

1. **Enhanced Version** - Traditional monolithic scripts with command-line feature toggles
2. **Modular Version** - Component-based architecture with separate module files

Both versions accomplish the same goal but with different organizational philosophies.

## Enhanced Version Architecture

### File Structure

```
bootstrap.sh                # Main orchestrator (installations)
macos-preferences.sh       # System preferences configuration
```

### Design Principles

**Feature Toggle Pattern:**
- Boolean variables defined at the top of each script
- Command-line arguments override defaults
- All functionality wrapped in conditional blocks

**Example:**
```bash
# At top of file
INSTALL_DOCKER=true
INSTALL_ASDF=true

# Command-line parsing
for arg in "$@"; do
  case "$arg" in
    --no-docker) INSTALL_DOCKER=false ;;
    --no-asdf) INSTALL_ASDF=false ;;
  esac
done

# Conditional execution
if [ "$INSTALL_DOCKER" = true ]; then
    # Docker installation code
fi
```

**Helper Functions:**
- `ensure_brew_cask()` - Idempotent cask installation
- `ensure_login_item_app()` - Add apps to login items
- Reusable patterns for common operations

**Benefits:**
- Familiar single-file structure
- Quick customization via command-line flags
- Backward compatible with simpler scripts
- Easy to understand and modify

**Use Cases:**
- Quick setup on new machines
- One-time bootstrapping
- Users who prefer simple scripts
- CI/CD environments

## Modular Version Architecture

### File Structure

```
modular/
├── bootstrap-modular.sh       # Orchestrator
├── config.sh                  # Central configuration
└── modules/                   # 17 independent modules
    ├── xcode-cli.sh
    ├── homebrew.sh
    ├── zsh.sh
    ├── keyboard.sh
    ├── language.sh
    ├── dock.sh
    ├── finder.sh
    ├── spotlight.sh
    ├── developer.sh
    ├── security.sh
    ├── safari.sh
    ├── sleep.sh
    ├── docker.sh
    ├── asdf.sh
    ├── git.sh
    ├── applications.sh
    └── default-browser.sh
```

### Design Principles

**Separation of Concerns:**
- Each module handles one specific aspect
- Modules are self-contained and independently executable
- No dependencies between modules (orchestrator handles ordering)

**Central Configuration:**
- All settings in `config.sh`
- Modules read from shared configuration
- No hardcoded values in module files

**Example Module Structure:**
```bash
#!/bin/bash
# MODULE_NAME MODULE

echo "Configuring module_name..."

# Read from config.sh (sourced by orchestrator)
if [ "$CONFIGURE_FEATURE" = true ]; then
    # Module implementation
    echo "✅ Feature configured"
fi
```

**Orchestrator Pattern:**
```bash
# Source configuration
source "$(dirname "$0")/config.sh"

# Define module runner
run_module() {
    local module="$1"
    source "$MODULES_DIR/$module.sh"
}

# Conditional execution based on config or arguments
if [ "$CONFIGURE_FEATURE" = true ]; then
    run_module "feature"
fi
```

**Benefits:**
- Easy to reference specific configurations
- Reusable components
- Independent testing
- Selective execution
- Clear separation of concerns
- Maintainable at scale

**Use Cases:**
- Complex customizations
- Frequent modifications
- Team environments
- Reusing components in other projects
- Learning macOS configuration

## Shared Design Patterns

### Idempotency

All operations must be safe to re-run:

```bash
# Check before installing
if ! command -v brew >/dev/null 2>&1; then
    echo "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
else
    echo "✅ Homebrew already installed"
fi

# Check before configuring
if ! defaults read com.apple.dock persistent-apps | grep -q "app_name"; then
    # Add to Dock
    defaults write com.apple.dock persistent-apps -array-add '...'
fi
```

### Error Handling

Both versions use strict error handling:

```bash
set -e  # Exit on error
set -u  # Exit on undefined variable
trap 'echo "❌ Error on line $LINENO. Exit code: $?"' ERR
```

### Service Restarts

Configuration changes require service restarts:

```bash
# Apply Dock changes
defaults write com.apple.dock ...
killall Dock

# Apply Finder changes
defaults write com.apple.finder ...
killall Finder

# Apply Spotlight changes
defaults write com.apple.spotlight ...
killall Spotlight
```

### Platform Detection

Homebrew path differs by architecture:

```bash
if [[ $(uname -m) == 'arm64' ]]; then
    # Apple Silicon
    eval "$(/opt/homebrew/bin/brew shellenv)"
else
    # Intel
    eval "$(/usr/local/bin/brew shellenv)"
fi
```

## Key Technical Decisions

### 1. Spotlight Configuration

**Problem:** Spotlight category names appeared to be language-specific.

**Solution:** Category names are **always in English** internally, regardless of system language.

```bash
# ✅ CORRECT - Works on all systems
defaults write com.apple.spotlight orderedItems -array \
    '{"enabled" = 1;"name" = "APPLICATIONS";}'

# ❌ WRONG - Localized names don't exist
defaults write com.apple.spotlight orderedItems -array \
    '{"enabled" = 1;"name" = "APLICACIONES";}'
```

### 2. Dock Downloads Folder

**Configuration:**
```bash
defaults write com.apple.dock persistent-others -array-add '{
    "tile-data" = {
        "file-data" = {
            "_CFURLString" = "file://$HOME/Downloads/";
            "_CFURLStringType" = 15;
        };
        arrangement = 4;    # Sort by date created
        displayas = 1;      # Display as folder
        showas = 1;         # Show as fan
    };
    "tile-type" = "directory-tile";
}'
```

**Options:**
- `arrangement`: 1=Name, 2=Date Added, 3=Date Modified, 4=Date Created, 5=Kind
- `displayas`: 0=Stack, 1=Folder
- `showas`: 0=Automatic, 1=Fan, 2=Grid, 3=List

### 3. Security Posture

**Philosophy:** Enable security features, never disable protections entirely.

```bash
# ✅ Enable Gatekeeper (App Store + identified developers)
sudo spctl --master-enable

# ✅ Enable Firewall with stealth mode
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate on
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setstealthmode on

# ❌ NEVER disable System Integrity Protection (SIP)
# sudo csrutil disable  # DON'T DO THIS
```

### 4. Homebrew vs ASDF

**Homebrew:** Package manager for system tools and GUI applications

**ASDF:** Version manager for programming language runtimes

```bash
# Homebrew - System tools
brew install git wget curl jq

# Homebrew Cask - GUI applications
brew install --cask visual-studio-code docker-desktop rectangle

# ASDF - Language runtimes (multiple versions)
asdf install nodejs 20.10.0
asdf install nodejs 18.4.0
asdf set -u nodejs 20.10.0
```

### 5. Git Configuration Strategy

**Global Configuration:**
- Default branch: `main`
- Pull strategy: `rebase` (cleaner history)
- Credential helper: macOS Keychain
- Editor: Auto-detect VS Code, fallback to vim

**User Identity:**
- Enhanced version: Prompts user to configure manually
- Modular version: Can be set in `config.sh`

```bash
# Modular version config.sh
GIT_USER_NAME="Your Name"
GIT_USER_EMAIL="your@email.com"
```

## macOS defaults Command Patterns

### Domain Hierarchy

```bash
# Global domain (all apps)
defaults write -g KeyRepeat -int 2

# Application domain
defaults write com.apple.dock autohide -bool true

# User domain (current user)
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
```

### Data Types

```bash
defaults write <domain> <key> -bool true/false      # Boolean
defaults write <domain> <key> -int 42               # Integer
defaults write <domain> <key> -float 2.5            # Float
defaults write <domain> <key> -string "value"       # String
defaults write <domain> <key> -array "a" "b"        # Array
defaults write <domain> <key> -dict k1 v1 k2 v2     # Dictionary
```

### Array Operations

```bash
# Replace entire array
defaults write com.apple.dock persistent-apps -array

# Append to array
defaults write com.apple.dock persistent-apps -array-add '<dict>...</dict>'

# Delete from array (requires key)
defaults delete com.apple.dock persistent-apps
```

## Integration Points

### Brewfile

Both versions support external Brewfile:

```bash
# Enhanced version
BREWFILE_URL="https://gist.githubusercontent.com/user/id/raw"
curl -fsSL "$BREWFILE_URL" -o Brewfile
brew bundle --file=Brewfile

# Modular version (config.sh)
BREWFILE_URL="https://gist.githubusercontent.com/user/id/raw"
```

### Custom .zshrc

```bash
# Download and apply custom shell configuration
ZSHRC_URL="https://gist.githubusercontent.com/user/id/raw"
curl -fsSL "$ZSHRC_URL" -o ~/.zshrc
```

### Login Items

```bash
# Add apps to start on login
osascript -e 'tell application "System Events" to make login item at end with properties {path:"/Applications/Rectangle.app", hidden:false}'
```

## Testing Strategy

No automated tests exist. Manual testing requires:

1. **Fresh macOS VM** - Test on clean system
2. **Idempotency Check** - Re-run script, verify no errors
3. **Verification Commands** - Use `defaults read` to check settings
4. **Cross-Architecture** - Test on Intel and Apple Silicon
5. **Language Testing** - Test with different system languages

**Verification Commands:**
```bash
# Verify Homebrew
command -v brew

# Check Dock configuration
defaults read com.apple.dock

# Check Finder settings
defaults read com.apple.finder

# Verify security settings
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate
spctl --status
```

## Performance Considerations

### Parallel Operations

Homebrew can install multiple packages in parallel:

```bash
# Sequential (slower)
brew install git
brew install wget
brew install curl

# Parallel (faster)
brew install git wget curl jq fzf
```

### Caching

Homebrew caches downloads:
- First install: Downloads packages
- Re-run: Uses cached packages

### Service Restarts

Minimize service restarts:

```bash
# ❌ Multiple restarts (inefficient)
defaults write com.apple.dock setting1 -bool true
killall Dock
defaults write com.apple.dock setting2 -int 2
killall Dock

# ✅ Single restart (efficient)
defaults write com.apple.dock setting1 -bool true
defaults write com.apple.dock setting2 -int 2
killall Dock
```

## Security Considerations

### sudo Usage

- **Never** use `sudo` with Homebrew (breaks permissions)
- Use `sudo` only for:
  - Firewall configuration
  - Gatekeeper settings
  - System-level security settings
  - Spotlight reindexing

### Script Distribution

```bash
# ❌ Dangerous - pipe to shell
curl -fsSL https://url/script.sh | bash

# ✅ Safe - download, review, then execute
curl -fsSL https://url/script.sh -o bootstrap.sh
less bootstrap.sh
chmod +x bootstrap.sh
./bootstrap.sh
```

### Sensitive Information

- Never hardcode credentials
- Use environment variables or prompts
- Add `.env` to `.gitignore`
- Use macOS Keychain for credentials

## Future Architecture Considerations

### Potential Improvements

1. **Plugin System** - Allow third-party modules
2. **Configuration Profiles** - Predefined profiles (developer, designer, etc.)
3. **Rollback Capability** - Save previous state before changes
4. **Dry-Run Mode** - Show what would be changed without applying
5. **Validation Mode** - Check if configuration matches desired state
6. **Remote Configuration** - Pull config from remote source
7. **Module Dependencies** - Explicit dependency management
8. **Parallel Execution** - Run independent modules in parallel

### Backward Compatibility

Both versions maintain backward compatibility:

- Enhanced version: Command-line flags are additive
- Modular version: New modules don't affect existing ones
- Configuration keys are never removed, only deprecated

## Conclusion

The dual-architecture approach provides flexibility:

- **Enhanced Version:** Quick, familiar, minimal overhead
- **Modular Version:** Flexible, maintainable, composable

Choose based on your needs:
- One-time setup → Enhanced
- Ongoing customization → Modular
- Team environment → Modular
- CI/CD pipeline → Enhanced (scriptable flags)
