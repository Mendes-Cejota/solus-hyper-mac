-- Variáveis de ambiente: NVIDIA + Wayland + tema

-- Só com o driver proprietário da NVIDIA carregado (em AMD/Intel essas variáveis quebrariam o Mesa)
local nv = io.open("/proc/driver/nvidia/version", "r")
if nv then
    nv:close()
    hl.env("LIBVA_DRIVER_NAME", "nvidia")
    hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
    hl.env("GBM_BACKEND", "nvidia-drm")
    hl.env("NVD_BACKEND", "direct")
end

local env = {
    ELECTRON_OZONE_PLATFORM_HINT = "auto",
    QT_QPA_PLATFORM            = "wayland;xcb",
    QT_QPA_PLATFORMTHEME       = "qt6ct",
    QT_WAYLAND_DISABLE_WINDOWDECORATION = "1",
    GDK_BACKEND                = "wayland,x11",
    SDL_VIDEODRIVER            = "wayland,x11",
    MOZ_ENABLE_WAYLAND         = "1",
    XDG_SESSION_TYPE           = "wayland",
    XDG_SESSION_DESKTOP        = "Hyprland",
    XDG_CURRENT_DESKTOP        = "Hyprland",
    XCURSOR_THEME              = "WhiteSur-cursors",
    XCURSOR_SIZE               = "24",
    HYPRCURSOR_THEME           = "WhiteSur-cursors",
    HYPRCURSOR_SIZE            = "24",
    GTK_THEME                  = "Colloid-Dark-Nord",
    LANG                       = "pt_BR.UTF-8",
    LC_ALL                     = "pt_BR.UTF-8",
}
for k, v in pairs(env) do
    hl.env(k, v)
end

-- ~/.local/bin no PATH da sessão (scripts do rice: configuracoes, nwg-displays, rice-*)
local home = os.getenv("HOME") or ""
local path = os.getenv("PATH") or "/usr/local/bin:/usr/bin"
if not path:find(home .. "/.local/bin", 1, true) then
    hl.env("PATH", home .. "/.local/bin:" .. path)
end
