# Desk Paper prompt — ink notes on ruled paper. An overlay for powerlevel10k: source it AFTER
# your own ~/.p10k.zsh (which gives the layout). No coloured pills: the paper shows through.
# Day/night: inks follow ~/.config/desk-theme/mode (written by `desk-theme`); open shells
# pick the change up at their next prompt.
_desk_paper_inks() {
  local ink='#2b2116' pencil='#8a7a60' brass='#a8783a' sepia='#7a4b1e'
  local red='#b23a2a' green='#3f7a4a' ochre='#b9731c' blue='#2f5d8a' violet='#7d4a7a' teal='#2f7a78'
  if [[ $1 == dark ]]; then
    ink='#e6d9bf' pencil='#8f8068' brass='#d9a860' sepia='#e0b070'
    red='#e07a66' green='#86c191' ochre='#e3a85a' blue='#7fa8d0' violet='#c9a0c6' teal='#74bdb8'
  fi

  # Drop every segment colour set so far, then no background anywhere
  unset -m 'POWERLEVEL9K_*_BACKGROUND' 'POWERLEVEL9K_*_FOREGROUND'
  typeset -g POWERLEVEL9K_BACKGROUND=
  typeset -g POWERLEVEL9K_FOREGROUND=$ink

  # No pill caps or powerline arrows; plain gaps between notes
  typeset -g POWERLEVEL9K_{LEFT,RIGHT}_SEGMENT_SEPARATOR=
  typeset -g POWERLEVEL9K_{LEFT,RIGHT}_SUBSEGMENT_SEPARATOR=' '
  typeset -g POWERLEVEL9K_{LEFT,RIGHT}_PROMPT_{FIRST_SEGMENT_START,LAST_SEGMENT_END}_SYMBOL=
  typeset -g POWERLEVEL9K_{LEFT,RIGHT}_{LEFT,RIGHT}_WHITESPACE=' '
  typeset -g POWERLEVEL9K_LEFT_LEFT_WHITESPACE=
  typeset -g POWERLEVEL9K_MULTILINE_FIRST_PROMPT_GAP_CHAR=' '

  # Inks
  typeset -g POWERLEVEL9K_OS_ICON_FOREGROUND=$brass
  typeset -g POWERLEVEL9K_DIR_FOREGROUND=$blue
  typeset -g POWERLEVEL9K_DIR_SHORTENED_FOREGROUND=$pencil
  typeset -g POWERLEVEL9K_DIR_ANCHOR_FOREGROUND=$blue
  typeset -g POWERLEVEL9K_DIR_ANCHOR_BOLD=true
  typeset -g POWERLEVEL9K_VCS_CLEAN_FOREGROUND=$green
  typeset -g POWERLEVEL9K_VCS_MODIFIED_FOREGROUND=$ochre
  typeset -g POWERLEVEL9K_VCS_UNTRACKED_FOREGROUND=$teal
  typeset -g POWERLEVEL9K_VCS_CONFLICTED_FOREGROUND=$red
  typeset -g POWERLEVEL9K_VCS_LOADING_FOREGROUND=$pencil
  typeset -g POWERLEVEL9K_PROMPT_CHAR_OK_{VIINS,VICMD,VIVIS,VIOWR}_FOREGROUND=$sepia
  typeset -g POWERLEVEL9K_PROMPT_CHAR_ERROR_{VIINS,VICMD,VIVIS,VIOWR}_FOREGROUND=$red
  typeset -g POWERLEVEL9K_STATUS_ERROR_FOREGROUND=$red
  typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_FOREGROUND=$ochre
  typeset -g POWERLEVEL9K_BACKGROUND_JOBS_FOREGROUND=$teal
  typeset -g POWERLEVEL9K_{VIRTUALENV,ANACONDA,PYENV}_FOREGROUND=$teal
  typeset -g POWERLEVEL9K_{NVM,NODEENV}_FOREGROUND=$green
  typeset -g POWERLEVEL9K_KUBECONTEXT_DEFAULT_FOREGROUND=$violet
  typeset -g POWERLEVEL9K_AWS_DEFAULT_FOREGROUND=$ochre
  typeset -g POWERLEVEL9K_GCLOUD_FOREGROUND=$blue
  typeset -g POWERLEVEL9K_TIME_FOREGROUND=$pencil
}
# The rest of the shell in the same inks
_desk_paper_shell() {
  export BAT_THEME="ansi"
  if [[ $1 == dark ]]; then
    ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#8f8068'
    export FZF_DEFAULT_OPTS="--height 40% --layout=reverse --border \
 --color=bg+:#4a3b28,bg:#1d1814,spinner:#d9a860,hl:#e07a66,fg:#e6d9bf,header:#e0b070,info:#74bdb8,pointer:#d9a860,marker:#86c191,fg+:#f3e9d4,prompt:#7fa8d0,hl+:#e07a66,border:#5c4d3a"
  else
    ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#a89a80'
    export FZF_DEFAULT_OPTS="--height 40% --layout=reverse --border \
 --color=bg+:#e6d3ab,bg:#fbf7ee,spinner:#a8783a,hl:#b23a2a,fg:#2b2116,header:#7a4b1e,info:#2f7a78,pointer:#a8783a,marker:#3f7a4a,fg+:#2b2116,prompt:#2f5d8a,hl+:#b23a2a,border:#c4ad86"
  fi
}
_desk_paper_mode() { local m; [[ -r ~/.config/desk-theme/mode ]] && m=$(<~/.config/desk-theme/mode); print -r -- ${m:-light} }
typeset -g _DESK_PAPER_MODE=$(_desk_paper_mode)
_desk_paper_inks $_DESK_PAPER_MODE; _desk_paper_shell $_DESK_PAPER_MODE
_desk_paper_precmd() {
  local m=$(_desk_paper_mode)
  [[ $m == $_DESK_PAPER_MODE ]] && return
  _DESK_PAPER_MODE=$m; _desk_paper_inks $m; _desk_paper_shell $m
  (( $+functions[p10k] )) && p10k reload
}
autoload -Uz add-zsh-hook && add-zsh-hook precmd _desk_paper_precmd
