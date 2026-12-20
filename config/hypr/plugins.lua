-- Plugin opcional: hyprbars (barra de título com "semáforo" estilo macOS)
-- Compilado manualmente contra o hyprland-devel 0.55.4 (o hyprpm não serve no
-- Solus: o CMake upstream exige Lua 5.5, mas o Hyprland do Solus usa Lua 5.4).
-- Binário: ~/.local/share/hypr-plugins/hyprbars.so
-- Se o plugin não carregar, este arquivo não faz nada e a config continua válida.

local HOME = os.getenv("HOME") or ""
local SO   = HOME .. "/.local/share/hypr-plugins/hyprbars.so"

local function setup_hyprbars()
    hl.config({
        plugin = {
            hyprbars = {
                bar_height            = 28,
                bar_color             = "rgb(1e222a)",   -- igual ao fundo das janelas
                ["col.text"]          = "rgb(d8dee9)",
                bar_text_size         = 10,
                bar_text_font         = "Inter",
                bar_text_align        = "center",
                bar_title_enabled     = true,
                bar_blur              = false,
                bar_buttons_alignment = "left",
                bar_padding           = 10,
                bar_button_padding    = 8,
                bar_part_of_window    = true,
                bar_precedence_over_border = true,
                icon_on_hover         = true,
                on_double_click       = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']],
            },
        },
    })

    -- Ordem da esquerda para a direita: fechar, flutuar, tela cheia
    hl.plugin.hyprbars.add_button({
        bg_color = "rgb(FF5F56)", fg_color = "rgb(4d0000)", size = 12, icon = "",
        action = "hyprctl dispatch 'hl.dsp.window.close()'",
    })
    hl.plugin.hyprbars.add_button({
        bg_color = "rgb(FFBD2E)", fg_color = "rgb(5a3a00)", size = 12, icon = "",
        action = [[hyprctl dispatch 'hl.dsp.window.float({ action = "toggle" })']],
    })
    hl.plugin.hyprbars.add_button({
        -- Verde = TELA CHEIA de verdade (como no macOS): cobre barra e dock. Duplo clique na barra = maximizar.
        bg_color = "rgb(27C93F)", fg_color = "rgb(003a00)", size = 12, icon = "",
        action = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "fullscreen" })']],
    })

    -- Sem barra em apps que já desenham a própria barra de título (CSD) — evita semáforo duplicado
    hl.window_rule({
        name  = "nobar-csd",
        match = { class = "^(org\\.gnome\\..*|nautilus|firefox|code-oss|code|discord|Spotify|spotify|dev\\.noctalia\\..*|xdg-desktop-portal-gtk|pavucontrol|org\\.pulseaudio\\.pavucontrol)$" },
        ["hyprbars:no_bar"] = true,
    })
end

local function file_exists(path)
    local f = io.open(path, "r")
    if f then f:close() return true end
    return false
end

if hl.plugin and hl.plugin.hyprbars then
    -- Plugin já carregado: aplica a configuração
    local ok, err = pcall(setup_hyprbars)
    if not ok then print("[rice] hyprbars: " .. tostring(err)) end
elseif file_exists(SO) then
    -- Carrega só depois que o compositor iniciou (carregar durante o parse inicial derruba o Hyprland).
    -- Uma tentativa por sessão: o marcador evita loop de reload se o plugin falhar.
    hl.on("hyprland.start", function()
        local sig    = os.getenv("HYPRLAND_INSTANCE_SIGNATURE") or "sem-sessao"
        local marker = (os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/rice-hyprbars-" .. sig
        if file_exists(marker) then return end
        local m = io.open(marker, "w"); if m then m:close() end
        -- (hl.plugin.load dentro do hook falha em silêncio; hyprctl plugin load foi testado e funciona)
        hl.exec_cmd("sh -c 'hyprctl plugin load \"" .. SO .. "\" && sleep 1 && hyprctl reload'")
    end)
end
