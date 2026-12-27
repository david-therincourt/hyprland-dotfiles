// Lanceur d'applications (remplace fuzzel)
//   bouton « Menu » ou raccourci clavier : au centre de l'écran
//   commande du raccourci : qs -c barre ipc call lanceur basculer
//   clavier : ↑ ↓ choisir, Tab / Maj+Tab catégorie, Entrée lancer, Échap fermer
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Widgets
import QtQuick

Surgissant {
    id: menu
    largeur: 620
    hauteurMenu: 540

    // ---------------------------------------------------------------- réglages
    readonly property var terminal: ["x-terminal-emulator", "-e"]
    readonly property var masquees: []          // noms de .desktop à cacher, ex. ["org.gnome.tweaks"]
    readonly property var categories: [         // libellé, puis catégories freedesktop
        { nom: "Tout",        cles: [] },
        { nom: "Internet",    cles: ["Network"] },
        { nom: "Bureau",      cles: ["Office"] },
        { nom: "Code",        cles: ["Development"] },
        { nom: "Sciences",    cles: ["Education", "Science"] },
        { nom: "Images",      cles: ["Graphics"] },
        { nom: "Médias",      cles: ["AudioVideo", "Audio", "Video"] },
        { nom: "Système",     cles: ["System", "Settings", "Utility"] }
    ]

    // -------------------------------------------------------------- ouverture
    property int categorie: 0

    // au centre de l'écran donné, sinon de l'écran actif
    function ouvrirAuCentre(ecran) {
        const nom = Hyprland.focusedMonitor?.name
        screen = ecran ?? Quickshell.screens.find(s => s.name === nom) ?? Quickshell.screens[0]
        centreX = screen.width / 2
        haut = Math.round((screen.height - hauteurMenu) / 2)
        ouvert = true
    }

    IpcHandler {
        target: "lanceur"
        function basculer(): void { if (menu.ouvert) menu.ouvert = false; else menu.ouvrirAuCentre() }
    }

    onOuvertChanged: if (ouvert) {
        recherche.text = ""
        categorie = 0
        liste.currentIndex = 0
        liste.positionViewAtBeginning()
        recherche.forceActiveFocus()
    }

    // -------------------------------------------------------------- recherche
    // ignore la casse et les accents
    function simplifier(s) {
        return (s ?? "").toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "")
    }

    // 0 = meilleur résultat, -1 = ne correspond pas
    function rang(app, q) {
        if (q === "") return 0
        const nom = simplifier(app.name)
        if (nom.startsWith(q)) return 0
        const mots = q.split(/\s+/)
        if (mots.every(m => nom.split(/[\s\-_.()]+/).some(n => n.startsWith(m)))) return 1
        if (mots.every(m => nom.includes(m))) return 2
        const tout = simplifier([app.name, app.genericName, app.comment, app.id, ...app.keywords].join(" "))
        if (mots.every(m => tout.includes(m))) return 3
        // lettres dans l'ordre : « lbw » trouve LibreOffice Writer
        let i = 0
        for (const c of nom) if (c === q[i]) i++
        return q.length > 1 && i === q.length ? 4 : -1
    }

    readonly property var applis: [...DesktopEntries.applications.values]
        .filter(a => !a.noDisplay && !masquees.includes(a.id))

    readonly property var resultats: {
        const q = simplifier(recherche.text.trim())
        const cles = categories[categorie].cles
        return applis
            .filter(a => cles.length === 0 || a.categories.some(c => cles.includes(c)))
            .map(a => ({ app: a, rang: rang(a, q), usages: Usages.nombre(a.id) }))
            .filter(r => r.rang >= 0)
            .sort((a, b) => a.rang - b.rang || b.usages - a.usages || a.app.name.localeCompare(b.app.name))
            .map(r => r.app)
    }

    function lancer(app) {
        if (!app) return
        ouvert = false
        Usages.ajouter(app.id)
        if (app.runInTerminal)
            Quickshell.execDetached([...terminal, ...app.command])
        else
            app.execute()
    }

    function changerCategorie(pas) {
        categorie = (categorie + pas + categories.length) % categories.length
    }

    // -------------------------------------------------------------- affichage
    Rectangle {
        id: champ
        width: parent.width
        height: 40
        radius: Theme.rayonBloc
        color: Theme.bloc

        Icone { id: loupe; nom: "loupe"; couleur: Theme.actif; x: 12; anchors.verticalCenter: parent.verticalCenter }

        TextInput {
            id: recherche
            anchors { left: loupe.right; leftMargin: 10; right: nombre.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
            focus: true
            clip: true
            color: Theme.texte
            selectionColor: Theme.accent
            font.family: Theme.police
            font.pixelSize: Theme.taille + 2
            onAccepted: menu.lancer(menu.resultats[liste.currentIndex])
            Keys.onDownPressed: liste.incrementCurrentIndex()
            Keys.onUpPressed: liste.decrementCurrentIndex()
            Keys.onTabPressed: menu.changerCategorie(1)
            Keys.onBacktabPressed: menu.changerCategorie(-1)
            Keys.onPressed: event => {
                const page = event.key === Qt.Key_PageDown ? 8 : event.key === Qt.Key_PageUp ? -8 : 0
                if (page === 0) return
                liste.currentIndex = Math.max(0, Math.min(liste.count - 1, liste.currentIndex + page))
                event.accepted = true
            }

            Text {
                visible: recherche.text === ""
                text: "Rechercher une application…"
                color: Theme.discret
                font: recherche.font
            }
        }
        Text {
            id: nombre
            anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
            text: liste.count
            color: Theme.discret
            font.family: Theme.police
            font.pixelSize: Theme.taille
        }
    }

    // catégories : mêmes pastilles que la barre
    Row {
        id: pastilles
        anchors { top: champ.bottom; topMargin: 8; left: parent.left }
        spacing: Theme.espace

        Repeater {
            model: menu.categories

            Rectangle {
                id: pastille
                required property var modelData
                required property int index
                readonly property bool choisie: menu.categorie === index
                width: Math.ceil(libelle.implicitWidth) + 2 * Theme.rembourrage
                height: Theme.hauteurBloc
                radius: Theme.rayonBloc
                color: choisie ? Theme.accent : zone.containsMouse ? Theme.blocSurvol : Theme.bloc

                Text {
                    id: libelle
                    anchors.centerIn: parent
                    text: pastille.modelData.nom
                    color: pastille.choisie ? Theme.clair : Theme.texte
                    font.family: Theme.police
                    font.pixelSize: Theme.taille
                }
                MouseArea {
                    id: zone
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: menu.categorie = pastille.index
                }
            }
        }
    }

    ListView {
        id: liste
        anchors { top: pastilles.bottom; topMargin: 8; left: parent.left; right: parent.right; bottom: parent.bottom }
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        highlightMoveDuration: 0
        model: menu.resultats
        onModelChanged: { currentIndex = 0; positionViewAtBeginning() }     // toujours le meilleur résultat

        delegate: Rectangle {
            id: ligne
            required property var modelData
            required property int index
            readonly property bool choisie: ListView.isCurrentItem
            readonly property string detail: modelData.comment || modelData.genericName
            width: liste.width
            height: 48
            radius: Theme.rayonBloc
            color: choisie ? Theme.survol : "transparent"

            Rectangle {                         // repère de la ligne choisie
                visible: ligne.choisie
                anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                width: 3
                height: 24
                radius: 2
                color: Theme.accent
            }
            IconImage {
                id: image
                x: 12
                anchors.verticalCenter: parent.verticalCenter
                implicitSize: 30
                source: Quickshell.iconPath(ligne.modelData.icon, "application-x-executable")
            }
            Column {
                anchors { left: image.right; leftMargin: 12; right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                spacing: 2
                Text {
                    width: parent.width
                    text: ligne.modelData.name
                    textFormat: Text.PlainText
                    color: ligne.choisie ? Theme.actif : Theme.texte
                    elide: Text.ElideRight
                    font.family: Theme.police
                    font.pixelSize: Theme.taille + 1
                }
                Text {
                    width: parent.width
                    visible: text !== ""
                    text: ligne.detail
                    textFormat: Text.PlainText
                    color: ligne.choisie ? Theme.texte : Theme.discret
                    elide: Text.ElideRight
                    font.family: Theme.police
                    font.pixelSize: Theme.taille - 2
                }
            }
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onPositionChanged: liste.currentIndex = ligne.index
                onClicked: menu.lancer(ligne.modelData)
            }
        }

        Text {
            visible: liste.count === 0
            anchors.centerIn: parent
            text: "Aucune application trouvée"
            color: Theme.discret
            font.family: Theme.police
            font.pixelSize: Theme.taille
        }
    }
}
