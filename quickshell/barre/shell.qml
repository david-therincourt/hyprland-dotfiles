// ~/.config/quickshell/barre/shell.qml
// Barre Quickshell de test pour Hyprland 0.55 (remplace Waybar)
// Lancement : qs -c barre
//
//   [ bureaux | titre de la fenêtre ]      [ zone de notif | volume | heure ]

import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import QtQuick
import QtQuick.Layouts

ShellRoot {
    id: root

    // ------------------------------------------------------------ couleurs
    readonly property color fond:    "#cc1e1e2e"   // fond semi-transparent
    readonly property color texte:   "#cdd6f4"
    readonly property color discret: "#6c7086"
    readonly property color cyan:    "#00d7ff"     // comme active_border
    readonly property color rose:    "#ff5fd7"
    readonly property string police: "JetBrains Mono"

    // ------------------------------------------------------------ données partagées
    SystemClock { id: horloge; precision: SystemClock.Minutes }

    // nécessaire pour lire le volume de la sortie audio par défaut
    PwObjectTracker { objects: [ Pipewire.defaultAudioSink ] }

    // ------------------------------------------------------------ une barre par écran
    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: barre
            required property var modelData
            screen: modelData

            anchors { top: true; left: true; right: true }
            implicitHeight: 32
            color: "transparent"

            Rectangle {
                anchors.fill: parent
                anchors.margins: 4
                anchors.leftMargin: 20      // aligné sur gaps_out
                anchors.rightMargin: 20
                radius: 10                  // comme rounding
                color: root.fond

                // -------------------------------------------- gauche
                RowLayout {
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6

                    // bureaux normaux (les espaces spéciaux ont un id négatif)
                    Repeater {
                        model: Hyprland.workspaces.values
                                   .filter(w => w.id > 0)
                                   .sort((a, b) => a.id - b.id)

                        Rectangle {
                            required property var modelData
                            readonly property bool actif:
                                Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id === modelData.id

                            implicitWidth: actif ? 28 : 20
                            implicitHeight: 20
                            radius: 6
                            color: actif ? root.cyan : "transparent"
                            border.color: actif ? root.cyan : root.discret
                            border.width: 1
                            Behavior on implicitWidth { NumberAnimation { duration: 120 } }

                            Text {
                                anchors.centerIn: parent
                                text: modelData.id
                                color: parent.actif ? "#1e1e2e" : root.texte
                                font.family: root.police
                                font.pixelSize: 12
                                font.bold: parent.actif
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                // syntaxe Lua de Hyprland 0.55
                                onClicked: Hyprland.dispatch(
                                    "hl.dsp.focus({ workspace = " + modelData.id + " })")
                            }
                        }
                    }

                    // titre de la fenêtre active
                    Text {
                        Layout.leftMargin: 10
                        Layout.maximumWidth: barre.width * 0.4
                        text: ToplevelManager.activeToplevel ? ToplevelManager.activeToplevel.title : ""
                        color: root.texte
                        elide: Text.ElideRight
                        font.family: root.police
                        font.pixelSize: 13
                    }
                }

                // -------------------------------------------- droite
                RowLayout {
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 14

                    // zone de notification (nm-applet, etc.)
                    Repeater {
                        model: SystemTray.items

                        IconImage {
                            required property var modelData
                            source: modelData.icon
                            implicitSize: 18

                            MouseArea {
                                anchors.fill: parent
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                onClicked: mouse => {
                                    if (mouse.button === Qt.LeftButton)
                                        modelData.activate()
                                    else if (modelData.hasMenu)
                                        modelData.display(barre, parent.x, barre.height)
                                }
                            }
                        }
                    }

                    // volume : clic = muet, molette = ±5 %
                    Text {
                        readonly property var sortie: Pipewire.defaultAudioSink
                        readonly property bool pret: sortie && sortie.audio
                        text: !pret ? "󰖁 --"
                              : sortie.audio.muted ? "󰖁 muet"
                              : "󰕾 " + Math.round(sortie.audio.volume * 100) + " %"
                        color: pret && sortie.audio.muted ? root.discret : root.texte
                        font.family: root.police
                        font.pixelSize: 13

                        MouseArea {
                            anchors.fill: parent
                            onClicked: if (parent.pret) parent.sortie.audio.muted = !parent.sortie.audio.muted
                            onWheel: wheel => {
                                if (!parent.pret) return
                                const v = parent.sortie.audio.volume + (wheel.angleDelta.y > 0 ? 0.05 : -0.05)
                                parent.sortie.audio.volume = Math.max(0, Math.min(1, v))
                            }
                        }
                    }

                    // date et heure
                    Text {
                        text: Qt.formatDateTime(horloge.date, "ddd d MMM  HH:mm")
                        color: root.rose
                        font.family: root.police
                        font.pixelSize: 13
                        font.bold: true
                    }
                }
            }
        }
    }
}
