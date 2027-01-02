# Paramétrage d'hyprland pour Debian

## Généralités

- Debian 13,

- Hyprland **0.55.2** (configuration en **Lua**) sous **Debian 13**, clavier **AZERTY**.

- Quickshell 0.3.0 (paquet Debian)

- Ecran 3440x1440 pixels

- Réponses en français.

## Configuration d'hyrpland

### Fichiers (`~/.config/hypr/`)

| Fichier                       | Rôle                                                                                    |
| ----------------------------- | --------------------------------------------------------------------------------------- |
| `hyprland.lua`                | Configuration principale. `hyprland.conf` est ignoré (obsolète).                        |
| `mastercenter.lua`            | Layout personnalisé « master au centre » (`hl.layout.register`).                        |
| `regles.lua`                  | Règles de fenêtres (`hl.window_rule`), chargé par `pcall(require, "regles")`.           |
| `wacom.lua`                   | Tablette Wacom Intuos 4 active seulement quand Rnote a le focus.                        |
| `~/.config/quickshell/barre/` | Barre Quickshell (remplace Waybar) + lanceur (`qs -c barre ipc call lanceur basculer`). |

Les modules sont chargés avec `pcall(require, …)` : une erreur dans un module est **silencieuse**.
Pour la voir : `local ok, err = pcall(require, "x"); if not ok then print(err) end`, puis `hyprctl rollinglog -f`.

### Vérifier et tester

- `hyprctl configerrors` — erreurs de configuration (rien affiché = OK).
- `hyprctl rollinglog -f` — journal en direct (erreurs Lua, `print`).
- `hyprctl reload` — recharger. Un changement dans `mastercenter.lua` peut exiger de se reconnecter.
- `luac -p fichier.lua` — vérifier la syntaxe avant de recharger.
- `hyprctl eval 'local w = hl.get_active_window(); for k,v in pairs(w) do print(k,v) end'` — inspecter un objet.
- Lister les raccourcis en double :
  `grep -o 'mainMod \.\. " + [^"]*"' hyprland.lua | sort | uniq -d` (doit ne rien afficher).
- `mastercenter.lua` se teste hors Hyprland en simulant `hl.layout.register` et un `ctx`
  (`targets`, `area`, `ctx:split`) avec Lua 5.4 — c'est ainsi qu'il a été mis au point.

### Syntaxe Lua de Hyprland 0.55 (rappels)

- Dans une fonction, chaque `hl.dsp.*` doit passer par `hl.dispatch(…)`.
- `hyprctl dispatch '…'` attend la syntaxe Lua : `hyprctl dispatch 'hl.dsp.focus({ workspace = 2 })'`.
- Noms **non confirmés dans la doc** mais utilisés : `w.floating`, `w.workspace.name`, `w.at`, `w.size`,
  `m.width`, `m.height`, `hl.dsp.window.center()`, `focus({ last = true })`. `stay_focused` (règle) fonctionne.
- `gaps_out` : une seule valeur (une liste `8, 20, …` n'est pas valide en Lua).

### Règle des modificateurs

- **Super** seul : applications, focus, actions principales.
- **Super + Maj** : déplacer / envoyer (flèches, bureaux, espaces spéciaux, inverser colonnes).
- **Super + Ctrl** : redimensionner.
- **Super + Alt** : étendre le centre.
- Touches AZERTY par **code physique** : bureaux `code:10`…`code:18` (& é " ' ( - è _ ç),
  `code:19` = à/0, `code:94` = < >, `code:60` = : /, `twosuperior` = ².

### Raccourcis actuels

| Raccourci                    | Action                                                                                          |
| ---------------------------- | ----------------------------------------------------------------------------------------------- |
| Super + A Z E R T Y U I O P  | lanceur, kitty, nautilus, radio (barre), Thunderbird et Spotify (lancer / afficher / masquer), Unison, Claude, agenda, Planify |
| Super + B / W                | Bitwarden / Brave                                                                               |
| Super + Q                    | fermer                                                                                          |
| Touche Lock PC (Solaar)      | verrouiller (hyprlock)                                                                          |
| Super + flèches / Tab        | focus / dernière fenêtre                                                                        |
| Super + Maj + Tab            | fenêtre flottante suivante                                                                      |
| Super + Espace               | flottant 60 %×90 % centré ↔ retour à sa place (`park`)                                          |
| Super + F / Super + Maj + F  | plein écran / agrandi                                                                           |
| Super + Entrée / D / <       | swapmaster / split / flip                                                                       |
| Super + Maj + flèches        | déplacer (`move`)                                                                               |
| Super + Ctrl + flèches       | redimensionner (`resize`, 50 px en flottant)                                                    |
| Super + Alt + ← →            | `extend`                                                                                        |
| Super + & … ç / + Maj        | bureau 1–9 / y envoyer                                                                          |
| Super + S / M / L / Y (+ Maj) | espaces `magic` / `mail` / `mail-edit` / `spotify` (y envoyer)                                 |
| Super + Echap                | masquer l'espace spécial affiché                                                                |
| Touche Snipping Tool (Solaar) | capture de zone → presse-papiers                                                               |
| Super + Maj + Retour arrière | quitter                                                                                         |
| Ctrl + Alt + ← →             | bureau précédent / suivant                                                                      |
| Menu / Calculatrice          | gnome-terminal / gnome-calculator                                                               |

Libres avec Super seul : ², :

Super + X C V G H J K N : bloqués volontairement (action vide, non transmis aux applications) ; pour en réutiliser une, la retirer de la boucle dans `hyprland.lua`.

### Layout `mastercenter.lua`

`| gauche | centre | droite |`, un état **par bureau** (retrouvé d'après les fenêtres présentes).

- Nouvelle fenêtre → **au centre** (`new_on_center`), l'ancienne passe sur le côté.
- Ordre de remplissage : centre, droite (`opener`), puis gauche, gauche bas, droite bas… (`first = "left"`).
- **Pile** `history` par bureau : Super + Entrée depuis le centre ramène la précédente ; fenêtres fermées sautées.
- Centre fermé → repris par le haut de la pile (`keep_empty = false`).
- Commandes `layout_msg` : `swapmaster`, `move <dir>`, `split`, `extend <dir>`, `resize <dir>`, `flip`, `park`.
- `park` mémorise la place avant de passer en flottant ; au retour en tiling la fenêtre la reprend.
  **Ordre important** : `park` → flottant → (déplacement éventuel) ; retour : déplacer → tiling.
- Largeurs `left_w`/`right_w` = 0.30, pas `STEP = 0.015`, minimum côté 0.1, centre 0.25.
- Commande inconnue → notification « mastercenter: attendu … » (ex. `togglesplit` de dwindle).

### Règles de fenêtres (`regles.lua`)

Flottantes et centrées : portail GTK, Unison (+ dialogue « Profile Selection » `stay_focused`), Planify,
imprimantes, nm-connection-editor, pavucontrol, System Monitor, calculatrice, Rnote (dans `wacom.lua`).
Espaces spéciaux : Spotify → `special:spotify` (Super + Y ou pastille de la barre),
Thunderbird → `special:mail` (Super + T ou M), rédaction → `special:mail-edit` (`dim_around`).

### Autres réglages notables

- `follow_mouse = 2` (focus au clic), `numlock_by_default = true`.
- `dim_special = 0.8`, `blur.special = true`.
- Autostart : hyprpaper, hypridle, hyprpolkitagent, cliphist, barre Quickshell,
  `gsettings … button-layout ':'` (pas de boutons de fenêtre GTK sous Hyprland ;
  `hl.on("hyprland.shutdown", …)` les rétablit en quittant Hyprland).
- Trousseau GNOME déverrouillé par PAM (`/etc/pam.d/login`, sauvegarde `login.bak`).

### Points ouverts

- **MarkText, Chromium et l'éditeur de texte** n'ont plus de raccourci (variables gardées dans `hyprland.lua`).

## Barre Quickshell pour Hyprland

Barre en QML qui remplace Waybar, fuzzel et mako. Elle est en service : ce dossier (`~/.config/quickshell/barre/`) est lu directement par Quickshell.

- Un écran de 3440 px de large ; la barre doit quand même fonctionner avec plusieurs écrans
- Paquets requis par chaque fonction : voir `DEPENDANCES.md`

### Façon de travailler

- Répondre en français. Commentaires, identifiants et textes affichés en français.
- Avancer par petites étapes : une demande = une modification, sans toucher au reste.
- « Faire une proposition » ou une question ouverte : proposer d'abord, ne modifier aucun fichier.
- Relire un fichier avant de le modifier : l'utilisateur le retouche aussi à la main. Ne pas réactiver ce qu'il a mis en commentaire.
- Dire ce qui a été vérifié et ce qui reste à essayer à la souris.
- Documents en Markdown ou LuaLaTeX, seulement sur demande.

### Commandes

```bash
qs -c barre -n                          # lancer au premier plan, sans doublon
qs kill -c barre; qs -c barre -d        # relancer en arrière-plan
qs log -c barre                         # journal : erreurs QML et avertissements
qs -c barre ipc call lanceur basculer   # ouvrir ou fermer le lanceur
notify-send -u critical "Test" "Urgent" # essayer les notifications
```

Quickshell recharge la barre à l'enregistrement d'un fichier, mais pas toujours : en cas de doute, relancer. Après chaque modification, lire le journal. Une erreur de syntaxe empêche toute la barre de se charger.

### Architecture

`shell.qml` place les modules (gauche, centre, droite) et relie chaque module à son menu. Un module comporte en général trois fichiers :

| Rôle              | Exemple             | Règle                                              |
| ----------------- | ------------------- | -------------------------------------------------- |
| État et commandes | `LecteurSignal.qml` | `pragma Singleton`, partagé par tous les écrans    |
| Pastille          | `Signal.qml`        | Base `Bloc`, émet `menuDemande(x)` avec `milieu()` |
| Menu              | `MenuSignal.qml`    | Base `Surgissant`, une instance par écran          |

Briques à réutiliser avant d'en créer :

- **Pastilles :** `Bloc`, `BlocIcone` (icône seule), `Mesure` (icône + valeur), `Segment` (zone d'une pastille partagée), `TexteCoupe` (texte raccourci)
- **Menus :** `Surgissant`, `LigneMenu`, `TitreMenu`, `Reglage` (− / +), `Bouton`
- **Commun :** `Theme` (couleurs, tailles), `Icone` (icônes SVG), `Menus` (un seul menu ouvert à la fois), `Notifs` (serveur de notifications)

Ajouter un module :

1. Créer les fichiers sur le modèle ci-dessus, avec un commentaire de rôle en première ligne.
2. Couleur dans `Theme.qml`, tracé dans `Icone.qml` si besoin.
3. Dans `shell.qml` : l'instance du menu avec `screen: barre.modelData`, puis la pastille à sa place.
4. Compléter le tableau de `DEPENDANCES.md`.

### Conventions

- Aucune couleur ni taille de police en dur : passer par `Theme`.
- Pas de Nerd Font ni de script shell externe : QML d'abord, `Process` pour appeler une commande. Seule exception : `evenements.py` (rendez-vous GNOME).
- Clic gauche = menu ou action principale, clic droit = action secondaire ou configuration, molette = réglage.
- Une fonction dont la commande manque est grisée ou masquée, jamais bloquante.
- Les actions qui ferment la session demandent un second clic (`MenuPower.qml`).

### Choix de l'utilisateur

- Barre transparente, pastilles arrondies, marge au-dessus
- Accent bleu roi, titre de l'application en orange, rendez-vous en vert
- Quatre bureaux toujours affichés ; lettre du raccourci (S, M, L, Y) quand un espace spécial est ouvert (table `lettres` de `Bureaux.qml`)
- Clavier, souris, imprimante et réseau dans une même pastille ; énergie et veille dans une autre ; CPU et RAM dans une troisième
- Clés et disques USB dans une pastille séparée, visible si un support est branché ; « Éjecter » seulement pour les disques non amovibles (`RM=0`)
- `Debit {}` (débit réseau) est volontairement en commentaire dans `shell.qml`
- Notifications urgentes affichées même en « Ne pas déranger » ; historique jamais écrit sur le disque

### Pièges connus

- **Hyprland en Lua :** écrire `Hyprland.dispatch("hl.dsp.focus({ workspace = 2 })")`. L'ancienne syntaxe `workspace 2` ne convient pas.
- **`//@ pragma UseQApplication`** en tête de `shell.qml` : indispensable aux menus du tray.
- **Notifications :** un seul service à la fois. D-Bus peut relancer `mako` si la barre est arrêtée ; vérifier avec `busctl --user status org.freedesktop.Notifications`.
- **`notify-send -r` :** la notification existante est modifiée sans nouveau signal `notification`. `Notifs.qml` surveille donc ses propriétés.
- **État à garder au rechargement :** `PersistentProperties`. D'une session à l'autre : `FileView` et `Quickshell.statePath()`.
- **Applications Flatpak :** la classe de fenêtre est l'identifiant complet, par exemple `org.signal.Signal`.
- **Solaar** doit tourner pour réappliquer les réglages Logitech. Les noms des appareils sont dans `Logitech.qml`.
- **Disques USB (`Disques.qml`) :** garder `NAME` dans les colonnes de `lsblk`, sinon la liste est plate et le disque système n'est plus écarté. Ne pas se fier à `ROTA` : des clés et lecteurs de cartes s'y déclarent rotatifs. Le mot de passe d'un volume chiffré passe par l'entrée standard de `udisksctl`, jamais en argument ni dans un journal. Il n'est enregistré que dans le trousseau GNOME (`secret-tool`, attribut `gvfs-luks-uuid` comme Nautilus), si l'utilisateur choisit « Retenir ».
- **QML :** `final` est un mot réservé et `flatMap` n'existe pas ; une erreur dans un singleton bloque toute la barre.
