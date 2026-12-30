# PATH lives only here. .zshrc loads this file for non-login shells too.
typeset -U path
eval "$(/opt/homebrew/bin/brew shellenv)"
export PNPM_HOME=~/Library/pnpm
path=(
	~/.local/bin
	$PNPM_HOME
	~/.nvm/versions/node/v*/bin(Nn[-1]) # newest installed Node, same as `nvm alias default node`
	~/.pyenv/shims
	$path
	/Applications/Obsidian.app/Contents/MacOS
)
