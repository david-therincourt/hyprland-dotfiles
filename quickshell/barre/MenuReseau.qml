// Menu du réseau : connexion en cours, Wi-Fi, VPN, configuration
import Quickshell
import Quickshell.Networking
import QtQuick

Surgissant {
    id: menu
    largeur: 340
    hauteurMenu: colonne.implicitHeight + 20

    readonly property int maxi: 6               // réseaux Wi-Fi listés au plus
    property var vise: null                     // réseau Wi-Fi dont on demande le mot de passe
    property string message: ""                 // erreur de connexion Wi-Fi
    property bool copie: false                  // adresse IP copiée

    onOuvertChanged: {
        vise = null
        message = ""
        copie = false
        EtatReseau.erreur = ""
        if (ouvert) EtatReseau.actualiser()
    }

    // la recherche de réseaux ne tourne que menu ouvert
    Binding {
        when: EtatReseau.carteWifi !== null
        target: EtatReseau.carteWifi
        property: "scannerEnabled"
        value: menu.ouvert && EtatReseau.wifiActif
    }

    readonly property var reseauxWifi: !EtatReseau.wifiActif || !EtatReseau.carteWifi ? []
        : [...EtatReseau.carteWifi.networks.values]
            .filter(n => n.name !== "")
            .sort((a, b) => b.connected - a.connected || b.known - a.known
                         || Math.round(b.signalStrength * 5) - Math.round(a.signalStrength * 5)
                         || a.name.localeCompare(b.name))

    function parMotDePasse(n) {
        return [WifiSecurityType.WpaPsk, WifiSecurityType.Wpa2Psk, WifiSecurityType.Sae].includes(n.security)
    }
    function ouvertATous(n) { return n.security === WifiSecurityType.Open || n.security === WifiSecurityType.Owe }

    function choisirWifi(n) {
        message = ""
        if (n.stateChanging) return
        if (n.connected) { vise = null; n.disconnect() }
        else if (n.known || ouvertATous(n)) { vise = null; suivi.target = n; n.connect() }
        else if (parMotDePasse(n)) demander(n)
        else { ouvert = false; EtatReseau.configurer() }    // identifiant et mot de passe (eduroam…)
    }
    function demander(n) {
        vise = n
        motDePasse.text = ""
        motDePasse.forceActiveFocus()
    }
    function valider() {
        if (!vise || motDePasse.text.length < 8) return
        suivi.target = vise
        vise.connectWithPsk(motDePasse.text)
        motDePasse.text = ""
        vise = null
    }

    Connections {
        id: suivi
        target: null
        function onConnectionFailed(raison) {
            const n = suivi.target
            if (raison === ConnectionFailReason.NoSecrets && menu.parMotDePasse(n)) {
                menu.message = "Mot de passe refusé"
                if (menu.ouvert) menu.demander(n)
            } else menu.message = "Connexion à " + n.name + " impossible"
        }
    }

    component Trait: Rectangle { width: parent.width; height: 1; color: Theme.survol }

    Column {
        id: colonne
        width: parent.width
        spacing: 2

        // ------------------------------------ connexion en cours
        LigneMenu {
            enabled: false
            icone: EtatReseau.etat === "horsligne" ? "croix" : EtatReseau.icone
            texte: {
                if (EtatReseau.etat === "horsligne") return "Hors ligne"
                if (EtatReseau.etat === "connexion") return "Connexion en cours…"
                if (EtatReseau.filaire) {
                    const v = EtatReseau.filaire.linkSpeed
                    return "Filaire" + (v >= 1000 ? " : " + String(v / 1000).replace(".", ",") + " Gb/s" : v > 0 ? " : " + v + " Mb/s" : "")
                }
                if (EtatReseau.wifi) return "Wi-Fi : " + EtatReseau.wifi.name + " (" + Math.round(EtatReseau.wifi.signalStrength * 100) + " %)"
                return "Connecté : " + EtatReseau.carte
            }
            couleur: EtatReseau.etat === "horsligne" ? Theme.critique : Theme.reseau
            gras: true
        }
        LigneMenu {
            visible: EtatReseau.etat === "limite"
            enabled: false
            icone: "alerte"
            texte: Networking.connectivity === NetworkConnectivity.Portal ? "Page de connexion à valider" : "Pas d'accès à Internet"
            couleur: Theme.pause
        }
        LigneMenu {
            visible: EtatReseau.ip !== ""
            icone: menu.copie ? "coche" : "copie"
            texte: EtatReseau.ip + (menu.copie ? " : copiée" : "")
            onClique: { Quickshell.clipboardText = EtatReseau.ip; menu.copie = true }
        }
        Row {
            visible: Systeme.interfaceReseau !== ""
            x: 8
            height: 30
            spacing: 6
            component Valeur: Text {
                width: 80
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.debit
                font.family: Theme.police
                font.pixelSize: Theme.taille
            }
            Icone { nom: "bas"; couleur: Theme.debit; anchors.verticalCenter: parent.verticalCenter }
            Valeur { text: Systeme.formaterDebit(Systeme.reception) + "/s" }
            Icone { nom: "haut"; couleur: Theme.debit; anchors.verticalCenter: parent.verticalCenter }
            Valeur { text: Systeme.formaterDebit(Systeme.emission) + "/s" }
        }

        // ------------------------------------ VPN
        Trait { visible: EtatReseau.vpn.length > 0 }
        Repeater {
            model: EtatReseau.vpn
            LigneMenu {
                required property var modelData
                readonly property bool change: EtatReseau.vpnEnCours === modelData.uuid
                icone: "verrou"
                texte: "VPN " + modelData.nom + (change ? " …" : modelData.actif ? " : actif, couper" : " : activer")
                couleur: change ? Theme.discret : modelData.actif ? Theme.actif : Theme.texte
                gras: modelData.actif
                onClique: EtatReseau.basculerVpn(modelData)
            }
        }
        Text {      // message de NetworkManager, sur plusieurs lignes au besoin
            visible: text !== ""
            x: 34
            width: parent.width - 42
            bottomPadding: 6
            text: EtatReseau.erreur
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            maximumLineCount: 4
            elide: Text.ElideRight
            color: Theme.critique
            font.family: Theme.police
            font.pixelSize: 11
        }

        // ------------------------------------ Wi-Fi, masqué sans carte Wi-Fi
        Trait { visible: EtatReseau.carteWifi !== null }
        LigneMenu {
            visible: EtatReseau.carteWifi !== null
            enabled: Networking.wifiHardwareEnabled
            icone: "wifi3"
            texte: !Networking.wifiHardwareEnabled ? "Wi-Fi bloqué par l'interrupteur"
                 : EtatReseau.wifiActif ? "Wi-Fi activé, couper" : "Wi-Fi coupé, activer"
            couleur: EtatReseau.wifiActif ? Theme.texte : Theme.discret
            onClique: { menu.vise = null; Networking.wifiEnabled = !EtatReseau.wifiActif }
        }
        Repeater {
            model: ScriptModel { values: menu.reseauxWifi.slice(0, menu.maxi) }
            LigneMenu {
                id: ligneWifi
                required property var modelData
                icone: EtatReseau.iconeSignal(modelData.signalStrength)
                texte: modelData.name + (modelData.stateChanging ? " …" : modelData.connected ? " : connecté, couper"
                                       : modelData.known ? " : connu" : "")
                couleur: modelData.connected ? Theme.actif : Theme.texte
                gras: modelData.connected
                choisie: menu.vise === modelData
                onClique: menu.choisirWifi(modelData)
                Icone {
                    visible: !menu.ouvertATous(ligneWifi.modelData)
                    anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    nom: "verrou"
                    couleur: Theme.discret
                    cote: 12
                }
            }
        }
        LigneMenu {
            visible: menu.message !== ""
            enabled: false
            icone: "alerte"
            texte: menu.message
            couleur: Theme.critique
        }
        Rectangle {
            visible: menu.vise !== null
            width: parent.width
            height: 32
            radius: 6
            color: Theme.bloc
            Icone { id: cle; nom: "verrou"; couleur: Theme.actif; x: 8; anchors.verticalCenter: parent.verticalCenter }
            TextInput {
                id: motDePasse
                anchors { left: cle.right; right: parent.right; margins: 10; verticalCenter: parent.verticalCenter }
                clip: true
                echoMode: TextInput.Password
                color: Theme.texte
                font.family: Theme.police
                font.pixelSize: Theme.taille
                onAccepted: menu.valider()
                Text {
                    visible: motDePasse.text === ""
                    text: "Mot de passe (8 caractères ou plus), puis Entrée"
                    color: Theme.discret
                    font.family: Theme.police
                    font.pixelSize: 11
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }

        Trait {}
        LigneMenu {
            icone: "reglages"
            texte: EtatReseau.outil ? "Configurer" : "nm-connection-editor (non installé)"
            couleur: EtatReseau.outil ? Theme.texte : Theme.discret
            enabled: EtatReseau.outil !== null
            onClique: { menu.ouvert = false; EtatReseau.configurer() }
        }
    }
}
