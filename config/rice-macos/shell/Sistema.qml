pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Estado do sistema lido por comandos (atualizado periodicamente)
Singleton {
    id: s
    property string redeTipo: ""        // "wifi" | "ethernet" | ""
    property string redeNome: ""
    property bool   wifiHw: false
    property bool   wifiLigado: false
    property bool   naoPerturbe: false
    property bool   espelhado: false
    property int    brilho: 50
    property bool   brilhoLido: false

    function atualizar() { procRede.running = true; procDnd.running = true; procEsp.running = true }
    function lerBrilho() { procBrilhoGet.running = true }
    function definirBrilho(v) { brilho = v; debounce.restart() }
    function alternarWifi() {
        Quickshell.execDetached(["nmcli", "radio", "wifi", wifiLigado ? "off" : "on"])
        wifiLigado = !wifiLigado; atrasado.restart()
    }
    function alternarDnd() { naoPerturbe = !naoPerturbe; Estado.acao("dnd"); atrasado.restart() }
    function alternarEspelho() { espelhado = !espelhado; Estado.acao("espelhar"); atrasado.restart(); atrasadoLongo.restart() }

    Timer { interval: 5000; running: true; repeat: true; triggeredOnStart: true; onTriggered: s.atualizar() }
    Timer { id: atrasado; interval: 900; onTriggered: s.atualizar() }
    Timer { id: atrasadoLongo; interval: 4500; onTriggered: s.atualizar() }   // desligar o espelho leva ~3 s (reload)
    Timer { id: debounce; interval: 350
            onTriggered: Quickshell.execDetached([Quickshell.env("HOME") + "/.config/rice-macos/bin/rice-brilho", "set", String(s.brilho)]) }

    Process {
        id: procRede
        command: ["sh", "-c", "nmcli -t -f DEVICE,TYPE,STATE,CONNECTION dev; echo '#'; nmcli -t radio wifi; echo '#'; nmcli -t -f WIFI-HW radio 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: {
                const partes = text.split("#")
                let tipo = "", nome = ""
                for (const l of partes[0].trim().split("\n")) {
                    const c = l.split(":")
                    if (c[2] === "connected" && (c[1] === "wifi" || c[1] === "ethernet")) {
                        if (!tipo || c[1] === "wifi") { tipo = c[1]; nome = c.slice(3).join(":") }
                    }
                }
                s.redeTipo = tipo; s.redeNome = nome
                s.wifiLigado = (partes[1] || "").trim() === "enabled" || (partes[1] || "").trim() === "habilitado"
                const hw = (partes[2] || "").trim()
                s.wifiHw = hw !== "" && hw !== "missing" && hw !== "ausente"
            }
        }
    }
    Process {
        id: procDnd
        command: ["noctalia", "msg", "notification-dnd-status"]
        stdout: StdioCollector { onStreamFinished: s.naoPerturbe = /on|true|enabled|ativ/i.test(text) && !/off|false|disabled/i.test(text) }
    }
    Process {
        id: procEsp
        command: [Quickshell.env("HOME") + "/.local/bin/rice-espelhar-telas", "status"]   // estado real (hyprctl)
        stdout: StdioCollector { onStreamFinished: s.espelhado = text.trim() === "1" }
    }
    Process {
        id: procBrilhoGet
        command: [Quickshell.env("HOME") + "/.config/rice-macos/bin/rice-brilho", "get"]
        stdout: StdioCollector { onStreamFinished: { const v = parseInt(text); if (!isNaN(v)) { s.brilho = v; s.brilhoLido = true } } }
    }
}
