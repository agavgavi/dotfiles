# zmodload zsh/zprof
# Set the directory we want to store zinit and plugins
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"

# Download Zinit, if it's not there yet
if [ ! -d "$ZINIT_HOME" ]; then
   mkdir -p "$(dirname $ZINIT_HOME)"
   git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

# Source/Load zinit
source "${ZINIT_HOME}/zinit.zsh"


export PATH="$PATH:/usr/local/bin:${HOME}/.local/bin:${HOME}/.cargo/bin:${HOME}/.pyenv/bin:${HOME}/.local/share/bob/nvim-bin"


# Configure Oh My Posh
eval "$(oh-my-posh init zsh --config ~/.config/oh-my-posh/catppuccin_mocha.omp.toml)"

# Add in zsh plugins
zinit light zsh-users/zsh-syntax-highlighting
zinit light zsh-users/zsh-completions
zinit light zsh-users/zsh-autosuggestions
zinit light Aloxaf/fzf-tab

# Load completions
autoload -Uz compinit
for dump in ~/.zcompdump(N.mh+24); do
  compinit
done
compinit -C

# Keybindings
bindkey -e
bindkey '^p' history-search-backward
bindkey '^n' history-search-forward
bindkey '^[w' kill-region
bindkey "^[[1;5C" forward-word
bindkey "^[[1;5D" backward-word

# History
HISTSIZE=5000
HISTFILE=~/.zsh_history
SAVEHIST=$HISTSIZE
HISTDUP=erase
setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_ignore_dups
setopt hist_find_no_dups

# Completion styling
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color $realpath'
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'ls --color $realpath'

# Color Aliases:
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'
alias rgrep='rgrep --color=auto'


# Old Bash Exports:
export PYTHONPATH=~/Dev/odoo/src/odoo:~/Dev/odoo/src/enterprise
[[ "$TERM_PROGRAM" == "vscode" ]] && . "$(codium --locate-shell-integration-path zsh)"

# source ~/Dev/odoo/support/support-tools/scripts/completion/oe-support-completion.sh
# complete -o default -F _oe-support oe-support
#
# source ~/Dev/odoo/support/support-tools/scripts/completion/clean-database-completion.sh
# complete -o default -F _clean-database clean-dat


export BAT_THEME="Catppuccin Mocha"
alias vim=nvim
# ngrok's TUI falls back to a "solaris" message for tmux-256color, so feed it xterm-256color.
alias ngrok='TERM=xterm-256color ngrok'

[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
if [[ "$CLAUDECODE" != "1" ]]; then
    eval "$(zoxide init --cmd cd zsh)"
fi

# eza/bat take GNU flags like -t as option values, so agent shells keep the real coreutils.
if [[ "$CLAUDECODE" != "1" ]]; then
    alias ls='eza --icons'
    alias ll='eza -l --icons'
    alias la='eza -a --icons'
    alias l='eza --icons'
    alias cat=bat
    alias more=bat
fi

# BASH ALIASES FILE:
if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi
if [ -f ~/.bash_aliases_support ]; then
    . ~/.bash_aliases_support
fi
# zprof
export PYDEVD_DISABLE_FILE_VALIDATION=1
export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init -)"

export NVM_DIR="$([ -z "${XDG_CONFIG_HOME-}" ] && printf %s "${HOME}/.nvm" || printf %s "${XDG_CONFIG_HOME}/nvm")"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh" # This loads nvm

# pnpm
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end

# WSLg: route OpenGL to the GPU (d3d12) instead of software rendering; set before tmux so it inherits it.
[[ -n "$WSL_DISTRO_NAME" ]] && export GALLIUM_DRIVER=d3d12

if command -v tmux &> /dev/null && [ -n "$PS1" ] && [[ ! "$TERM" =~ screen ]] && [[ ! "$TERM" =~ tmux ]] && [ -z "$TMUX" ] && [[ "$TERM_PROGRAM" != "vscode" ]]; then

  exec tmux new -As0
fi

# Added by the Hunk installer (https://hunk.dev)
export PATH="$HOME/.hunk/bin":"$PATH"
