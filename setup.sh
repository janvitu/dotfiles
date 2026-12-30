#!/bin/bash
set -euo pipefail

# Resolve the directory this script lives in (the dotfiles repo).
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOME_DIR="$HOME"
ZSH_CUSTOM="$HOME_DIR/.oh-my-zsh/custom"

# NOTE: .zshrc references $HOME/.dotfiles/starship.toml directly, so this
# repo must be cloned to ~/.dotfiles for the starship prompt to resolve.
if [[ "$DOTFILES_DIR" != "$HOME_DIR/.dotfiles" ]]; then
	echo "WARNING: repo is at $DOTFILES_DIR, but .zshrc expects ~/.dotfiles."
	echo "         Clone/move it to ~/.dotfiles for starship to work."
fi

# Detect OS
case "$(uname -s)" in
	Linux*)   machine="Linux";;
	Darwin*)  machine="Mac";;
	*)        machine="Unknown";;
esac

# Install zsh + oh-my-zsh if missing
if [[ ! -d "$HOME_DIR/.oh-my-zsh" ]]; then
	if [[ "$machine" == "Mac" ]]; then
		brew install zsh zsh-completions
	elif [[ "$machine" == "Linux" ]]; then
		sudo apt-get install -y zsh
	fi
	sh -c "$(curl -fsSL https://raw.githubusercontent.com/robbyrussell/oh-my-zsh/master/tools/install.sh)" "" --unattended
fi

# Install custom plugins if missing
if [[ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]]; then
	git clone https://github.com/zsh-users/zsh-autosuggestions.git "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
fi
if [[ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]]; then
	git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
fi

# Install CLI tools used by .zshrc (starship prompt, pyenv)
if [[ "$machine" == "Mac" ]]; then
	command -v starship >/dev/null || brew install starship
	command -v pyenv    >/dev/null || brew install pyenv
elif [[ "$machine" == "Linux" ]]; then
	command -v starship >/dev/null || sh -c "$(curl -fsSL https://starship.rs/install.sh)" -- --yes
	command -v pyenv    >/dev/null || curl -fsSL https://pyenv.run | bash
fi

# Symlink shell dotfiles into $HOME (overwrite existing)
for f in .zshrc .zprofile .bashrc; do
	ln -sf "$DOTFILES_DIR/$f" "$HOME_DIR/$f"
	echo "linked ~/$f"
done

# Claude Code settings + starship statusline
mkdir -p "$HOME_DIR/.claude"
# Never replace existing Claude settings: the live file is newer than the repo copy.
if [[ -e "$HOME_DIR/.claude/settings.json" ]]; then
	echo "kept existing ~/.claude/settings.json"
else
	ln -sf "$DOTFILES_DIR/claude-settings.json" "$HOME_DIR/.claude/settings.json"
	echo "linked ~/.claude/settings.json"
fi
ln -sf "$DOTFILES_DIR/starship-claude.toml" "$HOME_DIR/.claude/starship.toml"
echo "linked ~/.claude/starship.toml"
ln -sf "$DOTFILES_DIR/claude-global.md" "$HOME_DIR/.claude/CLAUDE.md"
echo "linked ~/.claude/CLAUDE.md"
chmod +x "$DOTFILES_DIR/starship-claude" "$DOTFILES_DIR/claude-hooks/block-secrets.sh"

echo "Done. Restart your shell or run: source ~/.zshrc"
