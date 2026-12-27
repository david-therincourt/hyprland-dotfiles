// Clic droit sur l'heure : agenda, heure de Paris, minuteur
import Quickshell
import QtQuick

Surgissant {
    id: menu
    largeur: 290
    hauteurMenu: colonne.implicitHeight + 20
    property int minutes: 15                    // durée libre

    readonly property var agenda: {
        DesktopEntries.applications.values      // relance la recherche une fois les applications chargées
        return DesktopEntries.byId("org.gnome.Calendar")
    }

    function lancer(n) { menu.ouvert = false; Minuteur.demarrer(n) }
    function regler(n) { minutes = Math.max(1, Math.min(600, minutes + n)) }

    component Trait: Rectangle { width: parent.width; height: 1; color: Theme.survol }

    Column {
        id: colonne
        width: parent.width
        spacing: 2

        LigneMenu {
            icone: "agenda"
            texte: menu.agenda ? menu.agenda.name : "GNOME Agenda (non installé)"
            couleur: menu.agenda ? Theme.texte : Theme.discret
            enabled: menu.agenda !== null
            onClique: { menu.ouvert = false; menu.agenda.execute() }
        }
        LigneMenu {
            enabled: false
            icone: "monde"
            texte: "Paris : " + Dates.heureParis(Dates.maintenant)
        }

        Trait {}

        LigneMenu {
            enabled: false
            icone: "minuteur"
            texte: Minuteur.visible ? "Minuteur : " + Minuteur.texte : "Minuteur"
            couleur: Theme.minuteur
        }

        // ------------------------------------ minuteur en cours
        LigneMenu {
            visible: Minuteur.visible
            icone: Minuteur.etat === "pause" ? "lecture" : "pause"
            texte: Minuteur.etat === "pause" ? "Reprendre" : "Pause"
            onClique: Minuteur.etat === "pause" ? Minuteur.reprendre() : Minuteur.pause()
        }
        LigneMenu {
            visible: Minuteur.visible
            icone: "arret"
            texte: "Arrêter"
            onClique: { menu.ouvert = false; Minuteur.arreter() }
        }

        // ------------------------------------ nouveau minuteur
        Row {
            visible: !Minuteur.visible
            spacing: 6
            Repeater {
                model: [5, 10, 25, 55]
                Rectangle {
                    id: duree
                    required property int modelData
                    width: (colonne.width - 18) / 4
                    height: 30
                    radius: 6
                    color: zone.containsMouse ? Theme.blocSurvol : Theme.bloc
                    Text {
                        anchors.centerIn: parent
                        text: duree.modelData + " min"
                        color: Theme.texte
                        font.family: Theme.police
                        font.pixelSize: 12
                    }
                    MouseArea {
                        id: zone
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: menu.lancer(duree.modelData)
                    }
                }
            }
        }
        Item {
            visible: !Minuteur.visible
            width: parent.width
            height: 34
            Bouton { id: moins; icone: "moins"; anchors.verticalCenter: parent.verticalCenter; onClique: menu.regler(-1) }
            Text {
                id: libre
                anchors { left: moins.right; verticalCenter: parent.verticalCenter }
                width: 80
                horizontalAlignment: Text.AlignHCenter
                text: menu.minutes + " min"
                color: Theme.texte
                font.family: Theme.police
                font.pixelSize: Theme.taille
                MouseArea {     // molette = ±5 min
                    anchors.fill: parent
                    onWheel: wheel => { if (wheel.angleDelta.y !== 0) menu.regler(wheel.angleDelta.y > 0 ? 5 : -5) }
                }
            }
            Bouton { id: plus; icone: "plus"; anchors { left: libre.right; verticalCenter: parent.verticalCenter } onClique: menu.regler(1) }
            LigneMenu {
                anchors { left: plus.right; leftMargin: 8; right: parent.right }
                icone: "lecture"
                texte: "Démarrer"
                couleur: Theme.minuteur
                onClique: menu.lancer(menu.minutes)
            }
        }
    }
}
