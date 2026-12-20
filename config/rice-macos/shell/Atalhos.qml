import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

// Ajuda → Atalhos do teclado
PanelWindow {
    id: w
    visible: Estado.atalhosAbertos
    screen: Quickshell.screens.find(s => Hyprland.focusedMonitor && s.name === Hyprland.focusedMonitor.name) || Quickshell.screens[0]
    anchors { top: true; bottom: true; left: true; right: true }
    color: Qt.rgba(0, 0, 0, 0.25)
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "rice-atalhos"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    onVisibleChanged: if (visible) painel.forceActiveFocus()

    readonly property var lista: [
        ["Super + D", "Spotlight (buscar aplicativos)"], ["Super + C", "Central de Controle"],
        ["Alt + Tab", "Alternar janelas (lateral)"], ["Super + T", "Terminal (Kitty)"],
        ["Super + E", "Arquivos"], ["Super + B", "Navegador"],
        ["Super + I", "Configurações"], ["Super + Shift + M", "Espelhar telas (liga/desliga)"],
        ["Super + Q", "Fechar janela"], ["Super + F", "Flutuar / tiling"],
        ["Super + Shift + F", "Tela cheia"], ["Super + M", "Maximizar"],
        ["Super + H", "Minimizar"], ["Super + Shift + H", "Mostrar minimizadas"],
        ["Super + Shift + C", "Centralizar janela"], ["Super + 1…9", "Ir para a mesa"],
        ["Super + Shift + 1…9", "Mover janela para a mesa"], ["Super + setas", "Mover o foco"],
        ["Super + Shift + 4", "Capturar área"], ["Super + Shift + 3", "Capturar tela"],
        ["Super + V", "Área de transferência"], ["Super + W", "Imagem de fundo"],
        ["Super + N", "Não Perturbe"],
        ["Super + S", "Painel completo do Noctalia"], ["Super + ,", "Configurações"],
        ["Super + L", "Bloquear tela"], ["Super + Shift + E", "Sair / reiniciar / desligar"],
        ["Super + /", "Esta janela de atalhos"]
    ]

    MouseArea { anchors.fill: parent; onClicked: Estado.atalhosAbertos = false }
    Rectangle {
        id: painel
        anchors.centerIn: parent
        width: 720; height: grade.implicitHeight + 76
        radius: 16
        color: Tema.fundoPainel
        border.color: Tema.borda; border.width: 1
        focus: true
        Keys.onEscapePressed: Estado.atalhosAbertos = false
        MouseArea { anchors.fill: parent }   // não fecha ao clicar dentro
        Text { id: tit; x: 24; y: 18; text: "Atalhos do teclado"; color: Tema.texto
               font { family: Tema.fonte; pixelSize: 18; weight: Font.Bold } }
        GridLayout {
            id: grade
            anchors { left: parent.left; right: parent.right; top: tit.bottom; margins: 24; topMargin: 14 }
            columns: 2; columnSpacing: 28; rowSpacing: 7
            Repeater {
                model: w.lista
                RowLayout {
                    required property var modelData
                    Layout.fillWidth: true
                    Rectangle {
                        implicitWidth: 138; implicitHeight: 22; radius: 6; color: Tema.fundoCartao
                        border.color: Tema.borda
                        Text { anchors.centerIn: parent; text: modelData[0]; color: Tema.texto
                               font { family: Tema.fonte; pixelSize: 12; weight: Font.DemiBold } }
                    }
                    Text { Layout.fillWidth: true; text: modelData[1]; color: Tema.textoFraco; elide: Text.ElideRight
                           font { family: Tema.fonte; pixelSize: 13 } }
                }
            }
        }
    }
}
