# 要 Nerd Font
autoload -Uz vcs_info add-zsh-hook

zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git:*' stagedstr '+'
zstyle ':vcs_info:git:*' unstagedstr '!'
zstyle ':vcs_info:git:*' formats '%b' '%c%u%m'
zstyle ':vcs_info:git:*' actionformats '%b (%a)' '%c%u%m'
zstyle ':vcs_info:git*+set-message:*' hooks git-extra

+vi-git-extra() {
  local message_index=$1 status_message_index=1
  (( message_index == status_message_index )) || return 0
  if [[ -n $(git ls-files --others --exclude-standard --directory --no-empty-directory 2>/dev/null | head -n1) ]]; then
    hook_com[unstaged]+='?'
  fi
  local counts
  counts=$(git rev-list --left-right --count HEAD...@{upstream} 2>/dev/null) || return 0
  local -a c=(${=counts})
  (( c[1] )) && hook_com[misc]+=" ⇡${c[1]}"
  (( c[2] )) && hook_com[misc]+=" ⇣${c[2]}"
  return 0
}

_prompt_build() {
  local exit_code=$?
  vcs_info

  local lcap=$'\uE0B6' rcap=$'\uE0B4'
  local icon_dir=$'\uF07C' icon_branch=$'\uE725' icon_clock=$'\uF017'

  local p="%F{blue}${lcap}%K{blue}%F{black}${icon_dir} %~ "
  if [[ -n $vcs_info_msg_0_ ]]; then
    local bg=green
    [[ $vcs_info_msg_1_ == *[+!?]* ]] && bg=yellow
    p+="%F{blue}%K{${bg}}${rcap}%F{black} ${icon_branch} ${vcs_info_msg_0_}${vcs_info_msg_1_:+ ${vcs_info_msg_1_# }} %k%F{${bg}}${rcap}%f"
  else
    p+="%k%F{blue}${rcap}%f"
  fi

  local mark_color=green
  (( exit_code )) && mark_color=red
  PROMPT=$'\n'"${p}"$'\n'"%F{${mark_color}}❯%f "

  RPROMPT=""
  (( exit_code )) && RPROMPT+="%F{red}✘ ${exit_code}%f  "
  RPROMPT+="%F{8}${icon_clock} %*%f"
}

add-zsh-hook precmd _prompt_build
