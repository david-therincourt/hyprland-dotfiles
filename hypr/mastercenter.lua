-- ~/.config/hypr/mastercenter.lua
-- Layout « master au centre » pour écran panoramique (Hyprland 0.55, Lua)
--
--   | gauche |      centre      | droite |
--
-- • Chaque bureau a son propre état (colonnes, largeurs, extension, pile),
--   retrouvé d'après les fenêtres présentes ; un bureau vidé est oublié.
-- • Largeurs par défaut : 0.30 à gauche et à droite, le centre prend le reste.
-- • Nouvelle fenêtre : toujours au centre (new_on_center) ; l'ancienne
--   centrale passe sur le côté selon l'ordre de remplissage ci-dessous.
-- • Ordre de remplissage (fenêtres envoyées sur le côté) :
--   1. une place réservée par « split », s'il y en a (la plus ancienne) ;
--   2. centre étendu : la seule colonne de côté visible ;
--   3. premier côté occupé : droite (state.opener) ;
--   4. ensuite la colonne la moins remplie, la gauche à égalité (state.first).
--   Soit : centre, droite, gauche, gauche bas, droite bas, gauche bas, …
-- • Centre fermé : repris par la fenêtre la plus récente de la pile encore
--   sur le côté, à défaut par la première fenêtre d'une colonne
--   (keep_empty = false ; true laisserait le centre vide).
-- • Pile (history) : chaque fenêtre qui quitte le centre y est empilée ;
--   les fenêtres fermées en sont retirées.
--
-- Commandes (layout_msg) :
-- • swapmaster      : depuis un côté → la fenêtre active prend le centre et
--                     l'ancienne centrale prend sa place (centre vide : elle
--                     y va simplement). Depuis le centre → ramène la fenêtre
--                     la plus récente de la pile, qui échange avec le centre.
-- • move <dir>      : left/right fait passer la fenêtre d'une colonne de côté
--                     à l'autre, à la même hauteur (jamais vers une colonne
--                     recouverte) ; up/down l'échange avec sa voisine dans la
--                     colonne. Sans effet sur la fenêtre centrale.
-- • split           : réserve une place vide SOUS la fenêtre active (colonne
--                     de côté). Plusieurs réservations possibles, remplies
--                     dans l'ordre. Relancé sur la même fenêtre → annule sa
--                     réservation. Depuis le centre → annule toutes les
--                     réservations.
-- • extend <dir>    : le centre recouvre la colonne de droite (ou de gauche),
--                     dont les fenêtres passent en bas de l'autre colonne.
--                     Direction opposée → retour à la normale, fenêtres remises
--                     de leur côté ; même direction → sans effet. Annule les
--                     réservations.
-- • park            : mémorise la place de la fenêtre active (colonne, rang) ;
--                     quand elle revient en tiling, elle la reprend
--                     (utilisé par Super + Espace avant de passer en flottant).
-- • flip            : inverse les colonnes gauche et droite avec leurs
--                     largeurs ; chaque fenêtre garde sa ligne (relancé →
--                     retour à l'état initial).
-- • resize <dir>    : centre      → / ← : élargit / rétrécit (pas STEP de chaque côté) ;
--                     côté        ←/→ : déplace la bordure intérieure (pas 2 × STEP) ;
--                     côté        ↓ / ↑ : agrandit / réduit la hauteur (± 0.25, de 0.25 à 4).
--                     STEP = 0.015 ; minimum 0.1 par côté et 0.25 au centre.
-- • Commande inconnue → message « mastercenter: attendu … ».
--
-- Activation dans hyprland.lua (dwindle reste actif si le fichier manque) :
--   if pcall(require, "mastercenter") then
--       hl.config({ general = { layout = "lua:mastercenter" } })
--       -- + raccourcis swapmaster, split, move
--   end

-- Un état par bureau : chaque bureau garde ses colonnes, largeurs et extension.
local function new_state()
    return {
        center = nil,        -- identifiant de la fenêtre centrale
        left = {},           -- colonne gauche (de haut en bas)
        right = {},          -- colonne droite (de haut en bas)
        left_w = 0.30,      -- largeur de la colonne gauche (fraction de l'écran)
        right_w = 0.30,     -- largeur de la colonne droite (le centre prend le reste)
        weight = {},         -- hauteur relative de chaque fenêtre de côté (1 par défaut)
        extend = nil,        -- nil | "left" | "right" : colonne recouverte par le centre
        moved = nil,         -- fenêtres déplacées par « extend » (pour les remettre)
        new_on_center = true, -- true : une nouvelle fenêtre prend toujours le centre
        keep_empty = false,  -- false : centre fermé → la dernière fenêtre de la pile le reprend
                             -- true  : le centre reste vide quand sa fenêtre se ferme
        opener = "right",    -- côté de la 2ᵉ fenêtre (la première de côté)
        first = "left",      -- ensuite, côté prioritaire à égalité : "left" ou "right"
        single_full = false, -- true : une fenêtre seule occupe tout l'écran
        history = {},        -- pile des anciennes fenêtres centrales (la plus récente en tête)
        pending = {},        -- liste de { col, after } : places réservées par « split »
        count = 0,
    }
end

local states = {}            -- un état par bureau occupé
local state = new_state()    -- état du bureau en cours de traitement
local parked = {}            -- place mémorisée des fenêtres sorties par « park »

-- Retrouve l'état du bureau d'après ses fenêtres (celui qui en contient le plus)
local function select_state(ctx)
    local ids = {}
    for _, target in ipairs(ctx.targets) do
        local w = target.window
        ids[w and tostring(w.stable_id) or tostring(target.index)] = true
    end
    local best, score = nil, 0
    for _, st in ipairs(states) do
        local n = (st.center and ids[st.center]) and 1 or 0
        for _, id in ipairs(st.left) do if ids[id] then n = n + 1 end end
        for _, id in ipairs(st.right) do if ids[id] then n = n + 1 end end
        if n > score then best, score = st, n end
    end
    if not best then
        best = new_state()
        table.insert(states, best)
    end
    state = best
end

-- Oublie les états des bureaux devenus vides
local function drop_empty()
    local out = {}
    for _, st in ipairs(states) do
        if st.center or #st.left > 0 or #st.right > 0 then table.insert(out, st) end
    end
    states = out
end

---------------------------------------------------------------- utilitaires

local function target_id(target)
    local window = target.window
    return window and tostring(window.stable_id) or tostring(target.index)
end

local function active_id(ctx)
    for _, target in ipairs(ctx.targets) do
        local window = target.window
        if window and window.active then
            return target_id(target)
        end
    end
end

local function index_of(tbl, value)
    for i, v in ipairs(tbl) do
        if v == value then
            return i
        end
    end
end

local function clamp(x, min, max)
    return math.max(min, math.min(max, x))
end

-- Où se trouve une fenêtre ? → "center" | "left" | "right", index
local function locate(id)
    if id == nil then return nil end
    if state.center == id then return "center", 1 end
    local i = index_of(state.left, id)
    if i then return "left", i end
    i = index_of(state.right, id)
    if i then return "right", i end
end

local function column(name)
    return name == "left" and state.left or state.right
end

-- colonne prioritaire (state.first) puis l'autre
local function sides()
    if state.first == "right" then
        return state.right, state.left
    end
    return state.left, state.right
end

-- Pile des anciennes fenêtres centrales
local function forget(id)                 -- retire une fenêtre de la pile
    local k = index_of(state.history, id)
    if k then table.remove(state.history, k) end
end

local function remember(id)               -- empile une fenêtre qui quitte le centre
    if not id then return end
    forget(id)
    table.insert(state.history, 1, id)
end

-- Change la fenêtre centrale en empilant l'ancienne
local function set_center(id)
    remember(state.center)
    forget(id)
    state.center = id
end

---------------------------------------------------------------- synchronisation

local function sync(ctx)
    local present, targets, n = {}, {}, 0
    for _, target in ipairs(ctx.targets) do
        local id = target_id(target)
        present[id] = true
        targets[id] = target
        n = n + 1
    end

    -- retirer les fenêtres fermées
    local function keep(list)
        local out = {}
        for _, id in ipairs(list) do
            if present[id] then table.insert(out, id) end
        end
        return out
    end
    state.left = keep(state.left)
    state.right = keep(state.right)
    if state.center and not present[state.center] then
        state.center = nil
    end

    -- la pile ne garde que les fenêtres encore présentes sur ce bureau
    local h = {}
    for _, id in ipairs(state.history) do
        if present[id] then table.insert(h, id) end
    end
    state.history = h

    -- centre vide : on le laisse vide (keep_empty), sinon on y remet la
    -- dernière fenêtre passée au centre (pile), à défaut la première d'un côté
    if not state.center and not state.keep_empty then
        local a, b = sides()
        local prev
        for _, h_id in ipairs(state.history) do
            local col_name, k = locate(h_id)
            if col_name == "left" or col_name == "right" then prev = h_id; break end
        end
        if prev then
            local col_name, k = locate(prev)
            table.remove(column(col_name), k)
            forget(prev)
            state.center = prev
        elseif #a > 0 then
            state.center = table.remove(a, 1)
        elseif #b > 0 then
            state.center = table.remove(b, 1)
        end
    end

    -- une réservation n'a plus de sens si sa fenêtre de référence a disparu
    local still = {}
    for _, p in ipairs(state.pending) do
        if present[p.after] and locate(p.after) == p.col then
            table.insert(still, p)
        end
    end
    state.pending = still

    -- range une fenêtre dans une colonne de côté, selon l'ordre de remplissage
    local function to_side(id)
        if #state.pending > 0 then
            local p = table.remove(state.pending, 1)   -- première réservée, première remplie
            local col = column(p.col)
            local i = index_of(col, p.after)
            table.insert(col, (i or #col) + 1, id)
            return
        elseif state.extend then
            -- centre étendu : une seule colonne de côté disponible
            table.insert(column(state.extend == "right" and "left" or "right"), id)
        elseif #state.left + #state.right == 0 then
            table.insert(column(state.opener), id)   -- 2ᵉ fenêtre
        else
            local a, b = sides()   -- à égalité, le côté prioritaire l'emporte
            if #a <= #b then
                table.insert(a, id)
            else
                table.insert(b, id)
            end
        end
    end

    -- placer les nouvelles fenêtres
    for _, target in ipairs(ctx.targets) do
        local id = target_id(target)
        if not locate(id) then
            if parked[id] then
                -- fenêtre qui revient (park) : elle reprend sa place
                local p = parked[id]
                parked[id] = nil
                if p.where == "center" then
                    if state.center then to_side(state.center) end
                    set_center(id)
                else
                    local name = p.where
                    if state.extend == name then        -- colonne recouverte : l'autre
                        name = name == "left" and "right" or "left"
                    end
                    local col = column(name)
                    table.insert(col, math.min(p.idx, #col + 1), id)
                end
            elseif not state.center then
                state.center = id
            elseif state.new_on_center then
                to_side(state.center)              -- l'ancien centre passe sur le côté
                set_center(id)
            else
                to_side(id)
            end
        end
    end

    state.count = n

    return targets
end

---------------------------------------------------------------- placement

-- Case k (1 = haut) d'une colonne ; w = hauteurs relatives des cases
local function row(ctx, area, k, w)
    if #w == 1 then return area end
    local total, upto = 0, 0
    for j, x in ipairs(w) do
        total = total + x
        if j <= k then upto = upto + x end
    end
    local upper = ctx:split(area, "top", upto / total)   -- les k premières cases
    if k == 1 then return upper end
    return ctx:split(upper, "bottom", w[k] / upto)        -- la dernière d'entre elles
end

-- Place une colonne de côté : fenêtres + places vides réservées sous
-- les fenêtres concernées (une case vide par réservation).
local function place_side(ctx, targets, name, area)
    local col = column(name)
    if #col == 0 then return end

    local reserved = {}
    for _, p in ipairs(state.pending) do
        if p.col == name then
            reserved[p.after] = (reserved[p.after] or 0) + 1
        end
    end

    -- liste d'affichage : identifiant de fenêtre ou false (case vide)
    local slots = {}
    for _, id in ipairs(col) do
        table.insert(slots, id)
        for _ = 1, (reserved[id] or 0) do
            table.insert(slots, false)
        end
    end

    local w = {}
    for k, id in ipairs(slots) do
        w[k] = id and (state.weight[id] or 1) or 1   -- case vide : hauteur 1
    end
    for k, id in ipairs(slots) do
        if id then
            targets[id]:place(row(ctx, area, k, w))
        end
    end
end

hl.layout.register("mastercenter", {
    recalculate = function(ctx)
        select_state(ctx)
        local targets = sync(ctx)
        drop_empty()
        local n = (state.center and 1 or 0) + #state.left + #state.right
        if n == 0 then
            return
        end

        local area = ctx.area

        if state.center and n == 1 and state.single_full and #state.pending == 0 then
            targets[state.center]:place(area)
            return
        end

        local lw, rw = state.left_w, state.right_w
        local left_area, center_area, right_area

        if state.extend == "right" then        -- centre + colonne droite
            left_area = ctx:split(area, "left", lw)
            center_area = ctx:split(area, "right", 1 - lw)
        elseif state.extend == "left" then     -- colonne gauche + centre
            right_area = ctx:split(area, "right", rw)
            center_area = ctx:split(area, "left", 1 - rw)
        else
            left_area = ctx:split(area, "left", lw)
            local rest = ctx:split(area, "right", 1 - lw)
            center_area = ctx:split(rest, "left", (1 - lw - rw) / (1 - lw))
            right_area = ctx:split(rest, "right", rw / (1 - lw))
        end

        if state.center then
            targets[state.center]:place(center_area)   -- sinon : place vide
        end
        if right_area then place_side(ctx, targets, "right", right_area) end
        if left_area then place_side(ctx, targets, "left", left_area) end
    end,

    layout_msg = function(ctx, msg)
        select_state(ctx)
        local command, arg = msg:match("^(%S+)%s*(%S*)")
        local id = active_id(ctx)
        local where, i = locate(id)

        ---------------------------------------------------- swapmaster
        if command == "swapmaster" then
            if not where then return true end
            if where == "center" then
                -- ramène la fenêtre la plus récente de la pile encore sur le côté
                for _, prev in ipairs(state.history) do
                    local col_name, k = locate(prev)
                    if col_name == "left" or col_name == "right" then
                        local col, old = column(col_name), state.center
                        set_center(prev)
                        col[k] = old                   -- l'ancien centre prend sa place
                        break
                    end
                end
            elseif not state.center then
                -- centre vide : la fenêtre y va simplement
                table.remove(column(where), i)
                set_center(id)
            else
                local col, old = column(where), state.center
                set_center(id)
                col[i] = old
            end

        ---------------------------------------------------- move
        elseif command == "move" then
            if not where then return true end
            -- gauche/droite : passe d'une colonne de côté à l'autre, à la même
            -- hauteur ; le centre n'est jamais touché (→ swapmaster pour ça)
            local function cross(from, to)
                local src, dst = column(from), column(to)
                table.remove(src, i)
                table.insert(dst, math.min(i, #dst + 1), id)
            end

            -- pas de passage vers une colonne recouverte par le centre étendu
            if arg == "left" then
                if where == "right" and state.extend ~= "left" then cross("right", "left") end
            elseif arg == "right" then
                if where == "left" and state.extend ~= "right" then cross("left", "right") end
            elseif (arg == "up" or arg == "down") and where ~= "center" then
                local col = column(where)
                local j = arg == "up" and i - 1 or i + 1
                if col[j] then
                    col[i], col[j] = col[j], col[i]
                end
            end

        ---------------------------------------------------- split (sur demande)
        elseif command == "split" then
            if where == "left" or where == "right" then
                local found
                for k, p in ipairs(state.pending) do
                    if p.after == id then found = k end
                end
                if found then
                    table.remove(state.pending, found)   -- annuler cette réservation
                else
                    table.insert(state.pending, { col = where, after = id })
                end
            elseif where == "center" then
                state.pending = {}                       -- tout annuler
            end

        ---------------------------------------------------- extension du centre
        -- trois positions : étendu à gauche ← normal → étendu à droite
        elseif command == "extend" then
            local function cover(name)        -- le centre recouvre la colonne « name »
                local src = column(name)
                local dst = column(name == "right" and "left" or "right")
                state.moved = {}
                for _, w in ipairs(src) do
                    table.insert(dst, w)
                    table.insert(state.moved, w)
                end
                if name == "right" then state.right = {} else state.left = {} end
                state.extend = name
            end
            local function restore()          -- les fenêtres déplacées reprennent leur côté
                local name = state.extend
                local back = column(name)
                local other = column(name == "right" and "left" or "right")
                for _, w in ipairs(state.moved or {}) do
                    local k = index_of(other, w)
                    if k then
                        table.remove(other, k)
                        table.insert(back, w)
                    end
                end
                state.moved = nil
                state.extend = nil
            end

            if arg ~= "left" and arg ~= "right" then
                return "mastercenter: extend left ou extend right"
            end
            if state.extend == nil then
                cover(arg)
            elseif state.extend ~= arg then
                restore()                     -- direction opposée : retour au normal
            end
            state.pending = {}

        ---------------------------------------------------- park
        -- mémorise la place de la fenêtre active avant qu'elle quitte le bureau
        elseif command == "park" then
            if where then parked[id] = { where = where, idx = i } end

        ---------------------------------------------------- flip
        -- inverse les colonnes gauche et droite (ordre vertical conservé)
        elseif command == "flip" then
            local other = { left = "right", right = "left" }
            state.left, state.right = state.right, state.left
            state.left_w, state.right_w = state.right_w, state.left_w
            if state.extend then state.extend = other[state.extend] end
            for _, p in ipairs(state.pending) do p.col = other[p.col] end

        ---------------------------------------------------- largeur
        -- resize <dir> : la flèche déplace la bordure intérieure
        --   centre      : → / ← élargit / rétrécit (des deux côtés)
        --   côté gauche : → / ← élargit / rétrécit la colonne
        --   côté droit  : ← / → élargit / rétrécit la colonne
        --   côtés       : ↓ / ↑ agrandit / réduit la hauteur de la fenêtre
        elseif command == "resize" then
            if not where then return true end
            local STEP, MIN_SIDE, MIN_CENTER = 0.015, 0.1, 0.25
            local function set_widths(lw, rw)
                if lw >= MIN_SIDE and rw >= MIN_SIDE and 1 - lw - rw >= MIN_CENTER then
                    state.left_w, state.right_w = lw, rw
                end
            end
            local lw, rw = state.left_w, state.right_w

            if where == "center" then
                if arg == "right" then set_widths(lw - STEP, rw - STEP)
                elseif arg == "left" then set_widths(lw + STEP, rw + STEP) end
            elseif arg == "left" or arg == "right" then
                local wider = (where == "left") == (arg == "right")
                local d = wider and 2 * STEP or -2 * STEP
                if where == "left" then set_widths(lw + d, rw) else set_widths(lw, rw + d) end
            elseif arg == "up" or arg == "down" then
                local x = (state.weight[id] or 1) + (arg == "down" and 0.25 or -0.25)
                state.weight[id] = clamp(x, 0.25, 4)
            end

        else
            return "mastercenter: attendu swapmaster, move <dir>, split, extend <dir>, resize <dir>, flip ou park"
        end

        return true
    end,
})
