// Accès à Spotify : lecture par MPRIS, fenêtre par sa classe (appId)
pragma Singleton

import Quickshell
import Quickshell.Services.Mpris
import Quickshell.Wayland
import QtQuick

Singleton {
    // application installée : paquet Debian, Flatpak ou Snap ; null si absente
    readonly property var application: DesktopEntries.applications.values
        .find(a => ["spotify", "com.spotify.Client", "spotify_spotify"].includes(a.id)) ?? null
    readonly property string icone: application ? Quickshell.iconPath(application.icon, true) : ""

    readonly property var lecteur: Mpris.players.values
        .find(p => p.dbusName.startsWith("org.mpris.MediaPlayer2.spotify")) ?? null
    readonly property var fenetre: ToplevelManager.toplevels.values
        .find(t => t.appId.toLowerCase() === "spotify") ?? null

    readonly property bool ouvert: lecteur !== null
    readonly property bool enLecture: lecteur?.isPlaying ?? false
    readonly property string titre: lecteur?.trackTitle ?? ""
    readonly property string artiste: lecteur?.trackArtist ?? ""
    readonly property string album: lecteur?.trackAlbum ?? ""
    readonly property string pochette: lecteur?.trackArtUrl ?? ""

    // Spotify met quelques secondes à démarrer : un second clic ne le relance pas
    function lancer() {
        if (!application || attente.running) return
        attente.start()
        application.execute()
    }
    Timer { id: attente; interval: 8000 }
    readonly property bool demarrage: attente.running && !ouvert

    function basculer()  { if (lecteur?.canTogglePlaying) lecteur.togglePlaying() }
    function precedent() { if (lecteur?.canGoPrevious) lecteur.previous() }
    function suivant()   { if (lecteur?.canGoNext) lecteur.next() }
    function afficher() {
        if (fenetre) fenetre.activate()
        else if (lecteur?.canRaise) lecteur.raise()     // fenêtre fermée ou réduite dans le tray
    }
}
