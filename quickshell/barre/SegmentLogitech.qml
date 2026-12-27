// Clavier ou souris Logitech ; le pourcentage n'apparaît que si la batterie est faible
import QtQuick

Segment {
    id: appareil
    property string icone: ""
    property color teinte: Theme.texte
    property bool present: false
    property bool charge: false
    property int niveau: -1

    readonly property bool critique: present && !charge && niveau >= 0 && niveau <= Logitech.critique
    readonly property bool faible: present && !charge && niveau >= 0 && niveau <= Logitech.faible
    readonly property color couleur: !present ? Theme.discret : critique ? Theme.clair : faible ? Theme.bloc : teinte

    fond: critique ? Theme.critique : faible ? Theme.pause : "transparent"
    onConfiguration: Logitech.configurer()

    Icone { nom: appareil.icone; couleur: appareil.couleur }
    Text {
        visible: appareil.faible
        anchors.verticalCenter: parent.verticalCenter
        text: appareil.niveau + " %"
        color: appareil.couleur
        font.family: Theme.police
        font.pixelSize: Theme.taille
    }
    Icone {
        visible: appareil.present && appareil.charge
        anchors.verticalCenter: parent.verticalCenter
        nom: "performance"
        couleur: appareil.couleur
        cote: 11
    }
}
