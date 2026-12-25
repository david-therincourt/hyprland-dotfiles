#!/bin/bash
export LC_ALL=C

if ! lpstat -r 2>/dev/null | grep -q "is running"; then
  jq -nc '{text:"🖨 ✗", tooltip:"CUPS arrêté", class:"erreur"}'
  exit
fi

jobs=$(lpstat -o 2>/dev/null)
n=$(grep -c . <<< "$jobs")
etat=$(lpstat -p 2>/dev/null)

classe=libre; texte="🖨"
[ "$n" -gt 0 ] && { classe=occupe; texte="🖨 $n"; }
grep -q "disabled" <<< "$etat" && { classe=pause; texte="$texte ⏸"; }

jq -nc --arg t "$texte" --arg c "$classe" \
  --arg i "$etat"$'\n\n'"${jobs:-Aucune impression en cours}" \
  '{text:$t, class:$c, tooltip:($i | @html)}'
