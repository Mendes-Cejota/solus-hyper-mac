import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
import Quickshell.Bluetooth

PanelWindow {
    id: cc
    screen: Estado.centralTela
    visible: Estado.centralAberta && Estado.centralTela !== null
    anchors { top: true; right: true }
    margins { top: Tema.margemBarraTopo + Tema.alturaBarra + 6; right: Tema.margemBarraLado }   // abaixo da barra flutuante
    implicitWidth: 300
    implicitHeight: conteudo.implicitHeight + 24
    color: "transparent"
    exclusionMode: ExclusionMode.Normal
    WlrLayershell.namespace: "rice-cc"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    onVisibleChanged: if (visible) { Sistema.atualizar(); Sistema.lerBrilho(); foco.forceActiveFocus() }

    HyprlandFocusGrab {
        active: cc.visible
        windows: [cc, ...Estado.barras]
        onCleared: Estado.centralAberta = false
    }

    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
    readonly property var audio: Pipewire.defaultAudioSink ? Pipewire.defaultAudioSink.audio : null
    readonly property var ad: Bluetooth.defaultAdapter
    readonly property var player: {
        const ps = Mpris.players.values
        return ps.find(p => p.isPlaying) || ps.find(p => p.canControl) || ps[0] || null
    }

    Rectangle {
        id: foco
        anchors.fill: parent
        radius: 14
        color: Tema.fundoPainel
        border.color: Tema.borda
        border.width: 1
        focus: true
        Keys.onEscapePressed: Estado.centralAberta = false

        ColumnLayout {
            id: conteudo
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
            spacing: 10

            // ---- Grade 2x2 de toggles
            GridLayout {
                Layout.fillWidth: true
                columns: 2; rowSpacing: 8; columnSpacing: 8

                Toggle {
                    glifo: Sistema.redeTipo === "ethernet" && !Sistema.wifiHw ? Tema.gCabo : Tema.gWifi
                    titulo: Sistema.wifiHw ? "Wi-Fi" : "Rede"
                    ativo: Sistema.wifiHw ? Sistema.wifiLigado : Sistema.redeTipo !== ""
                    subtitulo: Sistema.redeTipo === "wifi" ? Sistema.redeNome
                             : (!Sistema.wifiHw ? (Sistema.redeTipo === "ethernet" ? "Conectado" : "Desconectado")
                             : (Sistema.wifiLigado ? "Ativado" : "Desativado"))
                    onAlternado: if (Sistema.wifiHw) Sistema.alternarWifi(); else Estado.sh("noctalia msg panel-toggle control-center network")
                }
                Toggle {
                    glifo: cc.ad && cc.ad.enabled ? Tema.gBt : Tema.gBtOff
                    titulo: "Bluetooth"
                    ativo: cc.ad !== null && cc.ad.enabled
                    subtitulo: cc.ad === null ? "Indisponível" : (cc.ad.enabled ? "Ativado" : "Desativado")
                    onAlternado: if (cc.ad) cc.ad.enabled = !cc.ad.enabled
                }
                Toggle {
                    glifo: Tema.gLua
                    titulo: "Modo Foco"
                    ativo: Sistema.naoPerturbe
                    subtitulo: Sistema.naoPerturbe ? "Não Perturbe" : "Desativado"
                    onAlternado: Sistema.alternarDnd()
                }
                Toggle {
                    glifo: Tema.gMonitor
                    titulo: "Telas"
                    ativo: Sistema.espelhado
                    subtitulo: Sistema.espelhado ? "Espelhando" : "Espelhar"
                    onAlternado: Sistema.alternarEspelho()
                }
            }

            // ---- Sliders
            Cartao {
                Layout.fillWidth: true
                titulo: "Tela"
                Deslizador {
                    Layout.fillWidth: true
                    glifo: Tema.gSol
                    valor: Sistema.brilho / 100
                    onMovido: (v) => Sistema.definirBrilho(Math.round(v * 100))
                }
            }
            Cartao {
                Layout.fillWidth: true
                titulo: "Som"
                Deslizador {
                    Layout.fillWidth: true
                    glifo: !cc.audio || cc.audio.muted || cc.audio.volume === 0 ? Tema.gVolMudo : Tema.gVolAlto
                    valor: cc.audio ? Math.min(1, cc.audio.volume) : 0
                    onMovido: (v) => { if (cc.audio) { cc.audio.muted = false; cc.audio.volume = v } }
                }
            }

            // ---- Mídia (MPRIS)
            Cartao {
                Layout.fillWidth: true
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10
                    ClippingRectangle {
                        implicitWidth: 46; implicitHeight: 46; radius: 8
                        color: Tema.fundoHover
                        Image {
                            anchors.fill: parent
                            source: cc.player && cc.player.trackArtUrl ? cc.player.trackArtUrl : ""
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            visible: status === Image.Ready
                        }
                        Text { anchors.centerIn: parent; visible: !cc.player || !cc.player.trackArtUrl
                               text: Tema.gMusica; font { family: Tema.icones; pixelSize: 20 } color: Tema.textoFraco }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1
                        Text { Layout.fillWidth: true; elide: Text.ElideRight
                               text: cc.player && cc.player.trackTitle ? cc.player.trackTitle : "Nada tocando"
                               font { family: Tema.fonte; pixelSize: 13; weight: Font.DemiBold } color: Tema.texto }
                        Text { Layout.fillWidth: true; elide: Text.ElideRight
                               text: cc.player ? (cc.player.trackArtist || cc.player.identity || "") : "Abra o Spotify ou outro player"
                               font { family: Tema.fonte; pixelSize: 11 } color: Tema.textoFraco }
                    }
                    Repeater {
                        model: [
                            { g: Tema.gAnterior, f: () => cc.player && cc.player.previous(), ok: cc.player && cc.player.canGoPrevious },
                            { g: cc.player && cc.player.isPlaying ? Tema.gPausar : Tema.gTocar,
                              f: () => cc.player && cc.player.togglePlaying(), ok: cc.player && cc.player.canTogglePlaying },
                            { g: Tema.gProximo, f: () => cc.player && cc.player.next(), ok: cc.player && cc.player.canGoNext }
                        ]
                        delegate: Rectangle {
                            required property var modelData
                            implicitWidth: 26; implicitHeight: 26; radius: 13
                            color: bMa.containsMouse && modelData.ok ? Tema.fundoHover : "transparent"
                            Text { anchors.centerIn: parent; text: modelData.g
                                   font { family: Tema.icones; pixelSize: 17 }
                                   color: modelData.ok ? Tema.texto : Tema.textoApagado }
                            MouseArea { id: bMa; anchors.fill: parent; hoverEnabled: true; onClicked: if (modelData.ok) modelData.f() }
                        }
                    }
                }
            }

            // ---- Configurações (engrenagem) — abre o app de Configurações (SUPER+I)
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 38
                radius: 10
                color: cfgMa.containsMouse ? Qt.rgba(1, 1, 1, 0.11) : Tema.fundoCartao
                RowLayout {
                    anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                    spacing: 10
                    Text { text: Tema.gEngrenagem; font { family: Tema.icones; pixelSize: 16 } color: Tema.texto }
                    Text { Layout.fillWidth: true; text: "Configurações…"
                           font { family: Tema.fonte; pixelSize: 13; weight: Font.DemiBold } color: Tema.texto }
                    Text { text: "Super I"; font { family: Tema.fonte; pixelSize: 11 } color: Tema.textoFraco }
                }
                MouseArea {
                    id: cfgMa; anchors.fill: parent; hoverEnabled: true
                    onClicked: { Estado.centralAberta = false; Estado.acao("configuracoes") }
                }
            }
        }
    }

    // ---------- componentes internos ----------
    component Cartao: Rectangle {
        default property alias conteudoCartao: corpo.data
        property string titulo: ""
        implicitHeight: corpo.implicitHeight + 20
        radius: 12
        color: Tema.fundoCartao
        border.color: Tema.borda; border.width: 1
        ColumnLayout {
            id: corpo
            anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; margins: 10 }
            spacing: 7
            Text { visible: titulo !== ""; text: titulo; color: Tema.texto
                   font { family: Tema.fonte; pixelSize: 12; weight: Font.DemiBold } }
        }
    }

    component Toggle: Rectangle {
        id: t
        property string glifo; property string titulo; property string subtitulo; property bool ativo
        signal alternado()
        Layout.fillWidth: true
        Layout.preferredWidth: 1
        implicitHeight: 52
        radius: 12
        color: tMa.containsMouse ? Qt.rgba(1, 1, 1, 0.11) : Tema.fundoCartao
        border.color: Tema.borda; border.width: 1
        RowLayout {
            anchors { fill: parent; leftMargin: 8; rightMargin: 6 }
            spacing: 8
            Rectangle {
                implicitWidth: 30; implicitHeight: 30; radius: 15
                color: t.ativo ? Tema.azul : Tema.inativo
                Behavior on color { ColorAnimation { duration: 150 } }
                Text { anchors.centerIn: parent; text: t.glifo; color: "white"; font { family: Tema.icones; pixelSize: 15 } }
            }
            ColumnLayout {
                Layout.fillWidth: true; spacing: 0
                Text { Layout.fillWidth: true; elide: Text.ElideRight; text: t.titulo; color: Tema.texto
                       font { family: Tema.fonte; pixelSize: 12; weight: Font.DemiBold } }
                Text { Layout.fillWidth: true; elide: Text.ElideRight; text: t.subtitulo; color: Tema.textoFraco
                       font { family: Tema.fonte; pixelSize: 11 } }
            }
        }
        MouseArea { id: tMa; anchors.fill: parent; hoverEnabled: true; onClicked: t.alternado() }
    }

    component Deslizador: Item {
        id: d
        property real valor: 0
        property string glifo
        signal movido(real v)
        implicitHeight: 24
        Rectangle {
            id: trilho
            anchors.fill: parent
            radius: height / 2
            color: Qt.rgba(1, 1, 1, 0.12)
            Rectangle {
                height: parent.height; radius: parent.radius
                width: Math.max(height, parent.width * Math.max(0, Math.min(1, d.valor)))
                color: "#E5E9F0"
            }
            Text { anchors { left: parent.left; leftMargin: 6; verticalCenter: parent.verticalCenter }
                   text: d.glifo; font { family: Tema.icones; pixelSize: 14 }
                   color: d.valor > 0.08 ? "#1E222A" : Tema.texto }
        }
        MouseArea {
            anchors.fill: parent
            function definir(x) { d.movido(Math.max(0, Math.min(1, x / width))) }
            onPressed: (m) => definir(m.x)
            onPositionChanged: (m) => { if (pressed) definir(m.x) }
            onWheel: (w) => d.movido(Math.max(0, Math.min(1, d.valor + (w.angleDelta.y > 0 ? 0.05 : -0.05))))
        }
    }
}
