#!/usr/bin/env bash
# Usage: ./install.sh [--desktop]
#   --desktop   (Arch only) also link Hyprland + Noctalia configs.
#               Leave it off on a fresh Omarchy install so its desktop config stays intact.
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_SUFFIX=".bak-$(date +%Y%m%d-%H%M%S)"

DESKTOP=0
for arg; do
  case "$arg" in
    --desktop) DESKTOP=1 ;;
    -h | --help)
      sed -n '2,4p' "$0"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

echo "==> Detecting OS..."
if [[ "$(uname -s)" == "Darwin" ]]; then
  PLATFORM="macos"
elif [ -f /etc/arch-release ]; then
  PLATFORM="arch"
elif [ -f /etc/debian_version ]; then
  PLATFORM="debian" # Ubuntu, Debian, WSL
else
  echo "Unsupported OS (expected macOS, Arch, or Debian/Ubuntu)." >&2
  exit 1
fi
echo "    Platform: $PLATFORM"

if [[ "$DESKTOP" == 1 && "$PLATFORM" != "arch" ]]; then
  echo "--desktop is only supported on Arch." >&2
  exit 1
fi

##############################################################################
# Install packages
##############################################################################

install_packages_macos() {
  if ! command -v brew &>/dev/null; then
    echo "==> Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi
  echo "==> Installing packages via brew..."
  brew install neovim tmux zoxide bat fzf btop git lazygit ripgrep fd eza
  # fzf shell integration (creates ~/.fzf.zsh, picked up by zsh/extras.zsh)
  "$(brew --prefix)/opt/fzf/install" --key-bindings --completion --no-update-rc --no-bash --no-fish
}

install_packages_arch() {
  local pkgs=(
    git curl unzip zsh tmux btop fzf ripgrep fd neovim zoxide bat lazygit eza yazi ghostty
    zsh-syntax-highlighting zsh-autosuggestions
  )
  # skip if powerlevel10k is already there (e.g. the -git AUR package)
  [ -d /usr/share/zsh-theme-powerlevel10k ] || pkgs+=(zsh-theme-powerlevel10k)

  echo "==> Installing packages via pacman..."
  sudo pacman -Syu --needed --noconfirm "${pkgs[@]}"

  if command -v yay &>/dev/null; then
    echo "==> Installing AUR packages via yay..."
    yay -S --needed --noconfirm zsh-autopair-git
  else
    echo "    yay not found, skipping zsh-autopair-git (AUR)"
  fi
}

install_packages_debian() {
  echo "==> Installing packages via apt..."
  sudo apt-get update
  sudo apt-get install -y git curl unzip zsh tmux btop fzf ripgrep fd-find bat

  local tmp arch nvim_arch lazygit_arch
  tmp="$(mktemp -d)"
  arch="$(uname -m)"
  case "$arch" in
    x86_64) nvim_arch="x86_64" lazygit_arch="x86_64" ;;
    aarch64 | arm64) nvim_arch="arm64" lazygit_arch="arm64" ;;
    *)
      echo "Unsupported architecture: $arch" >&2
      exit 1
      ;;
  esac

  # Debian/Ubuntu ship these binaries as fdfind and batcat
  mkdir -p ~/.local/bin
  if command -v fdfind &>/dev/null; then ln -sf "$(command -v fdfind)" ~/.local/bin/fd; fi
  if command -v batcat &>/dev/null; then ln -sf "$(command -v batcat)" ~/.local/bin/bat; fi

  # neovim (apt is usually too old for LazyVim)
  if ! command -v nvim &>/dev/null; then
    echo "==> Installing Neovim ($nvim_arch)..."
    curl -fLo "$tmp/nvim.tar.gz" \
      "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-${nvim_arch}.tar.gz"
    sudo rm -rf "/opt/nvim-linux-${nvim_arch}"
    sudo tar -C /opt -xzf "$tmp/nvim.tar.gz"
    sudo ln -sf "/opt/nvim-linux-${nvim_arch}/bin/nvim" /usr/local/bin/nvim
  fi

  # zoxide
  if ! command -v zoxide &>/dev/null; then
    echo "==> Installing zoxide..."
    curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh
  fi

  # lazygit
  if ! command -v lazygit &>/dev/null; then
    echo "==> Installing lazygit ($lazygit_arch)..."
    local version
    version=$(curl -s "https://api.github.com/repos/jesseduffield/lazygit/releases/latest" | grep '"tag_name"' | sed 's/.*"v\([^"]*\)".*/\1/')
    curl -fLo "$tmp/lazygit.tar.gz" \
      "https://github.com/jesseduffield/lazygit/releases/latest/download/lazygit_${version}_Linux_${lazygit_arch}.tar.gz"
    tar -C "$tmp" -xf "$tmp/lazygit.tar.gz" lazygit
    sudo install "$tmp/lazygit" /usr/local/bin
  fi

  rm -rf "$tmp"
}

"install_packages_$PLATFORM"

##############################################################################
# Symlink configs
##############################################################################

# link <path in repo> <target>: symlink, moving anything already there to <target>.bak-<timestamp>
link() {
  local src="$DOTFILES_DIR/$1" dst="$2"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    return
  fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    mv "$dst" "$dst$BACKUP_SUFFIX"
    echo "    backed up $dst -> $dst$BACKUP_SUFFIX"
  fi
  mkdir -p "$(dirname "$dst")"
  ln -s "$src" "$dst"
  echo "    $dst -> $src"
}

echo "==> Creating symlinks..."

link btop/btop.conf ~/.config/btop/btop.conf
link btop/themes/btop-theme.theme ~/.config/btop/themes/btop-theme.theme
link btop/themes/dracula.theme ~/.config/btop/themes/dracula.theme
link tmux/tmux.conf ~/.tmux.conf
link nvim ~/.config/neobean
link git ~/.config/git

if [[ "$PLATFORM" != "debian" ]]; then
  link ghostty ~/.config/ghostty
  link zed ~/.config/zed
fi

if [[ "$DESKTOP" == 1 ]]; then
  link hypr ~/.config/hypr
  link noctalia ~/.config/noctalia
fi

# TPM
if [ ! -d ~/.tmux/plugins/tpm ]; then
  echo "==> Installing TPM..."
  git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
fi

##############################################################################
# zsh
##############################################################################

if [[ "$PLATFORM" == "arch" ]]; then
  echo "==> Linking full zsh config..."
  link zsh/zshrc.arch ~/.zshrc
  link zsh/p10k.zsh ~/.p10k.zsh
else
  echo "==> Adding zsh extras to ~/.zshrc..."
  EXTRAS_LINE="source \"$DOTFILES_DIR/zsh/extras.zsh\""
  touch ~/.zshrc
  if ! grep -qF "$EXTRAS_LINE" ~/.zshrc; then
    printf '\n# zq-personal-dotfiles\n%s\n' "$EXTRAS_LINE" >> ~/.zshrc
  fi
fi

if [[ "$(basename "${SHELL:-}")" != "zsh" ]]; then
  echo "==> Switching login shell to zsh..."
  chsh -s "$(command -v zsh)"
fi

##############################################################################

echo ""
echo "Done! Next steps:"
if ! git config --global user.email &>/dev/null; then
  echo "  0. Set git identity:   git config --global user.name ... && git config --global user.email ..."
fi
echo "  1. Reload shell:       exec zsh"
echo "  2. Install tmux plugins: tmux, then prefix + I"
echo "  3. Open neovim:        v  (runs neobean)"
echo "     Then wait for Lazy to install all plugins"
