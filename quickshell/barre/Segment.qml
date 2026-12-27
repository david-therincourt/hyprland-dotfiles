// Zone cliquable dans une pastille partagée ; son fond ne se colore qu'en cas d'alerte
import QtQuick

Rectangle {
    id: segment
    property color fond: "transparent"
    default property alias contenu: rangee.data
    signal menuDemande(real x)                  // clic gauche ; x : milieu du segment dans la barre
    signal configuration()                      // clic droit

    readonly property bool colore: fond.a > 0
    implicitWidth: rangee.implicitWidth + 12
    implicitHeight: Theme.hauteurBloc
    radius: 6
    color: !zone.containsMouse ? fond : colore ? Qt.lighter(fond, 1.2) : Theme.blocSurvol

    MouseArea {
        id: zone
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton) segment.configuration()
            else segment.menuDemande(segment.mapToItem(null, segment.width / 2, 0).x)
        }
    }
    Row {
        id: rangee
        anchors.centerIn: parent
        height: 16
        spacing: 4
    }
}
