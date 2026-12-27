// Menu des impressions : état des imprimantes, annulation, relance, configuration
import Quickshell
import QtQuick

Surgissant {
    id: menu
    largeur: 340
    hauteurMenu: colonne.implicitHeight + 20

    readonly property int maxi: 8               // impressions listées au plus
    property bool confirmer: false              // « Tout annuler » demande un second clic

    onOuvertChanged: {
        confirmer = false
        Impression.erreur = ""
        if (ouvert) Impression.actualiser()
    }

    function taille(octets) {
        return octets < 1e6 ? Math.max(1, Math.round(octets / 1000)) + " ko"
                            : (octets / 1e6).toFixed(1).replace(".", ",") + " Mo"
    }

    component Trait: Rectangle { width: parent.width; height: 1; color: Theme.survol }

    Column {
        id: colonne
        width: parent.width
        spacing: 2

        // ------------------------------------ imprimantes
        LigneMenu {
            visible: Impression.imprimantes.length === 0
            enabled: false
            icone: Impression.actif ? "imprimante" : "alerte"
            texte: Impression.actif ? "Aucune imprimante" : "CUPS arrêté"
            couleur: Impression.actif ? Theme.discret : Theme.critique
        }
        Repeater {
            model: Impression.imprimantes
            LigneMenu {
                required property var modelData
                icone: modelData.enPause ? "pause" : "imprimante"
                texte: modelData.nom + (modelData.enPause ? " : en pause, relancer" : modelData.imprime ? " : impression…" : " : prête")
                couleur: modelData.enPause ? Theme.pause : modelData.imprime ? Theme.actif : Theme.texte
                enabled: modelData.enPause
                onClique: Impression.relancer([modelData.nom])
            }
        }

        Trait {}

        // ------------------------------------ impressions en attente
        LigneMenu {
            visible: Impression.travaux.length === 0
            enabled: false
            icone: "coche"
            texte: "Aucune impression en cours"
            couleur: Theme.discret
        }
        Repeater {
            model: Impression.travaux.slice(0, menu.maxi)
            LigneMenu {
                required property var modelData
                icone: "croix"
                texte: "Annuler " + modelData.id + " (" + modelData.qui + ", " + menu.taille(modelData.taille) + ")"
                onClique: Impression.annuler(modelData.id)
            }
        }
        LigneMenu {
            visible: Impression.travaux.length > menu.maxi
            enabled: false
            texte: "et " + (Impression.travaux.length - menu.maxi) + " de plus"
            couleur: Theme.discret
        }
        LigneMenu {
            visible: Impression.travaux.length > 1
            icone: "croix"
            texte: menu.confirmer ? "Confirmer : tout annuler ?" : "Tout annuler"
            couleur: Theme.power
            onClique: {
                if (menu.confirmer) Impression.toutAnnuler()
                menu.confirmer = !menu.confirmer
            }
        }

        LigneMenu {
            visible: Impression.erreur !== ""
            enabled: false
            icone: "alerte"
            texte: Impression.erreur
            couleur: Theme.critique
        }

        Trait {}

        LigneMenu {
            icone: "reglages"
            texte: Impression.outil ? "Configurer" : "system-config-printer (non installé)"
            couleur: Impression.outil ? Theme.texte : Theme.discret
            enabled: Impression.outil !== null
            onClique: { menu.ouvert = false; Impression.configurer() }
        }
    }
}
