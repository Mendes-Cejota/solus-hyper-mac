pragma Singleton
import QtQuick
import Quickshell

// Estado compartilhado entre barras (uma por monitor) e painéis
Singleton {
    property string menuAberto: ""        // "arquivo", "editar", ...
    property string menuTela: ""          // monitor onde o menu está aberto
    property bool   centralAberta: false
    property var    centralTela: null     // ShellScreen
    property bool   atalhosAbertos: false
    property bool   barraVisivel: true
    property var    barras: []            // janelas das barras (para os focus grabs)

    function acao(...args) {
        Quickshell.execDetached([Quickshell.env("HOME") + "/.config/rice-macos/bin/rice-acao", ...args])
    }
    function sh(cmd) { Quickshell.execDetached(["sh", "-c", cmd]) }
    function fecharMenus() { menuAberto = "" }
    function alternarCentral(tela) {
        menuAberto = ""
        if (centralAberta && centralTela === tela) { centralAberta = false; return }
        centralTela = tela
        centralAberta = true
    }
}
