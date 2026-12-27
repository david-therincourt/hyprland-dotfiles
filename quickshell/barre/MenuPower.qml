// Menu d'arrêt : les actions qui ferment la session demandent un second clic
import Quickshell
import Quickshell.Hyprland
import QtQuick

Surgissant {
    id: menu
    aDroite: true
    largeur: 230
    hauteurMenu: actions.length * 34 + 20

    property string aConfirmer: ""

    readonly property var actions: [
        { nom: "Verrouiller", icone: "verrou",  confirmer: false, faire: () => Quickshell.execDetached(["sh", "-c", "pidof hyprlock || hyprlock"]) },
        { nom: "Veille",      icone: "veille",  confirmer: false, faire: () => Quickshell.execDetached(["systemctl", "suspend"]) },
        { nom: "Déconnexion", icone: "sortie",  confirmer: true,  faire: () => Hyprland.dispatch("hl.dsp.exit()") },
        { nom: "Redémarrer",  icone: "relance", confirmer: true,  faire: () => Quickshell.execDetached(["systemctl", "reboot"]) },
        { nom: "Éteindre",    icone: "power",   confirmer: true,  faire: () => Quickshell.execDetached(["systemctl", "poweroff"]) }
    ]

    onOuvertChanged: aConfirmer = ""

    Column {
        anchors.fill: parent

        Repeater {
            model: menu.actions

            Rectangle {
                id: ligne
                required property var modelData
                readonly property bool attente: menu.aConfirmer === modelData.nom
                readonly property color teinte: attente ? Theme.power : Theme.texte
                width: parent.width
                height: 34
                radius: 6
                color: zone.containsMouse ? Theme.survol : "transparent"

                Icone { id: image; nom: ligne.modelData.icone; couleur: ligne.teinte; x: 8; anchors.verticalCenter: parent.verticalCenter }
                Text {
                    anchors { left: image.right; leftMargin: 10; verticalCenter: parent.verticalCenter }
                    text: ligne.attente ? "Confirmer ?" : ligne.modelData.nom
                    color: ligne.teinte
                    font.family: Theme.police
                    font.pixelSize: Theme.taille
                }
                MouseArea {
                    id: zone
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (ligne.modelData.confirmer && !ligne.attente) {
                            menu.aConfirmer = ligne.modelData.nom
                            return
                        }
                        menu.ouvert = false
                        ligne.modelData.faire()
                    }
                }
            }
        }
    }
}
