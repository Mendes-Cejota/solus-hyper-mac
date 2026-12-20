#!/bin/bash
# Compila o que não existe no repositório do Solus (carregado com "source"; roda como usuário).

# ---------------------------------------------------------------------------
# hyprbars: barra de título com "semáforo". Não dá para usar o hyprpm no Solus:
# o CMake upstream do Hyprland 0.55 exige Lua 5.5 e o pacote do Solus usa Lua 5.4.
# Compila direto com make, no commit fixado pelo hyprland-plugins para o Hyprland instalado.
# ---------------------------------------------------------------------------
compilar_hyprbars() {
    local destino="$HOME/.local/share/hypr-plugins" versao w hcommit pin
    if ! command -v Hyprland >/dev/null || ! pkg-config --exists hyprland 2>/dev/null; then
        [ "$SIMULAR" = 1 ] && { info "[simular] compilaria o hyprbars"; return 0; }
        falha "hyprbars: Hyprland ou hyprland-devel ausente"; return 1
    fi
    versao="$(pkg-config --modversion hyprland 2>/dev/null)"
    if [ -f "$destino/hyprbars.so" ] && [ "$(cat "$destino/hyprbars.versao" 2>/dev/null)" = "$versao" ]; then
        ok "hyprbars já compilado para esta versão do Hyprland"; return 0
    fi
    [ "$SIMULAR" = 1 ] && { info "[simular] compilaria o hyprbars para: $versao"; return 0; }
    w="$(mktemp -d)"
    if ! git clone -q https://github.com/hyprwm/hyprland-plugins.git "$w/hp"; then
        rm -rf "$w"; falha "hyprbars: não consegui baixar o hyprland-plugins"; return 1
    fi
    hcommit="$(Hyprland --version | grep -oE 'commit [0-9a-f]+' | awk '{print $2}' | head -1)"
    pin=""
    [ -n "$hcommit" ] && pin="$(grep -E "\"$hcommit" "$w/hp/hyprpm.toml" | grep -oE '"[0-9a-f]{40}"' | tail -1 | tr -d '"')"
    # sem o commit (ex.: Hyprland --version falhou): procura o pin pela versão ("# 0.55.4")
    [ -z "$pin" ] && pin="$(grep -E "# *v?${versao//./\\.}\$" "$w/hp/hyprpm.toml" | grep -oE '"[0-9a-f]{40}"' | tail -1 | tr -d '"')"
    [ -n "$pin" ] && git -C "$w/hp" checkout -q "$pin" && info "commit do plugin fixado: $pin"
    if make -C "$w/hp/hyprbars" >"$w/make.log" 2>&1; then
        install -D -m 0755 "$w/hp/hyprbars/hyprbars.so" "$destino/hyprbars.so"
        echo "$versao" > "$destino/hyprbars.versao"
        ok "hyprbars compilado (~/.local/share/hypr-plugins/hyprbars.so)"
    else
        tail -20 "$w/make.log"
        falha "hyprbars não compilou (as janelas ficam sem o semáforo; o resto funciona)"
    fi
    rm -rf "$w"
}

# ---------------------------------------------------------------------------
# nwg-displays 0.5.0 (app "Telas"), com um patch de 1 linha para gravar em
# ~/.config/hypr/nwg/ em vez de sobrescrever o monitors.lua do rice.
# ---------------------------------------------------------------------------
instalar_nwg_displays() {
    local w main
    main="$(find "$HOME"/.local/lib -path "*/site-packages/nwg_displays/main.py" 2>/dev/null | head -1)"
    if [ -x "$HOME/.local/bin/.nwg-displays-real" ] && [ -n "$main" ] && grep -q NWG_DISPLAYS_HYPR_DIR "$main"; then
        ok "nwg-displays já instalado"; return 0
    fi
    [ "$SIMULAR" = 1 ] && { info "[simular] instalaria o nwg-displays 0.5.0 em ~/.local"; return 0; }
    w="$(mktemp -d)"
    if ! curl -fsSL --retry 3 https://codeload.github.com/nwg-piotr/nwg-displays/tar.gz/refs/tags/v0.5.0 | tar -xz -C "$w" --strip-components=1; then
        rm -rf "$w"; falha "nwg-displays: download falhou"; return 1
    fi
    if (cd "$w" && python3 -I -m build --wheel --no-isolation >/dev/null 2>&1 \
        && python3 -I -m installer --prefix "$HOME/.local" dist/*.whl >/dev/null 2>&1); then
        mv -f "$HOME/.local/bin/nwg-displays" "$HOME/.local/bin/.nwg-displays-real" 2>/dev/null
        main="$(find "$HOME"/.local/lib -path "*/site-packages/nwg_displays/main.py" 2>/dev/null | head -1)"
        sed -i 's|^hypr_config_dir = os.path.join(get_config_home(), "hypr")$|hypr_config_dir = os.environ.get("NWG_DISPLAYS_HYPR_DIR") or os.path.join(get_config_home(), "hypr")  # solus-hyper-mac|' "$main"
        install -D -m 0644 "$w/nwg-displays.svg" "$HOME/.local/share/icons/hicolor/scalable/apps/nwg-displays.svg" 2>/dev/null
        if grep -q NWG_DISPLAYS_HYPR_DIR "$main"; then ok "nwg-displays 0.5.0 instalado (com o patch)"; else aviso "nwg-displays instalado, mas o patch não aplicou"; fi
    else
        falha "nwg-displays não compilou (o app Telas não vai abrir)"
    fi
    rm -rf "$w"
}

# ---------------------------------------------------------------------------
# brightnessctl: não existe no repositório do Solus. Compilado do fonte (mesmo
# commit da máquina original) e instalado em /usr/local/bin. Útil em notebooks
# (/sys/class/backlight); em monitores externos o brilho é via ddcutil/Noctalia.
# ---------------------------------------------------------------------------
BRIGHTNESSCTL_COMMIT="e70bc55"
compilar_brightnessctl() {
    local w
    if [ -x /usr/local/bin/brightnessctl ] || command -v brightnessctl >/dev/null 2>&1; then
        ok "brightnessctl já instalado"; return 0
    fi
    [ "$SIMULAR" = 1 ] && { info "[simular] compilaria o brightnessctl ($BRIGHTNESSCTL_COMMIT) → /usr/local/bin"; return 0; }
    w="$(mktemp -d)"
    if git clone -q https://github.com/Hummer12007/brightnessctl.git "$w/b" \
        && git -C "$w/b" checkout -q "$BRIGHTNESSCTL_COMMIT" \
        && make -C "$w/b" >"$w/make.log" 2>&1 \
        && rodar_root install -D -m 0755 "$w/b/brightnessctl" /usr/local/bin/brightnessctl; then
        ok "brightnessctl compilado (/usr/local/bin/brightnessctl)"
    else
        tail -10 "$w/make.log" 2>/dev/null
        aviso "brightnessctl não compilou (opcional: o brilho continua pelo Noctalia/ddcutil)"
    fi
    rm -rf "$w"
}
