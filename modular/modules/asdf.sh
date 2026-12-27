#!/bin/bash
# ============================================================
# ASDF MODULE
# ============================================================

echo "🔧 Installing ASDF and language runtimes..."

# Install ASDF
if ! command -v asdf >/dev/null 2>&1; then
    echo "Installing ASDF..."
    brew install asdf
    echo "✅ ASDF installed"
else
    echo "✅ ASDF already installed"
fi

setup_asdf_path

# Install Node.js
if [ "${INSTALL_ASDF_NODEJS:-true}" = true ] && [ -n "${NODEJS_VERSIONS:-}" ]; then
    install_asdf_plugin nodejs https://github.com/asdf-vm/asdf-nodejs.git "${NODEJS_VERSIONS[@]}"
fi

# Install Python
if [ "${INSTALL_ASDF_PYTHON:-true}" = true ] && [ -n "${PYTHON_VERSIONS:-}" ]; then
    install_asdf_plugin python https://github.com/asdf-community/asdf-python.git "${PYTHON_VERSIONS[@]}"

    # Link python to python3
    for version in "${PYTHON_VERSIONS[@]}"; do
        PYTHON_BIN="$HOME/.asdf/installs/python/$version/bin"
        if [ -d "$PYTHON_BIN" ]; then
            ln -sf "$PYTHON_BIN/python3" "$PYTHON_BIN/python"
            echo "  Linked python3 to python for version $version"
        fi
    done
fi

# Install Ruby
if [ "${INSTALL_ASDF_RUBY:-true}" = true ] && [ -n "${RUBY_VERSIONS:-}" ]; then
    install_asdf_plugin ruby https://github.com/asdf-vm/asdf-ruby.git "${RUBY_VERSIONS[@]}"
fi

# Install Golang
if [ "${INSTALL_ASDF_GOLANG:-true}" = true ] && [ -n "${GOLANG_VERSIONS:-}" ]; then
    install_asdf_plugin golang https://github.com/asdf-community/asdf-golang.git "${GOLANG_VERSIONS[@]}"
fi

echo "✅ ASDF and language runtimes configured"
