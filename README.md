# dotfiles

Configs are symlinked into `$HOME` with [GNU Stow](https://www.gnu.org/software/stow/). Each top-level folder is a package that mirrors its paths under `$HOME`.

| Package | Links |
|---|---|
| `zsh` | `~/.zshrc` |
| `git` | `~/.gitconfig`, `~/.config/git/ignore` |
| `vim` | `~/.vimrc` |
| `tmux` | `~/.tmux.conf` |
| `nvim` | `~/.config/nvim/` (kickstart.nvim based) |
| `ghostty` | `~/Library/Application Support/com.mitchellh.ghostty/config` |
| `claude` | `~/.claude` statusline script, own skills |
| `agents` | `~/.agents/skills/*`, the same skills as `claude` |

## Installation

```sh
xcode-select --install
git clone https://github.com/canzden/dotfiles.git ~/Developer/dotfiles
cd ~/Developer/dotfiles
./install.sh              # add --personal on a personal Mac
./macos.sh                # then log out and back in
```

If stow reports a conflict, move the existing file away and re-run. Then turn on Settings Sync in VS Code and Cursor.

## Per machine, not in the repo

- `~/.zshrc.local`: env vars, PATHs and tokens. Sourced by `.zshrc`.
- `~/.gitconfig.local`: git overrides, such as the work email. This repo keeps the personal identity.
  ```sh
  git config -f ~/.gitconfig.local user.email you@company.com
  ```
- `~/.ssh/config`: `install.sh` copies `examples/ssh/config` there if none exists.
- SSH keys: `ssh-keygen -t ed25519` on each machine.

## Day to day

Edit the linked files in place and commit from here. After adding a file to a package, run `stow --no-folding --restow -t ~ <package>`. To update a Brewfile, check `brew bundle dump --file=-` and copy what you want.
