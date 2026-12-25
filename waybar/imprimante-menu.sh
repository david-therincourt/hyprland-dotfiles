#!/bin/bash

choix=$({
  LC_ALL=C lpstat -o 2>/dev/null | awk '{print "Annuler " $1 " (" $2 ")"}'
  echo "Tout annuler"
  echo "Relancer les imprimantes en pause"
  echo "Configurer"
} | fuzzel --dmenu --prompt "Impressions : ")

case "$choix" in
  "Annuler "*)    cancel "$(awk '{print $2}' <<< "$choix")" ;;
  "Tout annuler") cancel -a ;;
  "Relancer"*)    LC_ALL=C lpstat -p | awk '/disabled/ {print $2}' | xargs -r -n1 /usr/sbin/cupsenable ;;
  "Configurer")   system-config-printer & ;;
esac

pkill -RTMIN+8 waybar
