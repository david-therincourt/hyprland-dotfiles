// Notifications : clic gauche = menu, clic droit = ne pas déranger
import QtQuick

Bloc {
    id: cloche
    readonly property int nombre: Notifs.nonLues.length
    readonly property color couleur: Notifs.urgence ? Theme.clair : nombre > 0 ? Theme.notification : Theme.discret
    signal menuDemande(real x)                  // x : milieu du module dans la barre

    fond: Notifs.urgence ? Theme.critique : Theme.bloc
    cliquable: true
    boutons: Qt.LeftButton | Qt.RightButton
    onClique: mouse => mouse.button === Qt.RightButton ? Notifs.taire(Notifs.silencieux ? 0 : -1) : cloche.menuDemande(cloche.milieu())

    Icone { nom: Notifs.silencieux ? "clocheBarree" : "cloche"; couleur: cloche.couleur }
    Text {
        visible: cloche.nombre > 0
        text: cloche.nombre
        color: cloche.couleur
        font.family: Theme.police
        font.pixelSize: Theme.taille
    }
}
