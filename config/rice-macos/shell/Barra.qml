import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import Quickshell.Services.SystemTray
import Quickshell.Bluetooth
import QtQuick.Effects

// Menu Bar estilo macOS — uma por monitor
PanelWindow {
    id: barra
    required property var modelData
    screen: modelData
    visible: Estado.barraVisivel
    anchors { top: true; left: true; right: true }
    // Barra flutuante: 6 px do topo, 8 px das laterais; a janela tem uma folga transparente embaixo para a sombra
    margins { top: Tema.margemBarraTopo; left: Tema.margemBarraLado; right: Tema.margemBarraLado }
    implicitHeight: Tema.alturaBarra + Tema.folgaSombra
    exclusiveZone: Tema.alturaBarra
    mask: Region { item: fundoBarra }   // cliques só no retângulo da barra (a folga da sombra não bloqueia nada)
    color: "transparent"
    WlrLayershell.namespace: "rice-bar"
    WlrLayershell.layer: WlrLayer.Top

    Component.onCompleted: Estado.barras = [...Estado.barras, barra]
    Component.onDestruction: Estado.barras = Estado.barras.filter(b => b !== barra)

    // App ativo (só se estiver na mesa focada deste monitor)
    readonly property var janela: Hyprland.activeToplevel
    readonly property bool janelaNaMesa: !!(janela) && !!((!janela.workspace || !Hyprland.focusedWorkspace
                                         || janela.workspace.id === Hyprland.focusedWorkspace.id)
                                         && (janela.wayland || (janela.lastIpcObject && janela.lastIpcObject.class)))
    readonly property string classe: !janelaNaMesa ? ""
        : (janela.wayland && janela.wayland.appId ? janela.wayland.appId
           : (janela.lastIpcObject && janela.lastIpcObject.class ? janela.lastIpcObject.class : ""))
    readonly property string nomeApp: Tema.nomeApp(classe)

    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
    readonly property var saida: Pipewire.defaultAudioSink

    RectangularShadow {
        anchors.fill: fundoBarra
        radius: Tema.raioBarra
        offset.y: 2
        blur: 10
        spread: 0
        color: Qt.rgba(0, 0, 0, 0.26)   // < 0.3: a regra de blur (ignore_alpha 0.3) não borra a sombra
    }
    Rectangle {
        id: fundoBarra
        anchors { top: parent.top; left: parent.left; right: parent.right }
        height: Tema.alturaBarra
        radius: Tema.raioBarra
        color: Tema.fundoBarra
        border { width: 1; color: Tema.bordaBarra }
    }

    // ---------------- Esquerda: Tux, app, menus ----------------
    RowLayout {
        id: esquerda
        anchors { left: parent.left; leftMargin: 6; verticalCenter: fundoBarra.verticalCenter }
        spacing: 1

        // Tux = "menu Apple": clique abre o menu (Configurações, Spotlight…); botão direito = sessão
        ItemBarra {
            id: tituloTux
            texto: Tema.gTux; icone: true; tamanho: 15
            destacado: Estado.menuAberto === "tux" && Estado.menuTela === barra.screen.name
            onClicado: {
                if (destacado) { Estado.fecharMenus(); return }
                Estado.centralAberta = false
                Estado.menuTela = barra.screen.name
                Estado.menuAberto = "tux"
            }
            onEntrou: if (Estado.menuAberto !== "" && Estado.menuTela === barra.screen.name) Estado.menuAberto = "tux"
            onClicadoDireito: Estado.sh("noctalia msg panel-toggle session")
            MenuSuspenso {
                dono: barra
                nome: "tux"
                titulo: tituloTux
                itens: barra.itensMenu("tux")
            }
        }
        Repeater {
            model: [
                { n: "app",         t: barra.nomeApp, b: true },
                { n: "arquivo",     t: "Arquivo" },
                { n: "editar",      t: "Editar" },
                { n: "visualizar",  t: "Visualizar" },
                { n: "ir",          t: "Ir" },
                { n: "janela",      t: "Janela" },
                { n: "ajuda",       t: "Ajuda" }
            ]
            delegate: ItemBarra {
                id: tituloMenu
                required property var modelData
                texto: modelData.t
                negrito: modelData.b === true
                destacado: Estado.menuAberto === modelData.n && Estado.menuTela === barra.screen.name
                onClicado: {
                    if (destacado) { Estado.fecharMenus(); return }
                    Estado.centralAberta = false
                    Estado.menuTela = barra.screen.name
                    Estado.menuAberto = modelData.n
                }
                onEntrou: if (Estado.menuAberto !== "" && Estado.menuTela === barra.screen.name) Estado.menuAberto = modelData.n

                MenuSuspenso {
                    dono: barra
                    nome: tituloMenu.modelData.n
                    titulo: tituloMenu
                    itens: barra.itensMenu(tituloMenu.modelData.n)
                }
            }
        }
    }

    function itensMenu(n) {
        const app = barra.nomeApp
        const temJanela = barra.classe !== ""
        switch (n) {
        case "tux": return [
            { t: "Sobre este computador", a: ["relatorio"] },
            { sep: true },
            { t: "Configurações…", a: ["configuracoes"], k: "Super I" },
            { t: "Buscar aplicativos (Spotlight)", fn: () => Estado.sh("noctalia msg panel-toggle launcher"), k: "Super D" },
            { t: "Barra, dock e Noctalia…", fn: () => Estado.sh("noctalia msg settings-toggle"), k: "Super ," },
            { t: "Imagem de Fundo…", fn: () => Estado.sh("noctalia msg panel-toggle wallpaper"), k: "Super W" },
            { t: "Telas…", a: ["configuracoes", "telas"] },
            { sep: true },
            { t: "Bloquear tela", fn: () => Estado.sh("noctalia msg session lock"), k: "Super L" },
            { t: "Sair / Reiniciar / Desligar…", fn: () => Estado.sh("noctalia msg panel-toggle session"), k: "Super ⇧ E" } ]
        case "app": return [
            { t: "Sobre este rice", a: ["relatorio"] },
            { sep: true },
            { t: "Configurações…", a: ["configuracoes"], k: "Super I" },
            { t: "Barra, dock e Noctalia…", fn: () => Estado.sh("noctalia msg settings-toggle"), k: "Super ," },
            { t: "Imagem de Fundo…", fn: () => Estado.sh("noctalia msg panel-toggle wallpaper"), k: "Super W" },
            { sep: true },
            { t: "Bloquear tela", fn: () => Estado.sh("noctalia msg session lock"), k: "Super L" },
            { t: "Encerrar " + app, a: ["fechar"], k: "Super Q", off: !temJanela } ]
        case "arquivo": return [
            { t: temJanela ? "Nova janela do " + app : "Nova janela", a: ["nova-janela"] },
            { t: "Novo terminal", a: ["novo-terminal"], k: "Super T" },
            { t: "Abrir pasta pessoal", a: ["pasta-pessoal"], k: "Super E" },
            { sep: true },
            { t: "Fechar janela", a: ["fechar"], k: "Super Q", off: !temJanela } ]
        case "editar": return [
            { t: "Desfazer", a: ["desfazer"], k: "Ctrl Z" },
            { t: "Refazer", a: ["refazer"], k: "Ctrl ⇧ Z" },
            { sep: true },
            { t: "Recortar", a: ["recortar"], k: "Ctrl X" },
            { t: "Copiar", a: ["copiar"], k: "Ctrl C" },
            { t: "Colar", a: ["colar"], k: "Ctrl V" },
            { t: "Selecionar tudo", a: ["selecionar-tudo"], k: "Ctrl A" },
            { sep: true },
            { t: "Histórico da área de transferência", a: ["historico"], k: "Super V" },
            { t: "Emoji e símbolos", a: ["emoji"] } ]
        case "visualizar": return [
            { t: "Tela cheia", a: ["tela-cheia"], k: "Super ⇧ F", off: !temJanela },
            { t: "Maximizar", a: ["maximizar"], k: "Super M", off: !temJanela },
            { t: "Alternar flutuante", a: ["flutuar"], k: "Super F", off: !temJanela },
            { t: "Fixar em todas as mesas", a: ["fixar"], off: !temJanela },
            { sep: true },
            { t: Estado.barraVisivel ? "Ocultar barra de menus" : "Mostrar barra de menus", fn: () => Estado.barraVisivel = !Estado.barraVisivel } ]
        case "ir": return [
            { t: "Pasta pessoal", a: ["ir", "home"], k: "Super E" },
            { t: "Área de Trabalho", a: ["ir", "DESKTOP"] },
            { t: "Documentos", a: ["ir", "DOCUMENTS"] },
            { t: "Downloads", a: ["ir", "DOWNLOAD"] },
            { t: "Imagens", a: ["ir", "PICTURES"] },
            { t: "Músicas", a: ["ir", "MUSIC"] },
            { t: "Vídeos", a: ["ir", "VIDEOS"] },
            { sep: true },
            { t: "Lixeira", a: ["ir", "lixeira"] } ]
        case "janela": return [
            { ws: true },
            { sep: true },
            { t: "Centralizar", a: ["centralizar"], k: "Super ⇧ C", off: !temJanela },
            { t: "Minimizar", a: ["minimizar"], k: "Super H", off: !temJanela },
            { t: "Mostrar minimizadas", a: ["minimizadas"], k: "Super ⇧ H" } ]
        case "ajuda": return [
            { t: "Atalhos do teclado", a: ["atalhos"], k: "Super /" },
            { t: "Relatório do rice", a: ["relatorio"] } ]
        }
        return []
    }

    // ---------------- Centro: mesas (workspaces) com números ----------------
    // Cada monitor mostra só as próprias mesas (regras de monitors.lua):
    // HDMI-A-1 → 7 ; DP-2 (e qualquer outra saída) → 1 2 3 4 5 6 8 9
    readonly property var idsMesas: barra.screen.name === "HDMI-A-1" ? [7] : [1, 2, 3, 4, 5, 6, 8, 9]
    Row {
        anchors.centerIn: fundoBarra
        spacing: 2
        Repeater {
            model: barra.idsMesas
            delegate: Item {
                id: mesa
                required property int modelData
                readonly property var ws: Hyprland.workspaces.values.find(w => w.id === mesa.modelData) || null
                readonly property bool ativa: !!ws && ws.active
                readonly property bool ocupada: !!ws && ws.toplevels.values.length > 0
                anchors.verticalCenter: parent.verticalCenter
                width: 20; height: 17
                Rectangle {
                    anchors.fill: parent
                    radius: 5
                    color: mesa.ativa ? Tema.azul : (area.containsMouse ? Tema.fundoHover : "transparent")
                    Behavior on color { ColorAnimation { duration: 150 } }
                }
                Text {
                    anchors.centerIn: parent
                    text: mesa.modelData
                    font.family: Tema.fonte
                    font.pixelSize: 11
                    font.weight: (mesa.ativa || mesa.ocupada) ? Font.DemiBold : Font.Normal
                    color: mesa.ativa ? "#FFFFFF" : (mesa.ocupada ? "#FFFFFF" : Qt.rgba(1, 1, 1, 0.32))
                }
                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: Estado.sh("hyprctl dispatch 'hl.dsp.focus({ workspace = " + mesa.modelData + " })'")
                }
            }
        }
    }

    // ---------------- Direita: status, busca, Central, relógio ----------------
    RowLayout {
        anchors { right: parent.right; rightMargin: 6; verticalCenter: fundoBarra.verticalCenter }
        spacing: 2

        Repeater {
            model: SystemTray.items
            delegate: Item {
                required property var modelData
                implicitWidth: 24; implicitHeight: Tema.alturaBarra
                IconImage { anchors.centerIn: parent; implicitSize: 14; source: modelData.icon }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: (m) => {
                        if (m.button === Qt.LeftButton && !modelData.onlyMenu) modelData.activate()
                        else if (modelData.hasMenu) modelData.display(barra, parent.mapToItem(null, 0, 0).x, Tema.alturaBarra)
                    }
                }
            }
        }
        ItemBarra {   // Rede
            icone: true
            texto: Sistema.redeTipo === "wifi" ? Tema.gWifi : (Sistema.redeTipo === "ethernet" ? Tema.gCabo : Tema.gWifiOff)
            dica: Sistema.redeNome || "Desconectado"
            onClicado: Estado.alternarCentral(barra.screen)
        }
        ItemBarra {   // Bluetooth
            readonly property var ad: Bluetooth.defaultAdapter
            visible: ad !== null
            icone: true
            texto: !ad || !ad.enabled ? Tema.gBtOff : Tema.gBt
            onClicado: if (ad) ad.enabled = !ad.enabled
        }
        ItemBarra {   // Bateria (notebook) ou bateria do periférico
            readonly property var bat: UPower.displayDevice.isPresent ? UPower.displayDevice
                                        : UPower.devices.values.find(d => d.isPresent && d.percentage > 0 && d.type !== 2)
            visible: bat !== undefined && bat !== null
            icone: true
            texto: (UPower.displayDevice.isPresent ? Tema.gBateria : Tema.gMouse) + " " + (bat ? Math.round(bat.percentage * 100) + "%" : "")
            tamanho: 13
        }
        ItemBarra {   // Volume
            icone: true
            readonly property real vol: barra.saida && barra.saida.audio ? barra.saida.audio.volume : 0
            readonly property bool mudo: barra.saida && barra.saida.audio ? barra.saida.audio.muted : false
            texto: mudo || vol === 0 ? Tema.gVolMudo : (vol < 0.34 ? Tema.gVolBaixo : (vol < 0.67 ? Tema.gVolMedio : Tema.gVolAlto))
            onClicado: if (barra.saida && barra.saida.audio) barra.saida.audio.muted = !barra.saida.audio.muted
            onRolou: (d) => { if (barra.saida && barra.saida.audio) barra.saida.audio.volume = Math.max(0, Math.min(1, vol + d * 0.05)) }
        }
        ItemBarra {   // Busca (Spotlight)
            icone: true; texto: Tema.gBusca; tamanho: 14
            onClicado: Estado.sh("noctalia msg panel-toggle launcher")
        }
        ItemBarra {   // Botão da Central de Controle (dois toggles)
            id: botaoCentral
            destacado: Estado.centralAberta && Estado.centralTela === barra.screen
            implicitWidth: 30
            onClicado: Estado.alternarCentral(barra.screen)
            Column {
                anchors.centerIn: parent
                spacing: 2.5
                Repeater {
                    model: [false, true]
                    Rectangle {
                        required property bool modelData
                        width: 14; height: 6; radius: 3
                        color: "transparent"; border.color: Tema.texto; border.width: 1.3
                        Rectangle { width: 4.5; height: 4.5; radius: 2.25; color: Tema.texto
                                    anchors.verticalCenter: parent.verticalCenter
                                    x: modelData ? parent.width - width - 1 : 1 }
                    }
                }
            }
        }
        ItemBarra {   // Relógio "Sáb 19 Dez  17:39"
            SystemClock { id: relogio; precision: SystemClock.Minutes }
            function cap(s) { return s.charAt(0).toUpperCase() + s.slice(1).replace(".", "") }
            readonly property var loc: Qt.locale("pt_BR")
            texto: cap(relogio.date.toLocaleString(loc, "ddd")) + " " + relogio.date.toLocaleString(loc, "d") + " "
                   + cap(relogio.date.toLocaleString(loc, "MMM")) + "  " + relogio.date.toLocaleString(loc, "HH:mm")
            negrito: false
            onClicado: Estado.sh("noctalia msg panel-toggle control-center calendar")
        }
    }
}
