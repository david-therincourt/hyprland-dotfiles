// Un appareil Logitech, lu et réglé par la commande « solaar »
// Les commandes passent une par une : deux accès simultanés perturbent l'appareil
import Quickshell
import Quickshell.Io
import QtQuick

Scope {
    id: appareil
    required property string nom                // nom donné par « solaar show »
    property bool present: false                // a répondu à la dernière commande
    property bool lu: false                     // réglages lus au moins une fois
    property int batterie: -1                   // en %, -1 si inconnue
    property bool charge: false
    property var valeurs: ({})                  // { "fn-swap": "False", dpi: "1000", … }
    property var choix: ({})                    // valeurs permises : { backlight: ["Disabled", …] }
    property string erreur: ""
    readonly property bool occupe: commande.running

    function lireBatterie() { ajouter(["show", nom], "batterie") }
    function lireReglages() { ajouter(["config", nom], "reglages") }

    // l'affichage change tout de suite ; l'envoi attend la fin des clics répétés
    property var attente: ({})
    function regler(cle, valeur) {
        erreur = ""
        valeurs = Object.assign({}, valeurs, { [cle]: String(valeur) })
        attente = Object.assign({}, attente, { [cle]: String(valeur) })
        envoi.restart()
    }
    Timer {
        id: envoi
        interval: 500
        onTriggered: {
            for (const cle in appareil.attente) appareil.ajouter(["config", appareil.nom, cle, appareil.attente[cle]], "ecriture")
            appareil.attente = {}
        }
    }

    // ------------------------------------------------------------ file d'attente
    property var file: []
    property string genre: ""
    function ajouter(args, genre) {
        if (genre !== "ecriture" && file.some(t => t.genre === genre)) return
        file = [...file, { args: args, genre: genre }]
        suivante()
    }
    function suivante() {
        if (commande.running || file.length === 0) return
        const t = file[0]
        file = file.slice(1)
        genre = t.genre
        commande.command = ["solaar", ...t.args]
        commande.running = true
    }

    Process {
        id: commande
        environment: ({ LC_ALL: "C" })          // réponses en anglais, pour l'analyse
        stdout: StdioCollector { id: sortie }
        stderr: StdioCollector { id: messages }
        onExited: code => {
            appareil.traiter(code, sortie.text, messages.text)
            Qt.callLater(appareil.suivante)
        }
    }

    function traiter(code, texte, messages) {
        const probleme = messages.trim().split("\n").filter(l => /error|exception/i.test(l)).pop() ?? ""
        if (/no (online |supported )?device found/i.test(messages)) { present = false; return }
        if (genre === "ecriture") {
            if (code !== 0) erreur = probleme.replace(/^.*?(error|exception)\s*:\s*/i, "") || "Réglage refusé"
            if (code !== 0) lireReglages()
            return
        }
        if (code !== 0) return
        if (genre === "batterie") {
            // « Battery: 80%, 0. » ou « Battery: 80%, discharging. »
            const m = texte.match(/Battery: (\d+)%[^,]*, *([^.,]+)/)
            present = m !== null
            if (!m) return
            batterie = Number(m[1])
            charge = /^[1-4]$/.test(m[2]) || /recharg|slow|full/i.test(m[2])
        } else {
            const v = {}, c = {}
            let permis = null
            for (const l of texte.split("\n")) {
                const p = l.match(/possible values: one of \[ ?(.*?) ?\]/)
                if (p) { permis = p[1].split(", "); continue }
                const r = l.match(/^([\w-]+) = (.*)$/)
                if (!r) continue
                if (!r[2].startsWith("?")) {
                    v[r[1]] = r[2].trim()
                    if (permis) c[r[1]] = permis
                }
                permis = null
            }
            present = true
            lu = true
            choix = c
            valeurs = Object.assign(v, attente)     // garde ce qui n'est pas encore envoyé
        }
    }
}
