# Act I prototype (Godot 4.8)

Open this folder in Godot 4.8, or use the portable copy in `../tools/godot` (not in git).

| To change | Edit |
|---|---|
| Costs, rates, Chimes, Fittings, traits, Music Boxes | `data/balance.json` |
| Everything the characters say, journal pages | `data/text.json` |
| Season colours and light | `LOOKS` in `scripts/world.gd` |

## Code

- `scripts/sim.gd`: all the rules, no rendering. The game, the Long Tick and the pacing test share it.
- `scripts/game.gd`: saving, settings, frame-rate cap.
- `scripts/world.gd`, `clock_tree.gd`, `pim.gd`, `meshes.gd`: the 3D scene, all built in code.
- `scripts/hud.gd`, `dials.gd`, `icons.gd`: the interface.
- `scripts/sfx.gd`: placeholder sound, made at start-up.

## Commands

```
godot --headless --path game -s tests/bot.gd          pacing: an automatic keeper plays 2.5 hours
godot --path game -- --test                           plays the real game with mouse clicks and checks it
godot --path game -- --shot=out.png --season=autumn   takes a screenshot (nothing is saved)
godot --headless --path game --export-release Windows writes ../build/ClockworkOrchard.exe
```

Saves are in `%APPDATA%/ClockworkOrchard`.
