// Veille automatique : lune = autorisée, tasse = bloquée ; clic = menu de choix
import Quickshell.Wayland
import QtQuick

Segment {
    id: veille
    required property var fenetre

    Icone {
        nom: Systeme.veilleBloquee ? "cafe" : "veille"
        couleur: Systeme.veilleBloquee ? Theme.veille : Theme.texte
    }
    IdleInhibitor { window: veille.fenetre; enabled: Systeme.veilleBloquee }
}
