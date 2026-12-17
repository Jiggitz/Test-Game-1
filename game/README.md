# Act I prototype (Godot 4.8)

Open this folder in Godot 4.8, or use the portable copy in `../tools/godot` (not in git).

| To change | Edit |
|---|---|
| Costs, rates, Chimes, Fittings, traits, Music Boxes | `data/balance.json` |
| Everything the characters say, journal pages | `data/text.json` |
| Season colours and light | `LOOKS` in `scripts/world.gd` |

## Conversations

Conversations are the `lessons` in `data/text.json`. Each line has a `mood`, which picks the portrait `art/portraits/<who>/<mood>.png`.

- `replies`: two or three answers the player can click. `flag` is the name the save remembers, `roots` is how far it grows someone's Roots, and `answer` holds the lines said back. `tone` and `warm` are notes for later Acts.
- `after`: lines said whichever reply was picked.
- `if`: show a line or reply only when that `flag` was picked earlier, or (`"page:summer"`) when that journal page is found.

Roots tiers and what a Favor adds are under `roots` in `data/balance.json`. Make sure the most guarded replies still reach Budding, because it opens the Favor that a Chime asks for. `tests/smoke.gd` checks this.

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
