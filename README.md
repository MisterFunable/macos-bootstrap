# macOS Bootstrap

Automate your macOS setup with feature toggles and modular configuration.

## Quick Start

```bash
# Clone the repository
git clone https://github.com/yourusername/macos-bootstrap.git
cd macos-bootstrap

# Enhanced version (recommended for most users)
./bootstrap.sh

# Modular version (recommended for advanced users)
cd modular && ./bootstrap-modular.sh
```

## Features

- **System Preferences** - Keyboard, mouse, Finder, Dock, Spotlight
- **Security Settings** - Firewall, Gatekeeper, Safari HTTPS enforcement
- **Development Tools** - Homebrew, ASDF, multiple language runtimes
- **Shell Setup** - Zsh with Oh My Zsh and plugins
- **Applications** - GUI apps via Homebrew Cask

## Two Versions Available

### Enhanced Version (Simple & Traditional)

Single-file scripts with command-line feature toggles.

```bash
./bootstrap.sh                  # Full setup
./bootstrap.sh --minimal        # Minimal setup
./bootstrap.sh --no-docker      # Skip Docker
./macos-preferences.sh          # System preferences only
```

**Use this if you want:**
- Quick setup with command-line flags
- Traditional script structure
- Minimal configuration

[View all command-line options](#enhanced-version-usage)

### Modular Version (Flexible & Advanced)

Component-based architecture with 17 independent modules and central configuration.

```bash
cd modular
vim config.sh                            # Edit configuration
./bootstrap-modular.sh                   # Full setup
./bootstrap-modular.sh homebrew zsh      # Specific modules only
```

**Use this if you want:**
- Maximum customization
- Reusable components
- Easy-to-reference modules
- Single configuration file

[View modular documentation](modular/README.md)

## Installation

### Option 1: Clone Repository (Recommended)

```bash
git clone https://github.com/yourusername/macos-bootstrap.git
cd macos-bootstrap
chmod +x bootstrap.sh macos-preferences.sh
./bootstrap.sh
```

### Option 2: Direct Download

```bash
# Download scripts
curl -O https://raw.githubusercontent.com/yourusername/macos-bootstrap/main/bootstrap.sh
curl -O https://raw.githubusercontent.com/yourusername/macos-bootstrap/main/macos-preferences.sh
curl -O https://raw.githubusercontent.com/yourusername/macos-bootstrap/main/helpers.sh

# Make executable
chmod +x bootstrap.sh macos-preferences.sh

# Review before running
less bootstrap.sh

# Run
./bootstrap.sh
```

## Enhanced Version Usage

### Available Options

```bash
./bootstrap.sh [OPTIONS]

Options:
  --no-xcode          Skip Xcode Command Line Tools
  --no-homebrew       Skip Homebrew installation
  --no-zsh            Skip Zsh and Oh My Zsh setup
  --no-preferences    Skip macOS system preferences
  --no-browser        Skip default browser configuration
  --no-docker         Skip Docker configuration
  --no-asdf           Skip ASDF and language runtimes
  --no-git            Skip Git global configuration
  --no-apps           Skip application installation
  --minimal           Install only essentials (no apps, Docker, or ASDF)
  --help              Show help message
```

### macOS Preferences Options

```bash
./macos-preferences.sh [OPTIONS]

Options:
  --no-keyboard       Skip keyboard/mouse settings
  --no-dock           Skip Dock configuration
  --no-finder         Skip Finder configuration
  --no-spotlight      Skip Spotlight configuration
  --no-security       Skip security settings
  --no-sleep          Skip power management settings
  --minimal           Apply basic settings only
  --help              Show help message
```

### Common Workflows

```bash
# Full installation
./bootstrap.sh

# Development setup (no Docker/ASDF)
./bootstrap.sh --no-docker --no-asdf

# Just system preferences
./macos-preferences.sh

# Minimal development setup
./bootstrap.sh --minimal
```

## Using the Makefile

The Makefile provides convenient shortcuts:

```bash
# Show all available commands
make help

# Enhanced version
make install              # Full setup
make install-minimal      # Minimal setup
make preferences          # System preferences only

# Modular version
make install-modular      # Full modular setup
make list-modules         # Show available modules
make homebrew             # Install just Homebrew
make zsh                  # Setup just Zsh
make developer            # Configure developer settings

# Verification and testing
make verify               # Verify configuration
make test                 # Test scripts for syntax errors
make fix-permissions      # Fix script permissions

# Quick workflows
make dev-setup            # homebrew + zsh + asdf + developer
make system-preferences   # keyboard + dock + finder + spotlight + security
```

## What Gets Configured

### System Settings

- **Keyboard**: Fast key repeat rate (customizable)
- **Mouse**: Acceleration and secondary click enabled
- **Language**: Respects existing system language
- **Sleep**: Password required immediately after sleep

### Finder

- Show hidden files and all file extensions
- Path bar and status bar enabled
- List view as default
- Folders sorted first
- No .DS_Store on network/USB volumes

### Dock

- Downloads folder with fan view, sorted by date created
- Static apps only
- Recent applications hidden
- Auto-hide enabled (optional)

### Security

- **Gatekeeper**: Enabled (App Store + identified developers)
- **Firewall**: Enabled with stealth mode
- **Safari**: HTTPS upgrade, fraudulent site warnings, pop-up blocking
- **Remote Services**: Apple Events disabled, wake-on-network disabled
- **Guest User**: Disabled

### Development Tools

- **Homebrew**: macOS package manager
- **ASDF**: Multi-language version manager
  - Node.js: 22.11.0 (default), 20.18.0, 18.20.0
  - Python: 3.13.0 (default), 3.12.7, 3.11.10
  - Ruby: 3.3.6 (default), 3.2.6
  - Go: 1.23.4
- **Zsh Plugins**:
  - zsh-syntax-highlighting
  - zsh-autosuggestions
- **Git Configuration**: Aliases, better diff, rebase strategy

## Customization

### Modify Installed Applications

Create a `Brewfile` in the repository root or edit `Brewfile.example`:

```ruby
# Brewfile
tap 'homebrew/cask'

brew 'git'
brew 'wget'
brew 'jq'

cask 'visual-studio-code'
cask 'docker'
cask 'rectangle'
cask 'obsidian'
```

Then run:
```bash
brew bundle --file=Brewfile
```

### Use Your Custom Dotfiles

Both versions support custom `.zshrc` from a URL:

```bash
# Enhanced version - edit in bootstrap.sh
ZSHRC_URL="https://gist.githubusercontent.com/yourusername/id/raw"

# Modular version - edit in config.sh
ZSHRC_URL="https://gist.githubusercontent.com/yourusername/id/raw"
```

### Adjust System Settings

Edit keyboard speed, mouse acceleration, or other settings:

```bash
# Enhanced version - edit in macos-preferences.sh
defaults write -g InitialKeyRepeat -int 15  # Faster
defaults write -g KeyRepeat -int 2          # Very fast

# Modular version - edit in config.sh
KEY_REPEAT_INITIAL=15
KEY_REPEAT_RATE=2
```

## After Installation

1. **Logout and login** to apply all system preferences
2. **Configure Git** with your credentials:
   ```bash
   git config --global user.name "Your Name"
   git config --global user.email "your@email.com"
   ```
3. **Generate SSH key** for GitHub/GitLab:
   ```bash
   ssh-keygen -t ed25519 -C "your@email.com"
   pbcopy < ~/.ssh/id_ed25519.pub
   # Paste into GitHub: https://github.com/settings/keys
   ```
4. **Customize further** as needed for your workflow

## Verification

Check that everything installed correctly:

```bash
make verify
```

Or manually:

```bash
# Check Homebrew
brew --version

# Check Zsh
zsh --version

# Check Oh My Zsh
ls ~/.oh-my-zsh

# Check ASDF
asdf --version
asdf list

# Check Dock configuration
defaults read com.apple.dock persistent-others | grep Downloads

# Check Finder settings
defaults read com.apple.finder AppleShowAllFiles

# Check security
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate
spctl --status
```

## Troubleshooting

See the [Troubleshooting Guide](docs/TROUBLESHOOTING.md) for common issues and solutions.

**Quick fixes:**

- **"Command not found: brew"** → Close and reopen Terminal
- **Downloads folder not in Dock** → Run `killall Dock`
- **Hidden files not showing** → Run `killall Finder`
- **ASDF shims not working** → Run `asdf reshim`

## Documentation

- [ARCHITECTURE.md](docs/ARCHITECTURE.md) - Architecture and design decisions
- [IMPROVEMENTS.md](docs/IMPROVEMENTS.md) - Changelog and improvements
- [TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md) - Common issues and solutions
- [modular/README.md](modular/README.md) - Modular version guide
- [CLAUDE.md](CLAUDE.md) - Guide for Claude Code AI assistant

## Requirements

- macOS Ventura (13.0) or later
- Administrator access (for `sudo` commands)
- Internet connection

## Security

Always review bootstrap scripts before running:

```bash
less bootstrap.sh
less macos-preferences.sh
```

**What requires `sudo`:**
- Firewall configuration
- Gatekeeper settings
- System-level security settings
- Spotlight reindexing

**What this script never does:**
- Disable System Integrity Protection (SIP)
- Modify `/System/` directories
- Install unsigned applications
- Disable Gatekeeper entirely

## Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch
3. Test on a macOS VM
4. Ensure scripts remain idempotent (safe to re-run)
5. Update documentation
6. Submit a pull request

## License

MIT License - see [LICENSE](LICENSE) file for details.

## Credits

Inspired by:
- [mathiasbynens/dotfiles](https://github.com/mathiasbynens/dotfiles)
- [donnemartin/dev-setup](https://github.com/donnemartin/dev-setup)
- macOS defaults community

## Support

- [Report Issues](https://github.com/yourusername/macos-bootstrap/issues)
- [View Documentation](docs/)
- [Troubleshooting Guide](docs/TROUBLESHOOTING.md)
