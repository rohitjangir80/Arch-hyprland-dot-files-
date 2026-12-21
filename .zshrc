typeset -U path
path=("$HOME/.local/bin" $path "$HOME/.spicetify")
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""
plugins=(git archlinux extract dirhistory sudo zsh-autosuggestions zsh-syntax-highlighting)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=245'
source "$ZSH/oh-my-zsh.sh"

HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=30000
setopt appendhistory hist_ignore_space hist_ignore_dups hist_find_no_dups
zstyle ':completion:*' menu select
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

alias ls='lsd'
alias l='ls -l'
alias la='ls -a'
alias lla='ls -la'
alias lt='ls --tree'
alias ll='ls -lh'
alias tree2='eza --tree --level=2 --icons=auto'

export FZF_DEFAULT_OPTS='--height=45% --layout=reverse --border=rounded --color=hl:magenta,hl+:cyan,pointer:green,prompt:cyan'
export FZF_CTRL_T_OPTS='--preview "bat --color=always --style=numbers --line-range=:160 -- {} 2>/dev/null || eza --color=always -- {}"'
export FZF_ALT_C_OPTS='--preview "eza --tree --level=2 --color=always -- {} | head -100"'
source <(fzf --zsh)
eval "$(zoxide init zsh)"
export STARSHIP_CONFIG="$HOME/.config/zsh/starship.toml"
eval "$(starship init zsh)"

if [[ -t 1 && -z $ZSH_EXECUTION_STRING && -z $JANGIR_FETCH_SHOWN ]]; then
  export JANGIR_FETCH_SHOWN=1
  fastfetch -c "$HOME/.config/fastfetch/config-compact.jsonc"
fi
