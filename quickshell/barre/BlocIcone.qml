// Pastille cliquable avec une icône seule : profil, veille, power
import QtQuick

Bloc {
    id: bouton
    property string icone: ""
    property color couleur: Theme.texte
    cliquable: true
    Icone { nom: bouton.icone; couleur: bouton.couleur }
}
