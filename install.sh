#!/usr/bin/env bash
set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Detecting OS..."
OS="$(uname -s)"
if [[ "$OS" == "Darwin" ]]; then
  PLATFORM="macos"
elif grep -qi microsoft /proc/version 2>/dev/null; then
  PLATFORM="wsl"
else
  PLATFORM="linux"
fi
echo "    Platform: $PLATFORM"

##############################################################################
# Install packages
##############################################################################

install_packages_macos() {
  if ! command -v brew &>/dev/null; then
    echo "==> Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi
  echo "==> Installing packages via brew..."
  brew install neovim tmux zoxide bat fzf btop git lazygit ripgrep fd
  # fzf shell integration
  "$(brew --prefix)/opt/fzf/install" --key-bindings --completion --no-update-rc --no-bash --no-fish
}

install_packages_linux() {
  echo "==> Installing packages via apt..."
  sudo apt update
  sudo apt install -y git curl unzip tmux btop fzf ripgrep fd-find

  # neovim (latest via tarball)
  if ! command -v nvim &>/dev/null; then
    echo "==> Installing Neovim..."
    curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-arm64.tar.gz 2>/dev/null || \
    curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux64.tar.gz
    sudo rm -rf /opt/nvim
    sudo tar -C /opt -xzf nvim-linux*.tar.gz
    sudo ln -sf /opt/nvim-linux*/bin/nvim /usr/local/bin/nvim
    rm nvim-linux*.tar.gz
  fi

  # zoxide
  if ! command -v zoxide &>/dev/null; then
    echo "==> Installing zoxide..."
    curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh
  fi

  # bat (fd is named fdfind on ubuntu)
  if ! command -v bat &>/dev/null; then
    echo "==> Installing bat..."
    sudo apt install -y bat 2>/dev/null || sudo apt install -y batcat
    if command -v batcat &>/dev/null && ! command -v bat &>/dev/null; then
      mkdir -p ~/.local/bin
      ln -sf "$(which batcat)" ~/.local/bin/bat
    fi
  fi

  # lazygit
  if ! command -v lazygit &>/dev/null; then
    echo "==> Installing lazygit..."
    LAZYGIT_VERSION=$(curl -s "https://api.github.com/repos/jesseduffield/lazygit/releases/latest" | grep '"tag_name"' | sed 's/.*"v\([^"]*\)".*/\1/')
    curl -Lo lazygit.tar.gz "https://github.com/jesseduffield/lazygit/releases/latest/download/lazygit_${LAZYGIT_VERSION}_Linux_x86_64.tar.gz"
    tar xf lazygit.tar.gz lazygit
    sudo install lazygit /usr/local/bin
    rm lazygit lazygit.tar.gz
  fi
}

if [[ "$PLATFORM" == "macos" ]]; then
  install_packages_macos
else
  install_packages_linux
fi

##############################################################################
# Symlink configs
##############################################################################

echo "==> Creating symlinks..."

# btop
mkdir -p ~/.config/btop/themes
ln -sf "$DOTFILES_DIR/btop/btop.conf" ~/.config/btop/btop.conf
ln -sf "$DOTFILES_DIR/btop/themes/btop-theme.theme" ~/.config/btop/themes/btop-theme.theme
ln -sf "$DOTFILES_DIR/btop/themes/dracula.theme" ~/.config/btop/themes/dracula.theme

# tmux
ln -sf "$DOTFILES_DIR/tmux/tmux.conf" ~/.tmux.conf

# neovim
mkdir -p ~/.config
ln -sf "$DOTFILES_DIR/nvim" ~/.config/neobean

# TPM
if [ ! -d ~/.tmux/plugins/tpm ]; then
  echo "==> Installing TPM..."
  git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
fi

##############################################################################
# zsh extras
##############################################################################

echo "==> Adding zsh extras to ~/.zshrc..."
EXTRAS_LINE="source \"$DOTFILES_DIR/zsh/extras.zsh\""
if ! grep -qF "$EXTRAS_LINE" ~/.zshrc 2>/dev/null; then
  echo "" >> ~/.zshrc
  echo "# aksel-dotfiles" >> ~/.zshrc
  echo "$EXTRAS_LINE" >> ~/.zshrc
fi

##############################################################################

echo ""
echo "Done! Next steps:"
echo "  1. Reload shell:       source ~/.zshrc"
echo "  2. Install tmux plugins: tmux, then prefix + I"
echo "  3. Open neovim:        v  (runs neobean)"
echo "     Then wait for Lazy to install all plugins"
