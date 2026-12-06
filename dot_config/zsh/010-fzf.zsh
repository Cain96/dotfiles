# fzf のデフォルトオプション設定
export FZF_DEFAULT_OPTS="
  --height 40%
  --layout=reverse
  --border
  --preview-window=right:50%
  --cycle
  --ansi
  --tabstop=2
"

if command -v fzf &> /dev/null; then
  FZF_CTRL_T_COMMAND= FZF_ALT_C_COMMAND= source <(fzf --zsh)
fi
