// Imprimante : clic gauche = menu, clic droit = configuration
import QtQuick

Segment {
    id: imprimante
    readonly property string etat: Impression.etat
    readonly property color couleur: etat === "libre" ? Theme.imprimante : etat === "pause" ? Theme.bloc : Theme.clair

    fond: etat === "erreur" ? Theme.critique : etat === "pause" ? Theme.pause : etat === "occupe" ? Theme.accent : "transparent"
    onConfiguration: Impression.configurer()

    Icone { nom: "imprimante"; couleur: imprimante.couleur }
    Text {
        anchors.verticalCenter: parent.verticalCenter
        visible: Impression.travaux.length > 0      // nombre d'impressions en attente
        text: Impression.travaux.length
        color: imprimante.couleur
        font.family: Theme.police
        font.pixelSize: Theme.taille
    }
    Icone {
        visible: imprimante.etat === "pause" || imprimante.etat === "erreur"
        nom: imprimante.etat === "pause" ? "pause" : "croix"
        couleur: imprimante.couleur
        cote: 12
        anchors.verticalCenter: parent.verticalCenter
    }
}
