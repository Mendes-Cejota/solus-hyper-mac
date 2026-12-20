-- Atalhos. Launcher estilo Spotlight = SUPER + D (NÃO SUPER + Space).
local mod      = "SUPER"
local terminal = "kitty"
local files    = "nautilus --new-window"
local ipc      = "noctalia msg "

local function b(keys, dsp, opts) hl.bind(keys, dsp, opts) end
local exec = hl.dsp.exec_cmd

-- Shell / Noctalia
b(mod .. " + D",         exec(ipc .. "panel-toggle launcher"),        { desc = "Spotlight (buscar aplicativos)" })
b(mod .. " + S",         exec(ipc .. "panel-toggle control-center"),  { desc = "Painel completo do Noctalia" })
b(mod .. " + comma",     exec(ipc .. "settings-toggle"),              { desc = "Configurações do Noctalia" })
b(mod .. " + W",         exec(ipc .. "panel-toggle wallpaper"),       { desc = "Imagem de Fundo" })
b(mod .. " + V",         exec(ipc .. "panel-toggle clipboard"),       { desc = "Histórico da área de transferência" })
b(mod .. " + N",         exec(ipc .. "notification-dnd-toggle"),      { desc = "Não Perturbe" })
b(mod .. " + L",         exec(ipc .. "session lock"),                 { desc = "Bloquear tela" })
b(mod .. " + SHIFT + E", exec(ipc .. "panel-toggle session"),         { desc = "Menu de sessão (sair/reiniciar)" })
b(mod .. " + SHIFT + B", exec("qs -p " .. os.getenv("HOME") .. "/.config/rice-macos/shell ipc call barra alternar"), { desc = "Mostrar/ocultar barra" })

-- Alt+Tab lateral (Stage Manager) do shell Quickshell ~/.config/rice-macos/shell
-- ALT+Tab avança, ALT+SHIFT+Tab volta, soltar ALT foca a janela (bind de soltura), Esc cancela.
local g = hl.dsp.global
b("ALT + Tab",            g("rice:alttab-proximo"),   { desc = "Alternar janelas" })
b("ALT + SHIFT + Tab",    g("rice:alttab-anterior"),  { desc = "Alternar janelas (reverso)" })
b("ALT + Alt_L",          g("rice:alttab-confirmar"), { release = true, transparent = true })
b("ALT + SHIFT + Alt_L",  g("rice:alttab-confirmar"), { release = true, transparent = true })

-- Central de Controle (painel próprio, canto superior direito) e atalhos
b(mod .. " + C",          g("rice:central"),          { desc = "Central de Controle" })
b(mod .. " + slash",      g("rice:atalhos"),          { desc = "Atalhos do teclado" })

-- Apps
b(mod .. " + T",      exec(terminal), { desc = "Terminal (Kitty)" })
b(mod .. " + E",      exec(files),    { desc = "Arquivos" })
b(mod .. " + B",      exec("firefox"),{ desc = "Navegador" })
b(mod .. " + I",      exec(os.getenv("HOME") .. "/.local/bin/configuracoes"), { desc = "Configurações" })

-- Janelas
b(mod .. " + Q",          hl.dsp.window.close(),                           { desc = "Fechar janela" })
b(mod .. " + F",          hl.dsp.window.float({ action = "toggle" }),      { desc = "Flutuar/Tiling" })
b(mod .. " + SHIFT + F",  hl.dsp.window.fullscreen({ mode = "fullscreen" }), { desc = "Tela cheia" })
b(mod .. " + M",          hl.dsp.window.fullscreen({ mode = "maximized" }),  { desc = "Maximizar" })
b(mod .. " + P",          hl.dsp.window.pseudo(),                          { desc = "Pseudo-tiling" })
b(mod .. " + J",          hl.dsp.layout("togglesplit"),                    { desc = "Alternar divisão" })
b(mod .. " + SHIFT + C",  hl.dsp.window.center(),                          { desc = "Centralizar janela flutuante" })
b(mod .. " + H",          hl.dsp.window.move({ workspace = "special:minimizadas", follow = false }), { desc = "Minimizar" })
b(mod .. " + SHIFT + H",  hl.dsp.workspace.toggle_special("minimizadas"),  { desc = "Mostrar minimizadas" })

-- Captura de tela (estilo macOS Cmd+Shift+4 → área para a área de transferência)
b(mod .. " + SHIFT + 4", exec([[grim -g "$(slurp -d -b 1e222a99 -c 0a84ffff)" - | wl-copy --type image/png]]), { desc = "Capturar área" })
b(mod .. " + SHIFT + 3", exec([[grim - | wl-copy --type image/png]]),                                          { desc = "Capturar tela inteira" })
b("Print",               exec(ipc .. "screenshot-region"),                                                     { desc = "Captura do Noctalia" })

-- Foco / mover / redimensionar (tiling)
for _, d in ipairs({ "left", "right", "up", "down" }) do
    b(mod .. " + " .. d,           hl.dsp.focus({ direction = d }))
    b(mod .. " + SHIFT + " .. d,   hl.dsp.window.move({ direction = d }))
end
b(mod .. " + CTRL + left",  hl.dsp.window.resize({ x = -40, y = 0,   relative = true }), { repeating = true })
b(mod .. " + CTRL + right", hl.dsp.window.resize({ x = 40,  y = 0,   relative = true }), { repeating = true })
b(mod .. " + CTRL + up",    hl.dsp.window.resize({ x = 0,   y = -40, relative = true }), { repeating = true })
b(mod .. " + CTRL + down",  hl.dsp.window.resize({ x = 0,   y = 40,  relative = true }), { repeating = true })

-- Workspaces 1..9
for i = 1, 9 do
    b(mod .. " + " .. i,           hl.dsp.focus({ workspace = i }))
    b(mod .. " + SHIFT + " .. i,   hl.dsp.window.move({ workspace = i }))
end
b(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
b(mod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Mouse: arrastar / redimensionar
b(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
b(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Mídia / volume / brilho
local L = { locked = true, repeating = true }
b("XF86AudioRaiseVolume",  exec("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), L)
b("XF86AudioLowerVolume",  exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      L)
b("XF86AudioMute",         exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true })
b("XF86AudioMicMute",      exec("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true })
-- brightnessctl não existe no repo do Solus; o Noctalia controla brilho (ddcutil p/ monitores externos)
b("XF86MonBrightnessUp",   exec(ipc .. "brightness-up"),   L)
b("XF86MonBrightnessDown", exec(ipc .. "brightness-down"), L)
b("XF86AudioNext",  exec("playerctl next"),       { locked = true })
b("XF86AudioPrev",  exec("playerctl previous"),   { locked = true })
b("XF86AudioPlay",  exec("playerctl play-pause"), { locked = true })
b("XF86AudioPause", exec("playerctl play-pause"), { locked = true })
b("XF86AudioStop",  exec("playerctl stop"),       { locked = true })

-- Telas: espelhar / estender (equivalente ao "Espelhar" da Central de Controle do macOS)
b(mod .. " + SHIFT + M", exec(os.getenv("HOME") .. "/.local/bin/rice-espelhar-telas"), { desc = "Espelhar telas" })
