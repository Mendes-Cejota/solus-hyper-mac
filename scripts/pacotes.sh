#!/bin/bash
# Pacotes do repositório do Solus usados pelo Solus Hyper Mac (carregado com "source").
# Lista tirada do histórico do eopkg da máquina original e do que os scripts realmente chamam.
# shellcheck disable=SC2034

# Compositor, shell e portais
PACOTES_BASE=(
    hyprland hyprland-guiutils xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
    noctalia quickshell
)
# Terminal, utilitários chamados pelos menus/atalhos/Central de Controle
PACOTES_APPS=(
    kitty kitty-terminfo fastfetch
    grim slurp wl-clipboard wtype playerctl ddcutil
    pipewire wireplumber pavucontrol network-manager bluez
    nautilus gnome-control-center gnome-settings-daemon gnome-keyring
    xdg-user-dirs xdg-utils libnotify python-gobject
    qt6ct kvantum rofi
    firefox discord
)
# Fontes do repositório (as versões Nerd/Inter 4.1 são baixadas para ~/.local/share/fonts)
PACOTES_FONTES=( font-inter-ttf font-jetbrainsmono-ttf )
# Para compilar: hyprbars (plugin), temas Colloid (sassc) e nwg-displays (app "Telas")
PACOTES_COMPILAR=(
    git curl unzip sassc
    cmake meson ninja pkgconf
    hyprland-devel lua-devel hyprwayland-scanner
    glslang-devel mesalib-devel liblcms2-devel muparser-devel pango-devel re2-devel
    wayland-protocols-devel libxcursor-devel
    libgtk-layer-shell python-build python-installer python-setuptools python-wheel
)
COMPONENTE_COMPILAR="system.devel"

# NVIDIA (só se houver GPU NVIDIA). Turing ou mais nova (device id >= 0x1e00) → módulos abertos.
NVIDIA_ABERTO=( nvidia-open-current nvidia-utils nvidia-utils-32bit )
NVIDIA_580=( nvidia-580-glx-driver-current nvidia-580-glx-driver-32bit )
NVIDIA_EXTRAS=( egl-wayland egl-wayland2 nvidia-vaapi-driver )
