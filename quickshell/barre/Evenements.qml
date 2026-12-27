// Rendez-vous des agendas de GNOME (CalDAV compris), lus par evenements.py
pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: evenements
    property var liste: []              // { debut, fin, titre, lieu, agenda, couleur }
    property string erreur: ""
    property var voulu: null            // période demandée pendant une lecture

    function cle(d) { return Dates.formater(d, "yyyy-MM-dd") }

    // fin exclue
    function lire(debut, fin) {
        const periode = [cle(debut), cle(fin)]
        if (lecture.running) { voulu = periode; return }
        voulu = null
        lecture.command = ["python3", Quickshell.shellDir + "/evenements.py", ...periode]
        lecture.running = true
    }

    function couleur(e) { return Theme.rendezVous || e.couleur || Theme.actif }

    // événements d'un jour, y compris ceux commencés avant
    function duJour(d) {
        const k = cle(d)
        return liste.filter(e => {
            const premier = e.debut.slice(0, 10)
            return premier === k || (premier < k && e.fin > (e.fin.length === 10 ? k : k + "T00:00"))
        })
    }

    // « 14:30 », « … 03:00 » le dernier jour d'un événement à cheval, « jour » si le jour est entier
    function heure(e, d) {
        const k = cle(d)
        if (e.debut.length === 10) return "jour"
        if (e.debut.slice(0, 10) === k) return e.debut.slice(11)
        return e.fin.slice(0, 10) === k ? "→ " + e.fin.slice(11) : "jour"
    }

    Process {
        id: lecture
        stdout: StdioCollector {
            onStreamFinished: {
                let r
                try { r = JSON.parse(text) }
                catch (e) { evenements.erreur = "Lecture des agendas impossible"; return }
                evenements.liste = r.evenements
                evenements.erreur = r.erreurs.length > 0 ? r.erreurs[0] : ""
            }
        }
        onExited: if (evenements.voulu) {
            const p = evenements.voulu
            Qt.callLater(() => evenements.lire(new Date(p[0] + "T00:00"), new Date(p[1] + "T00:00")))
        }
    }
}
