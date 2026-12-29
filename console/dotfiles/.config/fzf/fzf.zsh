export FZF_DEFAULT_COMMAND='rg --files --hidden --follow --glob "!.git/*"'
export FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND

# Key bindings: ctrl-r history, ctrl-t insert a file, alt-c go to a directory
if [[ -t 0 ]] && (( $+commands[fzf] )); then
    source <(fzf --zsh)
    bindkey '^I' expand-or-complete  # fzf also takes over tab: keep the normal completion
fi
