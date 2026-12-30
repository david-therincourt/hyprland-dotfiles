// Serveur de notifications (remplace mako ou dunst), partagé par la cloche, les bulles et le menu
// L'historique reste en mémoire : rien n'est écrit sur le disque
pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import QtQuick

Singleton {
    id: notifs
    readonly property int duree: 6000           // affichage d'une bulle, en ms
    readonly property int bullesMaxi: 3
    readonly property int historiqueMaxi: 50

    signal recue(var n)                         // nouvelle notification

    // ------------------------------------------------------------ réception
    NotificationServer {
        id: serveur
        keepOnReload: true
        persistenceSupported: true
        bodySupported: true
        actionsSupported: true
        imageSupported: true
        onNotification: n => {
            if (n.lastGeneration) { n.tracked = true; return }      // rechargement de la barre
            if (n.transient && notifs.silencieux && !notifs.urgente(n)) return
            n.tracked = true
            notifs.annoncer(n)
            notifs.recue(n)
        }
    }
    // une application peut modifier une notification déjà affichée (téléchargement, morceau suivant…)
    Instantiator {
        model: serveur.trackedNotifications
        Connections {
            required property var modelData
            target: modelData
            function onSummaryChanged() { notifs.annoncer(modelData) }
            function onBodyChanged() { notifs.annoncer(modelData) }
        }
    }

    function urgente(n) { return n?.urgency === NotificationUrgency.Critical }

    function annoncer(n) {
        const connus = {}
        for (const v of serveur.trackedNotifications.values) if (infos[v.id]) connus[v.id] = infos[v.id]
        connus[n.id] = { t: Date.now(), lu: menuOuvert }
        memoire.infos = JSON.stringify(connus)

        if (!menuOuvert && (urgente(n) || (!silencieux && !muettes.some(m => vientDe(n, m))))) {
            const ids = [n.id, ...idsBulles.filter(i => i !== n.id)], chassees = []
            // trop de bulles : la plus ancienne non urgente s'efface
            while (ids.length > bullesMaxi) {
                let i = ids.length - 1
                while (i > 0 && urgente(trouver(ids[i]))) i--
                chassees.push(ids.splice(i > 0 ? i : ids.length - 1, 1)[0])
            }
            idsBulles = ids
            for (const id of chassees) { const v = trouver(id); if (v?.transient) v.expire() }
        }
        for (const vieille of liste.slice(historiqueMaxi)) vieille.expire()
    }

    // ------------------------------------------------------------ listes
    property var idsBulles: []
    readonly property var infos: JSON.parse(memoire.infos)      // { id: { t: date, lu: oui/non } }
    readonly property var liste: [...serveur.trackedNotifications.values]
        .sort((a, b) => (infos[b.id]?.t ?? 0) - (infos[a.id]?.t ?? 0) || b.id - a.id)
    readonly property var bulles: liste.filter(n => idsBulles.includes(n.id))
    readonly property var nonLues: liste.filter(n => infos[n.id] && !infos[n.id].lu)
    readonly property bool urgence: nonLues.some(n => urgente(n))

    function trouver(id) { return serveur.trackedNotifications.values.find(n => n.id === id) ?? null }

    function lire(ids) {
        const i = Object.assign({}, infos)
        for (const id of ids) if (i[id]) i[id] = { t: i[id].t, lu: true }
        memoire.infos = JSON.stringify(i)
    }
    // retire la bulle ; la notification reste dans le menu, sauf si l'application n'en veut pas
    function masquer(n) {
        idsBulles = idsBulles.filter(i => i !== n.id)
        if (n.transient) n.expire()
    }
    function fermer(n) { idsBulles = idsBulles.filter(i => i !== n.id); n.dismiss() }
    function toutEffacer() { for (const n of [...liste]) fermer(n) }

    // clic : action par défaut de l'application, s'il y en a une
    function ouvrir(n) {
        lire([n.id])
        const action = n.actions.find(a => a.identifier === "default")
        masquer(n)
        if (action) action.invoke()
    }

    property bool menuOuvert: false
    onMenuOuvertChanged: if (menuOuvert) {
        for (const n of [...bulles]) masquer(n)
        lire(liste.map(n => n.id))
        proprietaire.running = true
    }

    // ------------------------------------------------------------ affichage du texte
    // toujours en texte brut : une notification ne peut ni se déguiser ni charger d'image distante
    function nettoyer(s) {
        return (s ?? "").replace(/<br\s*\/?>/gi, "\n")
            .replace(/<\/?(b|i|u|a|p|img|span|font|em|strong|tt|small|big)\b[^>]*>/gi, "")
            .replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&quot;/g, "\"").replace(/&(apos|#39);/g, "'").replace(/&amp;/g, "&")
            .trim()
    }
    function image(n) {
        if (/^(image:|file:|\/)/.test(n?.image ?? "")) return n.image.startsWith("/") ? "file://" + n.image : n.image
        const i = n?.appIcon ?? ""
        if (i.startsWith("file:")) return i
        if (i.startsWith("/")) return "file://" + i
        return i === "" ? "" : Quickshell.iconPath(i, true)
    }
    function heure(n) {
        const t = infos[n?.id]?.t
        if (!t) return ""
        const d = new Date(t)
        return Dates.formater(d, Dates.memeJour(d, Dates.maintenant) ? "HH:mm" : "d MMM HH:mm")
    }

    // ------------------------------------------------------------ ne pas déranger
    // heures : 0 = non, -1 = sans limite, sinon durée ; les urgences passent toujours
    readonly property alias silence: memoire.silence
    readonly property bool silencieux: memoire.silence !== 0
    property int resteSilence: 0                // en minutes
    function taire(heures) {
        memoire.silence = heures
        memoire.finSilence = heures > 0 ? Date.now() + heures * 3600000 : 0
        verifierSilence()
        if (heures !== 0) for (const n of [...bulles]) if (!urgente(n)) masquer(n)
    }
    function verifierSilence() {
        if (memoire.silence <= 0) return
        resteSilence = Math.ceil((memoire.finSilence - Date.now()) / 60000)
        if (resteSilence <= 0) memoire.silence = 0
    }
    Timer { interval: 5000; repeat: true; running: notifs.silence > 0; onTriggered: notifs.verifierSilence() }

    PersistentProperties {
        id: memoire
        reloadableId: "barre-notifications"
        property string infos: "{}"
        property int silence: 0
        property real finSilence: 0
        onReloaded: notifs.verifierSilence()
    }

    // ------------------------------------------------------------ applications sans bulle
    // conservé d'une session à l'autre : ~/.local/state/quickshell/by-shell/<id>/notifications.json
    property var muettes: []                    // mots en minuscules, ex. ["signal"]
    function vientDe(n, mot) {
        return (n.desktopEntry + " " + n.appName).toLowerCase().split(/[^a-z0-9]+/).includes(mot)
    }
    function regler(mot, muette) {
        muettes = [...muettes.filter(m => m !== mot), ...(muette ? [mot] : [])]
        fichier.setText(JSON.stringify({ muettes: muettes }))
    }
    FileView {
        id: fichier
        path: Quickshell.statePath("notifications.json")
        printErrors: false                      // le fichier n'existe pas au premier lancement
        onLoaded: {
            try { notifs.muettes = JSON.parse(text())?.muettes ?? [] } catch (e) { notifs.muettes = [] }
        }
    }

    // ------------------------------------------------------------ autre service encore actif ?
    property string autre: ""                   // « mako », « dunst »… ; "" si tout va bien
    property int autrePid: 0
    Process {
        id: proprietaire
        running: true
        command: ["busctl", "--user", "status", "org.freedesktop.Notifications"]
        stderr: StdioCollector {}
        stdout: StdioCollector {
            onStreamFinished: {
                const pid = Number(text.match(/^PID=(\d+)/m)?.[1] ?? 0)
                notifs.autrePid = pid
                notifs.autre = pid === 0 || pid === Quickshell.processId ? "" : text.match(/^Comm=(.*)$/m)?.[1] ?? "un autre service"
            }
        }
    }
    // Quickshell prend la place dès qu'elle se libère
    function remplacerAutre() {
        if (autrePid > 1) arret.running = true
    }
    Process {
        id: arret
        command: ["kill", String(notifs.autrePid)]
        onExited: verification.start()
    }
    Timer { id: verification; interval: 700; onTriggered: proprietaire.running = true }
}
