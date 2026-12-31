// Base des menus : couvre l'écran pour qu'un clic à côté (ou Échap) ferme le menu
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: surgissant
    property bool ouvert: false
    property bool aDroite: false            // aligné à droite de la barre, sinon à gauche
    property real centreX: -1               // si ≥ 0 : centré sur cette position
    property real haut: Theme.hauteur + Theme.marge     // bord supérieur du menu
    property int largeur: 200
    property int hauteurMenu: 200
    default property alias contenu: portee.data

    // au centre de l'écran donné, sinon de l'écran actif
    function ouvrirAuCentre(ecran) {
        const nom = Hyprland.focusedMonitor?.name
        screen = ecran ?? Quickshell.screens.find(s => s.name === nom) ?? Quickshell.screens[0]
        centreX = screen.width / 2
        haut = Math.round((screen.height - hauteurMenu) / 2)
        ouvert = true
    }

    onOuvertChanged: Menus.signaler(surgissant)     // ferme l'éventuel autre menu
    visible: ouvert
    color: "transparent"
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "barre-menu"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onClicked: surgissant.ouvert = false
    }

    Rectangle {
        readonly property real xMax: parent.width - width - Theme.margeCote
        x: surgissant.centreX >= 0 ? Math.max(Theme.margeCote, Math.min(xMax, surgissant.centreX - width / 2))
         : surgissant.aDroite ? xMax : Theme.margeCote
        y: surgissant.haut
        width: surgissant.largeur
        height: surgissant.hauteurMenu
        radius: Theme.rayon
        color: Theme.fondMenu
        border.color: Theme.accent
        border.width: 1

        MouseArea { anchors.fill: parent }  // un clic dans le menu ne le ferme pas

        FocusScope {
            id: portee
            anchors.fill: parent
            anchors.margins: 10
            focus: true
            Keys.onEscapePressed: surgissant.ouvert = false
        }
    }
}
