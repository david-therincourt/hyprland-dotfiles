// Titre d'une section de menu, précédé d'un trait
import QtQuick

Column {
    id: titre
    property string texte: ""
    width: parent ? parent.width : 0
    topPadding: 2
    spacing: 4
    Rectangle { width: parent.width; height: 1; color: Theme.survol }
    Text {
        x: 8
        text: titre.texte
        color: Theme.discret
        font.family: Theme.police
        font.pixelSize: 11
    }
}
