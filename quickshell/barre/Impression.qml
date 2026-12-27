// État de CUPS et commandes d'impression, partagés par le module et le menu
pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: impression
    property bool pret: false           // première lecture faite
    property bool actif: false          // CUPS répond
    property var imprimantes: []        // { nom, enPause, imprime }
    property var travaux: []            // { id, qui, taille }
    property string erreur: ""          // message de la dernière commande en échec

    readonly property var enPause: imprimantes.filter(i => i.enPause).map(i => i.nom)
    readonly property string etat: !pret ? "libre" : !actif ? "erreur" : enPause.length > 0 ? "pause"
                                 : travaux.length > 0 ? "occupe" : "libre"

    // outil de configuration, null s'il n'est pas installé
    readonly property var outil: {
        DesktopEntries.applications.values      // relance la recherche une fois les applications chargées
        return DesktopEntries.byId("system-config-printer")
    }

    function actualiser() { lecture.running = true }
    function annuler(id)  { executer(["cancel", id]) }
    function toutAnnuler() { executer(["cancel", "-a"]) }
    function relancer(noms) { if (noms.length > 0) executer(["/usr/sbin/cupsenable", ...noms]) }
    function configurer() { if (outil) outil.execute() }

    function executer(commande) {
        // la liste remonte après une annulation : un double-clic viserait la ligne suivante
        if (action.running || pauseClic.running) return
        pauseClic.start()
        erreur = ""
        action.command = commande
        action.running = true
    }

    Timer { id: pauseClic; interval: 700 }
    Process {
        id: action
        stderr: StdioCollector { id: messages }
        onExited: code => {
            if (code !== 0) impression.erreur = messages.text.trim().split("\n")[0] || "Échec de la commande"
            impression.actualiser()
        }
    }

    Timer { interval: 5000; running: true; repeat: true; triggeredOnStart: true; onTriggered: impression.actualiser() }

    Process {
        id: lecture
        environment: ({ LC_ALL: "C" })          // réponses en anglais, pour l'analyse ci-dessous
        command: ["sh", "-c", "lpstat -r; echo @@; lpstat -o; echo @@; lpstat -p"]
        stderr: StdioCollector {}
        stdout: StdioCollector {
            onStreamFinished: {
                const [service, files, liste] = text.split("@@")
                impression.actif = service.includes("is running")
                // « HP-12  david  1024  Sun 27 Dec 2026 … »
                impression.travaux = (files ?? "").split("\n").filter(l => l.trim() !== "").map(l => {
                    const c = l.trim().split(/\s+/)
                    return { id: c[0], qui: c[1], taille: Number(c[2]) }
                })
                // « printer HP is idle. … », « printer HP now printing HP-12. … », « printer HP disabled since … »
                impression.imprimantes = (liste ?? "").split("\n").filter(l => l.startsWith("printer ")).map(l => {
                    const suite = l.split(" ").slice(2).join(" ")
                    return { nom: l.split(" ")[1], enPause: suite.startsWith("disabled"), imprime: suite.startsWith("now printing") }
                })
                impression.pret = true
            }
        }
    }
}
