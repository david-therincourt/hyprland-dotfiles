// Clés et disques USB, affiché si un support est branché : clic gauche = menu, clic droit = ouvrir dans Nautilus
import QtQuick

BlocIcone {
    id: disque
    signal menuDemande(real x)
    readonly property bool alerte: Disques.erreur !== "" || Disques.plein

    visible: Disques.present
    icone: "disque"
    fond: Disques.enCours !== "" ? Theme.pause : alerte ? Theme.critique : Theme.bloc       // jaune : ne pas débrancher
    couleur: Disques.enCours !== "" ? Theme.bloc : alerte ? Theme.clair : Disques.monte ? Theme.disque : Theme.discret
    boutons: Qt.LeftButton | Qt.RightButton
    onClique: mouse => {
        const v = Disques.volumes.find(v => v.monte !== "") ?? Disques.volumes.find(v => v.lisible)
        if (mouse.button === Qt.RightButton && v) Disques.ouvrir(v)
        else menuDemande(milieu())
    }
}
