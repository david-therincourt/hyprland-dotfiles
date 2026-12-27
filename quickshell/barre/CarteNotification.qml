// Une notification, dans une bulle ou dans le menu
import QtQuick

Rectangle {
    id: carte
    required property var notif
    property int lignesMaxi: 3
    readonly property bool survolee: survol.hovered
    readonly property string illustration: Notifs.image(notif)
    readonly property var boutons: (notif?.actions ?? []).filter(a => a.identifier !== "default" && a.text !== "")
    signal ouverte()
    signal fermee()

    implicitHeight: contenu.implicitHeight + 16
    radius: Theme.rayonBloc
    color: survolee ? Theme.blocSurvol : Theme.bloc

    HoverHandler { id: survol }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: carte.ouverte()
    }

    Rectangle {     // repère d'urgence
        visible: Notifs.urgente(carte.notif)
        width: 3
        radius: 1
        color: Theme.critique
        anchors { left: parent.left; leftMargin: 3; top: parent.top; bottom: parent.bottom; topMargin: 8; bottomMargin: 8 }
    }
    Item {
        id: vignette
        x: 12
        y: 10
        width: 32
        height: 32
        Image {
            anchors.fill: parent
            source: carte.illustration
            sourceSize: Qt.size(64, 64)
            fillMode: Image.PreserveAspectFit
            asynchronous: true
        }
        Icone { visible: carte.illustration === ""; anchors.centerIn: parent; nom: "cloche"; cote: 20; couleur: Theme.discret }
    }
    Column {
        id: contenu
        anchors { left: vignette.right; leftMargin: 10; right: parent.right; rightMargin: 10; top: parent.top; topMargin: 8 }
        spacing: 3

        component Ligne: Text {
            width: contenu.width
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Theme.texte
            font.family: Theme.police
            font.pixelSize: Theme.taille
        }
        Ligne {
            width: contenu.width - 24           // place de la croix
            text: [carte.notif?.appName === "notify-send" ? "" : carte.notif?.appName, Notifs.heure(carte.notif)].filter(t => t).join(" · ")
            color: Theme.discret
            font.pixelSize: 11
        }
        Ligne {
            text: Notifs.nettoyer(carte.notif?.summary).replace(/\s+/g, " ")
            font.bold: true
            color: Notifs.urgente(carte.notif) ? Theme.power : Theme.texte
        }
        Ligne {
            visible: text !== ""
            text: Notifs.nettoyer(carte.notif?.body)
            wrapMode: Text.Wrap
            maximumLineCount: carte.lignesMaxi
            font.pixelSize: 12
        }
        Flow {
            visible: carte.boutons.length > 0
            width: contenu.width
            topPadding: 3
            spacing: 6
            Repeater {
                model: carte.boutons
                Rectangle {
                    id: bouton
                    required property var modelData
                    width: Math.min(contenu.width, libelle.implicitWidth + 20)
                    height: 24
                    radius: 6
                    color: zone.containsMouse ? Qt.lighter(Theme.accent, 1.2) : Theme.accent
                    Text {
                        id: libelle
                        anchors.centerIn: parent
                        width: Math.min(implicitWidth, contenu.width - 20)
                        elide: Text.ElideRight
                        text: bouton.modelData?.text ?? ""
                        textFormat: Text.PlainText
                        color: Theme.clair
                        font.family: Theme.police
                        font.pixelSize: 12
                    }
                    MouseArea {
                        id: zone
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            const n = carte.notif
                            Notifs.lire([n.id])
                            bouton.modelData.invoke()
                        }
                    }
                }
            }
        }
    }
    Bouton {
        anchors { right: parent.right; top: parent.top; margins: 4 }
        implicitWidth: 22
        icone: "croix"
        couleur: Theme.discret
        onClique: carte.fermee()
    }
}
