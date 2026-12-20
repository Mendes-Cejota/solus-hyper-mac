#!/bin/bash
# =============================================================================
#  Solus Hyper Mac: instalador
#  Hyprland + Noctalia + Quickshell com visual macOS Sequoia (escuro) no Solus.
#
#  Uso (um comando):
#    curl -fsSL https://raw.githubusercontent.com/Mendes-Cejota/solus-hyper-mac/main/instalar.sh | bash
#  Ou:
#    git clone https://github.com/Mendes-Cejota/solus-hyper-mac && cd solus-hyper-mac && ./instalar.sh
#
#  Opções:
#    --sim, -y       não pergunta "Continuar?"
#    --simular       só mostra o que faria (não muda nada, não pede senha)
#    --so-usuario    pula as etapas de root (pacotes, driver, sistema): só temas, compilação e configs
#    --ajuda, -h     esta ajuda
# =============================================================================
# O script inteiro fica dentro de funções e só roda na última linha: assim o
# "curl | bash" lê o arquivo todo antes de executar qualquer coisa.

REPO_GITHUB="Mendes-Cejota/solus-hyper-mac"
DESTINO_REPO="$HOME/.local/share/solus-hyper-mac"

baixar_e_reexecutar() {
    echo "Solus Hyper Mac: baixando o instalador em $DESTINO_REPO ..."
    mkdir -p "$DESTINO_REPO" || exit 1
    if [ -d "$DESTINO_REPO/.git" ] && command -v git >/dev/null; then
        git -C "$DESTINO_REPO" pull -q --ff-only || { echo "Erro: git pull falhou em $DESTINO_REPO"; exit 1; }
    elif command -v git >/dev/null && [ -z "$(ls -A "$DESTINO_REPO" 2>/dev/null)" ]; then
        git clone -q "https://github.com/$REPO_GITHUB.git" "$DESTINO_REPO" || { echo "Erro: git clone falhou"; exit 1; }
    else
        # Sem git (ou pasta já com logs/backups): tarball por cima, mantendo logs/ e backups/
        curl -fsSL --retry 3 "https://codeload.github.com/$REPO_GITHUB/tar.gz/main" \
            | tar -xz -C "$DESTINO_REPO" --strip-components=1 || { echo "Erro: download falhou"; exit 1; }
    fi
    chmod +x "$DESTINO_REPO/instalar.sh" "$DESTINO_REPO/desinstalar.sh"
    # Liga a entrada ao terminal para o "Continuar? [S/n]" funcionar (se existir um terminal de verdade)
    if (exec < /dev/tty) 2>/dev/null; then
        exec bash "$DESTINO_REPO/instalar.sh" "$@" < /dev/tty
    else
        exec bash "$DESTINO_REPO/instalar.sh" "$@"
    fi
}

# Ao sair: encerra o laço que mantém o sudo e apaga a pasta temporária
limpar() {
    [ -n "${MANTER_SUDO:-}" ] && kill "$MANTER_SUDO" 2>/dev/null
    [ -n "${RUNTIME_TEMP:-}" ] && rm -rf "$RUNTIME_TEMP" 2>/dev/null
    return 0
}

ajuda() { sed -n '3,16p' "$1" | sed 's/^#  \{0,1\}//'; }

banner() {
    printf '%s' "$C_AZUL"
    cat <<'EOF'

    ╭──────────────────────────────────────────────╮
    │  ●  ●  ●      S O L U S   H Y P E R   M A C  │
    ╰──────────────────────────────────────────────╯
EOF
    printf '%s\n' "$C_FIM"
    cat <<EOF
  Hyprland + Noctalia com visual macOS Sequoia (escuro) para o Solus, em PT-BR.

  O que vai ser feito:
    • atualizar o sistema (eopkg up) e instalar o driver NVIDIA, se houver placa NVIDIA
    • instalar Hyprland, Noctalia, Quickshell, Kitty, fastfetch e utilitários
    • compilar o plugin hyprbars (semáforo nas janelas), o app Telas (nwg-displays) e o brightnessctl
    • instalar temas Colloid, ícones, cursor WhiteSur e fontes Inter/JetBrainsMono Nerd
    • fazer backup das suas configs em ~/.local/share/solus-hyper-mac/backups/
    • copiar barra, dock, Central de Controle, Alt+Tab, atalhos e papéis de parede
    • adicionar a sessão "Hyprland" no login (seu desktop atual continua como reserva)

  Nada é apagado. Para desfazer: ~/.local/share/solus-hyper-mac/desinstalar.sh
EOF
}

principal() {
    local AQUI SIM=0 SO_USUARIO=0 arg resp
    AQUI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    for arg in "$@"; do
        case "$arg" in
            --sim|-y|--yes) SIM=1 ;;
            --simular|--dry-run) SIMULAR=1 ;;
            --so-usuario|--só-usuário) SO_USUARIO=1 ;;
            --ajuda|-h|--help) ajuda "$AQUI/instalar.sh"; exit 0 ;;
            *) echo "Opção desconhecida: $arg (use --ajuda)"; exit 1 ;;
        esac
    done
    export SIMULAR="${SIMULAR:-0}"

    # shellcheck source=scripts/lib.sh
    . "$AQUI/scripts/lib.sh"
    # shellcheck source=scripts/pacotes.sh
    . "$AQUI/scripts/pacotes.sh"
    # shellcheck source=scripts/sistema.sh
    . "$AQUI/scripts/sistema.sh"
    # shellcheck source=scripts/temas.sh
    . "$AQUI/scripts/temas.sh"
    # shellcheck source=scripts/compilar.sh
    . "$AQUI/scripts/compilar.sh"
    # shellcheck source=scripts/configs.sh
    . "$AQUI/scripts/configs.sh"

    [ "$(id -u)" -eq 0 ] && morrer "não rode como root. Rode como seu usuário normal; a senha do sudo será pedida uma vez."
    grep -qsE '^ID="?solus"?' /etc/os-release || morrer "este instalador é só para o Solus (/etc/os-release não é Solus)."

    # Fora de uma sessão gráfica (TTY, sudo -iu) não há XDG_RUNTIME_DIR, e o Hyprland --version/--verify-config aborta
    if [ -z "${XDG_RUNTIME_DIR:-}" ] || [ ! -w "${XDG_RUNTIME_DIR:-/nonexistent}" ]; then
        XDG_RUNTIME_DIR="$(mktemp -d)"; export XDG_RUNTIME_DIR; RUNTIME_TEMP="$XDG_RUNTIME_DIR"
    fi
    trap limpar EXIT

    mkdir -p "$LOGS" "$BACKUPS"
    LOG="$LOGS/instalar-$(date +%Y-%m-%d-%H%M%S).log"
    exec > >(tee -a "$LOG") 2>&1

    banner
    [ "$SIMULAR" = 1 ] && printf '\n  %sMODO SIMULAÇÃO: nada será alterado.%s\n' "$C_AMARELO" "$C_FIM"
    [ "$SO_USUARIO" = 1 ] && printf '\n  %sSó a parte do usuário (sem pacotes, driver e sistema).%s\n' "$C_AMARELO" "$C_FIM"
    printf '\n  Log: %s\n' "$LOG"

    if [ "$SIM" != 1 ] && [ "$SIMULAR" != 1 ]; then
        printf '\n%sContinuar? [S/n] %s' "$C_NEGRITO" "$C_FIM"
        read -r resp || resp=n
        case "${resp:-s}" in s|S|sim|Sim|SIM|y|Y) ;; *) echo "Cancelado."; exit 0 ;; esac
    fi

    # ---------------------------------------------------------------- 1
    etapa "Verificando o sistema"
    . /etc/os-release; ok "$PRETTY_NAME, kernel $(uname -r)"
    if curl -fsI --max-time 15 https://github.com >/dev/null 2>&1; then ok "internet ok"
    else morrer "sem internet (não consegui acessar github.com)."; fi
    if [ "$SO_USUARIO" != 1 ] && [ "$SIMULAR" != 1 ]; then
        echo "    Digite sua senha (sudo) uma vez:"
        sudo -v || morrer "o sudo falhou. Seu usuário precisa ser administrador (grupo sudo)."
        # Mantém o sudo válido até o fim; o trap encerra o laço ao sair. Nenhum sudo sem senha é criado.
        ( while kill -0 "$$" 2>/dev/null; do sudo -n true 2>/dev/null; sleep 50; done ) &
        MANTER_SUDO=$!
        ok "sudo validado"
    fi

    if [ "$SO_USUARIO" != 1 ]; then
        # ------------------------------------------------------------ 2
        etapa "Atualizando o sistema (eopkg up)"
        atualizar_sistema
        # ------------------------------------------------------------ 3
        etapa "Driver de vídeo"
        driver_nvidia
        # ------------------------------------------------------------ 4
        etapa "Instalando os pacotes"
        instalar_pacotes
    else
        ETAPA_ATUAL=$((ETAPA_ATUAL + 3))
    fi

    # ---------------------------------------------------------------- 5
    etapa "Backup das suas configs, temas Colloid, cursor WhiteSur e fontes"
    fazer_backup          # antes de qualquer arquivo na pasta pessoal ser tocado
    instalar_temas

    # ---------------------------------------------------------------- 6
    etapa "Compilando o que não existe no repositório (hyprbars, nwg-displays, brightnessctl)"
    compilar_hyprbars
    instalar_nwg_displays
    [ "$SO_USUARIO" = 1 ] || compilar_brightnessctl

    # ---------------------------------------------------------------- 7
    etapa "Copiando as configurações"
    copiar_configs "$AQUI"
    aplicar_gtk4 "$AQUI"
    papeis_de_parede "$AQUI"
    configurar_teclado
    ajustar_dock

    # ---------------------------------------------------------------- 8
    etapa "Monitores"
    configurar_monitores

    # ---------------------------------------------------------------- 9
    if [ "$SO_USUARIO" != 1 ]; then
        etapa "Grupos, serviços e sessão de login"
        grupos_e_servicos
        sessao_hyprland
    else
        ETAPA_ATUAL=$((ETAPA_ATUAL + 1))
    fi

    # ---------------------------------------------------------------- 10
    etapa "Aplicando o tema e conferindo"
    gs org.gnome.desktop.interface gtk-theme 'Colloid-Dark-Nord'
    gs org.gnome.desktop.interface icon-theme 'Colloid-Mac-Settings'
    gs org.gnome.desktop.interface cursor-theme 'WhiteSur-cursors'
    gs org.gnome.desktop.interface cursor-size 24
    gs org.gnome.desktop.interface font-name 'Inter 11'
    gs org.gnome.desktop.interface document-font-name 'Inter 11'
    gs org.gnome.desktop.interface monospace-font-name 'JetBrainsMono Nerd Font 11'
    gs org.gnome.desktop.interface color-scheme 'prefer-dark'
    gs org.gnome.desktop.wm.preferences button-layout 'close,minimize,maximize:'
    ok "tema, ícones, cursor e fontes aplicados (gsettings)"
    if [ "$SIMULAR" != 1 ]; then
        if command -v Hyprland >/dev/null; then
            if Hyprland --verify-config 2>&1 | grep -q "config ok"; then ok "Hyprland --verify-config: config ok"
            else falha "Hyprland --verify-config acusou erro (veja: Hyprland --verify-config)"; fi
        fi
        if command -v noctalia >/dev/null; then
            if noctalia config validate >/dev/null 2>&1; then ok "noctalia config validate: válido"
            else falha "config do Noctalia inválida (veja: noctalia config validate)"; fi
        fi
    fi
    [ "$SIMULAR" = 1 ] || date '+%F %T' > "$DADOS/instalado"

    resumo_final
    cat <<EOF

${C_NEGRITO}Reinicie o computador e, na tela de login, escolha Hyprland.${C_FIM}
(Seu desktop atual continua disponível na mesma tela, como reserva.)

Atalhos principais (SUPER = tecla Windows):
  SUPER+T  Terminal         SUPER+D  Spotlight          SUPER+C        Central de Controle
  SUPER+E  Arquivos         SUPER+B  Navegador          SUPER+I        Configurações
  ALT+TAB  Alternar janelas SUPER+Q  Fechar janela      SUPER+SHIFT+F  Tela cheia
  SUPER+M  Maximizar        SUPER+H  Minimizar          SUPER+1…9      Mesas
  SUPER+L  Bloquear         SUPER+/  Todos os atalhos   SUPER+SHIFT+4  Capturar área

Log completo: $LOG
EOF
}

# Veio por pipe (curl | bash)? Baixa o repositório e se reexecuta de lá.
if [ -z "${BASH_SOURCE[0]:-}" ] || [ ! -f "${BASH_SOURCE[0]}" ] || [ ! -d "$(dirname "${BASH_SOURCE[0]}")/scripts" ]; then
    baixar_e_reexecutar "$@"
else
    principal "$@"
fi
