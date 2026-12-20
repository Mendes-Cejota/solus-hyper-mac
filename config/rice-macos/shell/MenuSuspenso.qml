import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland

// Dropdown escuro translúcido (blur via layerrule blur_popups da barra)
PopupWindow {
    id: menu
    required property var dono           // PanelWindow (barra) dona do menu
    required property string nome
    required property Item titulo        // item do título na barra
    property var itens: []               // [{t, a:[...], k, sep, ws}]

    readonly property bool aberto: Estado.menuAberto === nome && Estado.menuTela === dono.screen.name
    visible: aberto
    anchor.window: dono
    anchor.rect.x: titulo.mapToItem(null, 0, 0).x - 4
    anchor.rect.y: Tema.alturaBarra + 4   // logo abaixo da barra flutuante
    implicitWidth: Math.max(230, col.implicitWidth + 12)
    implicitHeight: col.implicitHeight + 12
    color: "transparent"

    HyprlandFocusGrab {
        active: menu.aberto
        windows: [menu, ...Estado.barras]
        onCleared: Estado.fecharMenus()
    }

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: Tema.fundoMenu
        border.color: Tema.borda
        border.width: 1
        focus: true
        Keys.onEscapePressed: Estado.fecharMenus()

        ColumnLayout {
            id: col
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 6 }
            spacing: 0

            Repeater {
                model: menu.itens
                delegate: Loader {
                    required property var modelData
                    Layout.fillWidth: true
                    sourceComponent: modelData.sep ? separador : (modelData.ws ? linhaWs : entrada)

                    Component {
                        id: separador
                        Item { implicitHeight: 9
                            Rectangle { anchors.centerIn: parent; width: parent.width - 12; height: 1; color: Tema.borda } }
                    }
                    Component {
                        id: entrada
                        Rectangle {
                            implicitHeight: 24
                            implicitWidth: rotulo.implicitWidth + atalho.implicitWidth + 48
                            radius: 5
                            color: ma.containsMouse && !modelData.off ? Tema.azul : "transparent"
                            Text {
                                id: rotulo
                                anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
                                text: modelData.t
                                font { family: Tema.fonte; pixelSize: 13 }
                                color: modelData.off ? Tema.textoApagado : (ma.containsMouse ? "white" : Tema.texto)
                            }
                            Text {
                                id: atalho
                                anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                                text: modelData.k || ""
                                font { family: Tema.fonte; pixelSize: 12 }
                                color: ma.containsMouse ? Qt.rgba(1,1,1,0.8) : Tema.textoFraco
                            }
                            MouseArea {
                                id: ma
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: {
                                    if (modelData.off) return
                                    Estado.fecharMenus()
                                    if (modelData.fn) modelData.fn(); else Estado.acao(...modelData.a)
                                }
                            }
                        }
                    }
                    Component {
                        id: linhaWs   // "Mover para a mesa" 1..9
                        ColumnLayout {
                            spacing: 4
                            Text { Layout.leftMargin: 10; Layout.topMargin: 2; text: "Mover para a mesa"
                                   font { family: Tema.fonte; pixelSize: 12 } color: Tema.textoFraco }
                            Row {
                                Layout.leftMargin: 8; Layout.bottomMargin: 4
                                spacing: 4
                                Repeater {
                                    model: 9
                                    Rectangle {
                                        required property int index
                                        width: 22; height: 22; radius: 6
                                        color: wsMa.containsMouse ? Tema.azul : Tema.fundoCartao
                                        Text { anchors.centerIn: parent; text: index + 1; color: Tema.texto
                                               font { family: Tema.fonte; pixelSize: 12; weight: Font.Medium } }
                                        MouseArea { id: wsMa; anchors.fill: parent; hoverEnabled: true
                                            onClicked: { Estado.fecharMenus(); Estado.acao("mover", String(index + 1)) } }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
