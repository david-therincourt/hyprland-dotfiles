// Petites icônes dessinées en SVG : aucune Nerd Font ni thème d'icônes requis
import QtQuick

Image {
    id: icone
    property string nom: ""
    property color couleur: Theme.texte
    property int cote: 16

    readonly property var traces: ({
        "apps": "M4 4h6v6h-6z M14 4h6v6h-6z M4 14h6v6h-6z M14 14h6v6h-6z",
        "volume": "M4 9v6h4l5 4v-14l-5 4z M16 9a4 4 0 0 1 0 6 M18.5 6a8 8 0 0 1 0 12",
        "muet": "M4 9v6h4l5 4v-14l-5 4z M17 9.5l5 5 M22 9.5l-5 5",
        "cpu": "M6 6h12v12h-12z M10 10h4v4h-4z M9 2v4 M15 2v4 M9 18v4 M15 18v4 M2 9h4 M2 15h4 M18 9h4 M18 15h4",
        "ram": "M3 7h18v9h-18z M7 10v3 M12 10v3 M17 10v3 M6 16v3 M10 16v3 M14 16v3 M18 16v3",
        "power": "M12 3v9 M7 6.3a8 8 0 1 0 10 0",
        "verrou": "M5 11h14v10h-14z M8 11v-4a4 4 0 0 1 8 0v4",
        "sortie": "M10 4h-5v16h5 M9 12h11 M16 8l4 4l-4 4",
        "veille": "M20 14a8.5 8.5 0 1 1 -10 -10a7 7 0 0 0 10 10z",
        "relance": "M20 12a8 8 0 1 1 -2.5 -5.8 M20 3v5h-5",
        "wifi0": "M12 19.5h.01",
        "wifi1": "M12 19.5h.01 M8.8 16a4.5 4.5 0 0 1 6.4 0",
        "wifi2": "M12 19.5h.01 M8.8 16a4.5 4.5 0 0 1 6.4 0 M5.6 12.5a9 9 0 0 1 12.8 0",
        "wifi3": "M12 19.5h.01 M8.8 16a4.5 4.5 0 0 1 6.4 0 M5.6 12.5a9 9 0 0 1 12.8 0 M2.5 9a13.5 13.5 0 0 1 19 0",
        "filaire": "M9 3h6v5h-6z M3 16h6v5h-6z M15 16h6v5h-6z M12 8v4 M6 16v-4h12v4",
        "horsligne": "M12 19.5h.01 M8.8 16a4.5 4.5 0 0 1 6.4 0 M5.6 12.5a9 9 0 0 1 12.8 0 M2.5 9a13.5 13.5 0 0 1 19 0 M4 3l16 18",
        "radio": "M3 9h18v11h-18z M7 9l10 -6 M8 14.5m-2 0a2 2 0 1 0 4 0a2 2 0 1 0 -4 0 M14 13h4 M14 16.5h4",
        "musique": "M9 18v-13l11 -2v13 M9 18a3 3 0 1 1 -6 0a3 3 0 1 1 6 0 M20 16a3 3 0 1 1 -6 0a3 3 0 1 1 6 0",
        "lecture": "M7 4l12 8l-12 8z",
        "pause": "M8 5v14 M16 5v14",
        "precedent": "M19 5l-10 7l10 7z M5 5v14",
        "suivant": "M5 5l10 7l-10 7z M19 5v14",
        "fenetre": "M3 5h18v14h-18z M3 9h18",
        "imprimante": "M7 9v-6h10v6 M7 17h-4v-8h18v8h-4 M7 14h10v7h-10z",
        "disque": "M5 4h14l2 10v6h-18v-6z M3 14h18 M17 17h.01 M13 17h.01",
        "dossier": "M3 6h6l2 3h10v10h-18z",
        "croix": "M6 6l12 12 M18 6l-12 12",
        "alerte": "M12 4l9.5 16h-19z M12 10v4 M12 17h.01",
        "agenda": "M4 5h16v15h-16z M4 10h16 M8 3v4 M16 3v4",
        "minuteur": "M12 6a7.5 7.5 0 1 0 0.01 0z M12 10v4 M10 2.5h4",
        "monde": "M12 3a9 9 0 1 0 0.01 0z M3 12h18 M12 3c5 5 5 13 0 18 M12 3c-5 5 -5 13 0 18",
        "gauche": "M15 5l-7 7l7 7",
        "droite": "M9 5l7 7l-7 7",
        "copie": "M9 9h11v11h-11z M15 9v-5h-11v11h5",
        "clavier": "M2 6h20v12h-20z M6 10h.01 M10 10h.01 M14 10h.01 M18 10h.01 M7 14h10",
        "souris": "M12 3a6 6 0 0 1 6 6v6a6 6 0 0 1 -12 0v-6a6 6 0 0 1 6 -6z M12 7v4",
        "message": "M4 5h16v11h-9l-5 4v-4h-2z",
        "cloche": "M5 17h14l-2 -3v-4a5 5 0 0 0 -10 0v4z M10 20a2 2 0 0 0 4 0",
        "clocheBarree": "M5 17h14l-2 -3v-4a5 5 0 0 0 -10 0v4z M10 20a2 2 0 0 0 4 0 M4 3l16 18",
        "moins": "M5 12h14",
        "plus": "M5 12h14 M12 5v14",
        "sortieAudio": "M4 15v-3a8 8 0 0 1 16 0v3 M4 14h3v6h-3z M17 14h3v6h-3z",
        "coche": "M5 12.5l5 5l9 -11",
        "reglages": "M4 7h9 M17 7h3 M15 5v4 M4 17h3 M11 17h9 M9 15v4",
        "arret": "M6 6h12v12h-12z",
        "bas": "M12 4v15 M6 13l6 6l6 -6",
        "haut": "M12 20v-15 M6 11l6 -6l6 6",
        "economie": "M5 19c0 -9 5 -14 15 -14c0 10 -5 14 -11 14c-2 0 -4 -1 -4 -4 M5 21c1 -5 4 -8 8 -10",
        "equilibre": "M4.5 18a9 9 0 1 1 15 0 M12 14l4 -5",
        "performance": "M13 3l-8 11h6l-1 7l8 -11h-6z",
        "cafe": "M5 9h12v6a4 4 0 0 1 -4 4h-4a4 4 0 0 1 -4 -4z M17 10h1.5a2.5 2.5 0 0 1 0 5h-1.5 M9 3v3 M13 3v3",
        "loupe": "M10.5 4a6.5 6.5 0 1 0 0.01 0z M15.5 15.5l5 5"
    })

    width: cote
    height: cote
    sourceSize: Qt.size(cote, cote)
    source: !traces[nom] ? "" : "data:image/svg+xml;utf8,"
        + encodeURIComponent("<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='"
            + couleur + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='"
            + traces[nom] + "'/></svg>")
}
