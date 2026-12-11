# --- Historique & Navigation ---
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt HIST_IGNORE_DUPS HIST_IGNORE_SPACE SHARE_HISTORY AUTO_CD

autoload -Uz compinit && compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# --- Raccourcis clavier (flèches, Ctrl+flèches, Suppr) ---
bindkey -e
bindkey '^[[3~' delete-char
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word

# --- Extensions Zsh (sans syntax-highlighting) ---
[ -f /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ] && source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#7c658f'

export LS_COLORS="di=1;35:ln=36:so=35:pi=33:ex=1;32:bd=35:cd=35:su=31:sg=31:tw=1;35:ow=1;35"
export EZA_COLORS="di=1;35:ln=36:ex=1;32:tw=1;35:ow=1;35"

[ -f /usr/share/doc/fzf/examples/key-bindings.zsh ] && source /usr/share/doc/fzf/examples/key-bindings.zsh
[ -f /usr/share/doc/fzf/examples/completion.zsh ] && source /usr/share/doc/fzf/examples/completion.zsh
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"

# --- Alias CLI modernes ---
command -v eza >/dev/null 2>&1 && alias ls='eza --icons --group-directories-first' && alias ll='eza -la --icons --group-directories-first' && alias lt='eza --tree --level=2 --icons'
command -v batcat >/dev/null 2>&1 && alias bat='batcat'
command -v btop >/dev/null 2>&1 && alias top='btop'

# --- Prompt minimaliste harmonise ---
PROMPT_EOL_MARK=""
PROMPT=$'\n%F{183}%~%f\n%F{212}>%f '
RPROMPT=""

if [[ $- == *i* ]] && command -v fastfetch >/dev/null 2>&1; then
  fastfetch
fi

# --- Alias Pentest & HTB ---
alias c='clear'
alias grep='grep --color=auto'
alias myip='ip -br -c a'
alias tunip="ip -4 addr show tun0 2>/dev/null | grep -oP '(?<=inet\s)\d+(\.\d+){3}' || echo 'tun0 down'"
alias serve='python3 -m http.server 8000'
alias nmap-quick='nmap -sC -sV -T4 -oN nmap_quick.txt'
alias nmap-full='sudo nmap -p- --min-rate 5000 -T4 -oN nmap_allports.txt'
alias seclists='cd /usr/share/seclists && ll'

# --- Workspace rapide Hack The Box ---
htb() {
  if [ -z "$1" ]; then
    echo "Usage: htb <nom_machine> [IP]"
    return 1
  fi

  local box_dir="$HOME/HTB/$1"
  mkdir -p "$box_dir"/{nmap,web,exploits,loot}

  if [ ! -f "$box_dir/notes.md" ]; then
    cat << EON > "$box_dir/notes.md"
# $1
- **IP :** ${2:-A renseigner}
- **OS :** 
- **Date :** $(date +%Y-%m-%d)

## Enumeration (Nmap / Web)

## Foothold (User)

## Privilege Escalation (Root)

## Flags & Credentials
- User: 
- Root: 
EON
  fi

  if [ -n "$2" ]; then
    export IP="$2"
    echo "Variable \$IP definie sur : $IP"
  fi

  cd "$box_dir" && ls -la
}
