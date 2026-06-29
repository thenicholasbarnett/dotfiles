#!/bin/bash
# install-tools.sh — install CLI tools on lxplus (CERN)
# No sudo, no package manager — downloads pre-built binaries to ~/.local/bin/
# Run from the dotfiles repo: ./lxplus/install-tools.sh
# Skips tools that are already installed. Re-run to update.

set -e

BIN_DIR="$HOME/.local/bin"
mkdir -p "$BIN_DIR"

ARCH="x86_64"
TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

INSTALLED=0
SKIPPED=0

echo "Installing CLI tools to $BIN_DIR..."
echo ""

# ── Neovim (AppImage) ──────────────────────────────────────────────────────
if [ -x "$BIN_DIR/nvim" ]; then
    echo "  Neovim — already installed, skipping"
    SKIPPED=$((SKIPPED + 1))
else
    echo "  Neovim..."
    NVIM_URL="https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.appimage"
    curl -fsSL "$NVIM_URL" -o "$BIN_DIR/nvim"
    chmod +x "$BIN_DIR/nvim"
    echo "    installed: $BIN_DIR/nvim"
    INSTALLED=$((INSTALLED + 1))
fi

# ── Starship ───────────────────────────────────────────────────────────────
if [ -x "$BIN_DIR/starship" ]; then
    echo "  Starship — already installed, skipping"
    SKIPPED=$((SKIPPED + 1))
else
    echo "  Starship..."
    STARSHIP_URL="https://github.com/starship/starship/releases/latest/download/starship-x86_64-unknown-linux-musl.tar.gz"
    curl -fsSL "$STARSHIP_URL" -o "$TMPDIR/starship.tar.gz"
    tar -xzf "$TMPDIR/starship.tar.gz" -C "$TMPDIR"
    cp "$TMPDIR/starship" "$BIN_DIR/starship"
    chmod +x "$BIN_DIR/starship"
    echo "    installed: $BIN_DIR/starship"
    INSTALLED=$((INSTALLED + 1))
fi

# ── Zoxide ─────────────────────────────────────────────────────────────────
if [ -x "$BIN_DIR/zoxide" ]; then
    echo "  Zoxide — already installed, skipping"
    SKIPPED=$((SKIPPED + 1))
else
    echo "  Zoxide..."
    ZOXIDE_URL="$(curl -fsSL https://api.github.com/repos/ajeetdsouza/zoxide/releases/latest \
        | grep "browser_download_url.*${ARCH}.*linux-musl.*tar.gz\"" \
        | head -1 | cut -d '"' -f 4)"
    if [ -z "$ZOXIDE_URL" ]; then
        echo "    ERROR: could not find zoxide release URL"
    else
        curl -fsSL "$ZOXIDE_URL" -o "$TMPDIR/zoxide.tar.gz"
        tar -xzf "$TMPDIR/zoxide.tar.gz" -C "$TMPDIR"
        cp "$TMPDIR/zoxide" "$BIN_DIR/zoxide"
        chmod +x "$BIN_DIR/zoxide"
        echo "    installed: $BIN_DIR/zoxide"
        INSTALLED=$((INSTALLED + 1))
    fi
fi

# ── Ripgrep ────────────────────────────────────────────────────────────────
if [ -x "$BIN_DIR/rg" ]; then
    echo "  Ripgrep — already installed, skipping"
    SKIPPED=$((SKIPPED + 1))
else
    echo "  Ripgrep..."
    RG_URL="$(curl -fsSL https://api.github.com/repos/BurntSushi/ripgrep/releases/latest \
        | grep "browser_download_url.*${ARCH}.*linux-musl.*tar.gz\"" \
        | head -1 | cut -d '"' -f 4)"
    if [ -z "$RG_URL" ]; then
        echo "    ERROR: could not find ripgrep release URL"
    else
        curl -fsSL "$RG_URL" -o "$TMPDIR/ripgrep.tar.gz"
        tar -xzf "$TMPDIR/ripgrep.tar.gz" -C "$TMPDIR"
        find "$TMPDIR" -name "rg" -type f -exec cp {} "$BIN_DIR/rg" \;
        chmod +x "$BIN_DIR/rg"
        echo "    installed: $BIN_DIR/rg"
        INSTALLED=$((INSTALLED + 1))
    fi
fi

# ── Yazi ───────────────────────────────────────────────────────────────────
if [ -x "$BIN_DIR/yazi" ]; then
    echo "  Yazi — already installed, skipping"
    SKIPPED=$((SKIPPED + 1))
else
    echo "  Yazi..."
    YAZI_URL="$(curl -fsSL https://api.github.com/repos/sxyazi/yazi/releases/latest \
        | grep "browser_download_url.*${ARCH}.*linux-musl.*zip\"" \
        | head -1 | cut -d '"' -f 4)"
    if [ -z "$YAZI_URL" ]; then
        echo "    ERROR: could not find yazi release URL"
    else
        curl -fsSL "$YAZI_URL" -o "$TMPDIR/yazi.zip"
        unzip -qo "$TMPDIR/yazi.zip" -d "$TMPDIR/yazi-extract"
        find "$TMPDIR/yazi-extract" -name "yazi" -type f -exec cp {} "$BIN_DIR/yazi" \;
        chmod +x "$BIN_DIR/yazi"
        echo "    installed: $BIN_DIR/yazi"
        INSTALLED=$((INSTALLED + 1))
    fi
fi

echo ""
echo "Done! $INSTALLED installed, $SKIPPED already present."
if [ $INSTALLED -gt 0 ]; then
    echo "Restart your shell or run: source ~/.bashrc"
fi
