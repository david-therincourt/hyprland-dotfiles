// État du réseau (NetworkManager) et VPN, partagés par le module et le menu
pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Networking
import QtQuick

Singleton {
    id: reseau

    // ------------------------------------------------------------ connexions
    readonly property var appareils: Networking.devices.values
    readonly property var filaire: appareils.find(a => a.type === DeviceType.Wired && a.connected) ?? null
    readonly property var carteWifi: appareils.find(a => a.type === DeviceType.Wifi) ?? null
    readonly property bool wifiActif: Networking.wifiEnabled
    readonly property var wifi: carteWifi?.networks.values.find(n => n.connected) ?? null

    // carte utilisée ; à défaut, celle de la route par défaut (réseau non géré par NetworkManager)
    readonly property string carte: filaire?.name ?? (wifi ? carteWifi.name : Systeme.interfaceReseau)
    readonly property bool enConnexion: appareils.some(a => a.state === ConnectionState.Connecting)
    readonly property bool sansInternet: Networking.connectivity === NetworkConnectivity.Portal
                                      || Networking.connectivity === NetworkConnectivity.Limited

    readonly property string etat: carte !== "" ? (sansInternet ? "limite" : "connecte")
                                 : enConnexion ? "connexion" : "horsligne"
    readonly property string icone: filaire ? "filaire" : wifi ? iconeSignal(wifi.signalStrength)
                                  : enConnexion ? "wifi1" : carte === "" ? "filaire"
                                  : carte.startsWith("wl") ? "wifi3" : "filaire"

    function iconeSignal(s) { return s >= 0.7 ? "wifi3" : s >= 0.45 ? "wifi2" : s >= 0.2 ? "wifi1" : "wifi0" }

    // ------------------------------------------------------------ adresse IP
    property string ip: ""
    onCarteChanged: lireIp()
    function lireIp() {
        if (carte === "") { ip = ""; return }
        adresse.command = ["ip", "-j", "addr", "show", "dev", carte]
        adresse.running = true
    }
    Process {
        id: adresse
        stderr: StdioCollector {}
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const a = JSON.parse(text)[0].addr_info.filter(a => a.scope === "global")
                    reseau.ip = (a.find(a => a.family === "inet") ?? a[0])?.local ?? ""
                } catch (e) { reseau.ip = "" }
            }
        }
    }

    // ------------------------------------------------------------ VPN (nmcli)
    property var vpn: []                // { uuid, nom, actif }
    property string vpnEnCours: ""      // uuid du VPN en train de changer
    property string erreur: ""
    readonly property bool vpnActif: vpn.some(v => v.actif)

    function basculerVpn(v) {
        if (action.running) return
        erreur = ""
        vpnEnCours = v.uuid
        action.command = ["nmcli", "--wait", "30", "connection", v.actif ? "down" : "up", "uuid", v.uuid]
        action.running = true
    }
    function actualiser() { lireIp(); listeVpn.running = true }

    Process {
        id: action
        stdout: StdioCollector {}
        stderr: StdioCollector { id: messages }
        onExited: code => {
            reseau.vpnEnCours = ""
            if (code !== 0) reseau.erreur = messages.text.trim().split("\n")[0].replace(/^(Error|Erreur)\s*: *(Connection activation failed: *)?/, "") || "Échec du VPN"
            reseau.actualiser()
        }
    }
    Process {
        id: listeVpn
        environment: ({ LC_ALL: "C.UTF-8" })
        command: ["nmcli", "-t", "-f", "UUID,TYPE,ACTIVE,NAME", "connection", "show"]
        stderr: StdioCollector {}
        stdout: StdioCollector {
            // « uuid:type:yes:nom », avec « \: » pour un deux-points dans le nom
            onStreamFinished: reseau.vpn = text.split("\n").map(l => l.match(/^([^:]+):(vpn|wireguard):(yes|no):(.*)$/))
                .filter(m => m)
                .map(m => ({ uuid: m[1], actif: m[3] === "yes", nom: m[4].replace(/\\(.)/g, "$1") }))
                .sort((a, b) => a.nom.localeCompare(b.nom))
        }
    }
    // prévient de chaque changement : pas de lecture répétée
    Process {
        running: true
        command: ["nmcli", "monitor"]
        stderr: StdioCollector {}
        stdout: SplitParser { onRead: apres.restart() }
    }
    Timer { id: apres; interval: 500; onTriggered: reseau.actualiser() }
    Component.onCompleted: actualiser()

    // ------------------------------------------------------------ configuration
    readonly property var outil: {
        DesktopEntries.applications.values      // relance la recherche une fois les applications chargées
        return DesktopEntries.byId("nm-connection-editor")
    }
    function configurer() { if (outil) outil.execute() }
}
