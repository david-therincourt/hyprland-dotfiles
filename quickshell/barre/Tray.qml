// Zone de notification : clic gauche = ouvrir, milieu = action secondaire, droit = menu
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import QtQuick

Bloc {
    id: tray
    required property var fenetre
    readonly property bool vide: SystemTray.items.values.length === 0

    // Remplace l'icône de nm-applet par une icône de la barre (voir Icone.qml).
    // Renvoie "" pour garder l'icône d'origine : autres applications, VPN, 4G…
    function iconeReseau(item) {
        if (item.id !== "nm-applet") return ""
        const nom = item.icon
        if (nom.includes("nm-no-connection")) return "horsligne"
        if (nom.includes("nm-device-wired"))  return "filaire"
        if (nom.includes("connecting"))       return "wifi1"     // connexion en cours
        const signal = nom.match(/nm-signal-(\d+)/)              // 00, 25, 50, 75 ou 100
        if (!signal) return ""
        const n = Number(signal[1])
        return n >= 75 ? "wifi3" : n >= 50 ? "wifi2" : n >= 25 ? "wifi1" : "wifi0"
    }

    Repeater {
        model: SystemTray.items

        Item {
            id: icone
            required property var modelData
            readonly property string reseau: tray.iconeReseau(modelData)
            implicitWidth: 18
            implicitHeight: 18

            IconImage {
                anchors.fill: parent
                visible: icone.reseau === ""
                source: icone.modelData.icon
            }
            Icone {     // arcs éteints derrière le niveau de signal
                visible: icone.reseau.startsWith("wifi")
                nom: "wifi3"
                cote: 18
                couleur: Theme.discret
                opacity: 0.6
            }
            Icone {
                visible: icone.reseau !== ""
                nom: icone.reseau
                cote: 18
                couleur: icone.reseau === "horsligne" || icone.modelData.icon.includes("connecting")
                         ? Theme.discret : Theme.reseau
            }

            function menu() {
                if (!modelData.hasMenu) return
                const p = icone.mapToItem(null, 0, 0)
                modelData.display(tray.fenetre, p.x, Theme.hauteur)
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton || icone.modelData.onlyMenu) icone.menu()
                    else if (mouse.button === Qt.MiddleButton) icone.modelData.secondaryActivate()
                    else icone.modelData.activate()
                }
            }
        }
    }
}
