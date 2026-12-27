// Pastille arrondie : base de tous les modules de la barre
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: bloc
    property color fond: Theme.bloc
    property bool cliquable: false
    property alias boutons: zone.acceptedButtons
    default property alias contenu: rangee.data
    signal clique(var mouse)
    signal molette(int sens)                    // +1 vers le haut, -1 vers le bas

    // milieu de la pastille dans la barre, pour centrer un menu dessous
    function milieu() { return bloc.mapToItem(null, bloc.width / 2, 0).x }

    implicitWidth: Math.ceil(rangee.implicitWidth) + 2 * Theme.rembourrage
    implicitHeight: Theme.hauteurBloc
    radius: Theme.rayonBloc
    color: !cliquable || !zone.containsMouse ? fond : fond === Theme.bloc ? Theme.blocSurvol : Qt.lighter(fond, 1.2)

    MouseArea {
        id: zone
        anchors.fill: parent
        enabled: bloc.cliquable
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => bloc.clique(mouse)
        onWheel: wheel => { if (wheel.angleDelta.y !== 0) bloc.molette(wheel.angleDelta.y > 0 ? 1 : -1) }
    }
    RowLayout {
        id: rangee
        anchors { fill: parent; leftMargin: Theme.rembourrage; rightMargin: Theme.rembourrage }
        spacing: 6
    }
}
