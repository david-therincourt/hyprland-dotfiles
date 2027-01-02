# Dépendances de la barre Quickshell

Barre pour Hyprland 0.55 (configuration Lua) sous Debian 13, écrite pour Quickshell 0.3.0.

Seule la première partie est indispensable. Pour le reste, il ne manque que la fonction concernée si le paquet est absent.

## Indispensable

| Paquet | Rôle |
|---|---|
| `quickshell` (0.3.0 ou plus) | Affiche la barre ; les versions plus anciennes ne gèrent pas la configuration Lua de Hyprland |
| `hyprland` (0.55 ou plus) | Bureaux et déconnexion, avec la syntaxe Lua `hl.dsp…` |
| `qml6-module-qtquick-layouts`, `qt6-svg-plugins` | Mise en page et icônes ; normalement installés avec Quickshell |
| `pipewire`, `wireplumber` | Module volume |
| `fonts-dejavu-core` | Police de la barre (`police` dans `Theme.qml`) |
| `adwaita-icon-theme` | Icônes des applications (`IconTheme` en tête de `shell.qml`) |

Les icônes de la barre sont dessinées dans `Icone.qml` : aucune Nerd Font n'est nécessaire.

## Par fonction

| Fonction | Paquets | Fichiers | Sans le paquet |
|---|---|---|---|
| Radio | `mpv` | `LecteurRadio.qml` | Aucune station ne démarre |
| Réglages audio | `pavucontrol` | `MenuVolume.qml` | Ligne grisée dans le menu |
| Moniteur système (clic sur CPU et RAM) | `gnome-system-monitor` | `Performances.qml` | Pas de clic possible |
| Profil d'énergie | `power-profiles-daemon` | `ProfilEnergie.qml`, `MenuProfil.qml` | Le choix est sans effet |
| Réseau, Wi-Fi et VPN | `network-manager`, `iproute2` | `EtatReseau.qml`, `Reseau.qml`, `MenuReseau.qml` | Ni Wi-Fi ni VPN ; seule la connexion est affichée |
| Configuration du réseau | `network-manager-gnome` (`nm-connection-editor`) | `MenuReseau.qml` | Ligne grisée dans le menu |
| Clés et disques USB | `udisks2` | `Disques.qml`, `Disque.qml`, `MenuDisques.qml` | État affiché, mais ni montage, ni démontage, ni déverrouillage (LUKS) |
| Mot de passe des disques chiffrés retenu | `libsecret-tools` (`secret-tool`), `gnome-keyring` | `Disques.qml`, `MenuDisques.qml` | « Retenir » grisé, mot de passe à saisir à chaque fois |
| Ouverture des clés et disques | `nautilus` | `Disques.qml` | Le dossier ne s'ouvre pas |
| Volume occupé : nom du programme | `psmisc` (`fuser`) | `Disques.qml` | Message d'erreur sans le nom du programme |
| Imprimante | `cups`, `cups-client` | `Impression.qml` | Pastille rouge « CUPS arrêté » |
| Configuration de l'imprimante | `system-config-printer` | `MenuImprimante.qml` | Ligne grisée dans le menu |
| Agenda | `gnome-calendar` | `MenuHorloge.qml` | Ligne grisée dans le menu |
| Rendez-vous du calendrier | `evolution-data-server`, `gir1.2-ecal-2.0`, `python3`, `python3-gi` | `evenements.py`, `Evenements.qml` | Message en rouge sous le calendrier |
| Signal | Signal en Flatpak (`org.signal.Signal`) ou paquet `signal-desktop` | `LecteurSignal.qml`, `Signal.qml`, `MenuSignal.qml` | Pas de pastille |
| Notifications | aucun (la barre remplace `mako` et `dunst`) | `Notifs.qml`, `Cloche.qml`, `Bulles.qml`, `CarteNotification.qml`, `MenuNotifications.qml` | |
| Alertes du minuteur et des batteries | `libnotify-bin` | `Minuteur.qml`, `Logitech.qml` | Pas de notification, les pastilles deviennent quand même rouges |
| Son du minuteur | `pipewire-bin`, `sound-theme-freedesktop` | `Minuteur.qml` | Fin silencieuse |
| Clavier et souris Logitech | `solaar`, `upower` | `Logitech.qml`, `Peripherique.qml`, `SegmentLogitech.qml`, `MenuClavier.qml`, `MenuSouris.qml` | Icônes grises, menus sans réglages |
| Verrouillage | `hyprlock` | `MenuPower.qml` | « Verrouiller » est sans effet |
| Blocage de la veille | `hypridle` | `Veille.qml`, `MenuVeille.qml` | Rien à bloquer, le module est sans effet |
| Applications en mode terminal | un terminal, par `x-terminal-emulator` | `Lanceur.qml` | Ces applications ne s'ouvrent pas |

Spotify est piloté par MPRIS : l'application suffit, sans autre paquet. Son icône vient de l'application installée (paquet Debian, Flatpak ou Snap). Voir aussi « Réglage de Spotify » plus bas.

CPU, RAM et débit réseau sont lus dans `/proc`. Veille, redémarrage et arrêt utilisent `systemctl`.

## Installation

```bash
sudo apt install fonts-dejavu-core adwaita-icon-theme pipewire wireplumber pipewire-bin \
    mpv pavucontrol gnome-system-monitor power-profiles-daemon network-manager-gnome solaar upower \
    cups cups-client system-config-printer \
    udisks2 nautilus psmisc libsecret-tools gnome-keyring \
    gnome-calendar evolution-data-server gir1.2-ecal-2.0 python3-gi \
    libnotify-bin sound-theme-freedesktop
```

À installer à part, car ils viennent de `trixie-backports`, comme Hyprland :

```bash
sudo apt install -t trixie-backports hyprlock hypridle
```

`nm-applet` n'a plus besoin d'être lancé, mais gardez `network-manager-gnome` pour `nm-connection-editor`. Si ce paquet est introuvable, essayez `nm-connection-editor` : le nom change selon la version de Debian.

La barre reçoit elle-même les notifications : `mako` et `dunst` ne doivent pas tourner en même temps. Si l'un d'eux est actif, le menu de la cloche propose de le remplacer.

## Droits

Relancer une imprimante en pause peut demander d'appartenir au groupe `lpadmin` (reconnexion nécessaire) :

```bash
sudo usermod -aG lpadmin "$USER"
```

## Réglage de Spotify

À faire dans l'application, pour que fermer sa fenêtre n'arrête pas la musique :

1. Ouvrez Spotify, puis **Paramètres**.
2. Dans la partie sur le démarrage et le comportement de la fenêtre, activez l'option qui **réduit la fenêtre avec le bouton Fermer** (en anglais : *Close button should minimize the Spotify window*).

| Option | Quand vous fermez la fenêtre |
|---|---|
| Activée | La musique continue ; le titre et le menu restent dans la barre |
| Désactivée | Spotify s'arrête ; la barre n'affiche plus que l'icône pour le relancer |

Pour retrouver la fenêtre : clic gauche sur le module, puis « Afficher Spotify », ou l'icône de Spotify dans le tray.

Pour quitter vraiment Spotify : son menu dans le tray, ou `pkill spotify`.

Selon la version de Spotify, cette option peut être absente ou sans effet sous Linux. Dans ce cas, laissez la fenêtre ouverte sur un autre bureau.

## Clavier et souris Logitech

Les noms des appareils sont dans `Logitech.qml` (`MX Keys S` et `MX Master 3S`). Ils doivent être ceux qu'affiche `solaar show`.

La batterie de la souris vient d'UPower. Celle du clavier, absente d'UPower en Bluetooth, est lue par Solaar toutes les 10 minutes.

Solaar doit rester lancé pour réappliquer les réglages au réveil des appareils. Dans `~/.config/hypr/hyprland.lua`, avec les autres lancements :

```lua
hl.exec_cmd("solaar --window=hide")
```

## Vérification

Ce bloc liste les commandes manquantes. S'il n'affiche rien, tout est présent.

```bash
for c in qs mpv pavucontrol gnome-system-monitor powerprofilesctl nmcli ip nm-connection-editor solaar lpstat system-config-printer \
         udisksctl nautilus fuser secret-tool \
         gnome-calendar python3 notify-send pw-play hyprlock hypridle x-terminal-emulator; do
    command -v "$c" >/dev/null || echo "manquant : $c"
done
python3 -c 'import gi; gi.require_version("ECal", "2.0")' 2>/dev/null || echo "manquant : gir1.2-ecal-2.0"
```

## Lancement

Dans `~/.config/hypr/hyprland.lua` :

```lua
hl.on("hyprland.start", function()
    hl.exec_cmd("qs -c barre -n")
end)
```

Raccourci du lanceur d'applications (remplace Fuzzel ; adaptez la touche) :

```lua
hl.bind("SUPER + D", hl.dsp.exec_cmd("qs -c barre ipc call lanceur basculer"))
```
