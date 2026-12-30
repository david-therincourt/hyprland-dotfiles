// Menu de Signal : fenêtre et bulles
import QtQuick

Surgissant {
    id: menu
    largeur: 250
    hauteurMenu: colonne.implicitHeight + 20

    Column {
        id: colonne
        width: parent.width
        spacing: 2

        LigneMenu {
            icone: "fenetre"
            texte: LecteurSignal.ouvert ? "Afficher Signal" : "Lancer Signal"
            onClique: { menu.ouvert = false; LecteurSignal.afficher() }
        }
        LigneMenu {
            visible: LecteurSignal.fenetre !== null
            icone: "croix"
            texte: "Fermer la fenêtre"
            onClique: { menu.ouvert = false; LecteurSignal.fermer() }
        }
        Rectangle { width: parent.width; height: 1; color: Theme.survol }
        LigneMenu {     // les messages restent comptés, et listés dans le menu de la cloche
            icone: LecteurSignal.bulles ? "cloche" : "clocheBarree"
            texte: "Bulles : " + (LecteurSignal.bulles ? "affichées" : "masquées")
            couleur: LecteurSignal.bulles ? Theme.texte : Theme.discret
            onClique: LecteurSignal.basculerBulles()
        }
    }
}
