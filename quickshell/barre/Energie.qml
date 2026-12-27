// Profil d'énergie et veille dans une même pastille ; clic gauche sur une icône = son menu
import QtQuick

Bloc {
    id: energie
    required property var fenetre
    signal profilDemande(real x)                // x : milieu de l'icône dans la barre
    signal veilleDemandee(real x)

    Row {
        leftPadding: -6     // compense la marge intérieure des segments
        rightPadding: -6
        spacing: 2
        ProfilEnergie { onMenuDemande: x => energie.profilDemande(x) }
        Veille { fenetre: energie.fenetre; onMenuDemande: x => energie.veilleDemandee(x) }
    }
}
