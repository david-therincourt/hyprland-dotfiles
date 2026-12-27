// Radio en cours : clic gauche ou droit = menu de choix (stations dans LecteurRadio.qml)
import QtQuick

Bloc {
    id: radio
    readonly property color couleur: LecteurRadio.station !== "" ? Theme.radio : Theme.discret
    readonly property int largeurMini: 16 + 2 * Theme.rembourrage       // l'icône seule
    signal menuDemande(real x)                  // x : milieu du module dans la barre

    cliquable: true
    boutons: Qt.LeftButton | Qt.RightButton
    onClique: radio.menuDemande(radio.milieu())

    Icone { nom: "radio"; couleur: radio.couleur }
    TexteCoupe { text: LecteurRadio.station; color: radio.couleur }
}
