// Texte d'une pastille, raccourci par « … » quand la place manque
import QtQuick
import QtQuick.Layouts

Text {
    id: texte
    property int largeurMaxi: 10000

    visible: text !== ""
    textFormat: Text.PlainText
    elide: Text.ElideRight
    color: Theme.texte
    font.family: Theme.police
    font.pixelSize: Theme.taille

    // largeur du texte complet, mesurée à part pour ne pas dépendre de la coupure
    TextMetrics { id: mesure; font: texte.font; text: texte.text }
    Layout.fillWidth: true
    Layout.minimumWidth: 0
    Layout.preferredWidth: Math.min(largeurMaxi, Math.ceil(mesure.advanceWidth) + 1)
    Layout.maximumWidth: Layout.preferredWidth
}
