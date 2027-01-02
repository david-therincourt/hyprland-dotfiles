//@ pragma UseQApplication
//@ pragma IconTheme Adwaita
// UseQApplication : indispensable aux menus du tray
// IconTheme : hors de GNOME, aucun thème d'icônes n'est choisi par défaut
//
// ~/.config/quickshell/barre/shell.qml
// Barre Quickshell pour Hyprland 0.55          Lancement : qs -c barre
//
//   [ apps | bureaux | application ]   [ date/heure ]   [ modules | tray | power ]

import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

ShellRoot {
    Bulles {}                               // notifications, sur l'écran actif
    Lanceur { id: lanceur }                 // un seul pour tous les écrans

    // radio au centre de l'écran actif, par raccourci : qs -c barre ipc call radio basculer
    MenuRadio { id: radioCentree }
    IpcHandler {
        target: "radio"
        function basculer(): void { if (radioCentree.ouvert) radioCentree.ouvert = false; else radioCentree.ouvrirAuCentre() }
    }

    Variants {
        model: Quickshell.screens           // une barre par écran

        PanelWindow {
            id: barre
            required property var modelData
            screen: modelData

            anchors { top: true; left: true; right: true }
            implicitHeight: Theme.hauteur
            color: "transparent"

            MenuSpotify { id: menuSpotify; screen: barre.modelData }
            MenuRadio { id: menuRadio; screen: barre.modelData }
            MenuVolume { id: menuVolume; screen: barre.modelData }
            MenuProfil { id: menuProfil; screen: barre.modelData }
            MenuDisques { id: menuDisques; screen: barre.modelData }
            MenuImprimante { id: menuImprimante; screen: barre.modelData }
            MenuCalendrier { id: menuCalendrier; screen: barre.modelData }
            MenuHorloge { id: menuHorloge; screen: barre.modelData }
            MenuReseau { id: menuReseau; screen: barre.modelData }
            MenuVeille { id: menuVeille; screen: barre.modelData }
            MenuClavier { id: menuClavier; screen: barre.modelData }
            MenuSouris { id: menuSouris; screen: barre.modelData }
            MenuNotifications { id: menuNotifications; screen: barre.modelData }
            MenuSignal { id: menuSignal; screen: barre.modelData }
            MenuPower { id: menuPower; screen: barre.modelData }

            // -------------------------------------------- gauche
            RowLayout {
                anchors { left: parent.left; leftMargin: Theme.margeCote; right: horloge.left; rightMargin: Theme.espace; verticalCenter: parent.verticalCenter }
                spacing: Theme.espace

                Bloc {
                    fond: Theme.accent
                    cliquable: true
                    onClique: lanceur.ouvrirAuCentre(barre.modelData)
                    Icone { nom: "apps"; cote: 14; couleur: Theme.clair }
                    Text { text: "Menu"; color: Theme.clair; font.family: Theme.police; font.pixelSize: Theme.taille }
                }
                Bureaux {}
                NomApp { Layout.fillWidth: true; Layout.maximumWidth: implicitWidth }   // coupé s'il touche l'horloge
                Item { Layout.fillWidth: true }                                         // pousse le tout à gauche
            }

            // -------------------------------------------- centre
            Horloge {
                id: horloge
                anchors.centerIn: parent
                onCalendrierDemande: x => { menuCalendrier.centreX = x; menuCalendrier.ouvert = true }
                onActionsDemandees: x => { menuHorloge.centreX = x; menuHorloge.ouvert = true }
            }

            // -------------------------------------------- droite
            RowLayout {
                id: droite
                // si la place manque, seuls le titre Spotify et le nom de la radio sont raccourcis
                readonly property real place: parent.width - horloge.x - horloge.width - Theme.margeCote - Theme.espace
                readonly property real reductible: radio.implicitWidth - radio.largeurMini
                                                 + spotify.implicitWidth - spotify.largeurMini
                width: Math.max(implicitWidth - reductible, Math.min(implicitWidth, place))
                anchors { right: parent.right; rightMargin: Theme.margeCote; verticalCenter: parent.verticalCenter }
                spacing: Theme.espace

                // modules : en ajouter d'autres ici
                /*Signal {
                    visible: LecteurSignal.application !== null || LecteurSignal.fenetre !== null
                    onMenuDemande: x => { menuSignal.centreX = x; menuSignal.ouvert = true }
                }*/
                Spotify {
                    id: spotify
                    Layout.fillWidth: true
                    Layout.minimumWidth: largeurMini
                    Layout.maximumWidth: implicitWidth
                    onMenuDemande: x => { menuSpotify.centreX = x; menuSpotify.ouvert = true }
                }
                Radio {
                    id: radio
                    Layout.fillWidth: true
                    Layout.minimumWidth: largeurMini
                    Layout.maximumWidth: implicitWidth
                    onMenuDemande: x => { menuRadio.centreX = x; menuRadio.ouvert = true }
                }
                Volume { onMenuDemande: x => { menuVolume.centreX = x; menuVolume.ouvert = true } }
                Performances {}
                // débit réseau masqué : décommenter cette ligne pour l'afficher
                // Debit {}
                Energie {
                    fenetre: barre
                    onProfilDemande: x => { menuProfil.centreX = x; menuProfil.ouvert = true }
                    onVeilleDemandee: x => { menuVeille.centreX = x; menuVeille.ouvert = true }
                }
                Disque { onMenuDemande: x => { menuDisques.centreX = x; menuDisques.ouvert = true } }
                Appareils {
                    onClavierDemande: x => { menuClavier.centreX = x; menuClavier.ouvert = true }
                    onSourisDemandee: x => { menuSouris.centreX = x; menuSouris.ouvert = true }
                    onImprimanteDemandee: x => { menuImprimante.centreX = x; menuImprimante.ouvert = true }
                    onReseauDemande: x => { menuReseau.centreX = x; menuReseau.ouvert = true }
                }
                Tray { visible: !vide; fenetre: barre }
                Cloche { onMenuDemande: x => { menuNotifications.centreX = x; menuNotifications.ouvert = true } }
                BlocIcone { icone: "power"; couleur: Theme.power; onClique: menuPower.ouvert = true }
            }
        }
    }
}
