// Clés et disques USB : état (lsblk) et commandes (udisksctl), partagés par la pastille et le menu
pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: disques

    readonly property int seuil: 90             // occupation en % à partir de laquelle la pastille passe au rouge

    // ------------------------------------------------------------ état
    // support : { chemin, nom, taille, amovible, volumes } ; amovible = clé ou carte, sinon disque à éjecter
    // volume  : { chemin, source, uuid, nom, format, taille, libre, occupation, monte, verrouille, lisible }
    //           source et uuid = partition chiffrée, "" sinon ; monte = dossier de montage, "" sinon
    property var liste: []
    property bool installe: true                // false si udisksctl est absent
    readonly property var volumes: [].concat(...liste.map(s => s.volumes))
    readonly property bool present: liste.length > 0
    readonly property bool monte: volumes.some(v => v.monte !== "")
    readonly property bool plein: volumes.some(v => v.occupation >= seuil)
    property string enCours: ""                 // « Déverrouillage », « Montage », « Démontage », « Éjection » ; "" au repos
    property string erreur: ""
    property string refuse: ""                  // partition dont le mot de passe vient d'être refusé
    property string aOuvrir: ""                 // volume, ou partition chiffrée, à ouvrir dès qu'il sera monté
    signal dossierOuvert()

    function taille(o) {
        if (!(o > 0)) return "0 o"
        const unites = ["o", "ko", "Mo", "Go", "To"]
        const n = Math.min(4, Math.floor(Math.log10(o) / 3)), v = o / Math.pow(1000, n)
        return (v < 10 ? String(Math.round(v * 10) / 10).replace(".", ",") : Math.round(v)) + " " + unites[n]
    }

    readonly property var formats: ({ vfat: "FAT32", exfat: "exFAT", ntfs: "NTFS", hfsplus: "HFS+", apfs: "APFS", iso9660: "ISO" })
    readonly property var chiffres: ["crypto_LUKS", "BitLocker"]
    readonly property var illisibles: ["LVM2_member", "linux_raid_member", "zfs_member", "swap"]
    readonly property var efi: ["c12a7328-f81f-11d2-ba4b-00a0c93ec93b", "0xef"]

    function dossier(n) { return (n.mountpoints ?? []).find(m => m) ?? "" }
    function lireVolumes(n) {
        const enfants = n.children ?? [], chiffre = chiffres.includes(n.fstype)
        if (!chiffre && enfants.length > 0) return [].concat(...enfants.map(lireVolumes))
        if (!n.fstype || (efi.includes(n.parttype) && dossier(n) === "")) return []     // partition vide ou technique
        const clair = chiffre ? enfants.find(e => e.type === "crypt") : null            // volume déverrouillé
        const fs = clair ?? n
        return [{
            chemin: fs.path, source: chiffre ? n.path : "", uuid: chiffre ? n.uuid ?? "" : "", verrouille: chiffre && !clair,
            nom: fs.label || n.label || n.partlabel || "Volume de " + taille(n.size),
            format: chiffre && !clair ? "chiffré" : (formats[fs.fstype] ?? fs.fstype ?? "?") + (clair ? " chiffré" : ""),
            taille: fs.fssize ?? n.size, libre: fs.fsavail ?? 0, occupation: parseInt(fs["fsuse%"]) || 0,
            monte: dossier(fs), lisible: !!fs.fstype && !chiffres.includes(fs.fstype) && !illisibles.includes(fs.fstype)
        }]
    }
    // un support USB qui porte le système n'est jamais proposé
    function systeme(n) {
        return (n.mountpoints ?? []).some(m => m && (["/", "/home", "/usr", "/var", "[SWAP]"].includes(m) || m.startsWith("/boot")))
            || (n.children ?? []).some(systeme)
    }

    property bool relire: false
    function actualiser() { if (lecture.running) relire = true; else lecture.running = true }
    Process {
        id: lecture
        running: true
        command: ["lsblk", "--json", "--bytes", "--output",         // sans NAME, la liste serait plate (pas de « children »)
                  "NAME,PATH,TYPE,TRAN,RM,SIZE,FSTYPE,UUID,LABEL,PARTLABEL,PARTTYPE,MOUNTPOINTS,VENDOR,MODEL,FSSIZE,FSAVAIL,FSUSE%"]
        stdout: StdioCollector {
            onStreamFinished: {
                let arbre
                try { arbre = JSON.parse(text).blockdevices } catch (e) { return }
                disques.recevoir(arbre.filter(d => d.tran === "usb" && d.size > 0 && !disques.systeme(d)).map(d => ({
                    chemin: d.path, taille: d.size, amovible: d.rm === true, volumes: disques.lireVolumes(d),
                    nom: [d.vendor, d.model].map(t => (t ?? "").trim()).filter(t => t && t !== "ATA").join(" ") || "Support USB"
                })))
            }
        }
        onExited: if (disques.relire) { disques.relire = false; Qt.callLater(disques.actualiser) }
    }
    function recevoir(nouveaux) {
        if (JSON.stringify(nouveaux) !== JSON.stringify(liste)) liste = nouveaux
        const v = aOuvrir !== "" ? volumes.find(v => [v.chemin, v.source].includes(aOuvrir) && v.monte !== "") : null
        if (v) ouvrir(v)
    }

    // udisks signale les branchements, les montages et les débranchements
    Process {
        id: surveillance
        running: true
        command: ["sh", "-c", "command -v udisksctl >/dev/null || exit 127; exec udisksctl monitor"]
        stdout: SplitParser { onRead: groupage.restart() }
        onExited: code => { if (code === 127) disques.installe = false; else reprise.start() }
    }
    Timer { id: groupage; interval: 400; onTriggered: disques.actualiser() }
    Timer { id: reprise; interval: 10000; onTriggered: { surveillance.running = true; disques.actualiser() } }
    Timer { interval: 60000; repeat: true; running: disques.monte; onTriggered: disques.actualiser() }     // occupation

    // ------------------------------------------------------------ commandes
    function ouvrir(v) {                        // dans Nautilus, en montant d'abord le volume si besoin
        if (v.monte === "") { if (v.lisible && lancer("Montage", [["mount", v.chemin]])) aOuvrir = v.chemin; return }
        aOuvrir = ""
        Quickshell.execDetached(["nautilus", "--new-window", v.monte])
        dossierOuvert()
    }
    function monter(v) { lancer("Montage", [["mount", v.chemin]]) }
    function demonter(v) {                      // un volume chiffré est aussi reverrouillé
        lancer(v.source !== "" ? "Verrouillage" : "Démontage", [["unmount", v.chemin], ...(v.source !== "" ? [["lock", v.source]] : [])])
    }
    // puis monte le volume ; sans motDePasse : celui du trousseau ; retenir : l'y enregistrer s'il est accepté
    function deverrouiller(v, motDePasse, puisOuvrir, retenir) {
        const etape = motDePasse ? ["unlock", v.source] : ["unlock", v.source, v.uuid]
        if (!lancer("Déverrouillage", [etape], motDePasse)) return
        if (motDePasse && retenir && v.uuid !== "") aRetenir = { uuid: v.uuid, nom: nomDe(v), motDePasse: motDePasse }
        if (puisOuvrir) aOuvrir = v.source
    }
    function ejecter(s) {                       // démonte, reverrouille, puis coupe l'alimentation
        lancer("Éjection", [...s.volumes.filter(v => v.monte !== "").map(v => ["unmount", v.chemin]),
                            ...s.volumes.filter(v => v.source !== "" && !v.verrouille).map(v => ["lock", v.source]),
                            ["power-off", s.chemin]])
    }

    property var etapes: []                     // [verbe d'udisksctl, périphérique]
    property string secret: ""                  // mot de passe : transmis par l'entrée standard, jamais en argument ni enregistré
    function lancer(libelle, suite, motDePasse) {
        if (!installe || enCours !== "") return false
        erreur = ""
        refuse = ""
        aOuvrir = ""
        secret = motDePasse ?? ""
        aRetenir = null
        enCours = libelle
        etapes = suite
        suivante()
        return true
    }
    function suivante() {
        if (etapes.length === 0) { enCours = ""; actualiser(); return }
        const [verbe, chemin, uuid] = etapes[0], cle = verbe === "unlock"
        const commande = ["udisksctl", verbe, "--block-device", chemin, "--no-user-interaction", ...(cle ? ["--key-file", "/dev/stdin"] : [])]
        action.stdinEnabled = cle && !uuid
        action.command = !uuid ? commande       // avec uuid : le mot de passe va du trousseau à udisksctl sans passer par la barre
            : ["sh", "-c", 'u=$1; shift; secret-tool lookup gvfs-luks-uuid "$u" | "$@"', "sh", uuid, ...commande]
        action.running = true
    }
    Process {
        id: action
        stdout: StdioCollector { id: sortie }
        stderr: StdioCollector { id: plainte }
        onStarted: if (stdinEnabled) {
            write(disques.secret)
            disques.secret = ""
            stdinEnabled = false                // fin de la saisie
        }
        onExited: code => {
            if (code !== 0) { disques.echouer(disques.etapes[0], plainte.text); return }
            const clair = disques.etapes[0][0] === "unlock" ? sortie.text.match(/(\/dev\/[^\s]+?)\.?\s*$/) : null    // « Unlocked /dev/sda as /dev/dm-0. »
            if (disques.etapes[0][0] === "unlock") disques.retenir()
            disques.etapes = [...(clair ? [["mount", clair[1]]] : []), ...disques.etapes.slice(1)]
            Qt.callLater(disques.suivante)
        }
    }
    function echouer(etape, texte) {
        const brut = texte.trim().split("\n").pop()
        aRetenir = null
        if (etape[0] === "unlock" && (etape[2] ? !/NotAuthorized/.test(brut) : /passphrase|password|not permitted/i.test(brut))) refuse = etape[1]
        else erreur = /NotAuthorized/.test(brut) ? "Action non autorisée"
               : etape[0] === "power-off" ? "Volumes démontés, mais l'alimentation n'a pas pu être coupée"
               : brut.replace(/^.*GDBus\.Error:\S+ /, "") || "udisksctl a échoué"
        const v = etape[0] === "unmount" ? volumes.find(v => v.chemin === etape[1]) : null
        if (v && v.monte !== "") {
            occupants.command = ["sh", "-c", 'p=$(fuser -m "$1" 2>/dev/null) && ps -o comm= -p "$(echo $p | tr " " ,)" | sort -u', "sh", v.monte]
            occupants.running = true
        }
        etapes = []
        aOuvrir = ""
        enCours = ""
        actualiser()
    }

    // ------------------------------------------------------------ trousseau GNOME (secret-tool)
    // même attribut que Nautilus : un mot de passe qu'il a retenu est retrouvé
    property bool trousseau: false              // false si secret-tool est absent
    property var retenus: []                    // uuid dont le mot de passe est dans le trousseau
    property var aRetenir: null                 // { uuid, nom, motDePasse } jusqu'à la fin du déverrouillage
    readonly property string uuids: volumes.map(v => v.uuid).filter(u => u !== "").join(" ")
    onUuidsChanged: verifier()

    function nomDe(v) { return liste.find(s => s.volumes.some(w => w.source === v.source))?.nom ?? v.nom }
    function retenu(v) { return v.uuid !== "" && retenus.includes(v.uuid) }
    function verifier() { if (presence.running) reverifier = true; else presence.running = true }
    property bool reverifier: false
    Process {
        id: presence                            // le mot de passe lui-même n'est pas transmis à la barre
        running: true
        command: ["sh", "-c", 'command -v secret-tool >/dev/null || exit 127
            for u; do secret-tool lookup gvfs-luks-uuid "$u" >/dev/null 2>&1 && echo "$u"; done; exit 0', "sh", ...disques.uuids.split(" ").filter(u => u)]
        stdout: StdioCollector { id: presents }
        onExited: code => {
            disques.trousseau = code === 0
            disques.retenus = presents.text.trim().split("\n").filter(u => u)
            if (disques.reverifier) { disques.reverifier = false; Qt.callLater(disques.verifier) }
        }
    }
    function retenir() {
        if (!aRetenir || depot.running) { aRetenir = null; return }
        depot.stdinEnabled = true
        depot.command = ["sh", "-c", 'secret-tool clear gvfs-luks-uuid "$1"; exec secret-tool store --label="$2" gvfs-luks-uuid "$1"',
                         "sh", aRetenir.uuid, "Mot de passe de chiffrement : " + aRetenir.nom]
        depot.running = true
    }
    Process {
        id: depot
        onStarted: {
            write(disques.aRetenir?.motDePasse ?? "")
            disques.aRetenir = null
            stdinEnabled = false
        }
        onExited: code => { if (code !== 0) disques.erreur = "Le mot de passe n'a pas pu être enregistré dans le trousseau"; disques.verifier() }
    }
    function oublier(v) {
        if (oubli.running) return
        oubli.command = ["secret-tool", "clear", "gvfs-luks-uuid", v.uuid]
        oubli.running = true
    }
    Process {
        id: oubli
        onExited: code => { if (code !== 0) disques.erreur = "Le mot de passe n'a pas pu être effacé du trousseau"; disques.verifier() }
    }

    Process {
        id: occupants                           // programmes qui empêchent le démontage
        stdout: StdioCollector {
            onStreamFinished: {
                const noms = text.trim().split("\n").filter(n => n)
                if (noms.length > 0) disques.erreur = "Volume utilisé par : " + noms.join(", ")
            }
        }
    }
}
