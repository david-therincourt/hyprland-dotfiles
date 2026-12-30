// Signal : application, fenêtre et nouveaux messages (d'après ses notifications)
pragma Singleton

import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Wayland
import QtQuick

Singleton {
    id: signal_
    readonly property var noms: ["org.signal.signal", "signal-desktop", "signal"]   // Flatpak, paquet Debian

    readonly property var application: DesktopEntries.applications.values.find(a => noms.includes(a.id.toLowerCase())) ?? null
    readonly property string icone: application ? Quickshell.iconPath(application.icon, true) : ""
    readonly property var fenetre: ToplevelManager.toplevels.values.find(t => noms.includes(t.appId.toLowerCase())) ?? null
    readonly property bool active: fenetre !== null && ToplevelManager.activeToplevel === fenetre
    // fenêtre fermée, mais Signal encore présent dans le tray
    readonly property bool reduit: SystemTray.items.values.some(i => /\bsignal\b/i.test(i.id + " " + i.title + " " + i.tooltipTitle))
    readonly property bool ouvert: fenetre !== null || reduit

    // ------------------------------------------------------------ nouveaux messages
    readonly property alias nouveaux: memoire.nouveaux
    onActiveChanged: if (active) memoire.nouveaux = 0
    Connections {
        target: Notifs
        function onRecue(n) { if (Notifs.vientDe(n, "signal") && !signal_.active) memoire.nouveaux++ }
    }
    PersistentProperties {
        id: memoire
        reloadableId: "barre-signal"
        property int nouveaux: 0
    }

    // ------------------------------------------------------------ actions
    readonly property bool bulles: !Notifs.muettes.includes("signal")
    function basculerBulles() { Notifs.regler("signal", bulles) }

    function afficher() {
        memoire.nouveaux = 0
        if (fenetre) { fenetre.activate(); return }
        if (!application || attente.running) return     // un second clic ne relance pas Signal
        attente.start()
        application.execute()                           // réaffiche aussi la fenêtre s'il est dans le tray
    }
    function fermer() { if (fenetre) fenetre.close() }
    Timer { id: attente; interval: 5000 }
    readonly property bool demarrage: attente.running && !ouvert
}
