// Retient le menu ouvert, pour qu'il n'y en ait jamais deux à la fois
pragma Singleton

import Quickshell
import QtQuick

Singleton {
    property var courant: null

    function signaler(menu) {
        if (menu.ouvert) {
            const precedent = courant
            courant = menu
            if (precedent && precedent !== menu) precedent.ouvert = false
        } else if (courant === menu) courant = null
    }
}
