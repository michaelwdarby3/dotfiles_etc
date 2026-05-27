# dotfiles_etc

Darby's macOS shell setup. Re-establishes oh-my-zsh + spaceship + the modern
CLI toolkit on a fresh machine in one command.

## One-shot setup on a new Mac

```bash
gh repo clone michaelwdarby3/dotfiles_etc
cd dotfiles_etc
./install.sh
```

Then in iTerm2: **Preferences → Profiles → Text → Font → "MesloLGS NF"**.
Open a new shell or `exec zsh`.

## What gets installed

- **Homebrew CLI:** bat, eza, fd, ripgrep, fzf, zoxide, git-delta, tldr.
- **Nerd Font:** font-meslo-lg-nerd-font (required for spaceship glyphs).
- **oh-my-zsh** + plugins: `git`, `zsh-autosuggestions`, `zsh-syntax-highlighting`.
- **Spaceship prompt** (theme) with the single-line config.
- **Symlinks** into `$HOME`: `.zshrc`, `.vimrc`, `.vim/colors/monokai.vim`.
  Pre-existing files get moved to `*.pre-dotfiles_etc.bak`.
- **Empty `~/.zshrc.local`** for per-machine overrides (gitignored).
- **gitconfig** defaults: delta pager, push.autoSetupRemote, fetch.prune,
  rerere, zdiff3, etc. The existing `[user]` and `[credential]` blocks are
  left alone.

## Repo layout

```
.zshrc                    # main interactive shell config
.zshrc.local.example      # template for the gitignored per-machine override
.vimrc                    # monokai-styled vim config
.vim/colors/monokai.vim   # the monokai colorscheme
.gitconfig.snippet        # the bits applied by install.sh (reference)
install.sh                # idempotent installer
.gitignore                # ignores .zshrc.local
```

Per-machine secrets and machine-local tweaks go in `~/.zshrc.local`
(gitignored). `.zshrc` sources it at the very end.

## Rolling back

```bash
mv ~/.zshrc.pre-dotfiles_etc.bak ~/.zshrc
exec zsh
```
