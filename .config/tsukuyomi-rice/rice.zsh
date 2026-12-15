# dodatki do ~/.zshrc (tylko sesje interaktywne)
[[ -o interactive ]] || return

# baner przy starcie kitty
if [[ -n $KITTY_WINDOW_ID && -z $TSUKUYOMI_BANNER ]] && command -v fastfetch >/dev/null; then
  export TSUKUYOMI_BANNER=1
  fastfetch
fi

alias ff='fastfetch'
alias ports='ss -tulpn'
alias myip='ip -br -4 addr'
alias matrix='cmatrix -b -C red'
