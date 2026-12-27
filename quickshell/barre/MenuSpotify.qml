// Menu Spotify : pochette, commandes, accès à la fenêtre
// Clavier : Espace = lecture/pause, flèches gauche/droite = précédent/suivant
import QtQuick

Surgissant {
    id: menu
    largeur: 360
    hauteurMenu: colonne.implicitHeight + 20

    onOuvertChanged: if (ouvert) colonne.forceActiveFocus()

    // se ferme si Spotify est quitté
    readonly property bool present: LecteurSpotify.ouvert
    onPresentChanged: if (!present) ouvert = false

    component Ligne: Text {
        width: parent.width
        textFormat: Text.PlainText
        color: Theme.texte
        elide: Text.ElideRight
        font.family: Theme.police
        font.pixelSize: Theme.taille
    }

    Column {
        id: colonne
        width: parent.width
        spacing: 8
        focus: true
        Keys.onSpacePressed: LecteurSpotify.basculer()
        Keys.onLeftPressed: LecteurSpotify.precedent()
        Keys.onRightPressed: LecteurSpotify.suivant()

        Item {
            width: parent.width
            height: 84

            Rectangle {
                id: cadre
                width: 84
                height: 84
                color: Theme.survol
                Icone { anchors.centerIn: parent; nom: "musique"; cote: 32; couleur: Theme.discret }
                Image {
                    anchors.fill: parent
                    source: LecteurSpotify.pochette
                    sourceSize: Qt.size(168, 168)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }
            Column {
                anchors { left: cadre.right; leftMargin: 12; right: parent.right; verticalCenter: parent.verticalCenter }
                spacing: 6
                Ligne { text: LecteurSpotify.titre || "Aucun titre"; font.bold: true; color: Theme.spotify }
                Ligne { text: LecteurSpotify.artiste; visible: text !== "" }
                Ligne { text: LecteurSpotify.album; visible: text !== ""; color: Theme.discret }
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 16
            Bouton { implicitWidth: 44; implicitHeight: 30; icone: "precedent"; onClique: LecteurSpotify.precedent() }
            Bouton {
                implicitWidth: 44
                implicitHeight: 30
                icone: LecteurSpotify.enLecture ? "pause" : "lecture"
                couleur: Theme.spotify
                onClique: LecteurSpotify.basculer()
            }
            Bouton { implicitWidth: 44; implicitHeight: 30; icone: "suivant"; onClique: LecteurSpotify.suivant() }
        }

        Rectangle { width: parent.width; height: 1; color: Theme.survol }

        LigneMenu {
            icone: "fenetre"
            texte: "Afficher Spotify"
            onClique: { menu.ouvert = false; LecteurSpotify.afficher() }
        }
    }
}
