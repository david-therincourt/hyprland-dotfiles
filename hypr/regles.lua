-- ~/.config/hypr/regles.lua
-- Sélecteurs de fichiers du portail GTK : flottants, centrés, 30 % × 60 % de l'écran
hl.window_rule({
  name  = "portail-gtk-flottant",
  match = { class = "^(xdg-desktop-portal-gtk)$" },
  float  = true,
  center = true,
  size   = "(monitor_w*0.3) (monitor_h*0.6)",
})

-- Unison : fenêtre principale flottante et centrée
hl.window_rule({
    name   = "unison-flottant",
    match  = { class = "^(unison-gtk)$", title = "^(Unison)$" },
    float  = true,
    center = true,
    size   = "(monitor_w*0.3) (monitor_h*0.6)",
})

-- Dialogue de choix du profil : plus petit, centré, garde le focus
hl.window_rule({
    name         = "unison-profil",
    match        = { class = "^(unison-gtk)$", title = "^(Profile Selection)$" },
    float        = true,
    center       = true,
    size         = "(monitor_w*0.2) (monitor_h*0.4)",
    stay_focused = true,
})

-- Spotify : espace spécial dédié, flottant, centré
hl.window_rule({
  name  = "spotify-special",
  match = { class = "^([Ss]potify)$" },
  workspace = "special:spotify",
  float     = true,
  size      = { 1600, 1000 },
  center    = true,
})


-- Planify : flottant, centré
hl.window_rule({
  name  = "planify-flottant",
  match = { class = "^(io\\.github\\.alainm23\\.planify)$" },
  float     = true,
  size      = { 1400, 1000 },
  center    = true,
})


-- Fenêtre principale de Thunderbird
hl.window_rule({
  name  = "thunderbird-principal",
  match = {
    class         = "^(org\\.mozilla\\.thunderbird.*|thunderbird)$",
    initial_title = "^Mozilla Thunderbird$",
  },
  workspace = "special:mail",
  float     = true,
  size      = { 2000, 1280 },
  center    = true,
})

-- Fenêtre de rédaction : espace spécial dédié
hl.window_rule({
  name  = "thunderbird-redaction",
  match = {
    class         = "^(org\\.mozilla\\.thunderbird.*|thunderbird)$",
    initial_title = "^Rédaction du message$",
  },
  workspace  = "special:mail-edit",
  float      = true,
  size       = { 1200, 900 },
  center     = true,
  dim_around = true,
})

-- Fenêtre de paramétrage des imprimantes
hl.window_rule({
  name = "imprimantes",
  match = { class = ".*system-config-printer.*" },
  float = true,
  center = true,
  size = { 800, 600 },
})

-- Fenêtre de paramétrage des interfaces réseau
hl.window_rule({
  name = "reseaux",
  match = { class = ".*nm-connection-editor.*" },
  float = true,
  center = true,
  size = { 800, 600 },
})

-- Fenêtre de paramétrage des entrées/sorties audio
hl.window_rule({
  name = "pulseaudio",
  match = { class = ".*org.pulseaudio.pavucontrol.*" },
  float = true,
  center = true,
  size = { 800, 600 },
})

-- Fenêtre Gnome System Monitor
hl.window_rule({
  name = "systemMonitor",
  match = { class = ".*org.gnome.SystemMonitor.*" },
  float = true,
  center = true,
  size = { 1000, 1000 },
})

-- Calculatrice : flottante, centrée
hl.window_rule({
  name   = "calculatrice",
  match  = { class = "^(org\\.gnome\\.Calculator)$" },
  float  = true,
  center = true,
})




