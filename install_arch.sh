#!/usr/bin/env bash
set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Detecting OS..."
if [ -f /etc/arch-release ]; then
  PLATFORM="arch"
else
  echo "This script is specifically for Arch Linux."
  exit 1
fi
echo "    Platform: $PLATFORM"

##############################################################################
# Install packages
##############################################################################

install_packages_arch() {
  echo "==> Installing packages via pacman..."
  sudo pacman -Syu --needed --noconfirm \
    git curl unzip tmux btop fzf ripgrep fd neovim zoxide bat lazygit
}

install_packages_arch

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
# Create .zshrc if it doesn't exist
touch ~/.zshrc
if ! grep -qF "$EXTRAS_LINE" ~/.zshrc 2>/dev/null; then
  echo "" >> ~/.zshrc
  echo "# zq-personal-dotfiles" >> ~/.zshrc
  echo "$EXTRAS_LINE" >> ~/.zshrc
fi

##############################################################################

echo ""
echo "Done! Next steps:"
echo "  1. Reload shell:       source ~/.zshrc"
echo "  2. Install tmux plugins: tmux, then prefix + I"
echo "  3. Open neovim:        v  (runs neobean)"
echo "     Then wait for Lazy to install all plugins"
