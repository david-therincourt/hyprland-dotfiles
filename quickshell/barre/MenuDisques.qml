// Menu des clés et disques USB : occupation, ouverture dans Nautilus, montage, déverrouillage, éjection
import QtQuick

Surgissant {
    id: menu
    largeur: 380
    hauteurMenu: colonne.implicitHeight + 20

    property string vise: ""                    // partition chiffrée dont on demande le mot de passe
    property bool retenir: false                // enregistrer le mot de passe dans le trousseau GNOME
    property bool puisOuvrir: false             // ouvrir le volume une fois déverrouillé
    readonly property var volumeVise: Disques.volumes.find(v => v.verrouille && v.source === vise) ?? null

    onOuvertChanged: {
        vise = ""
        retenir = false
        motDePasse.text = ""
        Disques.refuse = ""
        if (!ouvert) { Disques.erreur = ""; return }
        Disques.actualiser()
        Disques.verifier()
        const v = Disques.volumes
        if (v.length === 1 && v[0].verrouille && !Disques.retenu(v[0])) demander(v[0], false)     // seul volume : saisie directe
    }
    function demander(v, ouvrir) {              // avec le mot de passe du trousseau, sinon à saisir
        puisOuvrir = ouvrir
        if (Disques.retenu(v) && Disques.refuse !== v.source) { vise = ""; Disques.deverrouiller(v, "", ouvrir, false); return }
        if (vise !== v.source) retenir = false
        vise = v.source
        motDePasse.text = ""
        motDePasse.forceActiveFocus()
    }
    function valider() {
        if (!volumeVise || motDePasse.text === "" || !Disques.installe || Disques.enCours !== "") return
        Disques.deverrouiller(volumeVise, motDePasse.text, puisOuvrir, retenir)
        motDePasse.text = ""
    }
    Connections {
        target: Disques
        function onPresentChanged() { if (!Disques.present) menu.ouvert = false }
        function onRefuseChanged() {            // mot de passe du trousseau périmé : le saisir, et le remplacer
            const v = menu.ouvert ? Disques.volumes.find(v => v.source !== "" && v.source === Disques.refuse) : null
            if (v && Disques.retenu(v)) { menu.vise = v.source; menu.retenir = true }
        }
        function onDossierOuvert() { menu.ouvert = false }
    }

    component Lien: Rectangle {
        id: lien
        property string texte: ""
        signal clique()
        readonly property bool libre: Disques.installe && Disques.enCours === ""
        width: libelle.implicitWidth + 20
        height: 26
        radius: 6
        opacity: libre ? 1 : 0.5
        color: zone.containsMouse && libre ? Qt.lighter(Theme.accent, 1.2) : Theme.accent
        Text { id: libelle; anchors.centerIn: parent; text: lien.texte; color: Theme.clair; font.family: Theme.police; font.pixelSize: Theme.taille }
        MouseArea {
            id: zone
            anchors.fill: parent
            enabled: lien.libre
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: lien.clique()
        }
    }
    component Ligne: Text {
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: Theme.texte
        font.family: Theme.police
        font.pixelSize: Theme.taille
    }

    Column {
        id: colonne
        width: parent.width
        spacing: 2

        Repeater {
            model: Disques.liste
            Column {
                id: support
                required property var modelData
                required property int index
                readonly property bool libere: !modelData.volumes.some(v => v.monte !== "" || (v.source !== "" && !v.verrouille))
                width: colonne.width
                spacing: 2

                Rectangle { visible: support.index > 0; width: parent.width; height: 1; color: Theme.survol }
                Item {
                    width: parent.width
                    height: 34
                    Icone { id: image; nom: "disque"; couleur: Theme.disque; x: 8; anchors.verticalCenter: parent.verticalCenter }
                    Ligne {
                        anchors { left: image.right; leftMargin: 10; right: ejecter.visible ? ejecter.left : parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                        text: support.modelData.nom + " (" + Disques.taille(support.modelData.taille) + ")"
                        color: Theme.disque
                        font.bold: true
                    }
                    Lien {          // disques durs et SSD externes ; une clé ou une carte n'a qu'à être démontée
                        id: ejecter
                        visible: !support.modelData.amovible
                        anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
                        texte: "Éjecter"
                        onClique: Disques.ejecter(support.modelData)
                    }
                }

                Repeater {
                    model: support.modelData.volumes
                    Rectangle {     // un clic sur la ligne ouvre le volume, ou demande son mot de passe
                        id: volume
                        required property var modelData
                        readonly property bool monte: modelData.monte !== ""
                        readonly property bool plein: modelData.occupation >= Disques.seuil
                        readonly property bool ouvrable: monte || ((modelData.lisible || modelData.verrouille) && Disques.installe && Disques.enCours === "")
                        width: support.width
                        height: monte ? 54 : 46
                        radius: 6
                        color: survol.containsMouse && ouvrable ? Theme.survol : "transparent"

                        MouseArea {
                            id: survol
                            anchors.fill: parent
                            enabled: volume.ouvrable
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: if (volume.modelData.verrouille) menu.demander(volume.modelData, true); else Disques.ouvrir(volume.modelData)
                        }
                        Icone {
                            x: 8
                            y: 8
                            nom: volume.monte || volume.modelData.lisible ? "dossier" : "verrou"
                            couleur: volume.monte ? Theme.actif : Theme.discret
                        }
                        Column {
                            x: 34
                            y: 6
                            width: (bouton.visible ? bouton.x : parent.width) - x - 8
                            spacing: 3
                            Ligne {
                                width: parent.width
                                text: volume.modelData.nom
                                color: volume.monte || volume.modelData.lisible || volume.modelData.verrouille ? Theme.texte : Theme.discret
                            }
                            Ligne {
                                width: parent.width
                                text: volume.modelData.format + " · " + (volume.monte ? Disques.taille(volume.modelData.libre) + " libres sur " : "")
                                    + Disques.taille(volume.modelData.taille)
                                color: volume.plein ? Theme.power : Theme.discret
                                font.pixelSize: 11
                            }
                            Rectangle {     // occupation
                                visible: volume.monte
                                width: parent.width
                                height: 4
                                radius: 2
                                color: Theme.blocSurvol
                                Rectangle {
                                    width: parent.width * Math.min(100, volume.modelData.occupation) / 100
                                    height: 4
                                    radius: 2
                                    color: volume.plein ? Theme.critique : Theme.disque
                                }
                            }
                        }
                        Lien {
                            id: bouton
                            visible: volume.monte || volume.modelData.lisible || volume.modelData.verrouille
                            anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
                            texte: volume.modelData.verrouille ? "Déverrouiller" : !volume.monte ? "Monter" : volume.modelData.source !== "" ? "Verrouiller" : "Démonter"
                            onClique: {
                                if (volume.modelData.verrouille) menu.demander(volume.modelData, false)
                                else if (volume.monte) { menu.vise = ""; Disques.demonter(volume.modelData) }
                                else Disques.monter(volume.modelData)
                            }
                        }
                    }
                }
                LigneMenu {
                    visible: support.modelData.volumes.length === 0
                    enabled: false
                    icone: "alerte"
                    texte: "Aucun volume lisible"
                    couleur: Theme.discret
                }
                LigneMenu {
                    visible: support.modelData.amovible && support.libere && Disques.enCours === ""
                    enabled: false
                    icone: "coche"
                    texte: "Vous pouvez débrancher"
                    couleur: Theme.actif
                }
            }
        }

        Rectangle {     // mot de passe du volume chiffré, puis Entrée
            id: saisie
            readonly property bool refus: Disques.refuse !== "" && Disques.refuse === menu.vise
            visible: menu.volumeVise !== null && Disques.enCours === ""
            width: parent.width
            height: 34
            radius: 6
            color: Theme.bloc
            border.width: 1
            border.color: refus ? Theme.critique : Theme.accent
            Icone { id: cle; nom: "verrou"; couleur: Theme.actif; x: 8; anchors.verticalCenter: parent.verticalCenter }
            TextInput {
                id: motDePasse
                anchors { left: cle.right; right: parent.right; margins: 10; verticalCenter: parent.verticalCenter }
                clip: true
                echoMode: TextInput.Password
                color: Theme.texte
                font.family: Theme.police
                font.pixelSize: Theme.taille
                onVisibleChanged: if (visible) forceActiveFocus()       // nouvel essai après un refus
                onAccepted: menu.valider()
                Ligne {
                    visible: motDePasse.text === ""
                    width: parent.width
                    text: saisie.refus ? "Mot de passe refusé, recommencez" : "Mot de passe, puis Entrée"
                    color: saisie.refus ? Theme.power : Theme.discret
                }
            }
        }

        LigneMenu {
            readonly property bool possible: Disques.trousseau && (menu.volumeVise?.uuid ?? "") !== ""
            visible: saisie.visible
            enabled: possible
            icone: menu.retenir && possible ? "coche" : "croix"
            texte: Disques.trousseau ? "Retenir le mot de passe : " + (menu.retenir && possible ? "oui" : "non")
                                     : "Retenir : libsecret-tools (non installé)"
            couleur: menu.retenir && possible ? Theme.texte : Theme.discret
            onClique: menu.retenir = !menu.retenir
        }
        Repeater {          // mots de passe présents dans le trousseau
            model: Disques.volumes.filter(v => Disques.retenu(v))
            LigneMenu {
                required property var modelData
                icone: "croix"
                texte: "Oublier le mot de passe" + (Disques.retenus.length > 1 ? " de " + modelData.source : "")
                couleur: Theme.discret
                onClique: Disques.oublier(modelData)
            }
        }

        LigneMenu {
            visible: Disques.enCours !== ""
            enabled: false
            icone: "minuteur"
            texte: Disques.enCours + " en cours… Ne débranchez pas."
            couleur: Theme.pause
        }
        Ligne {
            visible: text !== ""
            x: 8
            width: parent.width - 16
            topPadding: 4
            bottomPadding: 6
            text: !Disques.installe ? "udisks2 n'est pas installé : ni montage ni démontage" : Disques.erreur
            wrapMode: Text.Wrap
            maximumLineCount: 4
            color: Theme.power
        }
    }
}
