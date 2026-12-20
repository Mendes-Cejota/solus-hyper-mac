#!/bin/bash
# =============================================================================
#  Solus Hyper Mac: desinstalador
#  Restaura as configurações de ANTES da primeira instalação e remove as do rice.
#  Drivers e pacotes continuam instalados (veja no final como removê-los).
#
#  Uso:  ~/.local/share/solus-hyper-mac/desinstalar.sh [opções]
#    --sim, -y          não pergunta "Continuar?"
#    --simular          só mostra o que faria
#    --tudo             também remove temas Colloid, cursor, fontes e plugins baixados
#    --backup <pasta>   restaura outro backup (padrão: o de antes da 1ª instalação)
# =============================================================================

principal() {
    local AQUI SIM=0 TUDO=0 B="" resp a guardado
    AQUI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    while [ $# -gt 0 ]; do
        case "$1" in
            --sim|-y) SIM=1 ;;
            --simular) SIMULAR=1 ;;
            --tudo) TUDO=1 ;;
            --backup) shift; B="$1" ;;
            --ajuda|-h) sed -n '3,12p' "$AQUI/desinstalar.sh" | sed 's/^#  \{0,1\}//'; exit 0 ;;
            *) echo "Opção desconhecida: $1"; exit 1 ;;
        esac
        shift
    done
    export SIMULAR="${SIMULAR:-0}"
    # shellcheck source=scripts/lib.sh
    . "$AQUI/scripts/lib.sh"
    # shellcheck source=scripts/configs.sh
    . "$AQUI/scripts/configs.sh"
    ETAPA_TOTAL=4

    [ "$(id -u)" -eq 0 ] && morrer "não rode como root."
    [ -n "$B" ] || B="$(cat "$BACKUPS/ORIGINAL" 2>/dev/null)"
    [ -d "$B" ] || morrer "backup não encontrado (${B:-nenhum}). Veja as pastas em $BACKUPS."

    mkdir -p "$LOGS"
    exec > >(tee -a "$LOGS/desinstalar-$(date +%Y-%m-%d-%H%M%S).log") 2>&1
    echo "Solus Hyper Mac: desinstalar"
    echo "  Backup que será restaurado: $B"
    [ "$SIMULAR" = 1 ] && echo "  MODO SIMULAÇÃO: nada será alterado."
    if [ "$SIM" != 1 ] && [ "$SIMULAR" != 1 ]; then
        printf 'Continuar? [S/n] '; read -r resp || resp=n
        case "${resp:-s}" in s|S|sim|Sim|y|Y) ;; *) echo "Cancelado."; exit 0 ;; esac
    fi

    etapa "Guardando as configs do rice"
    guardado="$BACKUPS/removido-$(date +%Y-%m-%d-%H%M%S)"
    for a in "${ALVOS[@]}"; do
        [ -e "$HOME/$a" ] || continue
        if [ "$SIMULAR" = 1 ]; then info "[simular] mover ~/$a → $guardado/"; continue; fi
        mkdir -p "$guardado/$(dirname "$a")"; mv "$HOME/$a" "$guardado/$a"
    done
    ok "configs do rice guardadas em $guardado (nada foi apagado)"

    etapa "Restaurando o backup"
    for a in "${ALVOS[@]}"; do
        [ -e "$B/$a" ] || continue
        if [ "$SIMULAR" = 1 ]; then info "[simular] restaurar ~/$a"; continue; fi
        mkdir -p "$HOME/$(dirname "$a")"; cp -a "$B/$a" "$HOME/$a"
    done
    # .bashrc sem backup (não existia): só tira o bloco do fastfetch
    if [ ! -e "$B/.bashrc" ] && [ -f "$guardado/.bashrc" ] && [ "$SIMULAR" != 1 ]; then
        sed '/# rice-macos fastfetch/,/^fi$/d' "$guardado/.bashrc" > "$HOME/.bashrc"
    fi
    ok "arquivos de antes da instalação restaurados"

    etapa "Tema da interface (dconf)"
    if command -v dconf >/dev/null && [ "$SIMULAR" != 1 ]; then
        local cmd=(); [ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ] || cmd=(env GIO_USE_VFS=local dbus-run-session --)
        "${cmd[@]}" dconf reset -f /org/gnome/desktop/interface/ >/dev/null 2>&1
        [ -s "$B/dconf-interface.ini" ] && "${cmd[@]}" dconf load /org/gnome/desktop/interface/ < "$B/dconf-interface.ini" >/dev/null 2>&1
        "${cmd[@]}" dconf reset /org/gnome/desktop/wm/preferences/button-layout >/dev/null 2>&1
        [ -s "$B/dconf-wm.ini" ] && "${cmd[@]}" dconf load /org/gnome/desktop/wm/preferences/ < "$B/dconf-wm.ini" >/dev/null 2>&1
        ok "tema, ícones, cursor e fontes da interface restaurados"
    else
        info "[simular] dconf load /org/gnome/desktop/interface/"
    fi

    etapa "Limpeza"
    if [ "$TUDO" = 1 ]; then
        rodar rm -rf "$HOME"/.themes/Colloid-Dark* "$HOME"/.local/share/icons/Colloid "$HOME"/.local/share/icons/Colloid-* \
            "$HOME/.local/share/icons/WhiteSur-cursors" "$HOME/.local/share/fonts/Inter" "$HOME/.local/share/fonts/JetBrainsMonoNerd" \
            "$HOME/.local/share/hypr-plugins" "$HOME/.local/bin/.nwg-displays-real" "$HOME/.local/bin/nwg-displays-apply" \
            "$HOME/.local/bin/nwg-displays-toggle-wallpapers"
        rodar fc-cache -f >/dev/null 2>&1
        ok "temas, cursor, fontes e plugins removidos"
    else
        info "temas, fontes e papéis de parede foram mantidos (use --tudo para remover)"
    fi
    [ "$SIMULAR" = 1 ] || rm -f "$DADOS/instalado"

    resumo_final
    cat <<'EOF'

Pronto. Saia da sessão e entre de novo no seu desktop de antes (Budgie/GNOME/Plasma/XFCE).
Os pacotes e o driver NVIDIA continuam instalados. Para removê-los, se quiser:
  sudo eopkg rm hyprland hyprland-guiutils xdg-desktop-portal-hyprland noctalia quickshell \
                kitty fastfetch wtype rofi qt6ct kvantum discord
  sudo eopkg rm hyprland-devel lua-devel hyprwayland-scanner       # ferramentas de compilação
  sudo rm /etc/kernel/cmdline.d/90-nvidia-hyprland.conf /etc/modprobe.d/90-rice-nvidia.conf \
          /etc/udev/rules.d/60-rice-i2c.rules /etc/modules-load.d/i2c-dev.conf /usr/local/bin/brightnessctl && sudo clr-boot-manager update
(Não remova o driver NVIDIA se o seu desktop de antes também o usa.)
EOF
}

principal "$@"
