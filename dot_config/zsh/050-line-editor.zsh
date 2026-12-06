zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

for plugin in zsh-autosuggestions zsh-syntax-highlighting; do
  [ -r "$HOMEBREW_PREFIX/share/$plugin/$plugin.zsh" ] && source "$HOMEBREW_PREFIX/share/$plugin/$plugin.zsh"
done
unset plugin
