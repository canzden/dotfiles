#!/usr/bin/env bash
# Set up a Mac from this repo. Safe to re-run.
#   ./install.sh             work or any Mac
#   ./install.sh --personal  also installs Brewfile.personal
set -euo pipefail

DOTFILES="$(cd "$(dirname "$0")" && pwd)"
PACKAGES=(zsh git vim tmux nvim ghostty claude agents)

if [ ! -x /opt/homebrew/bin/brew ]; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"

brew bundle --file="$DOTFILES/Brewfile" || echo "brew bundle had failures, continuing"
if [[ "${1:-}" == "--personal" ]]; then
  brew bundle --file="$DOTFILES/Brewfile.personal" || echo "brew bundle had failures, continuing"
fi

# Symlink configs into $HOME. --no-folding links individual files, not
# whole folders, so files apps create (caches, backups) stay out of the repo.
stow --dir="$DOTFILES" --target="$HOME" --no-folding --restow "${PACKAGES[@]}"

# Claude Code statusline: add it to settings.json only if it isn't set,
# so existing settings are left alone
SETTINGS="$HOME/.claude/settings.json"
if [ ! -f "$SETTINGS" ]; then
  echo '{}' > "$SETTINGS"
  chmod 600 "$SETTINGS"
fi
if [ "$(jq 'has("statusLine")' "$SETTINGS")" = "false" ]; then
  tmp="$(mktemp)"
  jq --arg cmd "bash $HOME/.claude/statusline-command.sh" \
    '.statusLine = {type: "command", command: $cmd}' "$SETTINGS" > "$tmp"
  cat "$tmp" > "$SETTINGS"  # keeps the file's permissions
  rm "$tmp"
fi

# This repo always commits with the personal identity, even on a Mac
# where ~/.gitconfig.local sets a work email
git -C "$DOTFILES" config user.name "$(git config -f "$DOTFILES/git/.gitconfig" user.name)"
git -C "$DOTFILES" config user.email "$(git config -f "$DOTFILES/git/.gitconfig" user.email)"

# Starting SSH config with placeholder hosts, only if there's none yet.
# Copied, not linked, so real servers never land in the repo.
if [ ! -f "$HOME/.ssh/config" ]; then
  mkdir -p "$HOME/.ssh"
  chmod 700 "$HOME/.ssh"
  cp "$DOTFILES/examples/ssh/config" "$HOME/.ssh/config"
  chmod 600 "$HOME/.ssh/config"
fi

# oh-my-zsh after stow, so it keeps the linked .zshrc
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  RUNZSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

echo "Done. Next: ./macos.sh, then log out and back in."
