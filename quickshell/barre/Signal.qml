// Signal : clic gauche = lancer ou afficher la fenêtre, clic droit = menu
import Quickshell.Widgets
import QtQuick

Bloc {
    id: module
    signal menuDemande(real x)                  // x : milieu du module dans la barre

    cliquable: true
    boutons: Qt.LeftButton | Qt.RightButton
    onClique: mouse => mouse.button === Qt.RightButton ? module.menuDemande(module.milieu()) : LecteurSignal.afficher()

    Item {
        implicitWidth: 16
        implicitHeight: 16
        opacity: LecteurSignal.ouvert || LecteurSignal.demarrage ? 1 : 0.55     // atténuée si Signal est fermé

        IconImage {     // icône de l'application installée
            anchors.fill: parent
            visible: LecteurSignal.icone !== ""
            source: LecteurSignal.icone
            mipmap: true
        }
        Icone { visible: LecteurSignal.icone === ""; nom: "message"; couleur: Theme.message }
    }
    Text {
        visible: LecteurSignal.nouveaux > 0
        text: LecteurSignal.nouveaux
        color: Theme.message
        font.family: Theme.police
        font.pixelSize: Theme.taille
        font.bold: true
    }
}
