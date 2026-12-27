// Lecture de /proc toutes les 2 s, une seule fois pour toutes les barres
pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: systeme
    property int cpu: 0         // en %
    property int ram: 0         // en %
    property var precedent: null

    property string interfaceReseau: ""     // celle de la route par défaut, "" si hors ligne
    property real reception: 0              // en octets/s
    property real emission: 0
    property var precedentReseau: null

    function formaterDebit(octets) {
        const ko = octets / 1000
        if (ko < 999.5) return Math.round(ko) + " ko"
        const mo = ko / 1000
        return (mo < 9.95 ? mo.toFixed(1).replace(".", ",") : Math.round(mo)) + " Mo"
    }

    // blocage de la veille automatique (commun à tous les écrans, conservé au rechargement)
    // heures : 0 = veille autorisée, -1 = bloquée sans limite, sinon durée du blocage
    readonly property alias blocageVeille: memoire.heures
    readonly property bool veilleBloquee: memoire.heures !== 0
    property int resteVeille: 0             // minutes avant le retour de la veille

    function bloquerVeille(heures) {
        memoire.heures = heures
        memoire.fin = heures > 0 ? Date.now() + heures * 3600000 : 0
        verifierVeille()
    }
    function verifierVeille() {
        if (memoire.heures <= 0) return
        resteVeille = Math.ceil((memoire.fin - Date.now()) / 60000)
        if (resteVeille <= 0) memoire.heures = 0
    }
    PersistentProperties {
        id: memoire
        reloadableId: "barre-veille"
        property int heures: 0
        property real fin: 0                // en ms
        onReloaded: systeme.verifierVeille()
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: { systeme.verifierVeille(); stat.reload(); meminfo.reload(); route.reload(); dev.reload() }
    }

    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: {
            // cpu  user nice system idle iowait irq softirq steal …
            const t = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number)
            const m = { total: t.reduce((a, b) => a + b, 0), repos: t[3] + t[4] }
            const p = systeme.precedent
            if (p && m.total > p.total)
                systeme.cpu = Math.round(100 * (1 - (m.repos - p.repos) / (m.total - p.total)))
            systeme.precedent = m
        }
    }

    FileView {
        id: route
        path: "/proc/net/route"
        onLoaded: {
            // Iface Destination Gateway Flags RefCnt Use Metric Mask …
            const r = text().trim().split("\n").slice(1).map(l => l.split(/\s+/))
                .filter(c => c[1] === "00000000" && c[7] === "00000000")
                .sort((a, b) => Number(a[6]) - Number(b[6]))
            systeme.interfaceReseau = r.length > 0 ? r[0][0] : ""
        }
    }

    FileView {
        id: dev
        path: "/proc/net/dev"
        onLoaded: {
            // « eth0: octets reçus, 7 autres compteurs, octets émis … »
            const nom = systeme.interfaceReseau
            const l = text().split("\n").find(l => l.trim().startsWith(nom + ":"))
            if (nom === "" || !l) {
                systeme.reception = systeme.emission = 0
                systeme.precedentReseau = null
                return
            }
            const c = l.split(":")[1].trim().split(/\s+/).map(Number)
            const m = { nom: nom, t: Date.now(), recu: c[0], emis: c[8] }
            const p = systeme.precedentReseau
            if (p && p.nom === nom && m.t > p.t) {
                const s = (m.t - p.t) / 1000
                systeme.reception = Math.max(0, (m.recu - p.recu) / s)
                systeme.emission  = Math.max(0, (m.emis - p.emis) / s)
            }
            systeme.precedentReseau = m
        }
    }

    FileView {
        id: meminfo
        path: "/proc/meminfo"
        onLoaded: {
            const lire = nom => Number(text().match(new RegExp(nom + ":\\s+(\\d+)"))[1])
            systeme.ram = Math.round(100 * (1 - lire("MemAvailable") / lire("MemTotal")))
        }
    }
}
