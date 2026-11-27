-- This is an example Hyprland Lua config file.
-- Refer to the wiki for more information.
-- https://wiki.hypr.land/Configuring/Start/

-- Please note not all available settings / options are set here.
-- For a full list, see the wiki

-- You can (and should!!) split this configuration into multiple files
-- Create your files separately and then require them like this:
-- require("myColors")

---------------------
---- MODULES --------
---------------------
pcall(require, "wacom")    -- tablette + Rnote
pcall(require, "regles")   -- règles de fenêtres perso


------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})



---------------------
---- MY PROGRAMS ----
---------------------

-- Set programs that you use
local terminal    = "kitty"
local fileManager = "nautilus"
local menu        = "fuzzel"   -- hyprlauncher n'est pas installé
local mail        = "flatpak run org.mozilla.thunderbird_esr"
local sync        = "unison-gtk"   -- synchronisation de fichiers
local browser     = "chromium"
local radio       = "~/.config/hypr/radio.sh"
local spotify     = "flatpak run com.spotify.Client"
local claude      = "claude-desktop"
local planify     = "flatpak run io.github.alainm23.planify"

-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
--
hl.on("hyprland.start", function ()
  hl.exec_cmd("hyprpaper")
  hl.exec_cmd("waybar")                                  -- barre
  hl.exec_cmd("mako")                                    -- notifications
  hl.exec_cmd("hypridle")                                -- veille / verrouillage
  hl.exec_cmd("systemctl --user start hyprpolkitagent")  -- demandes de mot de passe admin
  hl.exec_cmd("nm-applet --indicator")                   -- réseau dans la barre
  hl.exec_cmd("wl-paste --watch cliphist store")         -- historique du presse-papiers
  hl.exec_cmd("busctl call org.freedesktop.Accounts /org/freedesktop/Accounts/User$(id -u) org.freedesktop.Accounts.User SetSession s gnome") -- GDM à Gnome par défaut
end)


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")


-----------------------
----- PERMISSIONS -----
-----------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Permissions/
-- Please note permission changes here require a Hyprland restart and are not applied on-the-fly
-- for security reasons

-- hl.config({
--   ecosystem = {
--     enforce_permissions = true,
--   },
-- })

-- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
-- hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
-- hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")


-----------------------
---- LOOK AND FEEL ----
-----------------------


-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/
hl.config({
    general = {
        gaps_in  = 5,
        gaps_out = 8, 20, 20, 20,
        border_size = 4,
        col = {
            active_border   = { colors = {"rgba(00d7ffff)", "rgba(ff5fd7ff)"}, angle = 45 },
            inactive_border = "rgba(3a3a3a80)",
        },
        -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
        resize_on_border = false,
        -- Please see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Tearing/ before you turn this on
        allow_tearing = false,
        layout = "dwindle",   -- remplacé par lua:mastercenter si le fichier est présent (voir plus bas)
    },

    decoration = {
        rounding       = 10,
        rounding_power = 2,
        -- Change transparency of focused and unfocused windows
        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = 0xee1a1a1a,
        },

        blur = {
            enabled   = true,
            size      = 3,
            passes    = 1,
            vibrancy  = 0.1696,
            special   = true,   -- floute derrière « magic »   ← à ajouter
        },
	
	dim_inactive = true,  -- Assombrir les fenêtres inactives
        dim_strength = 0.1,   -- 0.1 léger … 0.3 marqué
        dim_special  = 0.8,   -- opacité du voile : 0 = aucun, 1.0 = masqué
        -- dim_around = 0.4,
        -- special   = true,   -- floute derrière « magic »   ← à ajouter
    },

    animations = {
        enabled = true,
    },
})

-- Default curves and animations, see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })

-- Default springs
hl.curve("easy",           { type = "spring", mass = 1, stiffness = 71.2633, dampening = 15.8273644 })

hl.animation({ leaf = "global",        enabled = true,  speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true,  speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true,  speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn",     enabled = true,  speed = 4.1,  spring = "easy",         style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true,  speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true,  speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true,  speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true,  speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true,  speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true,  speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true,  speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true,  speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true,  speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true,  speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true,  speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true,  speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor",    enabled = true,  speed = 7,    bezier = "quick" })

-- Ref https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/
-- "Smart gaps" / "No gaps when only"
-- uncomment all if you wish to use that.
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({
--     name  = "no-gaps-wtv1",
--     match = { float = false, workspace = "w[tv1]" },
--     border_size = 0,
--     rounding    = 0,
-- })
-- hl.window_rule({
--     name  = "no-gaps-f1",
--     match = { float = false, workspace = "f[1]" },
--     border_size = 0,
--     rounding    = 0,
-- })

-- See https://wiki.hypr.land/Configuring/Layouts/Dwindle-Layout/ for more
hl.config({
    dwindle = {
        preserve_split = true, -- You probably want this
    },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Master-Layout/ for more
hl.config({
    master = {
        new_status = "master",
    },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/ for more
hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
    },
})

----------------
----  MISC  ----
----------------

hl.config({
    misc = {
        force_default_wallpaper = -1,    -- Set to 0 or 1 to disable the anime mascot wallpapers
        disable_hyprland_logo   = false, -- If true disables the random hyprland logo / anime girl background. :(
    },
})


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "fr",
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",
	numlock_by_default = true,   -- pavé numérique activé au démarrage
	
        follow_mouse = 2,   -- focus au clic seulement

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = false,
        },

        -- Tablette Wacom Intuos 4 (écran ciblé : voir hyprctl monitors)
        -- tablet = {
        --     output         = "current",
        --     relative_input = false,
        -- },
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})

-- Example per-device config
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Devices/ for more
-- hl.device({
--     name        = "epic-mouse-v1",
--     sensitivity = -0.5,
-- })


---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER" -- Sets "Windows" key as main modifier

local closeWindowBind = hl.bind(mainMod .. " + Q", hl.dsp.window.close())   -- fermer la fenêtre
hl.bind(mainMod .. " + BackSpace", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))

hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))          -- Menu (Fuzzel)
hl.bind(mainMod .. " + Z", hl.dsp.exec_cmd(terminal))      -- Terminal Kitty
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))   -- File management

hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(mail))          -- Mail Thunderbird
--hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(browser))       -- Web browser
hl.bind(mainMod .. " + Y", hl.dsp.exec_cmd(spotify))       -- Spotify
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd(radio))         -- Web radio
hl.bind(mainMod .. " + U", hl.dsp.exec_cmd(sync))          -- Sync files Unison
hl.bind(mainMod .. " + I", hl.dsp.exec_cmd(claude))        -- Claude Desktop
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd(planify))       -- Planify (tâches)


--hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))   -- dwindle only
hl.bind(mainMod .. " + N", hl.dsp.window.pseudo())         -- Pseudo window

-- Inversion colonnes gauche/droite
hl.bind(mainMod .. " + code:94",         hl.dsp.layout("flip"))   -- touche < >
hl.bind(mainMod .. " + SHIFT + code:94", hl.dsp.layout("flip"))   -- même touche avec Maj

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
-- AZERTY : les chiffres sont en Maj, on utilise donc les codes physiques des touches
-- (code:10 = touche « & / 1 » … code:19 = touche « à / 0 »)
for i = 1, 10 do
    local key = "code:" .. (i + 9)
    hl.bind(mainMod .. " + " .. key,             hl.dsp.focus({ workspace = i}))
    hl.bind(mainMod .. " + SHIFT + " .. key,     hl.dsp.window.move({ workspace = i }))
end

-- Verrouillage et captures d'écran
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("hyprlock"))
hl.bind("Print",           hl.dsp.exec_cmd('grim -g "$(slurp)" - | wl-copy'))         -- zone → presse-papiers
hl.bind("SHIFT + Print",   hl.dsp.exec_cmd('grim -g "$(slurp)" - | swappy -f -'))     -- zone → annotation

-- Redimensionner la fenêtre active : Super + Maj + flèches
local pas = 200
for _, d in ipairs({ "left", "right", "up", "down" }) do
    local dx = (d == "right" and pas) or (d == "left" and -pas) or 0
    local dy = (d == "down"  and pas) or (d == "up"   and -pas) or 0
    hl.bind(mainMod .. " + SHIFT + " .. d, function()
        local w = hl.get_active_window()
        if w and w.floating then
            hl.dispatch(hl.dsp.window.resize({ x = dx, y = dy, relative = true }))
        else
            hl.dispatch(hl.dsp.layout("resize " .. d))
        end
    end, { repeating = true })
end

-- Redimensionnement de la fenetre master
hl.bind(mainMod .. " + ALT + right", hl.dsp.layout("extend right"))
hl.bind(mainMod .. " + ALT + left",  hl.dsp.layout("extend left"))

-- Plein écran (Super + F) et agrandi en gardant Waybar (Super + Maj + F)
hl.bind(mainMod .. " + F",         hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized",  action = "toggle" }))

-- Layout personnalisé « mastercenter » (fichier ~/.config/hypr/mastercenter.lua)
-- Chargé seulement s'il existe : sinon on reste en dwindle, sans erreur.
-- Déplacer la fenêtre active : Super + Ctrl + flèches
-- (avec mastercenter, le layout gère lui-même le déplacement)
local directions = { "left", "right", "up", "down" }

if pcall(require, "mastercenter") then
    hl.config({ general = { layout = "lua:mastercenter" } })
    hl.bind(mainMod .. " + Return",      hl.dsp.layout("swapmaster"))
    hl.bind(mainMod .. " + D",           hl.dsp.layout("split"))   -- réserver une place sous la fenêtre
    for _, d in ipairs(directions) do
        hl.bind(mainMod .. " + CTRL + " .. d, hl.dsp.layout("move " .. d))
    end
else
    for _, d in ipairs(directions) do
        hl.bind(mainMod .. " + CTRL + " .. d, hl.dsp.window.move({ direction = d }))
    end
end

-- Example special workspace (scratchpad)
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))
hl.bind(mainMod .. " + Y", hl.dsp.workspace.toggle_special("spotify"))
hl.bind(mainMod .. " + SHIFT + Y", hl.dsp.window.move({ workspace = "special:spotify" }))
hl.bind(mainMod .. " + T", hl.dsp.workspace.toggle_special("thunderbird"))
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.window.move({ workspace = "special:thunderbird" }))
hl.bind(mainMod .. " + G", hl.dsp.workspace.toggle_special("thunderbird-edit"))

-- Super + Échap : quitter l'espace spécial affiché
hl.bind(mainMod .. " + A", function()
    local w = hl.get_active_window()
    if w and w.workspace and w.workspace.name then
        local nom = w.workspace.name:match("^special:(.+)$")
        if nom then
            hl.dispatch(hl.dsp.workspace.toggle_special(nom))
        end
    end
end)

-- Super + V : flottant ↔ tiling ; en flottant → 60 % × 90 %, centrée
--             en revenant au tiling, la fenêtre reprend sa place
hl.bind(mainMod .. " + V", function()
    local avant = hl.get_active_window()
    if avant and not avant.floating then
        hl.dispatch(hl.dsp.layout("park"))          -- mémoriser sa place
    end
    hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
    local w = hl.get_active_window()
    local m = hl.get_active_monitor()
    if w and w.floating and m then
        local largeur = math.floor(m.width  * 0.6)
        local hauteur = math.floor(m.height * 0.9)
        hl.dispatch(hl.dsp.window.resize({ x = largeur, y = hauteur, relative = false }))
        hl.dispatch(hl.dsp.window.center())
    end
end)

-- Super + B : fenêtre flottante au premier plan, bureau derrière flouté
local flou_retour = {}   -- bureau d'origine et état flottant de chaque fenêtre
hl.bind(mainMod .. " + B", function()
    local w = hl.get_active_window()
    if not w then return end
    local cle = w.address or w.stable_id
    local ws  = w.workspace
    if ws and ws.name == "special:flou" then
        local r = flou_retour[cle] or {}
        hl.dispatch(hl.dsp.window.move({ workspace = r.ws or "e+0" }))   -- d'abord revenir…
        if not r.float then
            hl.dispatch(hl.dsp.window.float({ action = "toggle" }))      -- …puis retour au tiling
        end
        flou_retour[cle] = nil
    else
        flou_retour[cle] = { ws = ws and ws.id, float = w.floating }
        hl.dispatch(hl.dsp.layout("park"))                               -- mémoriser sa place
        if not w.floating then
            hl.dispatch(hl.dsp.window.float({ action = "toggle" }))      -- flottante avant de partir
        end
        hl.dispatch(hl.dsp.window.move({ workspace = "special:flou" }))
        local m = hl.get_active_monitor()
        if m then
            hl.dispatch(hl.dsp.window.resize({
                x = math.floor(m.width  * 0.6),
                y = math.floor(m.height * 0.9),
                relative = false,
            }))
        end
        hl.dispatch(hl.dsp.window.center())
    end
end)


-- Bureau précédent / suivant : Ctrl + Alt + ← / →
hl.bind("CTRL + ALT + left",  hl.dsp.focus({ workspace = "e-1" }))
hl.bind("CTRL + ALT + right", hl.dsp.focus({ workspace = "e+1" }))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

-- Example window rules that are useful

local suppressMaximizeRule = hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})
-- suppressMaximizeRule:set_enabled(false)

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

-- Layer rules also return a handle.
-- local overlayLayerRule = hl.layer_rule({
--     name  = "no-anim-overlay",
--     match = { namespace = "^my-overlay$" },
--     no_anim = true,
-- })
-- overlayLayerRule:set_enabled(false)

-- Hyprland-run windowrule
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})



