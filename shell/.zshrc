# ===== Instant Prompt =====
typeset -g POWERLEVEL9K_INSTANT_PROMPT=quiet
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# ===== Zinit Setup =====
if [[ $- == *i* && ! -f $HOME/.local/share/zinit/zinit.git/zinit.zsh ]]; then
  print -P "%F{33}Installing Zinit…%f"
  command mkdir -p "$HOME/.local/share/zinit" && command chmod g-rwX "$HOME/.local/share/zinit"
  command git clone https://github.com/zdharma-continuum/zinit "$HOME/.local/share/zinit/zinit.git"
fi

source "$HOME/.local/share/zinit/zinit.git/zinit.zsh"
autoload -Uz _zinit && ((${+_comps})) && _comps[zinit]=_zinit

# ===== Plugins =====
zinit wait lucid for \
  atinit"ZINIT[COMPINIT_OPTS]=-C; zicompinit; zicdreplay" \
  zdharma-continuum/fast-syntax-highlighting \
  atload"!_zsh_autosuggest_start" \
  zsh-users/zsh-autosuggestions \
  blockf zsh-users/zsh-completions \
  jeffreytse/zsh-vi-mode \
  MichaelAquilina/zsh-you-should-use \
  hlissner/zsh-autopair

zinit ice depth=1
zinit light romkatv/powerlevel10k
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
command -v thefuck &>/dev/null && eval "$(thefuck --alias)"

# ===== Modern Tools =====
if command -v eza &>/dev/null; then
  alias ls='eza --color=always --group-directories-first --icons'
  alias ll='eza -lah --color=always --group-directories-first --icons --git'
  alias la='eza -a --color=always --group-directories-first --icons'
  alias tree='eza --tree --color=always --icons'
else
  alias ll='ls -lah'
  alias la='ls -A'
fi

# Tool aliases with fallbacks
command -v bat &>/dev/null && alias cat='bat --style=plain --paging=never'
command -v rg &>/dev/null && alias grep='rg --color=always --smart-case'
command -v fd &>/dev/null && alias find='fd --color=always'
command -v btop &>/dev/null && alias top='btop'
command -v duf &>/dev/null && alias df='duf'
command -v procs &>/dev/null && alias ps='procs --color=always'
command -v fastfetch &>/dev/null && alias fetch='fastfetch'

# ===== Navigation =====
if command -v zoxide &>/dev/null; then
  eval "$(zoxide init zsh)"
  alias cd='z'
  alias cdi='zi'
fi

# ===== FZF =====
if command -v fzf &>/dev/null; then
  eval "$(fzf --zsh)"

  if command -v fd &>/dev/null; then
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git --exclude node_modules'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git --exclude node_modules'
  fi

  export FZF_DEFAULT_OPTS="--height 60% --layout=reverse --border=rounded --margin=1,2 --padding=1 --inline-info --multi --preview-window=right:50%:wrap:border-left --bind 'ctrl-/:toggle-preview,ctrl-a:select-all,ctrl-d:deselect-all' --color=fg:#f8f8f2,bg:#282a36,hl:#bd93f9,fg+:#f8f8f2,bg+:#44475a,hl+:#bd93f9,info:#ffb86c,prompt:#50fa7b,pointer:#ff79c6,marker:#ff79c6,spinner:#ffb86c,header:#6272a4"

  command -v bat &>/dev/null && export FZF_CTRL_T_OPTS="--preview 'bat --style=numbers --color=always --line-range :500 {}'"

  # FZF functions
  fe() {
    local files
    IFS=$'\n' files=($(fzf --query="$1" --multi --select-1 --exit-0 \
      --preview 'bat --color=always --line-range :500 {}'))
    [[ -n "$files" ]] && ${EDITOR:-nvim} "${files[@]}"
  }

  fcd() {
    local dir
    dir=$(fd --type d --hidden --follow --exclude .git 2>/dev/null |
      fzf --query="$1" --select-1 --exit-0)
    [[ -n "$dir" ]] && cd "$dir"
  }

  frg() {
    command -v rg &>/dev/null || {
      echo "ripgrep not found"
      return 1
    }
    rg --color=always --line-number --no-heading --smart-case "${*:-}" |
      fzf --ansi --delimiter : \
        --preview 'bat --color=always {1} --highlight-line {2}' \
        --preview-window 'up,60%,border-bottom,+{2}+3/3,~3' \
        --bind 'enter:become(${EDITOR:-nvim} {1} +{2})'
  }
fi

# ===== Git Aliases =====
alias gs='git status --short --branch'
alias ga='git add'
alias gaa='git add --all'
alias gc='git commit --verbose'
alias gcm='git commit --message'
alias gp='git push'
alias gpu='git push --set-upstream origin $(git branch --show-current)'
alias gl='git log --oneline --graph --decorate'
alias gd='git diff --color=auto'
alias gb='git branch'
alias gco='git checkout'
alias gcob='git checkout -b'
alias gf='git fetch --all --prune'
alias gsh='git stash'
alias gshp='git stash pop'

gcl() { git clone "$1" && cd "$(basename "$1" .git)"; }
command -v delta &>/dev/null && {
  export GIT_PAGER=delta
  alias gd='git diff --color=always | dgdlta'
}

# ===== History =====
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt EXTENDED_HISTORY HIST_EXPIRE_DUPS_FIRST HIST_FIND_NO_DUPS HIST_IGNORE_ALL_DUPS HIST_IGNORE_DUPS HIST_IGNORE_SPACE HIST_SAVE_NO_DUPS HIST_VERIFY INC_APPEND_HISTORY SHARE_HISTORY

# ===== Shell Options =====
setopt AUTO_CD CDABLE_VARS CORRECT GLOB_DOTS NO_BEEP PROMPT_SUBST PUSHD_IGNORE_DUPS PUSHD_MINUS PUSHD_SILENT PUSHD_TO_HOME

# ===== Key Bindings =====
bindkey -e
if command -v fzf &>/dev/null; then
  bindkey '^H' fzf-history-widget
  bindkey '^F' fzf-file-widget
  bindkey '^D' fzf-cd-widget
fi
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[3~' delete-char
bindkey '^H' backward-delete-word
bindkey '^[[A' history-search-backward
bindkey '^[[B' history-search-forward

# ===== Common Aliases =====
alias cls='clear'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias ~='cd ~'
alias -- -='cd -'
alias zshrc='${EDITOR:-nvim} ~/.zshrc'
alias reload='source ~/.zshrc'
alias h='history'
alias j='jobs -l'
alias path='echo -e ${PATH//:/\\n}'
alias now='date +"%T"'
alias nowdate='date +"%d-%m-%Y"'
alias cp='cp -i'
alias mv='mv -i'
alias rm='rm -i'
alias ln='ln -i'
alias nano='nvim'
alias ssh="kitty +kitten ssh"

# ===== Dev Aliases =====
alias vc= 'code . && sleep 0.3 && exit'

# ===== Plugin Config =====
# NOTE: Environment variables are managed in ~/.zshenv (sourced on all shells)
if [[ -f "$HOME/.zshenv" ]]; then
  source "$HOME/.zshenv"
elif [[ -f "$HOME/dotfiles/shell/env.zsh" ]]; then
  # fallback to dotfiles copy if ~/.zshenv is missing
  source "$HOME/dotfiles/shell/env.zsh"
fi

# ===== Plugin Config =====
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=240'
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20
export YSU_MESSAGE_POSITION="after"
export YSU_MODE=ALL

# ===== Completion =====
autoload -Uz compinit
[[ -n ${ZDOTDIR}/.zcompdump(#qN.mh+24) ]] && compinit || compinit -C

zstyle ':completion:*' menu select
zstyle ':completion:*' group-name ''
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' special-dirs true
zstyle ':completion:*' squeeze-slashes true
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$HOME/.zcompcache"
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'
zstyle ':completion:*:warnings' format '%F{red}-- no matches found --%f'

eval "$(ShiftTab --init zsh)"

export NVM_DIR="$HOME/.config/nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"                   # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion" # This loads nvm bash_completion
