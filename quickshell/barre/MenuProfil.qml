// Choix du profil d'énergie : clic, ou flèches et Entrée
import Quickshell.Services.UPower
import QtQuick

Surgissant {
    id: menu
    largeur: 210
    hauteurMenu: liste.count * 34 + 20

    readonly property var profils: [
        { nom: "Performance", icone: "performance", valeur: PowerProfile.Performance },
        { nom: "Équilibré",   icone: "equilibre",   valeur: PowerProfile.Balanced },
        { nom: "Économie",    icone: "economie",    valeur: PowerProfile.PowerSaver }
    ].filter(p => p.valeur !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile)

    function choisir(p) {
        menu.ouvert = false
        PowerProfiles.profile = p.valeur
    }

    onOuvertChanged: if (ouvert) {
        liste.currentIndex = profils.findIndex(p => p.valeur === PowerProfiles.profile)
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
        model: menu.profils
        Keys.onReturnPressed: menu.choisir(menu.profils[currentIndex])
        Keys.onEnterPressed: menu.choisir(menu.profils[currentIndex])

        delegate: LigneMenu {
            required property var modelData
            readonly property bool enCours: modelData.valeur === PowerProfiles.profile
            width: liste.width
            icone: modelData.icone
            texte: modelData.nom
            couleur: enCours ? Theme.actif : Theme.texte
            gras: enCours
            choisie: ListView.isCurrentItem
            onClique: menu.choisir(modelData)
        }
    }
}
