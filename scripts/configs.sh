#!/bin/bash
# Backup e cópia das configurações do usuário (carregado com "source"; roda como usuário).

# Tudo o que o rice instala na pasta pessoal (relativo a $HOME)
ALVOS=(
    .config/hypr .config/rice-macos .config/noctalia .config/kitty .config/fastfetch
    .config/gtk-3.0/settings.ini .config/gtk-4.0 .config/Kvantum .config/qt5ct .config/qt6ct
    .config/electron-flags.conf .config/code-flags.conf
    .local/bin/configuracoes .local/bin/nwg-displays .local/bin/rice-espelhar-telas .local/bin/rice-wallpaper-init
    .local/share/applications/lixeira.desktop .local/share/applications/org.gnome.Settings.desktop
    .local/share/icons/Colloid-Mac-Settings .icons/default/index.theme .bashrc
)

fazer_backup() {
    local data destino a
    data="$(date +%Y-%m-%d-%H%M%S)"; destino="$BACKUPS/$data"
    if [ "$SIMULAR" = 1 ]; then info "[simular] backup das configs atuais em $destino"; return 0; fi
    mkdir -p "$destino"
    : > "$destino/ausentes.txt"
    for a in "${ALVOS[@]}"; do
        if [ -e "$HOME/$a" ]; then
            mkdir -p "$destino/$(dirname "$a")"
            cp -a "$HOME/$a" "$destino/$a"
        else
            echo "$a" >> "$destino/ausentes.txt"
        fi
    done
    if command -v dconf >/dev/null; then
        dconf dump /org/gnome/desktop/interface/ > "$destino/dconf-interface.ini" 2>/dev/null
        dconf dump /org/gnome/desktop/wm/preferences/ > "$destino/dconf-wm.ini" 2>/dev/null
    fi
    # O primeiro backup é o estado ANTES do rice (é o que o desinstalar.sh restaura)
    [ -f "$BACKUPS/ORIGINAL" ] || echo "$destino" > "$BACKUPS/ORIGINAL"
    echo "$destino" > "$BACKUPS/ULTIMO"
    ok "backup das configs atuais: $destino"
}

copiar_configs() {
    local repo="$1" f
    if [ "$SIMULAR" = 1 ]; then
        info "[simular] copiaria config/ → ~/.config, local/ → ~/.local e papéis de parede"
        return 0
    fi
    mkdir -p "$HOME/.config" "$HOME/.local/bin" "$HOME/.local/share/applications" "$HOME/.local/share/icons"
    # ~/.config: pastas inteiras do rice (arquivos extras da pessoa são mantidos)
    for f in hypr rice-macos noctalia kitty fastfetch qt5ct qt6ct Kvantum; do
        mkdir -p "$HOME/.config/$f"; cp -R "$repo/config/$f/." "$HOME/.config/$f/"
    done
    mkdir -p "$HOME/.config/hypr/nwg" "$HOME/.config/gtk-3.0" "$HOME/.config/gtk-4.0"
    cp "$repo/config/gtk-3.0/settings.ini" "$HOME/.config/gtk-3.0/settings.ini"
    cp "$repo/config/gtk-4.0/settings.ini" "$HOME/.config/gtk-4.0/settings.ini"
    cp "$repo/config/electron-flags.conf" "$repo/config/code-flags.conf" "$HOME/.config/"
    chmod +x "$HOME"/.config/rice-macos/bin/*
    # ~/.local/bin
    for f in "$repo"/local/bin/*; do install -m 0755 "$f" "$HOME/.local/bin/$(basename "$f")"; done
    # .desktop (Configurações → wrapper, Lixeira na dock)
    cp "$repo/local/share/applications/lixeira.desktop" "$HOME/.local/share/applications/"
    sed "s|@HOME@|$HOME|g" "$repo/local/share/applications/org.gnome.Settings.desktop" \
        > "$HOME/.local/share/applications/org.gnome.Settings.desktop"
    command -v update-desktop-database >/dev/null && update-desktop-database "$HOME/.local/share/applications" 2>/dev/null
    # Tema de ícones de sobreposição (ícones coloridos das Configurações)
    rm -rf "$HOME/.local/share/icons/Colloid-Mac-Settings"
    cp -R "$repo/local/share/icons/Colloid-Mac-Settings" "$HOME/.local/share/icons/"
    command -v gtk-update-icon-cache >/dev/null && gtk-update-icon-cache -q -f "$HOME/.local/share/icons/Colloid-Mac-Settings" 2>/dev/null
    # fastfetch ao abrir o Kitty
    if ! grep -q "rice-macos fastfetch" "$HOME/.bashrc" 2>/dev/null; then
        { echo; cat "$repo/config/bashrc-fastfetch.sh"; } >> "$HOME/.bashrc"
    fi
    # Documentação local (menu Ajuda → Relatório)
    if [ "$repo" != "$DADOS" ]; then cp "$repo/README.md" "$DADOS/README.md" 2>/dev/null; fi
    ok "configs, scripts, widgets e .desktop copiados"
}

papeis_de_parede() {
    local repo="$1" imagens rel
    command -v xdg-user-dirs-update >/dev/null && rodar xdg-user-dirs-update >/dev/null 2>&1
    imagens="$(xdg-user-dir PICTURES 2>/dev/null)"
    [ -z "$imagens" ] || [ "$imagens" = "$HOME" ] && imagens="$HOME/Imagens"
    rel="${imagens#"$HOME"/}"
    if [ "$SIMULAR" = 1 ]; then info "[simular] papéis de parede → $imagens/Papéis de Parede"; return 0; fi
    mkdir -p "$imagens/Papéis de Parede"
    cp -R "$repo/local/share/papeis-de-parede/." "$imagens/Papéis de Parede/"
    if [ "$rel" != "Imagens" ]; then
        sed -i "s|~/Imagens/|~/$rel/|g" "$HOME/.config/noctalia/config.toml"
        sed -i "s|\$HOME/Imagens/|\$HOME/$rel/|g" "$HOME/.local/bin/rice-wallpaper-init"
    fi
    ok "papéis de parede em $imagens/Papéis de Parede"
}

# Monitores: na máquina original (HDMI-A-1 + DP-2) usa a config dela; senão gera uma genérica.
configurar_monitores() {
    local lista=() n principal secundario arq="$HOME/.config/hypr/monitors.lua" barra="$HOME/.config/rice-macos/shell/Barra.qml"
    mapfile -t lista < <(monitores_conectados)
    info "saídas conectadas: ${lista[*]:-(nenhuma detectada)}"
    if [ ${#lista[@]} -eq 2 ] && printf '%s\n' "${lista[@]}" | grep -qx HDMI-A-1 && printf '%s\n' "${lista[@]}" | grep -qx DP-2; then
        [ "$SIMULAR" = 1 ] || rm -f "$HOME/.config/rice-macos/monitores.conf"
        ok "monitores HDMI-A-1 (75 Hz) + DP-2 (165 Hz): config original, mesa 7 no HDMI-A-1"
        return 0
    fi
    principal="${lista[0]:-}"; secundario="${lista[1]:-}"
    if [ "$SIMULAR" = 1 ]; then info "[simular] monitors.lua genérico (principal=${principal:-auto}, secundário=${secundario:-nenhum})"; return 0; fi
    {
        echo "-- Gerado pelo instalador do Solus Hyper Mac em $(date '+%F %T')"
        echo "-- Saídas detectadas: ${lista[*]:-nenhuma}. Ajuste resolução/posição pelo app Telas (SUPER+I → Telas)."
        for n in "${lista[@]}"; do
            echo "hl.monitor({ output = \"$n\", mode = \"preferred\", position = \"auto\", scale = \"auto\" })"
        done
        echo 'hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })'
        echo
        if [ -n "$secundario" ]; then
            echo "-- Mesa 7 no segundo monitor ($secundario); as outras no principal ($principal)"
            echo "hl.workspace_rule({ workspace = \"7\", monitor = \"$secundario\", default = true, persistent = true })"
        fi
        if [ -n "$principal" ]; then
            echo "for _, ws in ipairs({ 1, 2, 3, 4, 5, 6, 8, 9 }) do"
            echo "    hl.workspace_rule({ workspace = tostring(ws), monitor = \"$principal\", default = (ws == 1), persistent = (ws == 1) })"
            echo "end"
        fi
        echo
        sed -n '/^-- Layout salvo pelo app "Telas"/,$p' "$HOME/.config/hypr/monitors.lua"
    } > "$arq.novo" && mv "$arq.novo" "$arq"
    if [ -n "$secundario" ]; then
        sed -i "s|barra.screen.name === \"HDMI-A-1\"|barra.screen.name === \"$secundario\"|" "$barra"
        printf 'PRINCIPAL="%s"\nSECUNDARIO="%s"\nMODO_SECUNDARIO="preferred"\nPOS_SECUNDARIO="auto"\nLAYOUT_EXATO=0\n' \
            "$principal" "$secundario" > "$HOME/.config/rice-macos/monitores.conf"
    else
        sed -i 's|readonly property var idsMesas: .*|readonly property var idsMesas: [1, 2, 3, 4, 5, 6, 7, 8, 9]|' "$barra"
        printf 'PRINCIPAL="%s"\nSECUNDARIO=""\nLAYOUT_EXATO=0\n' "$principal" > "$HOME/.config/rice-macos/monitores.conf"
    fi
    ok "monitors.lua gerado (preferred, auto) para: ${lista[*]:-qualquer saída}"
}

# Teclado: a config original é ABNT2; usa o layout do sistema se for outro
configurar_teclado() {
    local layout
    layout="$(localectl status 2>/dev/null | awk -F': ' '/X11 Layout/{print $2}' | cut -d, -f1 | tr -d ' ')"
    if [ -z "$layout" ] || [ "$layout" = br ]; then ok "teclado: br (ABNT2)"; return 0; fi
    if [ "$SIMULAR" = 1 ]; then info "[simular] teclado: $layout"; return 0; fi
    sed -i -e "s|kb_layout   = \"br\"|kb_layout   = \"$layout\"|" -e 's|kb_variant  = "abnt2"|kb_variant  = ""|' \
           -e 's|kb_model    = "abnt2"|kb_model    = ""|' "$HOME/.config/hypr/input.lua"
    ok "teclado: $layout (do sistema)"
}

# Dock: tira apps fixados que não estão instalados (ex.: Spotify, que o instalador não instala)
ajustar_dock() {
    local removidos
    [ "$SIMULAR" = 1 ] && return 0
    removidos="$(python3 -I - "$HOME/.config/noctalia/config.toml" "$HOME" <<'PY'
import os, re, sys
cfg, home = sys.argv[1], sys.argv[2]
dirs = [home + "/.local/share/applications", "/usr/share/applications", "/usr/local/share/applications",
        home + "/.local/share/flatpak/exports/share/applications", "/var/lib/flatpak/exports/share/applications"]
s = open(cfg).read()
m = re.search(r'^pinned = \[(.*?)\]', s, re.M | re.S)
if not m:
    sys.exit(0)
ids = re.findall(r'"([^"]+)"', m.group(1))
manter = [i for i in ids if i == "lixeira" or any(os.path.isfile(f"{d}/{i}.desktop") for d in dirs)]
if manter != ids:
    novo = "pinned = [" + ", ".join(f'"{i}"' for i in manter) + "]"
    open(cfg, "w").write(s[:m.start()] + novo + s[m.end():])
print(" ".join(i for i in ids if i not in manter))
PY
)"
    [ -n "$removidos" ] && info "dock: tirados da dock por não estarem instalados: $removidos"
    return 0
}
