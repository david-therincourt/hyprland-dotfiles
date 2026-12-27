// Date et heure : clic gauche = calendrier, clic droit = agenda, minuteur, heure de Paris
import QtQuick

Bloc {
    id: horloge
    readonly property bool fini: Minuteur.etat === "fini"
    signal calendrierDemande(real x)            // x : milieu du module dans la barre
    signal actionsDemandees(real x)

    fond: fini ? Theme.critique : Theme.bloc    // rouge à la fin du minuteur, jusqu'au prochain clic
    cliquable: true
    boutons: Qt.LeftButton | Qt.RightButton
    onClique: mouse => {
        if (fini) Minuteur.arreter()
        else if (mouse.button === Qt.RightButton) horloge.actionsDemandees(horloge.milieu())
        else horloge.calendrierDemande(horloge.milieu())
    }

    Text {
        text: Dates.formater(Dates.maintenant, "ddd d MMM  HH:mm")
        color: horloge.fini ? Theme.clair : Theme.texte
        font.family: Theme.police
        font.pixelSize: Theme.taille
    }
    Icone {
        visible: Minuteur.visible
        nom: Minuteur.etat === "pause" ? "pause" : "minuteur"
        couleur: horloge.fini ? Theme.clair : Theme.minuteur
        cote: 14
    }
    Text {
        visible: Minuteur.visible
        text: Minuteur.texte
        color: horloge.fini ? Theme.clair : Theme.minuteur
        font.family: Theme.police
        font.pixelSize: Theme.taille
    }
}
