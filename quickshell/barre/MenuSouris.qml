// Menu de la souris : batterie, sensibilité, molettes
import QtQuick

MenuLogitech {
    id: menu
    appareil: Logitech.souris
    icone: "souris"
    niveau: Logitech.batterieSouris
    charge: Logitech.chargeSouris

    readonly property var modes: ({ Ratcheted: "À crans, libre si on tourne vite", Freespinning: "Toujours libre" })
    readonly property int pasDpi: 100

    TitreMenu { visible: menu.existe("dpi"); texte: "Pointeur" }
    Reglage {
        visible: menu.existe("dpi")
        texte: "Sensibilité (DPI)"
        valeur: menu.valeur("dpi")
        onChanger: sens => {
            const permis = (menu.appareil.choix["dpi"] ?? []).map(Number)
            const v = Number(menu.valeur("dpi")) + sens * menu.pasDpi
            // valeur permise la plus proche
            const n = permis.length > 0 ? permis.reduce((a, b) => Math.abs(b - v) < Math.abs(a - v) ? b : a) : v
            menu.appareil.regler("dpi", n)
        }
    }

    TitreMenu { visible: menu.existe("scroll-ratchet"); texte: "Molette" }
    Repeater {
        model: menu.existe("scroll-ratchet") ? ["Ratcheted", "Freespinning"] : []
        LigneMenu {
            required property string modelData
            readonly property bool enCours: menu.valeur("scroll-ratchet") === modelData
            icone: enCours ? "coche" : ""
            texte: menu.modes[modelData]
            couleur: enCours ? Theme.actif : Theme.texte
            gras: enCours
            onClique: menu.appareil.regler("scroll-ratchet", modelData)
        }
    }
    Reglage {       // vitesse à partir de laquelle la molette se libère ; 50 = jamais
        visible: menu.valeur("scroll-ratchet") === "Ratcheted" && menu.existe("smart-shift")
        texte: "Seuil pour la libérer"
        valeur: Number(menu.valeur("smart-shift")) >= 50 ? "jamais" : menu.valeur("smart-shift")
        onChanger: sens => {
            const v = Number(menu.valeur("smart-shift"))
            const n = Math.max(1, Math.min(50, v + sens * 5 - (v === 1 && sens > 0 ? 1 : 0)))
            menu.appareil.regler("smart-shift", n)
        }
    }

    TitreMenu { visible: menu.existe("hires-smooth-invert") || menu.existe("thumb-scroll-invert"); texte: "Sens de défilement" }
    Repeater {
        model: [{ nom: "Molette", cle: "hires-smooth-invert" }, { nom: "Molette du pouce", cle: "thumb-scroll-invert" }].filter(r => menu.existe(r.cle))
        LigneMenu {
            required property var modelData
            readonly property bool actif: menu.valeur(modelData.cle) === "True"
            icone: actif ? "coche" : ""
            texte: modelData.nom + (actif ? " : inversée" : " : normale")
            couleur: actif ? Theme.actif : Theme.texte
            gras: actif
            onClique: menu.appareil.regler(modelData.cle, actif ? "False" : "True")
        }
    }
}
