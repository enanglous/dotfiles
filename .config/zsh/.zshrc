# zsh config. Loaded from ~/.zshrc.

##############
#### Path ####
##############

typeset -U path
export PYENV_ROOT="$HOME/.pyenv"
path=("$HOME/.local/bin" "$HOME/.cargo/bin" "$PYENV_ROOT/shims" $path "$HOME/scripts")
export MPD_HOST="$HOME/.config/mpd/socket"

# Everything below is for interactive shells only
[[ -o interactive ]] || return

#####################
#### Keybindings ####
#####################

bindkey -e
bindkey '^p' history-search-backward
bindkey '^n' history-search-forward
bindkey '^[w' kill-region

#################
#### History ####
#################

HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
HISTDUP=erase
setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_ignore_dups
setopt hist_find_no_dups

####################
#### Completion ####
####################

autoload -Uz compinit && compinit
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}' # case-insensitive
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu select

#################
#### Aliases ####
#################

# Better ls
if (( $+commands[eza] )); then
	alias ls='eza --icons --group-directories-first -1'
	alias ld='eza -lhD --icons=auto' # long list dirs
	alias lt='eza --icons=auto --tree' # list folder as tree
fi
alias l='ls'
alias ll='ls -l'
alias la='ls -a'
alias lla='ls -la'

# Git
alias lg='lazygit'
alias gd='git diff'
alias ga='git add .'
alias gc='git commit -am'
alias gl='git log'
alias gs='git status'
alias gst='git stash'
alias gsp='git stash pop'
alias gp='git push'
alias gpl='git pull'
alias gsw='git switch'
alias gsm='git switch main'
alias gb='git branch'
alias gbd='git branch -d'
alias gco='git checkout'
alias gsh='git show'

# Misc
alias vim='nvim'
alias c='clear'
alias hfetch='$(hfetch.sh) >> /dev/null'
alias ff='fastfetch.sh'
alias mcpe='zsh ~/scripts/mcpelauncherbash.sh'

# Directory navigation shortcuts
alias ..='cd ..'
alias ...='cd ../..'
alias .3='cd ../../..'
alias .4='cd ../../../..'
alias .5='cd ../../../../..'

# Always mkdir a path (this doesn't inhibit functionality to make a single dir)
alias mkdir='mkdir -p'

###################
#### Functions ####
###################

# Yazi: cd into the directory it was showing on exit
function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
	rm -f -- "$tmp"
}

############################
#### Shell integrations ####
############################

(( $+commands[starship] )) && eval "$(starship init zsh)"
(( $+commands[direnv] )) && eval "$(direnv hook zsh)"
(( $+commands[fzf] )) && eval "$(fzf --zsh)"
(( $+commands[zoxide] )) && eval "$(zoxide init --cmd cd zsh)"

# For jumping between prompts in foot (kitty does this itself)
if [[ $TERM == foot* ]]; then
	autoload -Uz add-zsh-hook
	_mark_prompt_start() { print -n '\e]133;A\e\\' }
	add-zsh-hook precmd _mark_prompt_start
fi

# Fish-style suggestions and highlighting, if the packages are installed
# (pacman -S zsh-autosuggestions zsh-syntax-highlighting). Highlighting must load last.
for plugin in zsh-autosuggestions/zsh-autosuggestions.zsh zsh-syntax-highlighting/zsh-syntax-highlighting.zsh; do
	[[ -r /usr/share/zsh/plugins/$plugin ]] && source /usr/share/zsh/plugins/$plugin
done
unset plugin
