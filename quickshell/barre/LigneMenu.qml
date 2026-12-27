// Ligne cliquable d'un menu : icône + texte
import QtQuick

Rectangle {
    id: ligne
    property string icone: ""
    property string texte: ""
    property color couleur: Theme.texte
    property bool gras: false
    property bool choisie: false            // sélection au clavier
    signal clique()

    width: parent ? parent.width : 0
    height: 34
    radius: 6
    color: (zone.containsMouse && enabled) || choisie ? Theme.survol : "transparent"

    Icone { id: image; nom: ligne.icone; couleur: ligne.couleur; x: 8; anchors.verticalCenter: parent.verticalCenter }
    Text {
        anchors { left: image.right; leftMargin: 10; right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
        text: ligne.texte
        color: ligne.couleur
        elide: Text.ElideRight
        font.family: Theme.police
        font.pixelSize: Theme.taille
        font.bold: ligne.gras
    }
    MouseArea {
        id: zone
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: ligne.clique()
    }
}
