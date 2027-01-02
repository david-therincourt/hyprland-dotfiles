// Couleurs, police et dimensions communes à toute la barre (modèle : style.css de Waybar)
pragma Singleton

import Quickshell
import QtQuick

Singleton {
    // pastilles
    readonly property color bloc:       "#313244"   // fond d'un module
    readonly property color blocSurvol: "#45475a"   // module ou bureau survolé
    readonly property color accent:     "#3f5fbf"   // bouton Menu, bureau en cours, cadre des menus
    readonly property color critique:   "#e64553"   // bureau urgent, CPU ou RAM au-delà de 85 %
    readonly property color clair:      "#ffffff"   // texte sur accent ou critique

    // textes
    readonly property color texte:    "#e0e0e0"
    readonly property color discret:  "#6c7086"

    readonly property color application: "#fab387"  // nom de l'application en cours

    // menus
    readonly property color actif:    "#89dceb"     // choix en cours
    readonly property string rendezVous: "#33d17a"  // vert pour tous les rendez-vous ; "" = couleur de chaque agenda
    readonly property color weekend:  "#89b4fa"     // samedis et dimanches du calendrier
    readonly property color fondMenu: "#f21e1e2e"
    readonly property color survol:   "#33cdd6f4"

    // une couleur par module
    readonly property color message:  "#89b4fa"     // Signal : nombre de nouveaux messages
    readonly property color spotify:  "#1ed760"
    readonly property color radio:    "#94e2d5"
    readonly property color volume:   "#f9e2af"
    readonly property color cpu:      "#a6e3a1"
    readonly property color ram:      "#cba6f7"
    readonly property color debit:    "#89dceb"
    readonly property color profil:   "#e0e0e0"
    readonly property color veille:   "#fab387"     // quand la veille est bloquée
    readonly property color clavier:  "#fab387"     // orange clair
    readonly property color souris:   "#f5c2e7"     // rose clair
    readonly property color disque:   "#b4befe"     // clé ou disque USB monté
    readonly property color imprimante: "#89dceb"   // au repos
    readonly property color pause:    "#f9e2af"     // fond de la pastille : imprimante en pause
    readonly property color reseau:   "#89b4fa"
    readonly property color notification: "#f9e2af" // cloche, quand il y a du nouveau
    readonly property color power:    "#f38ba8"
    readonly property color minuteur: "#fab387"

    readonly property string police: "DejaVu Sans"
    readonly property int taille: 13

    readonly property int hauteurBloc: 24   // hauteur des pastilles
    readonly property int marge: 3          // au-dessus et au-dessous des pastilles
    readonly property int hauteur: hauteurBloc + 2 * marge     // hauteur totale réservée
    readonly property int margeCote: 4      // bords gauche et droit de l'écran
    readonly property int espace: 4         // entre deux pastilles
    readonly property int rembourrage: 10   // à l'intérieur, à gauche et à droite
    readonly property int rayonBloc: 8
    readonly property int rayon: 10         // coins des menus
}
