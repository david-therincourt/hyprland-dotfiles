// Heure courante et calculs de calendrier : jours fériés, semaines, heure de Paris
pragma Singleton

import Quickshell
import QtQuick

Singleton {
    readonly property date maintenant: horloge.date
    SystemClock { id: horloge; precision: SystemClock.Minutes }

    function formater(d, modele) { return d.toLocaleString(Qt.locale("fr_FR"), modele) }
    function memeJour(a, b) {
        return a.getDate() === b.getDate() && a.getMonth() === b.getMonth() && a.getFullYear() === b.getFullYear()
    }

    // numéro de semaine ISO : celle du jeudi
    function semaine(d) {
        const j = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()))
        j.setUTCDate(j.getUTCDate() + 4 - (j.getUTCDay() || 7))
        return Math.ceil(((j - Date.UTC(j.getUTCFullYear(), 0, 1)) / 86400000 + 1) / 7)
    }

    // dimanche de Pâques (algorithme de Meeus)
    function paques(an) {
        const a = an % 19, b = Math.floor(an / 100), c = an % 100
        const d = Math.floor(b / 4), e = b % 4, f = Math.floor((b + 8) / 25)
        const g = Math.floor((b - f + 1) / 3), h = (19 * a + b - d - g + 15) % 30
        const i = Math.floor(c / 4), k = c % 4, l = (32 + 2 * e + 2 * i - h - k) % 7
        const m = Math.floor((a + 11 * h + 22 * l) / 451), n = h + l - 7 * m + 114
        return new Date(an, Math.floor(n / 31) - 1, n % 31 + 1)
    }

    // jours fériés d'un mois (0 à 11) : [{ jour, nom }], La Réunion comprise
    function feries(an, mois) {
        const p = paques(an)
        const apres = n => new Date(an, p.getMonth(), p.getDate() + n)
        return [
            { d: new Date(an, 0, 1),   nom: "Jour de l'An" },
            { d: apres(1),             nom: "Lundi de Pâques" },
            { d: new Date(an, 4, 1),   nom: "Fête du Travail" },
            { d: new Date(an, 4, 8),   nom: "Victoire de 1945" },
            { d: apres(39),            nom: "Ascension" },
            { d: apres(50),            nom: "Lundi de Pentecôte" },
            { d: new Date(an, 6, 14),  nom: "Fête nationale" },
            { d: new Date(an, 7, 15),  nom: "Assomption" },
            { d: new Date(an, 10, 1),  nom: "Toussaint" },
            { d: new Date(an, 10, 11), nom: "Armistice de 1918" },
            { d: new Date(an, 11, 20), nom: "Abolition de l'esclavage" },
            { d: new Date(an, 11, 25), nom: "Noël" }
        ].filter(f => f.d.getMonth() === mois)
         .sort((a, b) => a.d - b.d)
         .map(f => ({ jour: f.d.getDate(), nom: f.nom }))
    }

    // « 08:29 (−3 h) » : heure d'été du dernier dimanche de mars au dernier dimanche d'octobre, à 1 h UTC
    function heureParis(d) {
        const bascule = mois => {
            const j = new Date(Date.UTC(d.getUTCFullYear(), mois, 31, 1))
            return j.getTime() - j.getUTCDay() * 86400000
        }
        const ete = d.getTime() >= bascule(2) && d.getTime() < bascule(9)
        const minutes = ete ? 120 : 60
        const paris = new Date(d.getTime() + minutes * 60000)       // à lire en UTC
        const ecart = (minutes + d.getTimezoneOffset()) / 60
        const deux = n => String(n).padStart(2, "0")
        return deux(paris.getUTCHours()) + ":" + deux(paris.getUTCMinutes())
             + " (" + (ecart < 0 ? "−" : "+") + String(Math.abs(ecart)).replace(".", ",") + " h"
             + (paris.getUTCDate() === d.getDate() ? "" : ecart < 0 ? ", hier" : ", demain") + ")"
    }
}
