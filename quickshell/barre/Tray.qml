// Zone de notification : clic gauche = ouvrir, milieu = action secondaire, droit = menu
import Quickshell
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

    // en demande d'attention, l'image fournie est souvent vide, sans moyen de le vérifier
    function douteuse(item) { return item.status === Status.NeedsAttention && !/^image:\/\/icon\/./.test(item.icon) }

    // Icône à afficher. Certaines applications (Solaar…) donnent un nom absent du thème,
    // ou aucun nom quand elles demandent l'attention : on prend alors l'icône de l'application.
    // Renvoie { source, sombre } ; source = "" si rien ne convient.
    function iconeDe(item) {
        const source = douteuse(item) ? "" : item.icon
        const nom = source.startsWith("image://icon/") ? source.slice(13) : null     // null : image fournie par l'application
        if (source !== "" && (nom === null || nom.startsWith("/") || nom.includes("?path=") || (nom !== "" && Quickshell.hasThemeIcon(nom))))
            return { source: source, sombre: nom !== null && /-symbolic$/.test(nom.split("?")[0]) }

        const court = item.id.toLowerCase().replace(/^indicator-|-indicator$|_status_icon_\d+$/g, "")
        for (const essai of [court, item.title.toLowerCase(), DesktopEntries.heuristicLookup(court)?.icon]) {
            const chemin = essai ? Quickshell.iconPath(essai, true) : ""
            if (chemin !== "") return { source: chemin, sombre: false }
        }
        const symbole = nom ? Quickshell.iconPath(nom + "-symbolic", true) : ""
        return { source: symbole, sombre: symbole !== "" }
    }

    Repeater {
        model: SystemTray.items

        Item {
            id: icone
            required property var modelData
            readonly property string reseau: tray.iconeReseau(modelData)
            readonly property bool douteuse: tray.douteuse(modelData)
            property var precedente: null       // dernière icône sûre, gardée pendant une demande d'attention
            readonly property var image: douteuse && precedente ? precedente : tray.iconeDe(modelData)
            onImageChanged: Qt.callLater(retenir)       // l'image change juste avant l'état : attendre les deux
            function retenir() { if (!douteuse) precedente = image }
            implicitWidth: 18
            implicitHeight: 18

            Rectangle {     // fond clair : les icônes « symbolic » sont presque noires
                anchors.fill: parent
                visible: icone.reseau === "" && icone.image.sombre
                radius: 4
                color: Theme.texte
            }
            IconImage {
                anchors.fill: parent
                anchors.margins: icone.image.sombre ? 2 : 0
                visible: icone.reseau === "" && icone.image.source !== ""
                source: icone.image.source
            }
            Icone {     // aucune icône trouvée
                visible: icone.reseau === "" && icone.image.source === ""
                nom: "fenetre"
                cote: 18
                couleur: Theme.discret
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
