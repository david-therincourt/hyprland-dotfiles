// Nombre de lancements de chaque application, conservé d'une session à l'autre
// Fichier : ~/.local/state/quickshell/by-shell/<id>/lanceur.json
pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: usages
    property var compteurs: ({})

    function nombre(id) { return compteurs[id] ?? 0 }

    function ajouter(id) {
        compteurs = Object.assign({}, compteurs, { [id]: nombre(id) + 1 })
        fichier.setText(JSON.stringify(compteurs))
    }

    FileView {
        id: fichier
        path: Quickshell.statePath("lanceur.json")
        printErrors: false                      // le fichier n'existe pas au premier lancement
        onLoaded: {
            try { usages.compteurs = JSON.parse(text()) ?? {} } catch (e) { usages.compteurs = {} }
        }
    }
}
