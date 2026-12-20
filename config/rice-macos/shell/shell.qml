//@ pragma UseQApplication
//@ pragma Env QT_QUICK_FLICKABLE_WHEEL_DECELERATION=10000
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// Rice macOS — barra de menus, Central de Controle, Alt+Tab lateral e atalhos
// Iniciar: qs -p ~/.config/rice-macos/shell
ShellRoot {
    Variants {
        model: Quickshell.screens
        Barra {}
    }
    CentralControle {}
    AltTab {}
    Atalhos {}

    GlobalShortcut { appid: "rice"; name: "central";  onPressed: Estado.alternarCentral(Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor.name)) }
    GlobalShortcut { appid: "rice"; name: "atalhos";  onPressed: Estado.atalhosAbertos = !Estado.atalhosAbertos }

    IpcHandler {
        target: "central"
        function alternar(): void { Estado.alternarCentral(Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor.name)) }
        function fechar(): void { Estado.centralAberta = false }
    }
    IpcHandler {
        target: "atalhos"
        function alternar(): void { Estado.atalhosAbertos = !Estado.atalhosAbertos }
    }
    IpcHandler {
        target: "barra"
        function alternar(): void { Estado.barraVisivel = !Estado.barraVisivel }
        function menu(nome: string): void { Estado.menuTela = Hyprland.focusedMonitor.name; Estado.menuAberto = nome }
    }
}
