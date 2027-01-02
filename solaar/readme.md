# Paramétrage de Solaar pour Logitech MX Keys S

## Touche Screenshot et Lock

### Problème

Ces deux touches définissent Super+Shift+S et Super+L

### Solution

**1.** Dans Solaar, ouvrez MX Keys S → *Interception des boutons/touches* → `Snipping Tool`, puis passez de *Normal* à *intercepté*.

**2.** Créez `~/.config/solaar/rules.yaml` (s'il existe déjà, ajoutez-y seulement la règle) :

yaml

```yaml
%YAML 1.3
---
- Key: [Snipping Tool, pressed]
- Execute: [sh, -c, 'pidof slurp || { g=$(slurp) && grim -g "$g" - | wl-copy; }']
---
- Key: [Lock PC, pressed]
- Execute: [sh, -c, 'pidof hyprlock || hyprlock']
...
```

**3.** Lancez Solaar avec Hyprland, dans `hyprland.lua` :

lua

```lua
hl.on("hyprland.start", function()
    hl.exec_cmd("solaar --window=hide")
end)
```

**4.** Quittez Solaar complètement et relancez-le pour qu'il lise la règle.
