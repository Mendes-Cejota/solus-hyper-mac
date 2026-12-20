#!/bin/bash
# Temas Colloid (GTK + ícones + Kvantum), cursor WhiteSur e fontes (carregado com "source"; roda como usuário).

instalar_temas() {
    local w
    [ "$SIMULAR" = 1 ] || w="$(mktemp -d)"

    # GTK: Colloid-Dark e Colloid-Dark-Nord (rimless), mesmos parâmetros da máquina original
    if [ -d "$HOME/.themes/Colloid-Dark-Nord/gtk-4.0" ]; then
        ok "tema GTK Colloid-Dark-Nord já instalado"
    elif [ "$SIMULAR" = 1 ]; then
        info "[simular] Colloid-gtk-theme: install.sh -c dark -t default (+ --tweaks nord rimless -l fixed)"
    elif baixar_github vinceliuice/Colloid-gtk-theme "$w/gtk" \
        && (cd "$w/gtk" && ./install.sh -c dark -t default >/dev/null 2>&1 \
            && ./install.sh -c dark -t default --tweaks nord rimless -l fixed >/dev/null 2>&1) \
        && [ -d "$HOME/.themes/Colloid-Dark-Nord" ]; then
        ok "tema GTK Colloid-Dark-Nord instalado"
    else
        falha "tema GTK Colloid não instalou"
    fi

    # Ícones: Colloid (variantes default e nord)
    if [ -d "$HOME/.local/share/icons/Colloid-Nord-Dark" ]; then
        ok "ícones Colloid-Nord-Dark já instalados"
    elif [ "$SIMULAR" = 1 ]; then
        info "[simular] Colloid-icon-theme: install.sh -s default nord -t default"
    elif baixar_github vinceliuice/Colloid-icon-theme "$w/icones" \
        && (cd "$w/icones" && ./install.sh -s default nord -t default >/dev/null 2>&1) \
        && [ -d "$HOME/.local/share/icons/Colloid-Nord-Dark" ]; then
        ok "ícones Colloid-Nord-Dark instalados"
    else
        falha "ícones Colloid não instalaram"
    fi

    # Cursor: WhiteSur
    if [ -d "$HOME/.local/share/icons/WhiteSur-cursors" ]; then
        ok "cursor WhiteSur já instalado"
    elif [ "$SIMULAR" = 1 ]; then
        info "[simular] WhiteSur-cursors: install.sh"
    elif baixar_github vinceliuice/WhiteSur-cursors "$w/cursor" \
        && (cd "$w/cursor" && ./install.sh >/dev/null 2>&1) \
        && [ -d "$HOME/.local/share/icons/WhiteSur-cursors" ]; then
        ok "cursor WhiteSur instalado"
    else
        falha "cursor WhiteSur não instalou"
    fi
    if [ "$SIMULAR" != 1 ]; then
        mkdir -p "$HOME/.icons/default"
        printf '[Icon Theme]\nName=Default\nInherits=WhiteSur-cursors\n' > "$HOME/.icons/default/index.theme"
    fi

    # Qt: Kvantum ColloidNord (do Colloid-kde)
    if [ -f "$HOME/.config/Kvantum/ColloidNord/ColloidNordDark.kvconfig" ]; then
        ok "Kvantum ColloidNord já instalado"
    elif [ "$SIMULAR" = 1 ]; then
        info "[simular] Colloid-kde → ~/.config/Kvantum/ColloidNord"
    elif baixar_github vinceliuice/Colloid-kde "$w/kde" && [ -d "$w/kde/Kvantum/ColloidNord" ]; then
        mkdir -p "$HOME/.config/Kvantum"; cp -R "$w/kde/Kvantum/ColloidNord" "$HOME/.config/Kvantum/"
        ok "Kvantum ColloidNord instalado"
    else
        falha "Kvantum ColloidNord não instalou"
    fi

    # Fontes: Inter 4.1 e JetBrainsMono Nerd Font
    local fontes="$HOME/.local/share/fonts"
    if ls "$fontes"/Inter/Inter-Regular.ttf >/dev/null 2>&1; then
        ok "fonte Inter já instalada"
    elif [ "$SIMULAR" = 1 ]; then
        info "[simular] Inter 4.1 → ~/.local/share/fonts/Inter"
    elif curl -fsSL --retry 3 -o "$w/inter.zip" https://github.com/rsms/inter/releases/download/v4.1/Inter-4.1.zip \
        && mkdir -p "$w/inter" "$fontes/Inter" && unzip -q -o "$w/inter.zip" -d "$w/inter"; then
        cp "$w"/inter/extras/ttf/*.ttf "$w"/inter/InterVariable*.ttf "$fontes/Inter/" 2>/dev/null
        ok "fonte Inter 4.1 instalada"
    else
        falha "fonte Inter não instalou"
    fi
    if ls "$fontes"/JetBrainsMonoNerd/JetBrainsMonoNerdFont-Regular.ttf >/dev/null 2>&1; then
        ok "JetBrainsMono Nerd Font já instalada"
    elif [ "$SIMULAR" = 1 ]; then
        info "[simular] JetBrainsMono Nerd Font → ~/.local/share/fonts/JetBrainsMonoNerd"
    elif mkdir -p "$fontes/JetBrainsMonoNerd" \
        && curl -fsSL --retry 3 https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz \
           | tar -xJ -C "$fontes/JetBrainsMonoNerd" --wildcards '*.ttf'; then
        ok "JetBrainsMono Nerd Font instalada"
    else
        falha "JetBrainsMono Nerd Font não instalou"
    fi
    rodar fc-cache -f >/dev/null 2>&1
    [ "$SIMULAR" = 1 ] || rm -rf "$w"
}

# Ícones coloridos das Configurações + CSS do GTK4 (libadwaita com Colloid-Dark-Nord)
aplicar_gtk4() {
    local repo="$1" base="$HOME/.themes/Colloid-Dark-Nord/gtk-4.0" css="$HOME/.config/gtk-4.0/gtk.css"
    [ "$SIMULAR" = 1 ] && { info "[simular] ~/.config/gtk-4.0/gtk.css = Colloid-Dark-Nord + bloco dos ícones"; return 0; }
    if [ ! -f "$base/gtk.css" ]; then falha "GTK4: $base/gtk.css não existe"; return 1; fi
    mkdir -p "$HOME/.config/gtk-4.0"
    # CSS do Colloid-Dark-Nord, mas os assets (checkbox/slider azul #5b9bf8) do Colloid-Dark, como na máquina original
    local assets="$HOME/.themes/Colloid-Dark/gtk-4.0/assets"; [ -d "$assets" ] || assets="$base/assets"
    rm -rf "$HOME/.config/gtk-4.0/assets"; cp -R "$assets" "$HOME/.config/gtk-4.0/assets"
    { cat "$base/gtk.css"; echo; cat "$repo/config/gtk-4.0/rice-macos-icones.css"; } > "$css"
    ok "GTK4 (libadwaita) com Colloid-Dark-Nord + ícones coloridos nas Configurações"
}
