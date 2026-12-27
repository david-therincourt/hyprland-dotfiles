// Menu du volume : réglage, muet, choix de la sortie, pavucontrol
// Clavier : flèches gauche/droite = ±5 %, M = muet
import Quickshell
import QtQuick

Surgissant {
    id: menu
    largeur: 340
    hauteurMenu: colonne.implicitHeight + 20

    readonly property var pavucontrol: {
        DesktopEntries.applications.values      // relance la recherche une fois les applications chargées
        return DesktopEntries.byId("org.pulseaudio.pavucontrol") ?? DesktopEntries.byId("pavucontrol")
    }

    onOuvertChanged: if (ouvert) colonne.forceActiveFocus()

    Column {
        id: colonne
        width: parent.width
        spacing: 2
        focus: true
        Keys.onLeftPressed: Son.varier(-0.05)
        Keys.onRightPressed: Son.varier(0.05)
        Keys.onPressed: event => { if (event.key === Qt.Key_M) { Son.basculerMuet(); event.accepted = true } }

        // ------------------------------------ − curseur +
        Item {
            width: parent.width
            height: 34

            Bouton { id: moins; icone: "moins"; anchors.verticalCenter: parent.verticalCenter; onClique: Son.varier(-0.05) }

            Item {
                id: curseur
                anchors { left: moins.right; right: plus.left; margins: 8; verticalCenter: parent.verticalCenter }
                height: 20
                readonly property color teinte: Son.muet ? Theme.discret : Theme.volume

                Rectangle { // piste
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 6
                    radius: 3
                    color: Theme.survol
                    Rectangle { width: parent.width * Math.min(1, Son.volume); height: parent.height; radius: 3; color: curseur.teinte }
                }
                Rectangle { // poignée
                    x: (parent.width - width) * Math.min(1, Son.volume)
                    anchors.verticalCenter: parent.verticalCenter
                    width: 14
                    height: 14
                    radius: 7
                    color: curseur.teinte
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    function suivre(x) { Son.regler((x - 7) / (width - 14)) }
                    onPressed: mouse => suivre(mouse.x)
                    onPositionChanged: mouse => suivre(mouse.x)
                    onWheel: wheel => { if (wheel.angleDelta.y !== 0) Son.varier(wheel.angleDelta.y > 0 ? 0.05 : -0.05) }
                }
            }

            Bouton { id: plus; icone: "plus"; anchors { right: valeur.left; rightMargin: 6; verticalCenter: parent.verticalCenter } onClique: Son.varier(0.05) }

            Text {
                id: valeur
                anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
                width: 44
                horizontalAlignment: Text.AlignRight
                text: Son.texte
                color: curseur.teinte
                font.family: Theme.police
                font.pixelSize: Theme.taille
                font.bold: true
            }
        }

        LigneMenu {
            icone: Son.muet ? "volume" : "muet"
            texte: Son.muet ? "Rétablir le son" : "Couper le son"
            onClique: Son.basculerMuet()
        }

        Rectangle { width: parent.width; height: 1; color: Theme.survol }

        // ------------------------------------ sorties audio
        Repeater {
            model: ScriptModel { values: Son.sorties }

            LigneMenu {
                required property var modelData
                readonly property bool choisie: modelData === Son.sortie
                icone: choisie ? "coche" : "sortieAudio"
                texte: Son.nomDe(modelData)
                couleur: choisie ? Theme.volume : Theme.texte
                gras: choisie
                onClique: Son.choisir(modelData)
            }
        }

        Rectangle { width: parent.width; height: 1; color: Theme.survol }

        LigneMenu {
            icone: "reglages"
            texte: menu.pavucontrol ? menu.pavucontrol.name : "pavucontrol (non installé)"
            couleur: menu.pavucontrol ? Theme.texte : Theme.discret
            enabled: menu.pavucontrol !== null
            onClique: { menu.ouvert = false; menu.pavucontrol.execute() }
        }
    }
}
