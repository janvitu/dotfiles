#!/bin/bash
# Sets up a Mac from this repo, see readme.md. Safe to run again.
set -euo pipefail
cd ~/.dotfiles # .zshrc and claude-settings.json rely on this path

link() { # <file in repo> <target>; a real file at the target is renamed, not overwritten
	[[ ! -e $2 || -L $2 ]] || mv -v "$2" "$2.bak.$(date +%s)"
	ln -sfn "$PWD/$1" "$2"
}
clone() { # <GitHub repo> <target>
	[[ -d $2 ]] || git clone --depth 1 "https://github.com/$1" "$2"
}

brew=/opt/homebrew/bin/brew
[[ -x $brew ]] || /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
HOMEBREW_NO_INSTALL_UPGRADE=1 $brew install --adopt starship pyenv nvm lazygit neovim font-meslo-for-powerlevel10k

clone ohmyzsh/ohmyzsh ~/.oh-my-zsh
for plugin in zsh-autosuggestions zsh-syntax-highlighting; do
	clone zsh-users/$plugin ~/.oh-my-zsh/custom/plugins/$plugin
done

# Links come last, so a failed install leaves the current shell setup alone.
mkdir -p ~/.claude ~/.nvm
link .zprofile ~/.zprofile
link .zshrc ~/.zshrc
link claude-settings.json ~/.claude/settings.json
link claude-global.md ~/.claude/CLAUDE.md
link starship-claude.toml ~/.claude/starship.toml

echo "Done. Open a new terminal."
