# fzf (key-bindings + completion)
#   macOS brew install script -> ~/.fzf.zsh
#   fzf >= 0.48 (Arch)        -> fzf --zsh
#   older Debian/Ubuntu apt   -> /usr/share/doc/fzf/examples
if command -v fzf &>/dev/null; then
  if [ -f ~/.fzf.zsh ]; then
    source ~/.fzf.zsh
  elif fzf_init="$(fzf --zsh 2>/dev/null)"; then
    eval "$fzf_init"
  elif [ -f /usr/share/doc/fzf/examples/key-bindings.zsh ]; then
    source /usr/share/doc/fzf/examples/key-bindings.zsh
    source /usr/share/doc/fzf/examples/completion.zsh 2>/dev/null
  fi
  unset fzf_init
  export FZF_CTRL_T_OPTS="
    --preview 'bat -n --color=always {}'
    --bind 'ctrl-/:change-preview-window(down|hidden|)'"
  export FZF_COMPLETION_TRIGGER='::'
fi

# zoxide
if command -v zoxide &>/dev/null; then
  eval "$(zoxide init zsh)"
  alias cd='z'
  alias cdd='z -'
fi

# bat
if command -v bat &>/dev/null; then
  alias cat='bat --paging=never --style=plain'
  alias catt='bat'
  alias cata='bat --show-all --paging=never --style=plain'
fi

# claude
alias c='claude'
alias cc='claude -c'
alias cr='claude --resume'
[ -d "$HOME/ZQ-Space/yaka-vault" ] && alias co='cd "$HOME/ZQ-Space/yaka-vault" && claude'

# neovim
alias v='NVIM_APPNAME=neobean nvim'
