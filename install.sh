#!/usr/bin/env bash
# Idempotent installer for Darby's macOS shell setup.
# Run from the dotfiles_etc clone:
#   gh repo clone michaelwdarby3/dotfiles_etc
#   cd dotfiles_etc && ./install.sh

set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"

say() { printf "\n\033[1;36m▶ %s\033[0m\n" "$*"; }

# ---------- 1. Homebrew + modern CLI ----------
if ! command -v brew >/dev/null; then
  say "Installing Homebrew"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

say "Installing modern CLI tools"
brew install bat eza fd ripgrep fzf zoxide git-delta tldr
brew install --cask font-meslo-lg-nerd-font

say "Configuring fzf"
"$(brew --prefix)"/opt/fzf/install --key-bindings --completion --no-update-rc

# ---------- 2. oh-my-zsh ----------
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  say "Installing oh-my-zsh"
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

# ---------- 3. Spaceship + plugins ----------
ZSH_CUSTOM="$HOME/.oh-my-zsh/custom"
if [ ! -d "$ZSH_CUSTOM/themes/spaceship-prompt" ]; then
  say "Installing spaceship prompt"
  git clone --depth=1 https://github.com/spaceship-prompt/spaceship-prompt.git "$ZSH_CUSTOM/themes/spaceship-prompt"
  ln -sf "$ZSH_CUSTOM/themes/spaceship-prompt/spaceship.zsh-theme" "$ZSH_CUSTOM/themes/spaceship.zsh-theme"
fi
[ -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]     || git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions     "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
[ -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ] || git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"

# ---------- 4. Link dotfiles ----------
say "Linking dotfiles into \$HOME (backups go to .pre-dotfiles_etc.bak)"
link() {
  local src="$1" dst="$2"
  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    mv "$dst" "${dst}.pre-dotfiles_etc.bak"
  fi
  ln -sfn "$src" "$dst"
}
link "$REPO/.zshrc" "$HOME/.zshrc"
link "$REPO/.vimrc" "$HOME/.vimrc"
mkdir -p "$HOME/.vim/colors"
link "$REPO/.vim/colors/monokai.vim" "$HOME/.vim/colors/monokai.vim"

# Empty .zshrc.local if missing
if [ ! -e "$HOME/.zshrc.local" ]; then
  cp "$REPO/.zshrc.local.example" "$HOME/.zshrc.local"
fi

# ---------- 5. gitconfig defaults ----------
say "Setting gitconfig defaults"
git config --global init.defaultBranch main
git config --global pull.rebase false
git config --global push.autoSetupRemote true
git config --global push.default simple
git config --global branch.sort -committerdate
git config --global color.ui auto
git config --global core.editor vim
git config --global core.pager delta
git config --global interactive.diffFilter "delta --color-only"
git config --global delta.navigate true
git config --global delta.line-numbers true
git config --global merge.conflictstyle zdiff3
git config --global rerere.enabled true
git config --global fetch.prune true

cat <<'EOF'

✅ Done. Final manual step:
   iTerm2 → Preferences → Profiles → Text → Font → "MesloLGS NF"
   Then: exec zsh
EOF
