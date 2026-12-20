# rice-macos fastfetch: mostra o fastfetch ao abrir o Kitty
if [[ $- == *i* && "$TERM" == "xterm-kitty" ]] && command -v fastfetch >/dev/null 2>&1; then
    fastfetch
fi
