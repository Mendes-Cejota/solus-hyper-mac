-- Aparência: geometria, blur, sombras e animações estilo macOS
hl.config({
    general = {
        gaps_in     = 6,
        gaps_out    = { top = 12, right = 12, bottom = 12, left = 12 },  -- topo = laterais (abaixo da barra flutuante); embaixo a dock reserva espaço
        border_size = 1,
        col = {
            active_border   = "rgba(0a84ff88)",   -- azul Apple translúcido
            inactive_border = "rgba(ffffff1f)",   -- borda de vidro (~0.12)
        },
        resize_on_border = true,
        extend_border_grab_area = 12,
        allow_tearing = false,
        layout = "dwindle",
    },

    decoration = {
        rounding       = 12,
        rounding_power = 2.5,           -- cantos "squircle" mais próximos do macOS
        active_opacity   = 1.0,
        inactive_opacity = 1.0,
        dim_inactive     = false,

        shadow = {
            enabled      = true,
            range        = 24,
            render_power = 3,
            offset       = "0 6",
            color          = "rgba(00000055)",
            color_inactive = "rgba(00000033)",
        },

        blur = {
            enabled           = true,
            size              = 7,
            passes            = 3,
            new_optimizations = true,
            xray              = true,
            ignore_opacity    = true,
            noise             = 0.012,
            contrast          = 1.0,
            brightness        = 0.9,
            vibrancy          = 0.18,
            vibrancy_darkness = 0.1,
            popups            = true,
        },
    },

    animations = { enabled = true },

    dwindle = {
        preserve_split = true,
    },

    cursor = {
        no_hardware_cursors = true,     -- NVIDIA: evita cursor invisível/piscando
        hide_on_key_press   = false,
    },

    opengl = {
        nvidia_anti_flicker = true,
    },

    render = {
        direct_scanout = 0,             -- mais estável com NVIDIA + vários monitores
    },

    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
        disable_splash_rendering = true,
        background_color        = "rgb(1e222a)",
        focus_on_activate       = true,
        vrr                     = 0,
        font_family             = "Inter",
    },

    xwayland = {
        force_zero_scaling = true,
    },

    ecosystem = {
        no_update_news   = true,
        no_donation_nag  = true,
    },
})

-- Curva "macos": saída rápida, pouso suave
hl.curve("macos",     { type = "bezier", points = { {0.25, 1},   {0.5, 1}  } })
hl.curve("macosIn",   { type = "bezier", points = { {0.32, 0.72},{0, 1}    } })
hl.curve("linear",    { type = "bezier", points = { {0, 0},      {1, 1}    } })

hl.animation({ leaf = "global",        enabled = true, speed = 8,   bezier = "macos" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4,   bezier = "macos",   style = "popin 90%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 3,   bezier = "macosIn", style = "popin 90%" })
hl.animation({ leaf = "windowsMove",   enabled = true, speed = 4,   bezier = "macos" })
hl.animation({ leaf = "border",        enabled = true, speed = 6,   bezier = "macos" })
hl.animation({ leaf = "fade",          enabled = true, speed = 4,   bezier = "macos" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 3.5, bezier = "macos",   style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 2.5, bezier = "macosIn", style = "fade" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 5,   bezier = "macos",   style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 5, bezier = "macos",  style = "slidevert" })
