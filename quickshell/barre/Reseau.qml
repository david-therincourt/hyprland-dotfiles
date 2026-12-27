// Réseau : clic gauche = menu, clic droit = configuration
import QtQuick

Segment {
    id: reseau
    readonly property string etat: EtatReseau.etat
    readonly property color couleur: etat === "horsligne" ? Theme.clair : etat === "limite" ? Theme.bloc
                                   : etat === "connexion" ? Theme.discret : Theme.reseau

    fond: etat === "horsligne" ? Theme.critique : etat === "limite" ? Theme.pause : "transparent"
    onConfiguration: EtatReseau.configurer()

    Item {
        width: 16
        height: 16
        Icone {     // arcs éteints derrière le niveau de signal
            visible: EtatReseau.icone.startsWith("wifi")
            nom: "wifi3"
            couleur: Theme.discret
            opacity: 0.6
        }
        Icone { nom: EtatReseau.icone; couleur: reseau.couleur }
    }
    Icone { visible: reseau.etat === "horsligne"; nom: "croix"; couleur: reseau.couleur; cote: 12; anchors.verticalCenter: parent.verticalCenter }
    Icone { visible: EtatReseau.vpnActif; nom: "verrou"; couleur: reseau.couleur; cote: 12; anchors.verticalCenter: parent.verticalCenter }     // VPN actif
}
