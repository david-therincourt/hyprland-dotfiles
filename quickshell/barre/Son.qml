// Sortie audio par défaut, partagée par le module et le menu de volume
pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire
import QtQuick

Singleton {
    id: son
    readonly property var sortie: Pipewire.defaultAudioSink
    readonly property var audio: sortie?.audio ?? null
    readonly property bool muet: audio?.muted ?? true
    readonly property real volume: audio?.volume ?? 0       // 0 à 1
    readonly property string texte: !audio ? "--" : Math.round(volume * 100) + " %"

    // toutes les sorties matérielles ou virtuelles, sans les applications
    readonly property var sorties: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream && n.audio)

    function nomDe(n) { return n.description || n.nickname || n.name }
    function regler(v) { if (audio) audio.volume = Math.max(0, Math.min(1, Math.round(v * 100) / 100)) }
    function varier(pas) { regler(volume + pas) }
    function basculerMuet() { if (audio) audio.muted = !audio.muted }
    function choisir(n) { Pipewire.preferredDefaultAudioSink = n }

    // nécessaire pour lire et régler le volume
    PwObjectTracker { objects: [ son.sortie ] }
}
