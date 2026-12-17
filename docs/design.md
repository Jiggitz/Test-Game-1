# Clockwork Orchard: design note

Version 0.4, December 2026. A living document: change anything.

Related documents:
- [story.md](story.md): world, characters and the five-act story
- [progression.md](progression.md): full gameplay layers and the 50 to 250 hour timeline
- [art-direction.md](art-direction.md): how the game should look and sound
- [glossary.md](glossary.md): the game's own vocabulary; use these terms everywhere
- [rewards.md](rewards.md): the Pocket Watch, Music Boxes, Time Dilations and other boosts

## Core design rules

**Every step up in challenge must come with a reward big enough to make facing it worth it.** The game gets progressively harder, but before any new challenge goes in, we check: what does the player get for beating it, and does it feel bigger than the last reward? If a challenge has no matching payoff, it doesn't ship. See the challenge and reward curve in [progression.md](progression.md#challenge-and-reward-curve).

**The game speaks its own language.** It's built on standard idle-game foundations, but players never see generic genre terms like prestige, currency or upgrades. Every system has a name drawn from clockmaking, gardening or time, listed in [glossary.md](glossary.md).

## The pitch

You tend a mechanical tree made of brass, copper and glass. Every branch is a little production line, and the branches feed each other. The tree grows bigger and more elaborate as you play, cycles through seasons, and when growth slows you prune it back to a stump and choose permanent "grafts" that change how it regrows.

The feel is calm and satisfying, like tending a bonsai that is also a factory. Beauty is a top priority: the tree is the reward.

You are the apprentice of Ottilie Vane, a vanished clockmaker who built the tree to save her valley from the Stillness, a grey frost where time itself has stopped. Keeping the tree alive slowly thaws the valley and uncovers the truth: the Stillness is her own fault, and she went beneath the hill to fix it. See [story.md](story.md).

Target length: about 50 hours to finish the story, up to 250 hours to complete everything.

## Name check (December 16, 2026)

- No game called "Clockwork Orchard" turned up on Steam or in web searches.
- Nearest neighbors are different enough: [Idle Tree Keeper](https://store.steampowered.com/app/3709620) (a cozy magic sacred tree and tree house), [Trees Inc](https://store.steampowered.com/app/4634910/Trees_Inc/) (chopping and regrowing a forest with workers), and [Clockworks](https://store.steampowered.com/app/4376480) (a platformer). None combine a mechanical tree, linked production branches and seasons.
- itch.io's own search could not be checked directly from here; worth one manual search before going public.

## Core loop

1. The trunk makes **Gears**. Spend them to grow **branches**, each a production line feeding the next (Sap, Oil, Blossoms, Fruit).
2. Seasons rotate and change what is worth doing; winter brings the Stillness frost.
3. When growth slows, **prune** for permanent Grafts and regrow faster.
4. Every 10 to 20 hours, **plant** a Heartseed: a new tree species with new rules, while the old one matures into the orchard.
5. You earn **Keeper Levels** that never reset, and spend Jewels on **the Movement**, a watch-shaped skill tree. **Music boxes** hold Yield, Time Dilations and other boosts.
6. Throughout, the **Thaw** spreads across the valley and villagers return. From hour 30 the **Underworks** opens beneath the hill.

Full mechanics, numbers and the 250 hour timeline are in [progression.md](progression.md), which is the source of truth for gameplay.

## Starting a new game

Name, identity ("I identify as"), Pim's Lessons with rewards (skippable) and difficulty (Tempo) are specified in **new-game.md**.

## Look and sound

- One large tree as the centerpiece, filling most of the screen, that visibly grows from sapling to young tree, mature tree and ancient tree.
- Moving parts: ticking gears, turning cogs at the joints, dripping sap, falling petals, colors that shift with the seasons.
- Warm palette of brass, copper and green glass against a soft painted background.
- Calm music box and ambient sound, with soft ticking.
- The UI sits in a side panel so the tree stays visible.

## Prototype scope (step 2)

Act I, the first two to three hours, with placeholder art but real lighting and motion. Details at the end of [progression.md](progression.md). Out for now: later species, the Underworks, final art, music, Steam.

## Engine recommendation (to confirm)

**Godot 4.** It is free, exports a Windows .exe directly, handles 2D animation and particle effects well (good for gears and petals), and has a gentle learning curve. A free tool such as Inno Setup wraps the .exe in a normal installer. Unity would also work but is heavier for a 2D idle game.

## Decisions so far

- Story: yes, with real depth (see story.md).
- Length: about 50 hours main story, up to 250 hours total (see progression.md).
- Graphics: as beautiful as we can make them, and **fully 3D** with rich animation (see art-direction.md). The 2D concept was rejected.
- Platform: Windows .exe with an installer. Steam only if it catches on.
- Price: $9.99, a one-time purchase with no microtransactions.
- Controls: mouse only. Keyboard shortcuts only if a real need comes up.
- Dialogue: written text only for now (Pim chirps), with player reply choices that build Roots (relationships), romance and the six main endings. See story.md.
- Orchard view: one tree fills the screen; the view zooms out to the hillside orchard once you plant more trees.

## Review changes (version 0.4)

Gaps found in the earlier drafts and how they were fixed:
- **The Stillness had no real cause.** It is now the leak from the Regulator, a machine Ottilie built to stop winter after her husband died. This answers all three story mysteries.
- **"The Stillness grows as you grow" had no reason.** The orchard is turning the Regulator's jammed gears, which resist.
- **The tree was "under the hill" but the orchard is outside.** The tree is now in a hilltop glasshouse; the hatch in the workshop leads down.
- **Pim had no arc.** Pim carries Ottilie's memories and turns out to be the key to the hatch.
- **The postgame had no story.** Ottilie built three more Regulators for neighboring valleys, giving three postgame chapters and a true ending.
- **Ottilie's Seed was both the main ending and the last species.** It is now only the story seed; the last species is the Hollowmere Elm, a real tree.
- **Tree timings didn't add up.** Each species now has a set time slot that matches the acts.
- **Underworks used Orchard Lore, a permanent currency.** It now uses Rootflow from matured trees, and it never resets.
- **"Rebuilding Hollowmere" had no system.** The Thaw now runs all game: the valley greens in rings, villagers return and buildings come back.
- **Which things reset was unclear.** progression.md now has a table of what each reset clears and keeps.
- **Lantern Pine's twist duplicated the day and night cycle.** It now produces only at night and shields neighbors.
- **No pacing rules.** Added: always a visible next goal, no daily login pressure, automation earned for repetitive tasks.

## Open questions

- None right now. Next: concept art for review, then the Act I prototype.
