// Spotify, toujours affiché
//   fermé  : clic gauche = lancer l'application
//   ouvert : clic gauche = menu, clic du milieu = lecture/pause
import Quickshell.Widgets
import QtQuick

Bloc {
    id: spotify
    readonly property color couleur: LecteurSpotify.enLecture ? Theme.spotify : Theme.discret
    readonly property int largeurMini: 16 + 2 * Theme.rembourrage       // l'icône seule
    signal menuDemande(real x)                  // x : milieu du module dans la barre

    cliquable: true
    boutons: Qt.LeftButton | Qt.MiddleButton
    onClique: mouse => {
        if (mouse.button === Qt.MiddleButton) LecteurSpotify.basculer()
        else if (LecteurSpotify.ouvert) spotify.menuDemande(spotify.milieu())
        else LecteurSpotify.lancer()
    }

    Item {
        implicitWidth: 16
        implicitHeight: 16
        // atténuée si Spotify est fermé ou en pause
        opacity: LecteurSpotify.enLecture || LecteurSpotify.demarrage ? 1 : 0.55

        IconImage {     // icône de l'application installée
            anchors.fill: parent
            visible: LecteurSpotify.icone !== ""
            source: LecteurSpotify.icone
            mipmap: true
        }
        Icone { visible: LecteurSpotify.icone === ""; nom: "musique"; couleur: spotify.couleur }
    }
    TexteCoupe {
        largeurMaxi: 320                        // au-delà, le titre est coupé
        text: [LecteurSpotify.artiste, LecteurSpotify.titre].filter(t => t !== "").join(" – ")
        color: spotify.couleur
    }
}
