-- Monitores (nomes confirmados em /sys/class/drm: card0-HDMI-A-1 e card0-DP-2)
-- Esquerdo: Samsung 75 Hz  | Direito: AOC 165 Hz
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@75",  position = "0x0",    scale = 1 })
hl.monitor({ output = "DP-2",     mode = "1920x1080@165", position = "1920x0", scale = 1 })
-- Qualquer outra saída que aparecer
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

-- Workspace 7 travado no monitor esquerdo (HDMI-A-1)
hl.workspace_rule({ workspace = "7", monitor = "HDMI-A-1", default = true, persistent = true })

-- Workspaces 1–6 e 8–9 no monitor direito (DP-2)
for _, ws in ipairs({ 1, 2, 3, 4, 5, 6, 8, 9 }) do
    hl.workspace_rule({
        workspace  = tostring(ws),
        monitor    = "DP-2",
        default    = (ws == 1),
        persistent = (ws == 1),
    })
end

-- Layout salvo pelo app "Telas" (nwg-displays → ~/.config/hypr/nwg/monitors.lua).
-- Carregado por último para sobrepor as linhas acima; as regras das mesas continuam valendo.
-- Para voltar ao layout padrão: apague ~/.config/hypr/nwg/monitors.lua e rode `hyprctl reload`.
do
    local f = (os.getenv("HOME") or "") .. "/.config/hypr/nwg/monitors.lua"
    local h = io.open(f, "r")
    if h then
        h:close()
        local ok, err = pcall(dofile, f)
        if not ok then print("[rice] nwg/monitors.lua ignorado: " .. tostring(err)) end
    end
end
