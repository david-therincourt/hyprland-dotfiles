// CPU et RAM dans une même pastille ; la valeur passe sur fond rouge au-delà de 85 %
// Clic gauche = moniteur système de GNOME
import Quickshell
import QtQuick

Bloc {
    id: performances
    readonly property var moniteur: {
        DesktopEntries.applications.values      // relance la recherche une fois les applications chargées
        return DesktopEntries.byId("org.gnome.SystemMonitor") ?? DesktopEntries.byId("gnome-system-monitor")
    }
    cliquable: moniteur !== null
    onClique: moniteur.execute()

    component Jauge: Rectangle {
        id: jauge
        property string icone: ""
        property int valeur: 0
        property color teinte: Theme.texte
        readonly property bool alerte: valeur > 85
        readonly property color couleur: alerte ? Theme.clair : teinte

        implicitWidth: contenu.implicitWidth + 12
        implicitHeight: Theme.hauteurBloc
        radius: 6
        color: alerte ? Theme.critique : "transparent"

        Row {
            id: contenu
            anchors.centerIn: parent
            spacing: 6
            Icone { nom: jauge.icone; couleur: jauge.couleur; anchors.verticalCenter: parent.verticalCenter }
            Text {
                // largeur minimale, pour que la barre ne bouge pas
                width: Math.max(implicitWidth, Math.ceil(reference.advanceWidth))
                horizontalAlignment: Text.AlignRight
                anchors.verticalCenter: parent.verticalCenter
                text: jauge.valeur + " %"
                color: jauge.couleur
                font.family: Theme.police
                font.pixelSize: Theme.taille
            }
        }
        TextMetrics { id: reference; font.family: Theme.police; font.pixelSize: Theme.taille; text: "88 %" }
    }

    Row {
        leftPadding: -6     // compense la marge intérieure des jauges
        rightPadding: -6
        Jauge { icone: "cpu"; valeur: Systeme.cpu; teinte: Theme.cpu }
        Jauge { icone: "ram"; valeur: Systeme.ram; teinte: Theme.ram }
    }
}
