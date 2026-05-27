# ---------- PATH ----------
export PATH="$HOME/.local/bin:$PATH"
eval "$(/opt/homebrew/bin/brew shellenv)"
export PATH="$HOME/.npm-global/bin:$PATH"
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# ---------- oh-my-zsh ----------
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="spaceship"
DISABLE_AUTO_UPDATE="true"
# syntax-highlighting MUST be last
plugins=(git zsh-autosuggestions zsh-syntax-highlighting)

# ---------- Spaceship config (must be set BEFORE sourcing OMZ) ----------
SPACESHIP_PROMPT_ADD_NEWLINE=false
SPACESHIP_PROMPT_SEPARATE_LINE=false
SPACESHIP_PROMPT_FIRST_PREFIX_SHOW=true
SPACESHIP_PROMPT_SUFFIXES_SHOW=true
SPACESHIP_CHAR_PREFIX=': '
SPACESHIP_CHAR_SYMBOL='❯ '
SPACESHIP_CHAR_SUFFIX=' '
SPACESHIP_DIR_TRUNC=0
SPACESHIP_DIR_TRUNC_REPO=false
SPACESHIP_TIME_SHOW=false
SPACESHIP_USER_SHOW=always
SPACESHIP_USER_PREFIX=''
SPACESHIP_USER_SUFFIX=' '
SPACESHIP_DIR_PREFIX=''
SPACESHIP_GIT_BRANCH_SHOW=true
SPACESHIP_GIT_PREFIX=' on '

source "$ZSH/oh-my-zsh.sh"

# ---------- Aliases ----------
alias ll='eza -alF --git'
alias la='eza -a'
alias l='eza -F'
alias ls='eza'
alias cat='bat --paging=never'
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'
export CLICOLOR=1

# ---------- History ----------
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt HIST_IGNORE_DUPS HIST_IGNORE_SPACE APPEND_HISTORY SHARE_HISTORY HIST_REDUCE_BLANKS

# ---------- fzf, zoxide, direnv, mise ----------
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"
command -v direnv >/dev/null && eval "$(direnv hook zsh)"
command -v mise   >/dev/null && eval "$(mise activate zsh)"

# ---------- Aliases for new tools ----------
alias lg='lazygit'
alias p='proj'

# ---------- SFC project indicator on the right side of the prompt ----------
autoload -Uz add-zsh-hook
sfc_rprompt() {
    if [[ -n "${SFC_PROJECT_NUM:-}" ]]; then
        case "$SFC_PROJECT_NUM" in
            1) local col=red ;;
            2) local col=green ;;
            3) local col=cyan ;;
            4) local col=magenta ;;
            5) local col=yellow ;;
            *) local col=white ;;
        esac
        RPROMPT="%F{$col}[P${SFC_PROJECT_NUM}]%f"
    else
        RPROMPT=""
    fi
}
add-zsh-hook precmd sfc_rprompt

# ---------- Custom helpers ----------
# claude with discord development channels loaded
claudex() {
    claude --dangerously-load-development-channels server:discord "$@"
}

# git new branch — auto-detects project number from cwd
gn() {
    local proj_num prefix
    proj_num=$(echo "$PWD" | grep -oE "projects-([0-9]+)" | grep -oE "[0-9]+")
    if [ -n "$proj_num" ]; then
        prefix="darby/p${proj_num}"
    else
        prefix="darby"
    fi
    git fetch origin main && git checkout -b "${prefix}/$1" origin/main
}

# ---------- Per-machine overrides (gitignored) ----------
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"
