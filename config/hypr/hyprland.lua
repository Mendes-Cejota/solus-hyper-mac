-- ============================================================
--  Hyprland 0.55 (Lua) — Rice macOS Sequoia Dark • Colloid Nord
--  Arquivos modulares nesta pasta, carregados com require().
-- ============================================================
require("env")
require("monitors")
require("input")
require("look")
require("binds")
require("rules")
require("autostart")

-- Plugins opcionais (hyprbars). Só carrega se o arquivo existir,
-- e falhas não derrubam a config principal.
local ok, err = pcall(require, "plugins")
if not ok then
    print("[rice] plugins.lua ignorado: " .. tostring(err))
end
