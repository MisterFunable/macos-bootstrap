# Troubleshooting Guide

Common issues and solutions when using macOS Bootstrap scripts.

## Installation Issues

### "Command not found: brew"

**Problem:** Homebrew is not in PATH after installation.

**Solution:**

Close and reopen Terminal, or manually add to PATH:

```bash
# Apple Silicon
eval "$(/opt/homebrew/bin/brew shellenv)"

# Intel
eval "$(/usr/local/bin/brew shellenv)"
```

**Permanent fix:** Add to `~/.zshrc`:

```bash
# Apple Silicon
echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zshrc

# Intel
echo 'eval "$(/usr/local/bin/brew shellenv)"' >> ~/.zshrc

# Reload shell
source ~/.zshrc
```

---

### Homebrew Permission Errors

**Problem:** Errors like "Permission denied" or "Operation not permitted" during Homebrew installation.

**Solution:**

**Never use `sudo` with Homebrew.** Fix permissions instead:

```bash
# Fix Homebrew directory permissions
sudo chown -R $(whoami) /opt/homebrew  # Apple Silicon
# OR
sudo chown -R $(whoami) /usr/local     # Intel

# Reinstall Homebrew if needed
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/uninstall.sh)"
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

---

### Xcode Command Line Tools Installation Fails

**Problem:** `xcode-select --install` fails or hangs.

**Solution:**

Try alternative installation methods:

```bash
# Method 1: Manual download
# Visit https://developer.apple.com/download/more/
# Download and install Command Line Tools for Xcode

# Method 2: Install full Xcode
# Download from Mac App Store
# Then run:
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
sudo xcodebuild -license accept

# Method 3: Reset and retry
sudo rm -rf /Library/Developer/CommandLineTools
xcode-select --install
```

---

## Configuration Issues

### Downloads Folder Not Appearing in Dock

**Problem:** After running the script, Downloads folder doesn't appear in Dock.

**Solution:**

1. Restart the Dock:
```bash
killall Dock
```

2. If still not working, clear and re-add:
```bash
# Remove all folders from Dock
defaults delete com.apple.dock persistent-others

# Re-add Downloads folder
defaults write com.apple.dock persistent-others -array-add '{
    "tile-data" = {
        "file-data" = {
            "_CFURLString" = "file://'$HOME'/Downloads/";
            "_CFURLStringType" = 15;
        };
        arrangement = 4;
        displayas = 1;
        showas = 1;
    };
    "tile-type" = "directory-tile";
}'

# Restart Dock
killall Dock
```

3. Verify it was added:
```bash
defaults read com.apple.dock persistent-others | grep Downloads
```

---

### Spotlight Categories Not Working

**Problem:** Spotlight configuration doesn't apply or search results are wrong.

**Solution:**

**This is fixed in the current version!** Spotlight category names must be in English.

If still having issues:

1. Verify current configuration:
```bash
defaults read com.apple.spotlight orderedItems
```

2. Look for category names - they should be English (APPLICATIONS, DOCUMENTS), not localized (APLICACIONES, DOCUMENTOS).

3. Rebuild Spotlight index:
```bash
sudo mdutil -E /
```

4. Re-apply configuration:
```bash
# Enhanced version
./macos-preferences.sh

# Modular version
cd modular && ./bootstrap-modular.sh spotlight
```

---

### Hidden Files Not Showing in Finder

**Problem:** After running script, hidden files still not visible.

**Solution:**

1. Restart Finder:
```bash
defaults write com.apple.finder AppleShowAllFiles -bool true
killall Finder
```

2. Verify setting:
```bash
defaults read com.apple.finder AppleShowAllFiles
# Should output: 1
```

3. Alternative keyboard shortcut:
```
Cmd + Shift + . (period)
```

---

### File Extensions Not Showing

**Problem:** File extensions still hidden after configuration.

**Solution:**

```bash
# Apply setting
defaults write NSGlobalDomain AppleShowAllExtensions -bool true

# Restart Finder
killall Finder

# Verify
defaults read NSGlobalDomain AppleShowAllExtensions
# Should output: 1
```

---

## Security Issues

### Security Settings Require Password

**Problem:** Script prompts for password multiple times.

**Solution:**

This is **expected behavior**. The following operations require `sudo`:

- Enabling firewall
- Configuring Gatekeeper
- Disabling remote services
- Disabling guest user
- Rebuilding Spotlight index

**Security Note:** Always review what the script does before entering your password.

---

### Firewall Not Enabling

**Problem:** Firewall shows as disabled after running script.

**Solution:**

1. Manually enable:
```bash
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate on
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setstealthmode on
```

2. Verify status:
```bash
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate
# Should output: Firewall is enabled.
```

3. Check in System Settings:
```
System Settings > Network > Firewall
```

---

### Gatekeeper Blocking Applications

**Problem:** Apps from the script can't be opened due to Gatekeeper.

**Solution:**

Gatekeeper is **enabled by design** for security. To allow a specific app:

```bash
# Check Gatekeeper status
spctl --status
# Should output: assessments enabled

# Allow a specific app
sudo xattr -rd com.apple.quarantine /Applications/AppName.app

# Or right-click app > Open (first time only)
```

**Never disable Gatekeeper entirely** - it protects against malware.

---

## ASDF Issues

### ASDF Shims Not Working

**Problem:** After installing languages with ASDF, commands like `node` or `python` not found.

**Solution:**

1. Add ASDF to shell (asdf 0.16 or later; remove any older `asdf.sh` line from `~/.zshrc`):
```bash
echo 'export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:$PATH"' >> ~/.zprofile
source ~/.zprofile
```

2. Reshim ASDF:
```bash
asdf reshim
```

3. Verify installation:
```bash
asdf list
asdf current
```

4. Set global version:
```bash
asdf set -u nodejs 20.10.0
asdf set -u python 3.10.0
```

---

### ASDF Plugin Installation Fails

**Problem:** `asdf plugin add` fails with errors.

**Solution:**

1. Update ASDF:
```bash
brew upgrade asdf
```

2. Remove and re-add plugin:
```bash
asdf plugin remove nodejs
asdf plugin add nodejs https://github.com/asdf-vm/asdf-nodejs.git
```

3. Install dependencies (Node.js specific):
```bash
# Import Node.js release team's OpenPGP keys
bash -c '${ASDF_DATA_DIR:=$HOME/.asdf}/plugins/nodejs/bin/import-release-team-keyring'
```

---

### Wrong Language Version Active

**Problem:** Wrong version of Node.js/Python/Ruby is active.

**Solution:**

1. Check current versions:
```bash
asdf current
```

2. Set global version:
```bash
asdf set -u nodejs 20.10.0
asdf set -u python 3.10.0
asdf set -u ruby 3.4.1
```

3. Or use project-specific `.tool-versions` file:
```bash
# In project directory
echo "nodejs 18.4.0" > .tool-versions
echo "python 3.10.0" >> .tool-versions
```

---

## Zsh and Shell Issues

### Oh My Zsh Not Loading

**Problem:** After installation, Oh My Zsh themes/plugins don't work.

**Solution:**

1. Verify installation:
```bash
[ -d "$HOME/.oh-my-zsh" ] && echo "Installed" || echo "Not installed"
```

2. Check default shell:
```bash
echo $SHELL
# Should be: /bin/zsh
```

3. Set Zsh as default shell:
```bash
chsh -s /bin/zsh
```

4. Reload shell:
```bash
exec zsh
```

---

### Zsh Plugins Not Working

**Problem:** Syntax highlighting or autosuggestions not working.

**Solution:**

1. Verify plugins are installed:
```bash
ls ~/.oh-my-zsh/custom/plugins/
# Should list: zsh-syntax-highlighting, zsh-autosuggestions
```

2. Check they're enabled in `~/.zshrc`:
```bash
grep "plugins=" ~/.zshrc
# Should include: zsh-syntax-highlighting zsh-autosuggestions
```

3. Reinstall plugins:
```bash
# Syntax highlighting
git clone https://github.com/zsh-users/zsh-syntax-highlighting.git \
    ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting

# Autosuggestions
git clone https://github.com/zsh-users/zsh-autosuggestions \
    ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
```

4. Reload shell:
```bash
source ~/.zshrc
```

---

## Modular Version Issues

### Modules Not Running

**Problem:** Modular version doesn't run modules or shows permission errors.

**Solution:**

1. Check executability:
```bash
ls -l modular/modules/
# All should have 'x' permission
```

2. Fix permissions:
```bash
chmod +x modular/bootstrap-modular.sh
chmod +x modular/modules/*.sh
```

3. Or use Makefile:
```bash
make fix-permissions
```

---

### Config Not Loading

**Problem:** Modular version doesn't respect `config.sh` settings.

**Solution:**

1. Verify `config.sh` location:
```bash
ls -l modular/config.sh
# Should exist in modular/ directory
```

2. Check for syntax errors:
```bash
bash -n modular/config.sh
```

3. Verify sourcing in bootstrap:
```bash
grep "source.*config.sh" modular/bootstrap-modular.sh
```

---

### Module Not Found

**Problem:** Error like "Module 'xyz' not found".

**Solution:**

1. List available modules:
```bash
cd modular && ./bootstrap-modular.sh --list
# OR
make list-modules
```

2. Check module exists:
```bash
ls modular/modules/xyz.sh
```

3. Verify module name spelling in command.

---

## General Issues

### Changes Not Applied After Running Script

**Problem:** Script runs successfully but changes don't appear.

**Solution:**

Most macOS preference changes require:

1. **Service restart:**
```bash
killall Dock      # For Dock changes
killall Finder    # For Finder changes
killall Spotlight # For Spotlight changes
```

2. **Logout/login:**
- Keyboard repeat rate
- Language settings
- Some Finder preferences
- System security settings

3. **Full restart:**
- Some system-level security settings
- Deep system preferences

**Verification:**
```bash
# Check if setting was written
defaults read com.apple.dock autohide
# Should match your configuration
```

---

### Script Fails Midway

**Problem:** Script stops with error partway through.

**Solution:**

1. Check error message and line number:
```bash
# Error trap shows: "Error on line 123"
```

2. Review that line in the script:
```bash
sed -n '123p' bootstrap.sh
```

3. Common causes:
   - Missing dependency (check Xcode CLI Tools)
   - Network issue (check internet connection)
   - Permission issue (check file permissions)
   - Syntax error (test with `bash -n script.sh`)

4. Re-run script (scripts are idempotent):
```bash
./bootstrap.sh
```

---

### Script Runs Very Slowly

**Problem:** Script takes hours to complete.

**Solution:**

This is **normal** for first run:

- Homebrew downloads packages (can be GBs)
- ASDF compiles language runtimes
- Oh My Zsh clones repositories

**Speed it up:**

1. Skip heavy components:
```bash
# Enhanced version
./bootstrap.sh --no-asdf --no-docker

# Modular version
./bootstrap-modular.sh homebrew zsh developer
```

2. Use faster internet connection

3. Use cached Homebrew bottles:
```bash
# Homebrew prefers pre-built bottles
brew install --force-bottle package_name
```

---

## Verification

### How to Check if Everything Worked

Use the verification target:

```bash
make verify
```

Or manually check:

```bash
# Homebrew
command -v brew && echo "✅ Homebrew" || echo "❌ Homebrew"

# Zsh
command -v zsh && echo "✅ Zsh" || echo "❌ Zsh"

# Oh My Zsh
[ -d "$HOME/.oh-my-zsh" ] && echo "✅ Oh My Zsh" || echo "❌ Oh My Zsh"

# ASDF
command -v asdf && echo "✅ ASDF" || echo "❌ ASDF"

# Dock Downloads
defaults read com.apple.dock persistent-others | grep -q Downloads && echo "✅ Dock" || echo "❌ Dock"

# Finder
defaults read com.apple.finder AppleShowAllFiles | grep -q 1 && echo "✅ Finder" || echo "❌ Finder"

# Firewall
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate | grep -q enabled && echo "✅ Firewall" || echo "❌ Firewall"
```

---

## Getting Help

### Debug Mode

Run scripts in debug mode to see detailed output:

```bash
bash -x bootstrap.sh
# OR
bash -x modular/bootstrap-modular.sh
```

### Test Syntax

Check for syntax errors before running:

```bash
make test
# OR
bash -n bootstrap.sh
bash -n macos-preferences.sh
```

### Common Command Reference

```bash
# Restart services
killall Dock
killall Finder
killall Spotlight

# Check Gatekeeper
spctl --status

# Check firewall
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate

# Rebuild Spotlight
sudo mdutil -E /

# Check system language
defaults read -g AppleLanguages

# List Homebrew packages
brew list

# List ASDF versions
asdf list

# Check Dock configuration
defaults read com.apple.dock

# Check Finder settings
defaults read com.apple.finder
```

---

## Still Having Issues?

1. Check the [Architecture documentation](ARCHITECTURE.md) for design details
2. Review the [Improvements documentation](IMPROVEMENTS.md) for known fixes
3. Test on a fresh macOS VM to isolate the issue
4. Create an issue on GitHub with:
   - macOS version
   - Architecture (Intel/Apple Silicon)
   - Full error message
   - Steps to reproduce
