// Bureaux Hyprland : les 4 premiers toujours affichés, les suivants s'ils existent
// Clic = aller sur le bureau (Hyprland le crée au besoin)
// Espace spécial ouvert : sa lettre (touche du raccourci) remplace le numéro du bureau en cours ; clic = le refermer
import Quickshell
import Quickshell.Hyprland
import QtQuick

Bloc {
    id: bureaux
    readonly property int fixes: 4

    // espace spécial ouvert sur l'écran actif, sans le préfixe « special: » ; "" si aucun
    readonly property string special: {
        const m = Hyprland.focusedMonitor
        if (!m) return ""
        return (speciaux[m.name] ?? m.lastIpcObject?.specialWorkspace?.name ?? "").replace(/^special:/, "")
    }
    // touche du raccourci Hyprland de chaque espace (hyprland.lua) ; à défaut, l'initiale du nom
    readonly property var lettres: ({ "magic": "S", "mail": "M", "mail-edit": "L", "spotify": "Y" })
    readonly property string lettre: lettres[special] ?? special.charAt(0).toUpperCase()

    property var speciaux: ({})                 // par écran, tenu à jour par les événements
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name !== "activespecial") return
            const i = event.data.lastIndexOf(",")       // « special:nom,DP-1 » ou « ,DP-1 » à la fermeture
            bureaux.speciaux = Object.assign({}, bureaux.speciaux, { [event.data.slice(i + 1)]: event.data.slice(0, i) })
        }
    }

    Row {
        spacing: 4

        Repeater {
            // ScriptModel conserve les boutons existants quand la liste change
            model: ScriptModel {
                values: {
                    const ids = Array.from({ length: bureaux.fixes }, (_, i) => i + 1)
                    for (const w of Hyprland.workspaces.values)
                        if (w.id > bureaux.fixes) ids.push(w.id)    // les espaces spéciaux sont négatifs
                    return ids.sort((a, b) => a - b)
                }
            }

            Rectangle {
                id: bureau
                required property int modelData
                // null si le bureau est vide : Hyprland ne le crée qu'à l'usage
                readonly property var hypr: Hyprland.workspaces.values.find(w => w.id === modelData) ?? null
                readonly property bool actif: Hyprland.focusedWorkspace?.id === modelData
                readonly property bool urgent: hypr?.urgent ?? false
                readonly property bool enSpecial: actif && bureaux.special !== ""

                implicitWidth: 30       // largeur fixe : le gras ne décale rien
                implicitHeight: Theme.hauteurBloc
                radius: 6
                color: zone.containsMouse ? Theme.blocSurvol
                     : urgent ? Theme.critique
                     : actif ? Theme.accent : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: bureau.enSpecial ? bureaux.lettre : bureau.modelData
                    color: bureau.actif || bureau.urgent || zone.containsMouse ? Theme.clair
                         : bureau.hypr ? Theme.texte : Theme.discret
                    font.family: Theme.police
                    font.pixelSize: Theme.taille
                    font.bold: bureau.actif
                }
                MouseArea {
                    id: zone
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    // syntaxe Lua de Hyprland 0.55
                    onClicked: Hyprland.dispatch(bureau.enSpecial
                        ? "hl.dsp.workspace.toggle_special(" + JSON.stringify(bureaux.special) + ")"
                        : "hl.dsp.focus({ workspace = " + bureau.modelData + " })")
                }
            }
        }
    }
}
