# zq-personal-dotfiles

Config pribadi untuk macOS, Arch (laptop), dan Ubuntu/Debian (server).

| Folder | Isi | Di-link ke | Platform |
| --- | --- | --- | --- |
| `zsh/extras.zsh` | fzf, zoxide, bat, alias claude & neovim | di-`source` dari `~/.zshrc` | macOS, Debian |
| `zsh/zshrc.arch`, `zsh/p10k.zsh` | `.zshrc` lengkap (p10k, plugin, git alias) + `extras.zsh` | `~/.zshrc`, `~/.p10k.zsh` | Arch |
| `nvim` | Neovim "neobean" (LazyVim) | `~/.config/neobean` | semua |
| `tmux`, `btop` | tmux + btop | `~/.tmux.conf`, `~/.config/btop/` | semua |
| `git` | config git bersama + global ignore | `~/.config/git` | semua |
| `ghostty`, `zed` | terminal + editor | `~/.config/ghostty`, `~/.config/zed` | macOS, Arch |
| `hypr`, `noctalia` | Hyprland + Noctalia shell | `~/.config/hypr`, `~/.config/noctalia` | Arch, hanya dengan `--desktop` |
| `packages` | daftar paket pacman & AUR | - | Arch |

## Install

```sh
git clone https://github.com/zzeeqqee/zq-personal-dotfiles.git ~/zq-personal-dotfiles
cd ~/zq-personal-dotfiles
./install.sh            # tambah --desktop di Arch untuk Hyprland + Noctalia
```

File yang sudah ada di lokasi tujuan dipindah ke `<nama>.bak-<timestamp>`, tidak ditimpa.
Script aman dijalankan ulang.

Identitas git (`[user]`) sengaja tidak ada di repo. Isi sendiri di `~/.gitconfig` tiap mesin.

## Paket Arch

Perbarui daftar:

```sh
pacman -Qqen > packages/pacman.txt   # paket resmi yang di-install manual
pacman -Qqem > packages/aur.txt      # paket AUR
```

Pasang ulang di mesin baru:

```sh
sudo pacman -S --needed - < packages/pacman.txt
yay -S --needed - < packages/aur.txt
```

## Catatan Omarchy

- Shell default Omarchy adalah bash. `install.sh` meng-install zsh dan menjalankan `chsh`.
- Neovim memakai `NVIM_APPNAME=neobean` (alias `v`), jadi tidak bentrok dengan LazyVim bawaan Omarchy di `~/.config/nvim`.
- Jalankan tanpa `--desktop` dulu. Hyprland Omarchy punya config sendiri; ambil bagian dari `hypr/` secara manual kalau perlu.
- Jangan pasang semua isi `packages/pacman.txt` begitu saja di Omarchy: daftar ini termasuk paket GNOME dan driver laptop ini.
