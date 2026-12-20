-- Autostart da sessão
hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE HYPRLAND_INSTANCE_SIGNATURE QT_QPA_PLATFORMTHEME XCURSOR_THEME XCURSOR_SIZE")
    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE HYPRLAND_INSTANCE_SIGNATURE")
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
    hl.exec_cmd("hyprctl setcursor WhiteSur-cursors 24")
    -- Serviço de rfkill do GNOME: sem ele o painel Bluetooth das Configurações diz "Nenhum Bluetooth encontrado"
    hl.exec_cmd("env XDG_CURRENT_DESKTOP=GNOME /usr/lib64/gnome-settings-daemon/gsd-rfkill")
    -- Noctalia: dock, Central de Controle, Spotlight, notificações, OSD, wallpaper, polkit
    hl.exec_cmd("noctalia")
    -- Barra de menus estilo Mac, Central de Controle e Alt+Tab lateral (Quickshell)
    hl.exec_cmd("qs -p " .. os.getenv("HOME") .. "/.config/rice-macos/shell")
    -- Garante um papel de parede nos dois monitores no primeiro login
    hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/rice-wallpaper-init")
end)
