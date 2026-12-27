// Compte à rebours, commun à tous les écrans et conservé au rechargement de la barre
pragma Singleton

import Quickshell
import QtQuick

Singleton {
    id: minuteur
    property bool son: true             // jouer un son à la fin
    property int reste: 0               // en secondes

    readonly property alias etat: memoire.etat      // "arret", "marche", "pause" ou "fini"
    readonly property bool visible: etat !== "arret"
    readonly property string texte: {
        const deux = n => String(n).padStart(2, "0")
        const h = Math.floor(reste / 3600), m = Math.floor(reste / 60) % 60, s = reste % 60
        return (h > 0 ? h + ":" + deux(m) : deux(m)) + ":" + deux(s)
    }

    function demarrer(minutes) {
        memoire.minutes = minutes
        memoire.fin = Date.now() + minutes * 60000
        memoire.etat = "marche"
        calculer()
    }
    function pause()     { calculer(); if (etat === "marche") { memoire.resteMs = memoire.fin - Date.now(); memoire.etat = "pause" } }
    function reprendre() { memoire.fin = Date.now() + memoire.resteMs; memoire.etat = "marche" }
    function arreter()   { memoire.etat = "arret" }

    function calculer() {
        if (etat === "pause") { reste = Math.ceil(memoire.resteMs / 1000); return }
        if (etat !== "marche") { reste = 0; return }
        reste = Math.max(0, Math.ceil((memoire.fin - Date.now()) / 1000))
        if (reste > 0) return
        memoire.etat = "fini"
        Quickshell.execDetached(["notify-send", "-u", "critical", "-i", "alarm-symbolic", "Minuteur",
                                 memoire.minutes + (memoire.minutes > 1 ? " minutes écoulées" : " minute écoulée")])
        if (son) Quickshell.execDetached(["pw-play", "/usr/share/sounds/freedesktop/stereo/complete.oga"])
    }

    Timer { interval: 250; repeat: true; running: minuteur.etat === "marche"; onTriggered: minuteur.calculer() }

    PersistentProperties {
        id: memoire
        reloadableId: "barre-minuteur"
        property string etat: "arret"
        property real fin: 0            // date de fin, en ms
        property real resteMs: 0        // pendant une pause
        property int minutes: 0
        onReloaded: minuteur.calculer()
    }
}
