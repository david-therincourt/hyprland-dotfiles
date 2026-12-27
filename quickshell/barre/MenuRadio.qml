// Choix de la radio : clic, ou flèches et Entrée
import QtQuick

Surgissant {
    id: menu
    largeur: 230
    hauteurMenu: liste.count * 34 + 20

    function choisir(nom) {
        menu.ouvert = false
        LecteurRadio.lire(nom)
    }

    onOuvertChanged: if (ouvert) {
        liste.currentIndex = Math.max(0, LecteurRadio.stations.findIndex(s => s.nom === LecteurRadio.station))
        liste.forceActiveFocus()
    }

    ListView {
        id: liste
        anchors.fill: parent
        focus: true
        interactive: false
        keyNavigationEnabled: true
        highlightMoveDuration: 0
        keyNavigationWraps: true
        Keys.onReturnPressed: menu.choisir(currentItem.modelData)
        Keys.onEnterPressed: menu.choisir(currentItem.modelData)

        // "" = arrêter, proposé seulement si une radio joue
        model: [...LecteurRadio.stations.map(s => s.nom), ...(LecteurRadio.station !== "" ? [""] : [])]

        delegate: Rectangle {
            id: ligne
            required property string modelData
            required property int index
            readonly property bool enCours: modelData !== "" && modelData === LecteurRadio.station
            readonly property color teinte: enCours ? Theme.radio : Theme.texte
            width: liste.width
            height: 34
            radius: 6
            color: ListView.isCurrentItem ? Theme.survol : "transparent"

            Icone {
                id: image
                nom: ligne.modelData === "" ? "arret" : ligne.enCours ? "volume" : "radio"
                couleur: ligne.enCours ? Theme.radio : Theme.discret
                x: 8
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                anchors { left: image.right; leftMargin: 10; verticalCenter: parent.verticalCenter }
                text: ligne.modelData === "" ? "Arrêter" : ligne.modelData
                color: ligne.teinte
                font.family: Theme.police
                font.pixelSize: Theme.taille
                font.bold: ligne.enCours
            }
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onPositionChanged: liste.currentIndex = ligne.index
                onClicked: menu.choisir(ligne.modelData)
            }
        }
    }
}
