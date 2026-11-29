# ---------- env ----------
export EDITOR=nvim
export PATH="$HOME/.rd/bin:$PATH"            # Rancher Desktop
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.opencode/bin:$PATH"
export PNPM_HOME="$HOME/Library/pnpm"
export PATH="$PNPM_HOME:$PATH"
command -v go >/dev/null && export PATH="$(go env GOPATH)/bin:$PATH"
typeset -U path PATH                           # PATH の重複を除去

# ---------- oh-my-zsh ----------
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="agnoster"
DEFAULT_USER="$USER"                           # agnoster で user@host を隠す
zstyle ':omz:update' mode reminder

# 外部プラグインが無ければ取得（新しいマシン用）
() {
  local repo dir
  for repo in zsh-users/zsh-autosuggestions zsh-users/zsh-syntax-highlighting zsh-users/zsh-completions; do
    dir="${ZSH_CUSTOM:-$ZSH/custom}/plugins/${repo:t}"
    [[ -d $dir ]] || git clone -q --depth=1 "https://github.com/$repo" "$dir"
  done
}
fpath+="${ZSH_CUSTOM:-$ZSH/custom}/plugins/zsh-completions/src"

plugins=(
  git
  mise
  direnv
  zoxide
  zsh-autosuggestions
  zsh-syntax-highlighting                      # 最後に置く
)
source "$ZSH/oh-my-zsh.sh"

# ---------- history ----------
HISTSIZE=100000
SAVEHIST=100000
setopt hist_ignore_all_dups hist_reduce_blanks

# ---------- options ----------
setopt auto_cd interactive_comments no_beep

# ---------- aliases ----------
alias g=git
alias ll='eza -l -g --icons'
alias lla='ll -a'
alias vim=nvim
alias vi=vim
alias v=vi
alias pn=pnpm
alias gcurl='curl -H "Authorization: Bearer $(gcloud auth print-access-token)" -H "Content-Type: application/json" '
alias awsume='. awsume'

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
