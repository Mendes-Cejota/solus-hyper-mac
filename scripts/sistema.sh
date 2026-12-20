#!/bin/bash
# Etapas que precisam de root (carregado com "source"; usa sudo, que já foi validado uma vez).

atualizar_sistema() {
    rodar_root eopkg ur >/dev/null 2>&1
    if rodar_root eopkg up -y; then ok "sistema atualizado (eopkg up)"
    else falha "eopkg up falhou (veja o log); seguindo"; fi
}

instalar_lista() {   # instala uma lista de pacotes; em caso de erro, tenta um por um
    local nome="$1"; shift
    local faltam=() p
    for p in "$@"; do pacote_instalado "$p" || faltam+=("$p"); done
    if [ ${#faltam[@]} -eq 0 ]; then ok "$nome: tudo já instalado"; return 0; fi
    info "instalando: ${faltam[*]}"
    if rodar_root eopkg it -y "${faltam[@]}" >/dev/null 2>&1; then ok "$nome: ${#faltam[@]} pacote(s) instalado(s)"; return 0; fi
    for p in "${faltam[@]}"; do
        if rodar_root eopkg it -y "$p" >/dev/null 2>&1; then info "ok: $p"; else falha "pacote não instalou: $p"; fi
    done
}

driver_nvidia() {
    local dev pacotes alternativa
    if ! dev="$(gpu_nvidia)"; then ok "GPU AMD/Intel: nenhum driver extra necessário"; return 0; fi
    info "GPU NVIDIA detectada (device $dev)"
    case "$(uname -r)" in
        *.current) ;;
        *) aviso "kernel $(uname -r) não é o linux-current: o Solus só empacota o driver NVIDIA para o current. Instale o linux-current e rode de novo."; return 0 ;;
    esac
    if [ $((dev)) -ge $((0x1e00)) ]; then
        pacotes=("${NVIDIA_ABERTO[@]}"); alternativa=("${NVIDIA_580[@]}")
    else
        pacotes=("${NVIDIA_580[@]}"); alternativa=("${NVIDIA_ABERTO[@]}")
    fi
    if pacote_instalado "${pacotes[0]}" || pacote_instalado "${alternativa[0]}"; then
        ok "driver NVIDIA já instalado"
    elif rodar_root eopkg it -y "${pacotes[@]}"; then
        ok "driver NVIDIA instalado: ${pacotes[0]}"
    elif rodar_root eopkg it -y "${alternativa[@]}"; then
        ok "driver NVIDIA instalado (alternativa): ${alternativa[0]}"
    else
        falha "driver NVIDIA não instalou"
    fi
    instalar_lista "NVIDIA (Wayland/VA-API)" "${NVIDIA_EXTRAS[@]}"
    # modeset DRM (obrigatório para o Hyprland)
    if printf 'nvidia_drm.modeset=1 nvidia_drm.fbdev=1\n' | gravar_root /etc/kernel/cmdline.d/90-nvidia-hyprland.conf; then
        rodar_root clr-boot-manager update && ok "modeset NVIDIA no kernel (clr-boot-manager update)"
    else
        ok "modeset NVIDIA já configurado"
    fi
    # suspender/retomar sem tela preta
    printf 'options nvidia NVreg_PreserveVideoMemoryAllocations=1\n' | gravar_root /etc/modprobe.d/90-rice-nvidia.conf
    local s
    for s in nvidia-suspend nvidia-resume nvidia-hibernate; do
        systemctl list-unit-files "$s.service" >/dev/null 2>&1 && rodar_root systemctl enable "$s.service" >/dev/null 2>&1
    done
}

instalar_pacotes() {
    instalar_lista "Hyprland, Noctalia e Quickshell" "${PACOTES_BASE[@]}"
    instalar_lista "aplicativos e utilitários" "${PACOTES_APPS[@]}"
    instalar_lista "fontes" "${PACOTES_FONTES[@]}"
    if rodar_root eopkg it -y -c "$COMPONENTE_COMPILAR" >/dev/null 2>&1; then ok "ferramentas de compilação ($COMPONENTE_COMPILAR)"
    else falha "componente $COMPONENTE_COMPILAR não instalou"; fi
    instalar_lista "dependências de compilação" "${PACOTES_COMPILAR[@]}"
}

grupos_e_servicos() {
    # Brilho dos monitores externos via DDC/CI
    printf 'i2c-dev\n' | gravar_root /etc/modules-load.d/i2c-dev.conf
    printf 'KERNEL=="i2c-[0-9]*", GROUP="i2c", MODE="0660"\n' | gravar_root /etc/udev/rules.d/60-rice-i2c.rules \
        && rodar_root udevadm control --reload-rules
    rodar_root modprobe i2c-dev 2>/dev/null
    getent group i2c >/dev/null || rodar_root groupadd -r i2c
    if id -nG "$USER" | tr ' ' '\n' | grep -qx i2c; then ok "grupo i2c (brilho DDC/CI) e módulo i2c-dev"
    else rodar_root usermod -aG i2c "$USER" && ok "$USER adicionado ao grupo i2c; módulo i2c-dev no boot"; fi
    local s
    for s in bluetooth NetworkManager; do
        if systemctl list-unit-files "$s.service" 2>/dev/null | grep -q "^$s"; then
            rodar_root systemctl enable --now "$s.service" >/dev/null 2>&1 && info "serviço $s ativo"
        else
            aviso "serviço $s não encontrado"
        fi
    done
    ok "serviços bluetooth e NetworkManager"
}

sessao_hyprland() {
    local d=/usr/share/wayland-sessions/hyprland.desktop dm
    if [ -f "$d" ] && grep -q '^Exec=.*start-hyprland' "$d"; then
        ok "sessão Hyprland registrada ($d, start-hyprland)"
    elif [ -x /usr/bin/start-hyprland ]; then
        printf '[Desktop Entry]\nName=Hyprland\nComment=Solus Hyper Mac\nExec=/usr/bin/start-hyprland\nType=Application\nDesktopNames=Hyprland\n' \
            | gravar_root /usr/share/wayland-sessions/hyprland-solus-hyper-mac.desktop
        ok "sessão Hyprland criada (hyprland-solus-hyper-mac.desktop)"
    else
        falha "start-hyprland não encontrado: a sessão pode não aparecer no login"
    fi
    info "as variáveis XDG_CURRENT_DESKTOP/XDG_SESSION_TYPE/XDG_SESSION_DESKTOP são definidas em ~/.config/hypr/env.lua"
    # O ambiente atual (Budgie/GNOME/Plasma/XFCE) continua instalado como reserva.
    dm="$(systemctl show -p Id --value display-manager.service 2>/dev/null)"; dm="${dm%.service}"
    case "$dm" in
        gdm)
            if grep -qsE '^\s*WaylandEnable\s*=\s*false' /etc/gdm/custom.conf; then
                aviso "GDM com WaylandEnable=false em /etc/gdm/custom.conf: a sessão Hyprland não vai aparecer. Comente essa linha."
            fi
            if [ -f /usr/lib/udev/rules.d/61-gdm.rules ] && gpu_nvidia >/dev/null; then
                aviso "o GDM pode esconder sessões Wayland com NVIDIA (61-gdm.rules). Se o Hyprland não aparecer, veja o README."
            fi ;;
        lightdm)
            if grep -qsE '^\s*sessions-directory\s*=' /etc/lightdm/lightdm.conf /etc/lightdm/lightdm.conf.d/*.conf 2>/dev/null \
               && ! grep -qsE '^\s*sessions-directory\s*=.*wayland-sessions' /etc/lightdm/lightdm.conf /etc/lightdm/lightdm.conf.d/*.conf 2>/dev/null; then
                aviso "o LightDM está configurado sem /usr/share/wayland-sessions: a sessão Hyprland pode não aparecer."
            fi ;;
        sddm|"") ;;
        *) info "gerenciador de login: $dm" ;;
    esac
}
