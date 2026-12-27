// Lecteur radio, commun à tous les écrans. Le son est joué par mpv.
pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: lecteur

    // une ligne par station : à compléter ici
    readonly property var stations: [
        { nom: "FIP",            url: "https://icecast.radiofrance.fr/fip-hifi.aac" },
        { nom: "France Inter",   url: "https://icecast.radiofrance.fr/franceinter-hifi.aac" },
        { nom: "France Culture", url: "https://icecast.radiofrance.fr/franceculture-hifi.aac" },
        { nom: "France Musique", url: "https://icecast.radiofrance.fr/francemusique-hifi.aac" },
        { nom: "RTL2",           url: "http://icecast.rtl2.fr/rtl2-1-44-128" }
    ]

    readonly property alias station: memoire.station    // "" si aucune

    function lire(nom) {
        if (nom === memoire.station) return
        memoire.station = nom
        if (mpv.running) mpv.running = false            // la suite dans onRunningChanged
        else demarrer()
    }
    function arreter() { lire("") }

    function demarrer() {
        const s = stations.find(s => s.nom === memoire.station)
        if (!s) { memoire.station = ""; return }
        mpv.nom = s.nom
        mpv.command = ["mpv", "--no-video", "--no-terminal", s.url]
        mpv.running = true
    }

    Process {
        id: mpv
        property string nom: ""
        onRunningChanged: {
            if (running) return
            if (nom === memoire.station) memoire.station = ""           // flux coupé ou mpv absent
            else if (memoire.station !== "") Qt.callLater(lecteur.demarrer)  // changement de station
        }
    }

    // la station reprend quand Quickshell recharge les fichiers de la barre
    PersistentProperties {
        id: memoire
        reloadableId: "barre-radio"
        property string station: ""
        onReloaded: if (station !== "") lecteur.demarrer()
    }
}
