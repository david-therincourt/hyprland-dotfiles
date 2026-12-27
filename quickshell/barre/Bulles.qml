// Bulles de notification, sous la barre à droite de l'écran actif
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: bulles
    readonly property bool affiche: Notifs.bulles.length > 0

    visible: affiche
    onAfficheChanged: if (affiche) {
        const nom = Hyprland.focusedMonitor?.name
        screen = Quickshell.screens.find(s => s.name === nom) ?? Quickshell.screens[0]
    }

    anchors { top: true; right: true }
    margins { top: Theme.hauteur + Theme.marge; right: Theme.margeCote }
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: 380
    implicitHeight: Math.max(1, colonne.implicitHeight)
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "barre-bulles"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    Column {
        id: colonne
        width: parent.width
        spacing: 6

        Repeater {
            model: ScriptModel { values: Notifs.bulles }

            CarteNotification {
                id: bulle
                required property var modelData
                notif: modelData
                width: colonne.width
                color: survolee ? Theme.bloc : Theme.fondMenu
                border.width: 1
                border.color: Notifs.urgente(modelData) ? Theme.critique : Theme.accent
                onOuverte: Notifs.ouvrir(modelData)
                onFermee: Notifs.fermer(modelData)

                // notification modifiée par l'application : la bulle repart pour un tour
                readonly property real arrivee: Notifs.infos[modelData?.id]?.t ?? 0
                onArriveeChanged: if (minuterie.running) minuterie.restart()

                // le survol suspend la disparition ; les urgences attendent un clic
                Timer {
                    id: minuterie
                    interval: {
                        const voulu = bulle.modelData?.expireTimeout ?? -1      // en ms, demandé par l'application
                        return voulu > 0 ? Math.max(2000, Math.min(15000, voulu)) : Notifs.duree
                    }
                    running: !bulle.survolee && !Notifs.urgente(bulle.modelData)
                    onTriggered: Notifs.masquer(bulle.modelData)
                }
            }
        }
    }
}
