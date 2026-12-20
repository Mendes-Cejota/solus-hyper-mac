-- Regras de layers (Noctalia) e janelas
local noct = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$"

-- Vidro fosco em barra, dock, Central de Controle, Spotlight, OSD e Alt+Tab
hl.layer_rule({
    name = "noctalia-blur",
    match = { namespace = noct },
    blur = true,
    blur_popups = true,
    ignore_alpha = 0.5,
})
-- O Noctalia anima as próprias superfícies; evita animação dupla
hl.layer_rule({
    name = "noctalia-no-anim",
    match = { namespace = noct },
    no_anim = true,
})
-- Shell próprio (Quickshell): barra + dropdowns (popups), Central, Alt+Tab, atalhos
hl.layer_rule({
    name = "rice-blur",
    match = { namespace = "^rice-(bar|cc|alttab|atalhos)$" },
    blur = true,
    blur_popups = true,
    ignore_alpha = 0.3,
})
hl.layer_rule({ name = "rice-cc-anim", match = { namespace = "^rice-(cc|alttab)$" }, animation = "fade" })

-- Seleção do slurp sem blur/animação
hl.layer_rule({ name = "slurp", match = { namespace = "^selection$" }, no_anim = true })

-- Ignora pedidos de maximizar (mantém o tiling)
hl.window_rule({ name = "suppress-maximize", match = { class = ".*" }, suppress_event = "maximize" })

-- Corrige arrasto em XWayland
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

-- Janelas que devem flutuar (diálogos e utilitários)
local floaters = {
    "^(org.pulseaudio.pavucontrol|pavucontrol)$",
    "^(nm-connection-editor)$",
    "^(blueman-manager|.blueman-manager-wrapped)$",
    "^(qt5ct|qt6ct|kvantummanager)$",
    "^(xdg-desktop-portal-gtk)$",
    "^(org.gnome.Calculator|gnome-calculator)$",
    "^(dev.noctalia.Noctalia)$",
    "^(hyprland-run|hyprland-share-picker)$",
}
for i, cls in ipairs(floaters) do
    hl.window_rule({ name = "float-" .. i, match = { class = cls }, float = true, center = true })
end
hl.window_rule({ name = "float-dialog-titles",
    match = { title = "^(Abrir arquivo|Abrir Arquivo|Salvar como|Salvar Como|Selecionar.*|Open File|Save As|Escolha.*|Propriedades.*)$" },
    float = true, center = true })
hl.window_rule({ name = "pip",
    match = { title = "^(Picture-in-Picture|Imagem em imagem)$" },
    float = true, pin = true, keep_aspect_ratio = true })

-- Navegador/VS Code com leve transparência quando inativos não é macOS-like: mantém 1.0
-- Kitty usa background_opacity própria (0.78) e recebe blur do compositor.

-- App de Configurações (gnome-control-center via ~/.local/bin/configuracoes) e Telas (nwg-displays):
-- flutuantes, centralizadas, ~1000x700 (como as Ajustes do Mac)
hl.window_rule({ name = "configuracoes",
    match = { class = "^(org.gnome.Settings|gnome-control-center)$" },
    float = true, size = "1000 700", center = true })
-- nwg-displays precisa de mais largura (em 1000 px o botão Aplicar fica cortado)
hl.window_rule({ name = "telas-nwg-displays",
    match = { class = "^(nwg-displays)$" },
    float = true, size = "1320 760", center = true })
