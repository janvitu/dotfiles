# Dotfiles

zsh (Oh My Zsh, Starship) and Claude Code settings for a Mac with Apple silicon.

```bash
git clone https://github.com/janvitu/dotfiles ~/.dotfiles
~/.dotfiles/setup.sh
```

`setup.sh` links the files into `~`, installs what they need and can be run again at any time. A real file that is in the way gets renamed to `*.bak.<time>`.

On a new Mac, finish by hand:

- `nvm install node` and `pyenv install 3.13 && pyenv global 3.13`
- set the terminal font to MesloLGS NF

To pin a version for one project, run in its folder:

- Python: `pyenv local 3.11.4` (switches by itself in that folder)
- Node: `echo 22 > .nvmrc`, then `nvm use` in each new terminal
