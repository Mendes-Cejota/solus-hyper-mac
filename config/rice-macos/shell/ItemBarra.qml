import QtQuick

// Item clicável da barra (texto ou glifo) com realce estilo macOS
Item {
    id: item
    property string texto: ""
    property bool icone: false
    property bool negrito: false
    property bool destacado: false
    property int tamanho: icone ? 14 : 13   // 13 px ≈ 10 pt
    property string dica: ""
    signal clicado()
    signal clicadoDireito()
    signal entrou()
    signal rolou(int delta)

    implicitWidth: Math.max(rotulo.implicitWidth + (icone ? 10 : 14), 22)
    implicitHeight: Tema.alturaBarra

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: 3; anchors.bottomMargin: 3
        anchors.leftMargin: 0
        radius: 6
        color: item.destacado ? Qt.rgba(1, 1, 1, 0.18) : (ma.containsMouse ? Qt.rgba(1, 1, 1, 0.08) : "transparent")
    }
    Text {
        id: rotulo
        anchors.centerIn: parent
        text: item.texto
        color: Tema.texto
        font.family: item.icone ? Tema.icones : Tema.fonte
        font.pixelSize: item.tamanho
        font.weight: item.negrito ? Font.Bold : Font.Medium
    }
    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: (m) => m.button === Qt.RightButton ? item.clicadoDireito() : item.clicado()
        onEntered: item.entrou()
        onWheel: (w) => item.rolou(w.angleDelta.y > 0 ? 1 : -1)
    }
}
