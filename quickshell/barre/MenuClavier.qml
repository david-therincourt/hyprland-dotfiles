// Menu du clavier : batterie, touches F1 à F12, rétroéclairage
import QtQuick

MenuLogitech {
    id: menu
    appareil: Logitech.clavier
    icone: "clavier"
    niveau: Logitech.clavier.batterie
    charge: Logitech.clavier.charge

    onOuvertChanged: if (ouvert) Logitech.clavier.lireBatterie()

    readonly property var modes: ({ Disabled: "Éteint", Enabled: "Activé", Automatic: "Automatique", Manual: "Manuel" })
    readonly property int niveauMaxi: 7

    TitreMenu { visible: menu.existe("fn-swap"); texte: "Touches F1 à F12, sans appuyer sur Fn" }
    Repeater {
        model: menu.existe("fn-swap") ? [{ nom: "Multimédia (volume, luminosité…)", v: "True" }, { nom: "F1 à F12", v: "False" }] : []
        LigneMenu {
            required property var modelData
            readonly property bool enCours: menu.valeur("fn-swap") === modelData.v
            icone: enCours ? "coche" : ""
            texte: modelData.nom
            couleur: enCours ? Theme.actif : Theme.texte
            gras: enCours
            onClique: menu.appareil.regler("fn-swap", modelData.v)
        }
    }

    TitreMenu { visible: menu.existe("backlight"); texte: "Rétroéclairage" }
    Repeater {
        model: menu.appareil.choix["backlight"] ?? []
        LigneMenu {
            required property string modelData
            readonly property bool enCours: menu.valeur("backlight") === modelData
            icone: enCours ? "coche" : ""
            texte: menu.modes[modelData] ?? modelData
            couleur: enCours ? Theme.actif : Theme.texte
            gras: enCours
            onClique: menu.appareil.regler("backlight", modelData)
        }
    }
    Reglage {       // sans effet dans les autres modes
        visible: menu.valeur("backlight") === "Manual" && menu.existe("backlight_level")
        texte: "Niveau"
        valeur: menu.valeur("backlight_level")
        onChanger: sens => {
            const n = Math.max(0, Math.min(menu.niveauMaxi, Number(menu.valeur("backlight_level")) + sens))
            menu.appareil.regler("backlight_level", n)
        }
    }
}
