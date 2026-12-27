// Veille automatique : autorisée ou bloquée ; clic, ou flèches et Entrée
import QtQuick

Surgissant {
    id: menu
    largeur: 270
    hauteurMenu: liste.count * 34 + 20

    // heures : 0 = autorisée, -1 = sans limite ; ajoutez une ligne pour une autre durée
    readonly property var choix: [
        { nom: "Veille autorisée",     icone: "veille",   heures: 0 },
        { nom: "Bloquée 1 h",          icone: "minuteur", heures: 1 },
        { nom: "Bloquée 2 h",          icone: "minuteur", heures: 2 },
        { nom: "Bloquée 4 h",          icone: "minuteur", heures: 4 },
        { nom: "Bloquée sans limite",  icone: "cafe",     heures: -1 }
    ]

    function choisir(c) {
        menu.ouvert = false
        Systeme.bloquerVeille(c.heures)
    }
    function reste(minutes) {
        return minutes >= 60 ? Math.floor(minutes / 60) + " h " + String(minutes % 60).padStart(2, "0") : minutes + " min"
    }

    onOuvertChanged: if (ouvert) {
        liste.currentIndex = Math.max(0, choix.findIndex(c => c.heures === Systeme.blocageVeille))
        liste.forceActiveFocus()
    }

    ListView {
        id: liste
        anchors.fill: parent
        focus: true
        interactive: false
        keyNavigationEnabled: true
        keyNavigationWraps: true
        highlightMoveDuration: 0
        model: menu.choix
        Keys.onReturnPressed: menu.choisir(menu.choix[currentIndex])
        Keys.onEnterPressed: menu.choisir(menu.choix[currentIndex])

        delegate: LigneMenu {
            required property var modelData
            readonly property bool enCours: modelData.heures === Systeme.blocageVeille
            width: liste.width
            icone: modelData.icone
            texte: modelData.nom + (enCours && modelData.heures > 0 ? " (reste " + menu.reste(Systeme.resteVeille) + ")" : "")
            couleur: enCours ? Theme.actif : Theme.texte
            gras: enCours
            choisie: ListView.isCurrentItem
            onClique: menu.choisir(modelData)
        }
    }
}
