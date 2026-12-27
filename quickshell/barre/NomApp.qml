// Nom de l'application active (« Firefox » plutôt que le titre de la page)
import Quickshell
import Quickshell.Wayland
import QtQuick

Bloc {
    id: app
    readonly property string appId: ToplevelManager.activeToplevel?.appId ?? ""
    visible: appId !== ""

    TexteCoupe {
        color: Theme.application
        font.bold: true
        text: {
            DesktopEntries.applications.values      // relance le calcul une fois les applications chargées
            return app.appId === "" ? "" : (DesktopEntries.heuristicLookup(app.appId)?.name ?? app.appId)
        }
    }
}
