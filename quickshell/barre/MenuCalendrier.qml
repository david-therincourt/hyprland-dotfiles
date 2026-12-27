// Calendrier du mois : numéros de semaine, jours fériés et rendez-vous
// Clic sur un jour = ses rendez-vous ; molette ou flèches gauche/droite = changer de mois
// Clic sur le titre ou touche Début = aujourd'hui
import QtQuick

Surgissant {
    id: menu
    largeur: 8 * cellule + 20
    hauteurMenu: colonne.implicitHeight + 20

    readonly property int cellule: 36
    property int annee: 2000
    property int mois: 0                        // 0 à 11
    readonly property date premier: new Date(annee, mois, 1)
    readonly property int decalage: (premier.getDay() + 6) % 7                          // cases vides avant le 1er
    readonly property int lignes: Math.ceil((decalage + new Date(annee, mois + 1, 0).getDate()) / 7)
    property date choisi: new Date()            // jour dont les rendez-vous sont listés
    readonly property var duJour: { Evenements.liste; return Evenements.duJour(choisi) }
    readonly property int maxi: 8               // rendez-vous listés au plus
    readonly property var feries: Dates.feries(annee, mois)

    function aujourdhui() { choisir(Dates.maintenant) }
    function changer(n) { choisir(new Date(annee, mois + n, 1)) }
    function choisir(d) {
        choisi = d
        if (d.getFullYear() === annee && d.getMonth() === mois) return
        annee = d.getFullYear()
        mois = d.getMonth()
        lire()
    }
    // rendez-vous de toute la grille, débuts et fins de mois voisins compris
    function lire() {
        Evenements.lire(new Date(annee, mois, 1 - decalage), new Date(annee, mois, 1 - decalage + 7 * lignes))
    }

    onOuvertChanged: if (ouvert) { aujourdhui(); lire(); colonne.forceActiveFocus() }

    component Case: Text {
        width: menu.cellule
        height: 28
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        color: Theme.texte
        font.family: Theme.police
        font.pixelSize: Theme.taille
    }

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => { if (event.angleDelta.y !== 0) menu.changer(event.angleDelta.y > 0 ? -1 : 1) }
    }

    Column {
        id: colonne
        width: parent.width
        spacing: 4
        focus: true
        Keys.onLeftPressed: menu.changer(-1)
        Keys.onRightPressed: menu.changer(1)
        Keys.onPressed: event => { if (event.key === Qt.Key_Home) { menu.aujourdhui(); event.accepted = true } }

        // ------------------------------------ titre
        Item {
            width: parent.width
            height: 30
            Bouton { icone: "gauche"; anchors.verticalCenter: parent.verticalCenter; onClique: menu.changer(-1) }
            Text {
                anchors.centerIn: parent
                text: Dates.formater(menu.premier, "MMMM yyyy")
                color: Theme.texte
                font.family: Theme.police
                font.pixelSize: Theme.taille + 1
                font.bold: true
                font.capitalization: Font.Capitalize
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: menu.aujourdhui() }
            }
            Bouton { icone: "droite"; anchors { right: parent.right; verticalCenter: parent.verticalCenter } onClique: menu.changer(1) }
        }

        Row {
            Repeater {
                model: ["S", "lu", "ma", "me", "je", "ve", "sa", "di"]
                Case { required property string modelData; text: modelData; color: Theme.discret; font.pixelSize: 11 }
            }
        }

        // ------------------------------------ semaines
        Repeater {
            model: menu.lignes
            Row {
                id: ligne
                required property int index
                readonly property int lundi: 1 + index * 7 - menu.decalage      // peut être négatif : mois précédent

                Case {
                    height: 30
                    text: Dates.semaine(new Date(menu.annee, menu.mois, ligne.lundi))
                    color: Theme.discret
                    font.pixelSize: 11
                }
                Repeater {
                    model: 7
                    Rectangle {
                        id: jour
                        required property int index
                        readonly property date d: new Date(menu.annee, menu.mois, ligne.lundi + index)
                        readonly property bool dansLeMois: d.getMonth() === menu.mois
                        readonly property bool actuel: Dates.memeJour(d, Dates.maintenant)
                        readonly property bool ferie: dansLeMois && menu.feries.some(f => f.jour === d.getDate())
                        readonly property var rdv: { Evenements.liste; return Evenements.duJour(d) }
                        width: menu.cellule
                        height: 30
                        radius: 6
                        color: actuel ? Theme.accent : zoneJour.containsMouse ? Theme.survol : "transparent"
                        border.width: Dates.memeJour(d, menu.choisi) ? 1 : 0
                        border.color: Theme.actif

                        Row {       // un point de couleur par rendez-vous, trois au plus
                            anchors { bottom: parent.bottom; bottomMargin: 3; horizontalCenter: parent.horizontalCenter }
                            spacing: 2
                            opacity: jour.dansLeMois ? 1 : 0.35
                            Repeater {
                                model: jour.rdv.slice(0, 3)
                                Rectangle {
                                    required property var modelData
                                    width: 4; height: 4; radius: 2
                                    color: jour.actuel ? Theme.clair : Evenements.couleur(modelData)
                                }
                            }
                        }
                        MouseArea {
                            id: zoneJour
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: menu.choisir(jour.d)
                        }
                        Case {
                            text: jour.d.getDate()
                            opacity: jour.dansLeMois ? 1 : 0.35
                            font.bold: jour.actuel || jour.ferie
                            color: jour.actuel ? Theme.clair : jour.ferie ? Theme.power
                                 : jour.index >= 5 ? Theme.weekend : Theme.texte
                        }
                    }
                }
            }
        }

        // ------------------------------------ jours fériés du mois
        Repeater {
            model: menu.feries
            Text {
                required property var modelData
                x: 8
                text: modelData.jour + "  " + modelData.nom
                color: Theme.power
                font.family: Theme.police
                font.pixelSize: 12
            }
        }

        // ------------------------------------ rendez-vous du jour choisi
        Rectangle { width: parent.width; height: 1; color: Theme.survol }
        Text {
            x: 8
            text: Dates.formater(menu.choisi, "dddd d MMMM")
            color: Theme.actif
            font.family: Theme.police
            font.pixelSize: Theme.taille
            font.bold: true
        }
        Repeater {
            model: menu.duJour.slice(0, menu.maxi)
            Row {
                id: rdv
                required property var modelData
                x: 8
                height: lieu.visible ? 36 : 20
                spacing: 8

                Rectangle { width: 3; height: parent.height - 4; radius: 1; color: Evenements.couleur(rdv.modelData) }
                Text {
                    width: 54
                    text: Evenements.heure(rdv.modelData, menu.choisi)
                    color: Theme.discret
                    font.family: Theme.police
                    font.pixelSize: 12
                }
                Column {
                    Text {
                        width: colonne.width - 90
                        text: rdv.modelData.titre
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        color: Theme.texte
                        font.family: Theme.police
                        font.pixelSize: 12
                    }
                    Text {
                        id: lieu
                        width: colonne.width - 90
                        visible: text !== ""
                        text: rdv.modelData.lieu
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        color: Theme.discret
                        font.family: Theme.police
                        font.pixelSize: 11
                    }
                }
            }
        }
        Text {
            x: 8
            width: parent.width - 16
            visible: text !== ""
            text: Evenements.erreur !== "" ? Evenements.erreur
                : menu.duJour.length === 0 ? "Aucun rendez-vous"
                : menu.duJour.length > menu.maxi ? "et " + (menu.duJour.length - menu.maxi) + " de plus" : ""
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Evenements.erreur !== "" ? Theme.critique : Theme.discret
            font.family: Theme.police
            font.pixelSize: 12
        }
    }
}
