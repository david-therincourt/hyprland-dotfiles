// Clavier et souris Logitech, partagés par la pastille et les menus
pragma Singleton

import Quickshell
import Quickshell.Services.UPower
import QtQuick

Singleton {
    id: logitech
    readonly property int faible: 20            // fond jaune, en %
    readonly property int critique: 10          // fond rouge et notification

    readonly property Peripherique clavier: Peripherique { nom: "MX Keys S" }
    readonly property Peripherique souris: Peripherique { nom: "MX Master 3S" }

    // ------------------------------------------------------------ batteries
    // souris : UPower ; le clavier n'y figure pas en Bluetooth, il est lu par Solaar
    readonly property var upowerSouris: UPower.devices.values.find(d => d.model.includes(souris.nom)) ?? null
    readonly property int batterieSouris: upowerSouris ? Math.round(upowerSouris.percentage * 100) : -1
    readonly property bool chargeSouris: upowerSouris !== null
        && (upowerSouris.state === UPowerDeviceState.Charging || upowerSouris.state === UPowerDeviceState.FullyCharged)

    Timer {
        interval: 600000                        // 10 minutes
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: logitech.clavier.lireBatterie()
    }

    // une seule notification par décharge
    property var prevenus: ({})
    function surveiller(nom, niveau, charge) {
        if (niveau < 0) return
        if (charge || niveau > faible) prevenus[nom] = false
        else if (niveau <= critique && !prevenus[nom]) {
            prevenus[nom] = true
            Quickshell.execDetached(["notify-send", "-u", "critical", "-i", "battery-caution-symbolic", nom, "Batterie : " + niveau + " %"])
        }
    }
    readonly property int batterieClavier: clavier.batterie
    onBatterieClavierChanged: surveiller(clavier.nom, batterieClavier, clavier.charge)
    onBatterieSourisChanged: surveiller(souris.nom, batterieSouris, chargeSouris)

    // ------------------------------------------------------------ configuration
    readonly property var outil: DesktopEntries.applications.values
        .find(a => ["solaar", "io.github.pwr_solaar.solaar"].includes(a.id)) ?? null
    function configurer() { if (outil) outil.execute() }
}
