# Clockwork Orchard: design note

Version 0.3, December 2026. A living document: change anything.

Related documents:
- [story.md](story.md): world, characters and the five-act story
- [progression.md](progression.md): full gameplay layers and the 50 to 250 hour timeline
- [art-direction.md](art-direction.md): how the game should look and sound

## The pitch

You tend a mechanical tree made of brass, copper and glass. Every branch is a little production line, and the branches feed each other. The tree grows bigger and more elaborate as you play, cycles through seasons, and when growth slows you prune it back to a stump and choose permanent "grafts" that change how it regrows.

The feel is calm and satisfying, like tending a bonsai that is also a factory. Beauty is a top priority: the tree is the reward.

You are the apprentice of Ottilie Vane, a vanished clockmaker who built the tree to save her valley from the Stillness, a grey frost that stops all growth. Keeping the tree alive slowly brings the valley back and uncovers where she went. See [story.md](story.md).

Target length: about 50 hours to finish the story, up to 250 hours to complete everything.

## Name check (December 16, 2026)

- No game called "Clockwork Orchard" turned up on Steam or in web searches.
- Nearest neighbors are different enough: [Idle Tree Keeper](https://store.steampowered.com/app/3709620) (a cozy magic sacred tree and tree house), [Trees Inc](https://store.steampowered.com/app/4634910/Trees_Inc/) (chopping and regrowing a forest with workers), and [Clockworks](https://store.steampowered.com/app/4376480) (a platformer). None combine a mechanical tree, linked production branches and seasons.
- itch.io's own search could not be checked directly from here; worth one manual search before going public.

## Core loop

1. The trunk makes **Gears** on its own. Click the mainspring to wind it for a short speed burst.
2. Spend Gears to grow **branches** and level them up.
3. Branches turn one resource into the next, so the fun is spotting and fixing the slowest link in the chain.
4. Seasons rotate, changing what is worth doing right now.
5. When progress slows, **Prune** for Grafts and regrow faster.

## Resources and branches

| Resource | Made by | Used for |
|---|---|---|
| Gears | Trunk (passive, plus mainspring winding) | Growing and leveling branches |
| Sap | Sap Tap branch | Feeding the Refinery |
| Oil | Refinery branch (Sap into Oil) | Lubricating: a speed boost that slowly runs out; feeding Bloom branches |
| Blossoms | Bloom branch (Oil plus Gears) | Research unlocks |
| Fruit | Blossoms ripen in autumn | Big milestone upgrades and new branch types |
| Grafts | Pruning (based on lifetime Fruit) | Permanent bonuses |

Later branch types (after the prototype): Copper Vine (doubles a neighboring branch), Glass Lantern (works at night or in winter), Hive of clockwork bees (auto-collects fruit).

## Seasons

One full year takes about 12 minutes at first (tunable).

- **Spring:** branches grow 25 percent faster.
- **Summer:** blossom output up.
- **Autumn:** blossoms ripen into Fruit; some fruit falls and can be clicked for a bonus.
- **Winter:** production slows, but upgrades cost 30 percent less, so it is the time to spend.

## Pruning (the reset)

In short: when growth slows, you choose to cut the tree back to a stump in exchange for permanent Grafts that make every future tree stronger. Full explanation in [progression.md](progression.md). Pruning is the second of four layers (Growing, Pruning, Planting new trees, the Underworks). The Underworks opens around hour 30 as part of the main story, which ends around hour 50; a postgame carries on to about 250 hours.

Pruning cuts the tree to a stump and clears all resources and branches. You earn Grafts based on lifetime Fruit, then choose one of three offered Graft traits each prune, for example Copper Bark (+Gears), Early Spring (longer springs), Heavy Fruit (double fruit value), or Deep Roots (more offline earnings). Over time the tree regrows differently depending on your choices.

## Active play (light touch)

- Winding the mainspring.
- Catching falling fruit in autumn.
- Occasional rust spots on a branch to tap away (otherwise that branch slows).

The game should still make good progress if you never click.

## Offline progress

On return, the game calculates what was earned while closed (capped at 8 hours at first, raised by grafts) and shows a "while you were away" summary.

## Look and sound

- One large tree as the centerpiece, filling most of the screen, that visibly grows from sapling to young tree, mature tree and ancient tree.
- Moving parts: ticking gears, turning cogs at the joints, dripping sap, falling petals, colors that shift with the seasons.
- Warm palette of brass, copper and green glass against a soft painted background.
- Calm music box and ambient sound, with soft ticking.
- The UI sits in a side panel so the tree stays visible.

## Prototype scope (step 2)

In: trunk plus three branches (Sap Tap, Refinery, Bloom), Fruit in autumn, four seasons, about 15 upgrades, pruning with 5 grafts, save and load, offline earnings, placeholder art for the tree, and a Windows installer.

Out for now: extra branch types, achievements, final art, music, Steam.

## Engine recommendation (to confirm)

**Godot 4.** It is free, exports a Windows .exe directly, handles 2D animation and particle effects well (good for gears and petals), and has a gentle learning curve. A free tool such as Inno Setup wraps the .exe in a normal installer. Unity would also work but is heavier for a 2D idle game.

## Decisions so far

- Story: yes, with real depth (see story.md).
- Length: 50 to 250 hours (see progression.md).
- Graphics: as beautiful as we can make them (see art-direction.md).
- Platform: Windows .exe with an installer. Steam only if it catches on.

## Open questions

- Single screen, or zoom and pan around the tree and later the orchard? (Suggest: one tree fills the screen, and the orchard view zooms out once you plant more trees.)
