// Ligne de menu avec une valeur et des boutons − / + (molette possible)
import QtQuick

Item {
    id: reglage
    property string texte: ""
    property string valeur: ""
    signal changer(int sens)                    // -1 ou +1

    width: parent ? parent.width : 0
    height: 34

    Text {
        anchors { left: parent.left; leftMargin: 34; right: moins.left; verticalCenter: parent.verticalCenter }
        text: reglage.texte
        elide: Text.ElideRight
        color: Theme.texte
        font.family: Theme.police
        font.pixelSize: Theme.taille
    }
    Bouton { id: moins; icone: "moins"; anchors { right: affiche.left; verticalCenter: parent.verticalCenter } onClique: reglage.changer(-1) }
    Text {
        id: affiche
        anchors { right: plus.left; verticalCenter: parent.verticalCenter }
        width: 48
        horizontalAlignment: Text.AlignHCenter
        text: reglage.valeur
        color: Theme.actif
        font.family: Theme.police
        font.pixelSize: Theme.taille
    }
    Bouton { id: plus; icone: "plus"; anchors { right: parent.right; verticalCenter: parent.verticalCenter } onClique: reglage.changer(1) }
    MouseArea {
        anchors.fill: affiche
        onWheel: wheel => { if (wheel.angleDelta.y !== 0) reglage.changer(wheel.angleDelta.y > 0 ? 1 : -1) }
    }
}
