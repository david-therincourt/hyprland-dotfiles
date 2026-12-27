#!/usr/bin/env python3
"""Lit les agendas de GNOME (evolution-data-server), CalDAV compris.

Usage : evenements.py AAAA-MM-JJ AAAA-MM-JJ     (fin exclue)
Affiche en JSON : {"agendas": n, "erreurs": [...], "evenements": [...]}
Lecture seule : le script ne modifie jamais les agendas.
"""
import json
import sys
from datetime import datetime

# les données déjà synchronisées suffisent : inutile d'attendre chaque serveur
SANS_ATTENTE = 0xFFFFFFFF

resultat = {"agendas": 0, "erreurs": [], "evenements": []}

try:
    import gi
    gi.require_version("ECal", "2.0")
    gi.require_version("EDataServer", "1.2")
    gi.require_version("ICalGLib", "3.0")
    from gi.repository import ECal, EDataServer, ICalGLib
except (ImportError, ValueError):
    resultat["erreurs"].append("Paquet manquant : gir1.2-ecal-2.0")
    print(json.dumps(resultat))
    sys.exit()


def quand(t, fuseau):
    """Date locale : « 2026-12-27 » (jour entier) ou « 2026-12-27T14:30 »."""
    if t.is_date():
        return f"{t.get_year():04d}-{t.get_month():02d}-{t.get_day():02d}"
    d = datetime.fromtimestamp(t.as_timet_with_zone(t.get_timezone() or fuseau))
    return d.strftime("%Y-%m-%dT%H:%M")


try:
    debut, fin = (int(datetime.fromisoformat(a).timestamp()) for a in sys.argv[1:3])
    fuseau = ECal.util_get_system_timezone()
    registre = EDataServer.SourceRegistry.new_sync(None)

    for source in registre.list_enabled(EDataServer.SOURCE_EXTENSION_CALENDAR):
        agenda = source.get_extension(EDataServer.SOURCE_EXTENSION_CALENDAR)
        if not agenda.get_selected():           # décoché dans GNOME Agenda
            continue
        try:
            client = ECal.Client.connect_sync(source, ECal.ClientSourceType.EVENTS, SANS_ATTENTE, None)
            client.set_default_timezone(fuseau)

            def ajouter(evenement, t1, t2, *_):
                # les occurrences annulées d'une série sont ignorées
                if evenement.get_status() != ICalGLib.PropertyStatus.CANCELLED:
                    resultat["evenements"].append({
                        "debut": quand(t1, fuseau),
                        "fin": quand(t2, fuseau),
                        "titre": evenement.get_summary() or "(sans titre)",
                        "lieu": evenement.get_location() or "",
                        "agenda": source.get_display_name(),
                        "couleur": agenda.dup_color() or "",
                    })
                return True

            client.generate_instances_sync(debut, fin, None, ajouter)
            resultat["agendas"] += 1
        except Exception as e:                  # un agenda en panne ne bloque pas les autres
            resultat["erreurs"].append(f"{source.get_display_name()} : {getattr(e, 'message', e)}")
except Exception as e:
    resultat["erreurs"].append(str(getattr(e, "message", e)))

resultat["evenements"].sort(key=lambda e: (e["debut"], e["titre"]))
print(json.dumps(resultat, ensure_ascii=False))
