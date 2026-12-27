// Menu des notifications : liste, tout effacer, ne pas déranger
import Quickshell
import QtQuick

Surgissant {
    id: menu
    largeur: 400
    hauteurMenu: colonne.implicitHeight + 20
    onOuvertChanged: Notifs.menuOuvert = ouvert

    Column {
        id: colonne
        width: parent.width
        spacing: 6

        Item {
            width: parent.width
            height: 26
            Text {
                x: 8
                anchors.verticalCenter: parent.verticalCenter
                text: "Notifications"
                color: Theme.actif
                font.family: Theme.police
                font.pixelSize: Theme.taille
                font.bold: true
            }
            Text {
                visible: Notifs.liste.length > 0
                anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                text: "Tout effacer"
                color: effacer.containsMouse ? Theme.clair : Theme.power
                font.family: Theme.police
                font.pixelSize: 12
                MouseArea {
                    id: effacer
                    anchors { fill: parent; margins: -4 }
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Notifs.toutEffacer()
                }
            }
        }

        LigneMenu {
            visible: Notifs.autre !== ""
            icone: "alerte"
            texte: Notifs.autre + " reçoit les notifications : le remplacer"
            couleur: Theme.pause
            onClique: Notifs.remplacerAutre()
        }

        ListView {
            id: vue
            visible: count > 0
            width: parent.width
            height: Math.min(contentHeight, Math.max(120, Math.min(480, menu.height - 220)))
            clip: true
            spacing: 6
            boundsBehavior: Flickable.StopAtBounds
            model: ScriptModel { values: Notifs.liste }
            delegate: CarteNotification {
                required property var modelData
                notif: modelData
                width: vue.width
                lignesMaxi: 6
                onOuverte: {
                    if (modelData.actions.some(a => a.identifier === "default")) menu.ouvert = false
                    Notifs.ouvrir(modelData)
                }
                onFermee: Notifs.fermer(modelData)
            }
        }
        Text {
            visible: !vue.visible
            x: 8
            text: "Aucune notification"
            color: Theme.discret
            font.family: Theme.police
            font.pixelSize: Theme.taille
        }

        // ------------------------------------ ne pas déranger
        TitreMenu {
            texte: "Ne pas déranger (les urgences passent toujours)"
                 + (Notifs.silence > 0 ? ", reste " + Notifs.resteSilence + " min" : "")
        }
        Row {
            spacing: 6
            Repeater {
                model: [{ nom: "Non", heures: 0 }, { nom: "1 h", heures: 1 }, { nom: "2 h", heures: 2 }, { nom: "Sans limite", heures: -1 }]
                Rectangle {
                    id: choix
                    required property var modelData
                    readonly property bool enCours: Notifs.silence === modelData.heures
                    width: (colonne.width - 18) / 4
                    height: 28
                    radius: 6
                    color: enCours ? Theme.accent : zone.containsMouse ? Theme.blocSurvol : Theme.bloc
                    Text {
                        anchors.centerIn: parent
                        text: choix.modelData.nom
                        color: choix.enCours ? Theme.clair : Theme.texte
                        font.family: Theme.police
                        font.pixelSize: 12
                    }
                    MouseArea {
                        id: zone
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Notifs.taire(choix.modelData.heures)
                    }
                }
            }
        }
    }
}
