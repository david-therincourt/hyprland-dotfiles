// Clavier, souris, imprimante et réseau dans une même pastille
// Clic gauche sur une icône = son menu, clic droit = son outil de configuration
import QtQuick

Bloc {
    id: appareils
    signal clavierDemande(real x)               // x : milieu de l'icône dans la barre
    signal sourisDemandee(real x)
    signal imprimanteDemandee(real x)
    signal reseauDemande(real x)

    Row {
        leftPadding: -6     // compense la marge intérieure des segments
        rightPadding: -6
        spacing: 2

        SegmentLogitech {
            icone: "clavier"
            teinte: Theme.clavier
            present: Logitech.clavier.present
            niveau: Logitech.clavier.batterie
            charge: Logitech.clavier.charge
            onMenuDemande: x => appareils.clavierDemande(x)
        }
        SegmentLogitech {
            icone: "souris"
            teinte: Theme.souris
            present: Logitech.batterieSouris >= 0
            niveau: Logitech.batterieSouris
            charge: Logitech.chargeSouris
            onMenuDemande: x => appareils.sourisDemandee(x)
        }
        Imprimante { onMenuDemande: x => appareils.imprimanteDemandee(x) }
        Reseau { onMenuDemande: x => appareils.reseauDemande(x) }
    }
}
