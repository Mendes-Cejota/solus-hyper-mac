pragma Singleton
import QtQuick
import Quickshell

// Paleta Colloid Nord + azul Apple
Singleton {
    readonly property int    alturaBarra: 26          // barra flutuante (vidro)
    readonly property int    margemBarraTopo: 6
    readonly property int    margemBarraLado: 8
    readonly property int    raioBarra: 10
    readonly property int    folgaSombra: 10          // área transparente abaixo da barra para a sombra
    readonly property color  fundoBarra:   Qt.rgba(26/255, 30/255, 38/255, 0.58)
    readonly property color  fundoPainel:  Qt.rgba(30/255, 34/255, 42/255, 0.75)
    readonly property color  fundoMenu:    Qt.rgba(30/255, 34/255, 42/255, 0.80)
    readonly property color  fundoCartao:  Qt.rgba(1, 1, 1, 0.07)
    readonly property color  fundoHover:   Qt.rgba(1, 1, 1, 0.10)
    readonly property color  borda:        Qt.rgba(1, 1, 1, 0.10)
    readonly property color  bordaBarra:   Qt.rgba(1, 1, 1, 0.08)
    readonly property color  azul:         "#0A84FF"
    readonly property color  azulSec:      "#5E81AC"
    readonly property color  texto:        "#E5E9F0"
    readonly property color  textoFraco:   "#A3ABBA"
    readonly property color  textoApagado: "#6B7385"
    readonly property color  inativo:      Qt.rgba(1, 1, 1, 0.14)
    readonly property string fonte:  "Inter"
    readonly property string icones: "JetBrainsMono Nerd Font"

    function g(cp) { return String.fromCodePoint(cp) }   // glifo Nerd Font
    readonly property string gTux:       g(0xF31A)   // nf-linux-tux
    readonly property string gEngrenagem: g(0xF0493)  // nf-md-cog
    readonly property string gCabo:      g(0xF0200)
    readonly property string gWifi:      g(0xF05A9)
    readonly property string gWifiOff:   g(0xF05AA)
    readonly property string gBt:        g(0xF00AF)
    readonly property string gBtOff:     g(0xF00B2)
    readonly property string gBtCon:     g(0xF00B1)
    readonly property string gVolAlto:   g(0xF057E)
    readonly property string gVolMedio:  g(0xF0580)
    readonly property string gVolBaixo:  g(0xF057F)
    readonly property string gVolMudo:   g(0xF075F)
    readonly property string gBateria:   g(0xF0079)
    readonly property string gMouse:     g(0xF037D)
    readonly property string gBusca:     g(0xF0349)
    readonly property string gLua:       g(0xF0594)
    readonly property string gMonitor:   g(0xF0379)
    readonly property string gSol:       g(0xF00E0)
    readonly property string gAnterior:  g(0xF04AE)
    readonly property string gTocar:     g(0xF040A)
    readonly property string gPausar:    g(0xF03E4)
    readonly property string gProximo:   g(0xF04AD)
    readonly property string gMusica:    g(0xF075A)
    readonly property string gCheck:     g(0xF012C)

    // Nome curto do app (estilo macOS) a partir da classe da janela
    readonly property var nomesApps: ({
        "kitty": "Kitty", "org.gnome.Nautilus": "Arquivos", "nautilus": "Arquivos",
        "firefox": "Firefox", "code-oss": "Code", "code": "Code", "discord": "Discord",
        "Spotify": "Spotify", "spotify": "Spotify", "dev.noctalia.Noctalia": "Configurações",
        "org.gnome.TextEditor": "Editor de Texto", "org.gnome.Calculator": "Calculadora",
        "org.pulseaudio.pavucontrol": "Volume", "pavucontrol": "Volume",
        "org.gnome.Settings": "Configurações", "nwg-displays": "Telas", "rice-atalhos": "Ajuda"
    })
    function nomeApp(classe) {
        if (!classe) return "Área de Trabalho"
        if (nomesApps[classe] !== undefined) return nomesApps[classe]
        const e = DesktopEntries.heuristicLookup(classe)
        if (e && e.name && e.name.length <= 16) return e.name
        let n = classe.split(".").pop().replace(/[-_]/g, " ")
        return n.charAt(0).toUpperCase() + n.slice(1)
    }
    function iconeApp(classe) {
        const e = classe ? DesktopEntries.heuristicLookup(classe) : null
        return Quickshell.iconPath(e && e.icon ? e.icon : (classe || ""), "application-x-executable")
    }
}
