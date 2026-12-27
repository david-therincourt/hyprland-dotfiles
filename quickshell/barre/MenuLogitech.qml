// Base commune aux menus du clavier et de la souris : batterie, messages, Solaar
import QtQuick

Surgissant {
    id: menu
    required property Peripherique appareil
    property string icone: ""
    property int niveau: -1
    property bool charge: false
    default property alias reglages: corps.data

    largeur: 320
    hauteurMenu: colonne.implicitHeight + 20

    onOuvertChanged: if (ouvert) { appareil.erreur = ""; appareil.lireReglages() }

    function valeur(cle) { return appareil.valeurs[cle] ?? "" }
    function existe(cle) { return appareil.valeurs[cle] !== undefined }

    component Trait: Rectangle { width: parent.width; height: 1; color: Theme.survol }

    Column {
        id: colonne
        width: parent.width
        spacing: 2

        LigneMenu {
            enabled: false
            icone: menu.icone
            texte: menu.appareil.nom + (menu.niveau >= 0 ? " : " + menu.niveau + " %" : "") + (menu.charge ? ", en charge" : "")
            couleur: menu.niveau < 0 || menu.charge || menu.niveau > Logitech.faible ? Theme.actif
                   : menu.niveau > Logitech.critique ? Theme.pause : Theme.critique
            gras: true
        }
        Text {
            visible: text !== ""
            x: 34
            width: parent.width - 42
            bottomPadding: 6
            text: menu.appareil.erreur !== "" ? menu.appareil.erreur
                : menu.appareil.occupe && !menu.appareil.lu ? "Lecture des réglages…"
                : !menu.appareil.occupe && !menu.appareil.present ? "Éteint, en veille, ou Solaar absent" : ""
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            maximumLineCount: 4
            elide: Text.ElideRight
            color: menu.appareil.erreur !== "" ? Theme.critique : Theme.discret
            font.family: Theme.police
            font.pixelSize: 11
        }

        Column {
            id: corps
            visible: menu.appareil.lu
            width: parent.width
            spacing: 2
        }

        Trait {}
        LigneMenu {
            icone: "reglages"
            texte: Logitech.outil ? "Configurer dans Solaar" : "Solaar (non installé)"
            couleur: Logitech.outil ? Theme.texte : Theme.discret
            enabled: Logitech.outil !== null
            onClique: { menu.ouvert = false; Logitech.configurer() }
        }
    }
}
