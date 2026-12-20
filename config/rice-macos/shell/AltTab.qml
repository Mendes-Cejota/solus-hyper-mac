import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets

// Alt+Tab lateral estilo Stage Manager: coluna de cards à esquerda
Scope {
    id: at
    property bool aberto: false
    property bool carregando: false
    property bool confirmarPendente: false
    property int  direcaoInicial: 1
    property int  indice: 0
    property var  lista: []

    function norm(a) { return String(a || "").replace(/^0x/, "").toLowerCase() }

    function avancar(d) {
        if (carregando) return
        if (!aberto) { direcaoInicial = d; carregando = true; confirmarPendente = false; procClientes.running = true; return }
        if (at.lista.length > 0) indice = (indice + d + at.lista.length) % at.lista.length
        seguranca.restart()
    }
    function confirmar() {
        if (carregando) { confirmarPendente = true; return }
        if (!aberto) return
        const alvo = at.lista[indice]
        aberto = false              // solta o teclado exclusivo ANTES de focar
        focar(alvo)
    }
    function cancelar() { aberto = false; confirmarPendente = false }
    property var focoPendente: null
    function focar(item) {
        if (!item) return
        focoPendente = item
        timerFoco.restart()
    }
    Timer {
        id: timerFoco
        interval: 180
        onTriggered: {
            const it = at.focoPendente
            if (!it) return
            Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.focus({ window = \"address:0x" + it.endereco + "\" })"])
            at.focoPendente = null
        }
    }

    Process {
        id: procClientes
        command: ["hyprctl", "clients", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                let cs = []
                try { cs = JSON.parse(text) } catch (e) { cs = [] }
                const tls = Hyprland.toplevels.values
                const l = cs.filter(c => c.mapped && !c.hidden && c.workspace && c.workspace.id > 0)
                            .sort((a, b) => a.focusHistoryID - b.focusHistoryID)
                            .map(c => ({
                                endereco: at.norm(c.address),
                                classe: c.class || c.initialClass || "",
                                titulo: c.title || "",
                                mesa: c.workspace.id,
                                toplevel: tls.find(t => at.norm(t.address) === at.norm(c.address)) || null
                            }))
                at.lista = l
                at.carregando = false
                if (l.length === 0) return
                at.indice = l.length > 1 ? (at.direcaoInicial > 0 ? 1 : l.length - 1) : 0
                if (at.confirmarPendente) { at.confirmarPendente = false; at.focar(l[at.indice]); return }  // toque rápido
                at.aberto = true
                seguranca.restart()
            }
        }
    }
    Timer { id: seguranca; interval: 30000; onTriggered: at.cancelar() }   // nunca prende o teclado

    // Atalhos globais (binds do Hyprland → hl.dsp.global("rice:...")), sem abrir processos
    GlobalShortcut { appid: "rice"; name: "alttab-proximo";   onPressed: at.avancar(1) }
    GlobalShortcut { appid: "rice"; name: "alttab-anterior";  onPressed: at.avancar(-1) }
    GlobalShortcut { appid: "rice"; name: "alttab-confirmar"; onPressed: at.confirmar() }
    IpcHandler {
        target: "alttab"
        function proximo(): void { at.avancar(1) }
        function anterior(): void { at.avancar(-1) }
        function confirmar(): void { at.confirmar() }
        function cancelar(): void { at.cancelar() }
    }

    PanelWindow {
        id: janela
        visible: at.aberto
        screen: Quickshell.screens.find(s => Hyprland.focusedMonitor && s.name === Hyprland.focusedMonitor.name) || Quickshell.screens[0]
        anchors { left: true; top: true; bottom: true }
        implicitWidth: 236
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "rice-alttab"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: at.aberto ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        onVisibleChanged: if (visible) teclas.forceActiveFocus()

        Item {
            id: teclas
            anchors.fill: parent
            focus: true
            Keys.onPressed: (e) => {
                if (e.key === Qt.Key_Escape) { at.cancelar(); e.accepted = true }
                else if (e.key === Qt.Key_Backtab || e.key === Qt.Key_Up) { at.avancar(-1); e.accepted = true }
                else if (e.key === Qt.Key_Tab || e.key === Qt.Key_Down) { at.avancar(1); e.accepted = true }
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) { at.confirmar(); e.accepted = true }
            }
            Keys.onReleased: (e) => { if (e.key === Qt.Key_Alt || e.key === Qt.Key_Meta) { at.confirmar(); e.accepted = true } }
            MouseArea { anchors.fill: parent; onClicked: at.cancelar() }
        }

        // Faixa de vidro atrás dos cards
        Rectangle {
            id: faixa
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            width: 204
            height: Math.min(parent.height - 80, colunaCards.contentHeight + 28)
            radius: 18
            color: Qt.rgba(30/255, 34/255, 42/255, 0.55)
            border.color: Tema.borda; border.width: 1

            ListView {
                id: colunaCards
                anchors { fill: parent; topMargin: 14; bottomMargin: 14 }
                model: at.lista
                spacing: 14
                clip: true
                currentIndex: at.indice
                highlightFollowsCurrentItem: false
                onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)
                boundsBehavior: Flickable.StopAtBounds

                delegate: Item {
                    id: d
                    required property var modelData
                    required property int index
                    readonly property bool sel: index === at.indice
                    width: colunaCards.width
                    height: 100 + 18

                    Rectangle {
                        id: cartao
                        width: 160; height: 100
                        anchors.horizontalCenter: parent.horizontalCenter
                        radius: 10
                        color: Qt.rgba(1, 1, 1, 0.05)
                        border.color: d.sel ? Tema.azul : Qt.rgba(1, 1, 1, 0.14)
                        border.width: d.sel ? 2.5 : 1
                        scale: d.sel ? 1.05 : 1.0
                        Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

                        ClippingRectangle {
                            anchors { fill: parent; margins: d.sel ? 2.5 : 1 }
                            radius: 8
                            color: "#242932"
                            ScreencopyView {
                                id: mini
                                anchors.centerIn: parent
                                captureSource: d.modelData.toplevel ? d.modelData.toplevel.wayland : null
                                live: at.aberto
                                constraintSize: Qt.size(parent.width, parent.height)
                            }
                            IconImage {   // sem miniatura: ícone grande
                                anchors.centerIn: parent
                                visible: !mini.hasContent
                                implicitSize: 56
                                source: Tema.iconeApp(d.modelData.classe)
                            }
                        }
                        IconImage {     // ícone do app sobreposto no canto inferior esquerdo
                            implicitSize: 36
                            anchors { left: parent.left; bottom: parent.bottom; leftMargin: -8; bottomMargin: -8 }
                            source: Tema.iconeApp(d.modelData.classe)
                        }
                        MouseArea { anchors.fill: parent; onClicked: { at.cancelar(); at.focar(d.modelData) } }
                    }
                    Text {
                        anchors { top: cartao.bottom; topMargin: 3; horizontalCenter: cartao.horizontalCenter }
                        width: 150
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        text: Tema.nomeApp(d.modelData.classe)
                        color: d.sel ? Tema.texto : Tema.textoFraco
                        font { family: Tema.fonte; pixelSize: 11; weight: d.sel ? Font.DemiBold : Font.Normal }
                    }
                }
            }
        }
    }
}
