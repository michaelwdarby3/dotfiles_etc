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

- **Homebrew CLI:** bat, eza, fd, ripgrep, fzf, zoxide, git-delta, tldr,
  zellij, direnv, mise, lazygit, gum.
- **Nerd Font:** font-meslo-lg-nerd-font (required for spaceship glyphs).
- **oh-my-zsh** + plugins: `git`, `zsh-autosuggestions`, `zsh-syntax-highlighting`.
- **Spaceship prompt** (theme) with the single-line config.
- **Symlinks** into `$HOME`: `.zshrc`, `.vimrc`, `.vim/colors/monokai.vim`,
  `~/.local/bin/proj`, `~/.local/bin/pulse`,
  `~/.config/zellij/layouts/sfc-project.kdl`, and the Raycast scripts
  under `~/.config/raycast-scripts/`. Pre-existing files get moved to
  `*.pre-dotfiles_etc.bak`.
- **Empty `~/.zshrc.local`** for per-machine overrides (gitignored).
- **gitconfig** defaults: delta pager, push.autoSetupRemote, fetch.prune,
  rerere, zdiff3, etc. The existing `[user]` and `[credential]` blocks are
  left alone.
- **`.envrc` files** dropped into each existing `~/sfc/project_<N>/` so
  `direnv` exports `SFC_PROJECT_NUM` / `SFC_DISCORD_CHANNEL` on cd.

## Parallel project workflow

The setup is built around running 3-5 SFC sub-projects in parallel, one per
`~/sfc/project_<N>/` folder:

| Command       | What it does |
|---------------|--------------|
| `proj`        | fzf picker over the 5 project folders |
| `proj 3`      | open iTerm2 + zellij session for `project_3` (tab color + title set) |
| `proj list`   | list configured project numbers |
| `pulse`       | one-screen dashboard: branch, dirty/clean, last CI, open PRs, zellij session per project |
| `lg`          | `lazygit` |

Each `proj <N>` call:

- Opens **two iTerm2 windows** for the project — one for Claude, one for you.
- The current terminal becomes the "me" window (shell + lazygit tab + logs tab).
- A new iTerm2 window opens with the "claude" session (one full-pane Claude).
- Both windows get the project's tab color + a `P<N>-me` / `P<N>-claude` title.
- Each window attaches to a persistent zellij session: `project-<N>` (me) and
  `project-<N>-claude` (claude). Close iTerm2, reopen, `proj <N>` again — both
  panes are still alive with their scrollback, Claude conversation, and any
  long-running processes.
- direnv exports `SFC_PROJECT_NUM=<N>` and `SFC_DISCORD_CHANNEL=project-<N>`
  on cd; the prompt shows `[P<N>]` on the right (colored per project).

`proj <N>` opens both windows. If you only want one:

```
proj 3 me        # just the shell side, in the current terminal
proj 3 claude    # just the claude side, in the current terminal
```

### Discord channel mapping (optional)

`config/raycast-scripts/open-discord-channel.sh` opens the Discord channel
for the current project. It reads channel IDs from `~/.config/sfc-discord.env`
(gitignored):

```
DISCORD_GUILD_ID=...
DISCORD_CHANNEL_1=...
DISCORD_CHANNEL_2=...
...
```

Get IDs from Discord (Developer Mode → right-click → Copy Channel ID).

## Repo layout

```
.zshrc                              # main interactive shell config
.zshrc.local.example                # template for gitignored per-machine override
.vimrc                              # monokai-styled vim config
.vim/colors/monokai.vim             # the monokai colorscheme
.gitconfig.snippet                  # the bits applied by install.sh (reference)
bin/proj                            # SFC project switcher
bin/pulse                           # SFC pulse dashboard
config/zellij/layouts/sfc-me.kdl        # "me" session: shell + lazygit + logs
config/zellij/layouts/sfc-claude.kdl    # "claude" session: full-pane Claude
config/raycast-scripts/*.sh         # Raycast script commands
templates/envrc-template            # template seeded into ~/sfc/project_<N>/
install.sh                          # idempotent installer
.gitignore                          # ignores .zshrc.local
```

Per-machine secrets and machine-local tweaks go in `~/.zshrc.local`
(gitignored). `.zshrc` sources it at the very end.

## Rolling back

```bash
mv ~/.zshrc.pre-dotfiles_etc.bak ~/.zshrc
exec zsh
```
