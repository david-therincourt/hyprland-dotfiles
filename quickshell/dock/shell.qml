// ~/.config/quickshell/dock/shell.qml
// Lancement : quickshell -c dock
// Quickshell recharge la config à chaque enregistrement : les modifications sont immédiates.

import QtQuick
import Quickshell

ShellRoot {
    // Un dock par écran
    Variants {
        model: Quickshell.screens

        Dock {
            required property var modelData
            screen: modelData
        }
    }
}
