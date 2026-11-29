# ---------- env ----------
export EDITOR=nvim
export PATH="$HOME/.rd/bin:$PATH"            # Rancher Desktop
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.opencode/bin:$PATH"
export PNPM_HOME="$HOME/Library/pnpm"
export PATH="$PNPM_HOME:$PATH"
export PATH="/opt/homebrew/opt/libpq/bin:$PATH"   # psql など（libpq は keg-only）
command -v go >/dev/null && export PATH="$(go env GOPATH)/bin:$PATH"
typeset -U path PATH                           # PATH の重複を除去

# ---------- history ----------
HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt share_history hist_ignore_all_dups hist_ignore_space hist_reduce_blanks extended_history

# ---------- options ----------
setopt auto_cd auto_pushd pushd_ignore_dups interactive_comments no_beep
bindkey -e

# ---------- plugins (sheldon) ----------
eval "$(sheldon source)"

# ---------- completion ----------
autoload -Uz compinit && compinit -C
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'   # 大文字小文字を区別しない
zstyle ':completion:*' menu select
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# ---------- tools ----------
eval "$(mise activate zsh)"
eval "$(direnv hook zsh)"
eval "$(zoxide init zsh)"
eval "$(starship init zsh)"

# ---------- aliases ----------
alias g=git
alias ll='eza -l -g --icons'
alias lla='ll -a'
alias vim=nvim
alias vi=vim
alias v=vi
alias pn=pnpm
alias gcurl='curl -H "Authorization: Bearer $(gcloud auth print-access-token)" -H "Content-Type: application/json" '

# ---------- functions ----------
mkd() { command mkdir -p "$1" && cd "$1" }

peco_kill() {
  ps ax -o pid,time,command | peco --query "$*" | awk '{print $1}' | xargs kill
}

# Ctrl-R: peco で履歴検索
peco_select_history() {
  local selected
  selected=$(fc -lnr 1 | awk '!seen[$0]++' | peco --layout=bottom-up --query "$LBUFFER")
  if [[ -n $selected ]]; then
    BUFFER=$selected
    CURSOR=${#BUFFER}
  fi
  zle reset-prompt
}
zle -N peco_select_history
bindkey '^R' peco_select_history

# Ctrl-]: peco で ghq リポジトリに移動
peco_select_ghq_repository() {
  local selected
  selected=$(ghq list | peco --query "$LBUFFER")
  if [[ -n $selected ]]; then
    BUFFER="cd ${(q)$(ghq list --full-path --exact "$selected")}"
    zle accept-line
  fi
  zle reset-prompt
}
zle -N peco_select_ghq_repository
bindkey '^]' peco_select_ghq_repository
