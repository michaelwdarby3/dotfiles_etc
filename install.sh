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
brew install bat eza fd ripgrep fzf zoxide git-delta tldr \
             zellij direnv mise lazygit gum
brew install --cask font-meslo-lg-nerd-font raycast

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

# ---------- 4b. SFC parallel-project tooling ----------
say "Installing SFC project launcher (proj) and dashboard (pulse)"
mkdir -p "$HOME/.local/bin"
link "$REPO/bin/proj"  "$HOME/.local/bin/proj"
link "$REPO/bin/pulse" "$HOME/.local/bin/pulse"

say "Installing zellij layouts (me + claude)"
mkdir -p "$HOME/.config/zellij/layouts"
link "$REPO/config/zellij/layouts/sfc-me.kdl"     "$HOME/.config/zellij/layouts/sfc-me.kdl"
link "$REPO/config/zellij/layouts/sfc-claude.kdl" "$HOME/.config/zellij/layouts/sfc-claude.kdl"
# Remove the old single layout if it was linked by a previous install.
rm -f "$HOME/.config/zellij/layouts/sfc-project.kdl"

say "Seeding .envrc into existing ~/sfc/project_<N>/ folders"
for d in "$HOME"/sfc/project_*; do
  [ -d "$d" ] || continue
  n="${d##*project_}"
  if [ ! -e "$d/.envrc" ]; then
    sed "s/<N>/$n/g" "$REPO/templates/envrc-template" > "$d/.envrc"
    direnv allow "$d" 2>/dev/null || true
  fi
  # Trust any mise.toml inside the project's repo checkouts so cd doesn't warn.
  while IFS= read -r -d '' mt; do
    mise trust "$mt" 2>/dev/null || true
  done < <(find "$d" -maxdepth 3 -name 'mise.toml' -print0 2>/dev/null)
done

say "Linking Raycast scripts (point Raycast at ~/.config/raycast-scripts)"
mkdir -p "$HOME/.config/raycast-scripts"
for s in "$REPO"/config/raycast-scripts/*.sh; do
  link "$s" "$HOME/.config/raycast-scripts/$(basename "$s")"
done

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

✅ Done. Final manual steps:

  1. iTerm2 → Preferences → Profiles → Text → Font → "MesloLGS NF"
  2. Raycast → Settings → Extensions → Script Commands → Add Directory
     point it at:  ~/.config/raycast-scripts
  3. Inside any repo with a mise.toml, run `mise trust` once.
  4. exec zsh

Usage:
  proj            # fzf picker over the 5 SFC projects
  proj 3          # switch iTerm2 + zellij session into project_3
  pulse           # one-screen status across all 5 projects
EOF
