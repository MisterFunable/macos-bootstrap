#!/bin/bash
# Functions shared by bootstrap.sh and the modular version. Sourced, not run.

# Keep a dated copy of a file before replacing it
backup_file() {
  local file="$1"
  if [ -f "$file" ]; then
    local backup
    backup="${file}.backup-$(date +%Y%m%d%H%M%S)"
    cp -p "$file" "$backup"
    echo "  ℹ️  Previous $(basename "$file") saved as $backup"
  fi
}

# Download to a temporary file first, so a failed download changes nothing
download_config() {
  local url="$1"
  local dest="$2"
  local tmp
  tmp="$(mktemp)"
  if curl -fsSL "$url" -o "$tmp" && [ -s "$tmp" ]; then
    if ! cmp -s "$tmp" "$dest"; then
      backup_file "$dest"
      cat "$tmp" > "$dest"
    fi
    rm -f "$tmp"
  else
    rm -f "$tmp"
    echo "⚠️  Could not download $url; $dest was not changed"
    return 1
  fi
}

# A Brewfile is Ruby code that Homebrew runs. It is saved under a private name,
# because another account could put its own file at a fixed path in /tmp, and it
# only runs when the download worked.
install_brewfile() {
  local url="$1"
  local brewfile
  brewfile="$(mktemp)"
  if curl -fsSL "$url" -o "$brewfile" && [ -s "$brewfile" ]; then
    brew bundle install --file="$brewfile" --quiet || echo "⚠️  Some Brewfile entries were not installed"
  else
    echo "⚠️  Could not download $url; no applications were installed"
  fi
  rm -f "$brewfile"
}

# Set up asdf 0.16 or later, which finds its tools through the shims folder.
# The line goes in ~/.zprofile because ~/.zshrc is replaced by the custom one.
setup_asdf_path() {
  local shims="${ASDF_DATA_DIR:-$HOME/.asdf}/shims"
  if ! grep -qs 'asdf.*/shims' "$HOME/.zprofile"; then
    # shellcheck disable=SC2016 # expanded when the shell starts
    echo 'export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:$PATH"' >> "$HOME/.zprofile"
  fi
  export PATH="$shims:$PATH"
}

asdf_has_version() {
  # The current version is marked with a *
  asdf list "$1" 2>/dev/null | sed 's/^[ *]*//' | grep -qxF "$2"
}

install_asdf_plugin() {
  local name="$1"
  local url="$2"
  shift 2
  local latest_version="$1"
  local version

  echo "• Installing $name plugin..."
  if ! asdf plugin list 2>/dev/null | grep -qx "$name"; then
    asdf plugin add "$name" "$url" || echo "  ⚠️  Could not add the $name plugin"
  fi

  for version in "$@"; do
    if asdf_has_version "$name" "$version"; then
      echo "  ✓ $name $version already installed"
    else
      echo "  Installing $name $version..."
      asdf install "$name" "$version" || echo "  ⚠️  Failed to install $name $version"
    fi
  done

  # The first version is the default for the whole user account
  if asdf_has_version "$name" "$latest_version" && asdf set -u "$name" "$latest_version"; then
    echo "  ✓ $name $latest_version is the default"
  else
    echo "  ⚠️  Could not make $name $latest_version the default"
  fi
}
