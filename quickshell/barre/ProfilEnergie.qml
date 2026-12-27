// Profil d'énergie : clic = menu de choix (service power-profiles-daemon)
import Quickshell.Services.UPower
import QtQuick

Segment {
    Icone {
        couleur: Theme.profil
        nom: PowerProfiles.profile === PowerProfile.PowerSaver ? "economie"
           : PowerProfiles.profile === PowerProfile.Performance ? "performance"
           : "equilibre"
    }
}
