// Bouton carré avec icône (menu des applications, power)
import QtQuick

Rectangle {
    id: bouton
    property string icone: ""
    property color couleur: Theme.texte
    signal clique()

    implicitWidth: 28
    implicitHeight: 22
    radius: 6
    color: zone.containsMouse ? Theme.survol : "transparent"

    Icone { anchors.centerIn: parent; nom: bouton.icone; couleur: bouton.couleur }

    MouseArea {
        id: zone
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: bouton.clique()
    }
}
