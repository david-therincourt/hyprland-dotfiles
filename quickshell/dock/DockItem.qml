// ~/.config/quickshell/dock/DockItem.qml
// Clic gauche : ouvrir / activer (clics répétés = fenêtre suivante)
// Clic milieu : nouvelle instance
import QtQuick
import Quickshell
import Quickshell.Widgets

Item {
    id: item

    required property var modelData
    property var dock

    readonly property bool isSep: modelData.separator === true
    readonly property var entry: isSep ? null : modelData.entry
    readonly property var windows: isSep ? [] : modelData.windows
    readonly property bool running: windows.length > 0
    readonly property bool active: windows.some(w => w.activated)
    readonly property string label: entry ? entry.name : (modelData.id ?? "")

    width: isSep ? 9 : dock.cell
    height: dock.cell
    z: mouse.containsMouse ? 1 : 0

    function launch() {
        if (entry) entry.execute();
        else Quickshell.execDetached([modelData.id]);
    }

    function focusNext() {
        const i = windows.findIndex(w => w.activated);
        const next = windows[(i + 1) % windows.length];
        next.activate();
    }

    // Séparateur
    Rectangle {
        visible: item.isSep
        anchors.centerIn: parent
        width: 1
        height: item.dock.iconSize * 0.7
        color: item.dock.borderColor
    }

    // Fond au survol
    Rectangle {
        visible: !item.isSep
        anchors.fill: parent
        anchors.margins: 2
        radius: 14
        color: mouse.containsMouse ? item.dock.hoverColor : "transparent"
        Behavior on color { ColorAnimation { duration: 150 } }
    }

    // Icône (grossit vers le haut au survol)
    IconImage {
        visible: !item.isSep
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -2
        implicitSize: item.dock.iconSize
        source: {
            const name = item.entry?.icon || item.modelData.id || "";
            return Quickshell.iconPath(name, true) || Quickshell.iconPath("application-x-executable");
        }
        transformOrigin: Item.Bottom
        scale: mouse.containsMouse ? item.dock.hoverScale : 1
        Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
    }

    // Indicateur : point = ouvert, pilule colorée = fenêtre active
    Rectangle {
        visible: item.running
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 3
        height: 4
        radius: 2
        width: item.active ? 14 : 4
        color: item.active ? item.dock.accent : item.dock.fg
        opacity: item.active ? 1 : 0.6
        Behavior on width { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
    }

    // Infobulle
    Rectangle {
        visible: mouse.containsMouse && !item.isSep && item.label !== ""
        anchors.horizontalCenter: parent.horizontalCenter
        y: -height - item.dock.extra - 6
        width: tip.implicitWidth + 20
        height: tip.implicitHeight + 10
        radius: 10
        color: Qt.rgba(0.086, 0.086, 0.118, 0.85)
        border.width: 1
        border.color: item.dock.borderColor

        Text {
            id: tip
            anchors.centerIn: parent
            text: item.label
            color: item.dock.fg
            font.pixelSize: 12
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: !item.isSep
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        onClicked: (ev) => {
            if (ev.button === Qt.MiddleButton || !item.running) item.launch();
            else item.focusNext();
        }
    }
}
