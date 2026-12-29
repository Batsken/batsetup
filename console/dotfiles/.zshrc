# Set TERM to prevent spurious characters when running over an SSH connection
TERM=screen-256color

# If you come from bash you might have to change your $PATH.
export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH

# Ask to update this setup when there is a new version. Not for zsh -c, or without a terminal.
if [[ -t 0 && -t 1 && -z $ZSH_EXECUTION_STRING ]] && (( $+commands[batsetup-update] )); then
    batsetup-update --prompt && exec zsh
fi

# History
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=10000
setopt extended_history       # record timestamp of command in HISTFILE
setopt hist_expire_dups_first # delete duplicates first when HISTFILE size exceeds HISTSIZE
setopt hist_ignore_dups       # ignore duplicated commands in the history list
setopt hist_ignore_space      # ignore commands that start with a space
setopt hist_verify            # show command with history expansion before running it
setopt share_history          # share history between sessions

# Directories
setopt auto_cd auto_pushd pushd_ignore_dups pushdminus

# Misc
setopt interactivecomments long_list_jobs
unsetopt flowcontrol          # free up ctrl-s and ctrl-q
WORDCHARS=''                  # ctrl-left/right stop at every / . - etc.
export PAGER="${PAGER:-less}"
export LESS="${LESS:--R}"

# Colors for completion, configured in ~/.config/dircolors
if [[ -r ~/.config/dircolors ]]; then
    eval "$(dircolors -b ~/.config/dircolors)"
else
    eval "$(dircolors -b)"
fi
typeset +x LS_COLORS          # do not export: it would override the eza theme

# For zoxide
eval "$(zoxide init zsh)"

# Completion
zmodload -i zsh/complist
autoload -Uz compinit && compinit
setopt complete_in_word always_to_end
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{[:lower:][:upper:]}={[:upper:][:lower:]}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' special-dirs true
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# Key bindings. Terminals send either ^[[ or ^[O for the arrow, home and end keys.
bindkey -e
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search edit-command-line
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
zle -N edit-command-line
bindkey '^[[A' up-line-or-beginning-search      # up: search history for what is typed
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search    # down
bindkey '^[OB' down-line-or-beginning-search
bindkey '^[[H' beginning-of-line                # home
bindkey '^[OH' beginning-of-line
bindkey '^[[1~' beginning-of-line
bindkey '^[[F' end-of-line                      # end
bindkey '^[OF' end-of-line
bindkey '^[[4~' end-of-line
bindkey '^[[3~' delete-char                     # delete
bindkey '^[[3;5~' kill-word                     # ctrl-delete
bindkey '^[[1;5C' forward-word                  # ctrl-right
bindkey '^[[1;5D' backward-word                 # ctrl-left
bindkey '^[[Z' reverse-menu-complete            # shift-tab
bindkey ' ' magic-space                         # expand !history on space
bindkey '^X^E' edit-command-line                # edit the command in $EDITOR

# The text console of the machine itself (/dev/tty1 etc., not SSH) can not show a
# Nerd Font: use a plain text prompt and no icons there. Inside tmux, look at the
# terminal tmux is shown on.
console_tty=$TTY
[[ -n $TMUX ]] && console_tty=$(tmux display-message -p '#{client_tty}' 2>/dev/null)
if [[ $console_tty == /dev/tty<-> ]]; then
    export STARSHIP_CONFIG=~/.config/starship-plain.toml
    eza_icons=never
else
    # started from a text console, for example with startx
    [[ $STARSHIP_CONFIG == ~/.config/starship-plain.toml ]] && unset STARSHIP_CONFIG
    eza_icons=auto
fi

# Aliases
alias ls="eza"
alias ll="eza -lAhg --group-directories-first --color-scale --icons=$eza_icons"
alias lld="eza -lAhg --group-directories-first --color-scale --icons=$eza_icons -D"
alias llf="eza -lAhg --group-directories-first --color-scale --icons=$eza_icons -f"
alias llg="eza -lAhg --group-directories-first --color-scale --icons=$eza_icons --git -I .git"
alias llgd="eza -lAhg --group-directories-first --color-scale --icons=$eza_icons -D --git -I .git"
alias llgf="eza -lAhg --group-directories-first --color-scale --icons=$eza_icons -f --git"
unset eza_icons console_tty
alias bat="batcat"             # the name of the command on Debian and Ubuntu
alias grep="grep --color=auto"
if (( $+commands[nvim] )); then
    export EDITOR=nvim
    alias vi="nvim"
    alias vim="nvim"
fi
alias md="mkdir -p"
alias -g ...="../.."
alias -g ....="../../.."
alias cd='z'

# Git aliases (same names as the oh-my-zsh git plugin)
alias g="git"
alias ga="git add"
alias gaa="git add --all"
alias gb="git branch"
alias gba="git branch --all"
alias gc="git commit --verbose"
alias gc!="git commit --verbose --amend"
alias gcmsg="git commit --message"
alias gco="git checkout"
alias gcb="git checkout -b"
alias gsw="git switch"
alias gswc="git switch --create"
alias gd="git diff"
alias gds="git diff --staged"
alias gf="git fetch"
alias gl="git pull"
alias gp="git push"
alias gm="git merge"
alias grb="git rebase"
alias grs="git restore"
alias gst="git status"
alias gss="git status --short"
alias gstp="git stash pop"
alias glog="git log --oneline --decorate --graph"
alias gloga="git log --oneline --decorate --graph --all"

# Prompt: starship, configured in ~/.config/starship.toml
if (( $+commands[starship] )); then
    eval "$(starship init zsh)"
    [[ -n $TMUX ]] && RPROMPT=''  # the tmux status bar already shows this

    # Transient prompt: shrink the prompt to just the arrow once a command is entered.
    # Starship does not support this itself in zsh.
    full_prompt=$PROMPT
    full_rprompt=$RPROMPT
    transient-prompt() {
        PROMPT='$(starship module character --status="$STARSHIP_CMD_STATUS")'
        RPROMPT=''
        zle .reset-prompt
    }
    restore-prompt() {
        PROMPT=$full_prompt
        RPROMPT=$full_rprompt
        # zsh puts the right prompt on the last line: move it up, next to the left bar.
        # Not in a narrow terminal, it would overwrite the left bar there.
        [[ -n $RPROMPT ]] && (( COLUMNS >= 120 )) && RPROMPT=$'%{\e[1A%}'$RPROMPT$'%{\e[1B%}'
    }
    TRAPINT() {                 # ctrl-c does not trigger line-finish
        zle && transient-prompt
        return $(( 128 + $1 ))
    }
    autoload -Uz add-zsh-hook add-zle-hook-widget
    add-zle-hook-widget line-finish transient-prompt
    add-zsh-hook precmd restore-prompt
fi

# fzf settings
[[ -r ~/.config/fzf/fzf.zsh ]] && source ~/.config/fzf/fzf.zsh

# Plugins, installed with apt. zsh-syntax-highlighting has to be the last one.
for plugin in \
    /etc/zsh_command_not_found \
    /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
    /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
do
    [[ -r $plugin ]] && source $plugin
done
unset plugin

# Syntax highlighting uses the 16 terminal colors by default: replace them by the
# exact Nord colors, same palette as starship.toml.
if (( $+ZSH_HIGHLIGHT_STYLES )); then
    typeset -A nord=(
        black   '#616e88'
        red     '#bf616a'
        green   '#a3be8c'
        yellow  '#ebcb8b'
        blue    '#81a1c1'
        magenta '#b48ead'
        cyan    '#88c0d0'
    )
    for key style in "${(@kv)ZSH_HIGHLIGHT_STYLES}"; do
        color=${${style#fg=}%%,*}
        [[ -n $nord[$color] ]] && ZSH_HIGHLIGHT_STYLES[$key]=${style/$color/$nord[$color]}
    done
    unset nord key style color
fi
