#!/bin/bash
# Funções comuns do instalador Solus Hyper Mac (carregado com "source", não execute direto).
# shellcheck disable=SC2034  # variáveis usadas pelos scripts que carregam este arquivo

DADOS="$HOME/.local/share/solus-hyper-mac"
LOGS="$DADOS/logs"
BACKUPS="$DADOS/backups"
SIMULAR="${SIMULAR:-0}"

if [ -t 1 ]; then
    C_AZUL=$'\e[1;34m'; C_VERDE=$'\e[1;32m'; C_AMARELO=$'\e[1;33m'; C_VERMELHO=$'\e[1;31m'
    C_CINZA=$'\e[0;90m'; C_NEGRITO=$'\e[1m'; C_FIM=$'\e[0m'
else
    C_AZUL=""; C_VERDE=""; C_AMARELO=""; C_VERMELHO=""; C_CINZA=""; C_NEGRITO=""; C_FIM=""
fi

RESUMO_OK=(); RESUMO_AVISO=(); RESUMO_FALHA=()
ETAPA_ATUAL=0; ETAPA_TOTAL=10

etapa()  { ETAPA_ATUAL=$((ETAPA_ATUAL + 1)); printf '\n%s[%d/%d] %s%s\n' "$C_AZUL" "$ETAPA_ATUAL" "$ETAPA_TOTAL" "$*" "$C_FIM"; }
info()   { printf '    %s%s%s\n' "$C_CINZA" "$*" "$C_FIM"; }
ok()     { printf '    %s✔%s %s\n' "$C_VERDE" "$C_FIM" "$*"; RESUMO_OK+=("$*"); }
aviso()  { printf '    %s!%s %s\n' "$C_AMARELO" "$C_FIM" "$*"; RESUMO_AVISO+=("$*"); }
falha()  { printf '    %s✘%s %s\n' "$C_VERMELHO" "$C_FIM" "$*"; RESUMO_FALHA+=("$*"); }
morrer() { printf '\n%sErro:%s %s\n' "$C_VERMELHO" "$C_FIM" "$*" >&2; exit 1; }

# Executa um comando (ou só mostra, no modo --simular)
rodar() {
    if [ "$SIMULAR" = 1 ]; then printf '    %s[simular]%s %s\n' "$C_AMARELO" "$C_FIM" "$*"; return 0; fi
    "$@"
}
# Igual, mas com sudo
rodar_root() {
    if [ "$SIMULAR" = 1 ]; then printf '    %s[simular]%s sudo %s\n' "$C_AMARELO" "$C_FIM" "$*"; return 0; fi
    sudo "$@"
}
# Grava um arquivo de sistema (conteúdo pela entrada padrão) só se mudou
gravar_root() {
    local destino="$1" tmp
    tmp="$(mktemp)"; cat > "$tmp"
    if [ -f "$destino" ] && cmp -s "$tmp" "$destino"; then rm -f "$tmp"; return 1; fi
    if [ "$SIMULAR" = 1 ]; then printf '    %s[simular]%s gravar %s\n' "$C_AMARELO" "$C_FIM" "$destino"; rm -f "$tmp"; return 0; fi
    sudo install -D -m 0644 "$tmp" "$destino"; rm -f "$tmp"; return 0
}

pacote_instalado() { eopkg li 2>/dev/null | awk '{print $1}' | grep -qx "$1"; }
pacote_existe()    { eopkg info "$1" 2>/dev/null | grep -qE '^(Nome|Name)'; }

# Baixa o tar.gz da branch padrão de um repositório do GitHub e extrai em $2
baixar_github() {
    local repo="$1" destino="$2"
    mkdir -p "$destino"
    curl -fsSL --retry 3 "https://codeload.github.com/$repo/tar.gz/HEAD" | tar -xz -C "$destino" --strip-components=1
}

# Saídas de vídeo conectadas, lidas do /sys (funciona antes do Hyprland existir).
# Imprime uma por linha, com o painel interno (eDP/LVDS) primeiro.
monitores_conectados() {
    local s n lista=()
    for s in /sys/class/drm/card*-*/status; do
        [ -r "$s" ] || continue
        [ "$(cat "$s" 2>/dev/null)" = connected ] || continue
        n="$(basename "$(dirname "$s")")"; n="${n#card*-}"
        case "$n" in Writeback*|Virtual*) continue ;; esac
        lista+=("$n")
    done
    [ ${#lista[@]} -eq 0 ] && return 0
    printf '%s\n' "${lista[@]}" | sort -u | awk '/^(eDP|LVDS|DSI)/{print; next} {r[++n]=$0} END{for(i=1;i<=n;i++) print r[i]}'
}

# GPU NVIDIA? Imprime o device id (ex.: 0x2504) da primeira encontrada.
gpu_nvidia() {
    local d
    for d in /sys/bus/pci/devices/*; do
        case "$(cat "$d/class" 2>/dev/null)" in 0x03*) ;; *) continue ;; esac
        [ "$(cat "$d/vendor" 2>/dev/null)" = 0x10de ] && { cat "$d/device"; return 0; }
    done
    return 1
}

# gsettings que funciona mesmo sem sessão gráfica (ex.: instalando de um TTY ou via sudo -iu)
gs() {
    command -v gsettings >/dev/null || return 0
    if [ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]; then rodar gsettings set "$@"
    else GIO_USE_VFS=local rodar dbus-run-session -- gsettings set "$@" >/dev/null 2>&1; fi
}

resumo_final() {
    local i
    printf '\n%s══════════════ Resumo ══════════════%s\n' "$C_NEGRITO" "$C_FIM"
    printf '%s✔ %d etapa(s) concluída(s)%s\n' "$C_VERDE" "${#RESUMO_OK[@]}" "$C_FIM"
    if [ ${#RESUMO_AVISO[@]} -gt 0 ]; then
        printf '%s! Avisos:%s\n' "$C_AMARELO" "$C_FIM"
        for i in "${RESUMO_AVISO[@]}"; do printf '   - %s\n' "$i"; done
    fi
    if [ ${#RESUMO_FALHA[@]} -gt 0 ]; then
        printf '%s✘ Falhas:%s\n' "$C_VERMELHO" "$C_FIM"
        for i in "${RESUMO_FALHA[@]}"; do printf '   - %s\n' "$i"; done
    else
        printf '%s✔ Nenhuma falha.%s\n' "$C_VERDE" "$C_FIM"
    fi
}
