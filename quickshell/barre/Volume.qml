// Volume : clic gauche = menu, clic du milieu = muet, molette = ±5 %
import QtQuick

Mesure {
    id: volume
    signal menuDemande(real x)                  // x : milieu du module dans la barre

    icone: Son.muet ? "muet" : "volume"
    couleur: Son.muet ? Theme.discret : Theme.volume
    valeur: Son.audio && Son.muet ? "muet" : Son.texte

    cliquable: true
    boutons: Qt.LeftButton | Qt.MiddleButton
    onClique: mouse => mouse.button === Qt.MiddleButton ? Son.basculerMuet() : volume.menuDemande(volume.milieu())
    onMolette: sens => Son.varier(sens * 0.05)
}
