// ~/.config/quickshell/dock/Dock.qml
import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: root

    // ================= Réglages =================
    // Identifiants des fichiers .desktop (sans ".desktop")
    property var pinned: [
    	"chromium",
    	"org.mozilla.thunderbird_esr",
    	"org.signal.Signal",
    	"org.gnome.Calendar",
    	"io.github.alainm23.planify",
    	"org.gnome.Nautilus",
    	"org.gnome.TextEditor",
    	"marktext",
    	"thonny",
    	"com.microsoft.VSCode",
    	"com.bitwarden.desktop",
    	"spotify",
    	"org.localsend.localsend_app",
    	"com.anthropic.Claude",
    	]
    property int iconSize: 44
    property real hoverScale: 1.5        // grossissement au survol
    property bool autoHide: true         // false = toujours visible (réserve la place)
    property int bottomMargin: 10
    property int hideDelay: 1500          // ms avant masquage

    property color bg: Qt.rgba(0.086, 0.086, 0.118, 0.55)
    property color borderColor: Qt.rgba(1, 1, 1, 0.10)
    property color hoverColor: Qt.rgba(1, 1, 1, 0.12)
    property color accent: "#89b4fa"
    property color fg: "#e6e6f0"
    property int radius: 22
    // ============================================

    readonly property int cell: iconSize + 12
    readonly property int extra: Math.ceil(iconSize * (hoverScale - 1))
    readonly property int tooltipSpace: 40

    property bool shown: !autoHide
    readonly property bool hovering: dockHover.hovered || hotHover.hovered

    onHoveringChanged: {
        if (hovering) {
            hideTimer.stop();
            shown = true;
        } else if (autoHide) {
            hideTimer.restart();
        }
    }

    Timer {
        id: hideTimer
        interval: root.hideDelay
        onTriggered: root.shown = false
    }

    // ---------- Fenêtre layer-shell ----------
    anchors.bottom: true
    implicitWidth: Math.max(dockBg.width + 2 * extra, 200)
    implicitHeight: cell + bottomMargin + extra + tooltipSpace
    color: "transparent"
    exclusiveZone: autoHide ? 0 : cell + bottomMargin
    WlrLayershell.namespace: "qs-dock"
    WlrLayershell.layer: WlrLayer.Top

    // Zone cliquable : le dock s'il est affiché, sinon une fine bande en bas
    mask: Region { item: root.shown ? dockBg : hotspot }

    // ---------- Données ----------
    function lookup(id) {
        if (!id) return null;
        return DesktopEntries.heuristicLookup(id) ?? DesktopEntries.byId(id);
    }

    // Épinglés + applis ouvertes non épinglées (séparées par un trait)
    readonly property var apps: {
        const pinnedItems = [];
        const others = [];
        const byKey = {};

        for (const id of root.pinned) {
            const item = { id: id, entry: lookup(id), windows: [] };
            pinnedItems.push(item);
            byKey[id.toLowerCase()] = item;
        }

        for (const t of ToplevelManager.toplevels.values) {
            const appId = t.appId || "";
            if (appId === "") continue;
            const key = appId.toLowerCase();
            let item = byKey[key];
            if (!item) {
                const entry = lookup(appId);
                item = pinnedItems.find(p => entry && p.entry === entry);
                if (!item) {
                    item = { id: appId, entry: entry, windows: [] };
                    others.push(item);
                }
                byKey[key] = item;
            }
            item.windows.push(t);
        }

        return others.length > 0
            ? pinnedItems.concat([{ separator: true }], others)
            : pinnedItems;
    }

    // ---------- Bande de détection (dock masqué) ----------
    Item {
        id: hotspot
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: dockBg.width
        height: 4
        HoverHandler { id: hotHover }
    }

    // ---------- Dock ----------
    Rectangle {
        id: dockBg
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.shown ? parent.height - root.bottomMargin - height : parent.height + 2
        Behavior on y { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

        width: row.implicitWidth + 16
        height: root.cell
        radius: root.radius
        color: root.bg
        border.width: 1
        border.color: root.borderColor

        HoverHandler { id: dockHover }

        Row {
            id: row
            anchors.centerIn: parent
            spacing: 2

            Repeater {
                model: root.apps
                delegate: DockItem { dock: root }
            }
        }
    }
}
