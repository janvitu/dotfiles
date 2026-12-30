typeset -U fpath
[[ $PATH == *$HOME/.pyenv/shims* ]] || source ~/.zprofile # non-login shell outside a login one

export ZSH=~/.oh-my-zsh
zstyle ':omz:update' mode disabled # update by hand with `omz update`
COMPLETION_WAITING_DOTS=true
plugins=(git extract zsh-autosuggestions zsh-syntax-highlighting) # highlighting has to be last
source $ZSH/oh-my-zsh.sh
setopt correct

export EDITOR=nvim
export OLLAMA_HOST=http://localServer:11434 # Ollama on the old Mac (LAN)
alias lg=lazygit python=python3 pip=pip3

# Man page colours: headings cyan, search yellow on blue, arguments white and underlined
export LESS_TERMCAP_md=$'\e[1;36m' LESS_TERMCAP_me=$'\e[m'
export LESS_TERMCAP_so=$'\e[1;33;44m' LESS_TERMCAP_se=$'\e[m'
export LESS_TERMCAP_us=$'\e[1;4;37m' LESS_TERMCAP_ue=$'\e[m'

# Loading nvm is slow, so it waits for the first use. Node itself is already on PATH.
export NVM_DIR=~/.nvm
nvm() { source /opt/homebrew/opt/nvm/nvm.sh --no-use && nvm "$@" }

# Tab completion. Has to come after Oh My Zsh and the nvm function.
source /opt/homebrew/opt/nvm/etc/bash_completion.d/nvm
source /opt/homebrew/opt/pyenv/completions/pyenv.zsh

export STARSHIP_CONFIG=~/.dotfiles/starship.toml
eval "$(starship init zsh)"
