// Pastille icône + valeur : volume, CPU, RAM, débit
import QtQuick
import QtQuick.Layouts

Bloc {
    id: mesure
    property string icone: ""
    property string valeur: ""
    property string gabarit: "88 %"     // largeur minimale, pour que la barre ne bouge pas
    property color couleur: Theme.texte

    Icone { nom: mesure.icone; couleur: mesure.couleur }
    Text {
        Layout.minimumWidth: Math.ceil(reference.advanceWidth)
        horizontalAlignment: Text.AlignRight
        text: mesure.valeur
        color: mesure.couleur
        font.family: Theme.police
        font.pixelSize: Theme.taille
        TextMetrics { id: reference; font.family: Theme.police; font.pixelSize: Theme.taille; text: mesure.gabarit }
    }
}
