// Débit réseau par seconde (ko, Mo) : réception puis émission
import QtQuick

Row {
    id: debit
    readonly property bool enLigne: Systeme.interfaceReseau !== ""
    spacing: Theme.espace

    function formater(octets) { return enLigne ? Systeme.formaterDebit(octets) : "--" }

    Mesure {
        icone: "bas"
        gabarit: "888 ko"
        valeur: debit.formater(Systeme.reception)
        couleur: debit.enLigne ? Theme.debit : Theme.discret
    }
    Mesure {
        icone: "haut"
        gabarit: "888 ko"
        valeur: debit.formater(Systeme.emission)
        couleur: debit.enLigne ? Theme.debit : Theme.discret
    }
}
