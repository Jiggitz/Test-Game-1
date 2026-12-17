# Releases

The build name has one source: `application/config/version` in game/project.godot, shown as "Pre Release Beta <version>" (Game.CHANNEL). The window title, the main menu, the pause menu, saves and the Ledger all read it. The Windows file version in export_presets.cfg must match it with plain numbers (0.0.1.02 becomes 0.0.1.2); the smoke test checks that.

## Pre Release Beta 0.0.1.04: Hands On

Windows file version 0.0.1.4. The first of the three active-play betas Rob approved (docs/active-play.md), built on 0.0.1.03.

- **Clean Strikes:** hold the Trunk's gear to wind the mainspring. A brass dial fills over 1.2 s; let go in the gold (the last 20%, 35% on Sunday Garden) for a Clean Strike worth 1.5x a tend, rising by 0.25x for each Strike in a row up to 2.25x. Let go early for a plain tend; hold too long and the spring jams for 3 s. A quick click is still a plain tend, so nothing has to be timed.
- **Ticking to the music:** each act's track has its beat (100, 108, 84, 88 and 76 BPM, from tools/music/v3). A Clean Strike on the beat earns 15% more. With Settings > Gameplay > Wind to the music off, or the Original Theme playing, every Clean Strike gets half of that.
- **Branch actions:** a drop swells under the Sap Tap (click it when it glows), blossoms open on the Bloom (pick them, up to 3 wait), and the Refinery has a pressure gauge (click it back into the green for 1.25x Oil for 20 s).
- **Things that happen on the tree:** squeaky joints between branches (oil one for 1.2x on both for 60 s), Gilded Gears that tumble down the trunk (catch one for a boon; Pim's Luck makes every tenth a Copper box), Rust Mites in winters after the first Prune (they slow a frosted branch by 25% until flicked), and once a winter from the first Thaw ring, a Stillness surge that gathers on your strongest branch for 5 s (click it to drive it off for a Copper box). A frozen branch can seize into a small gear puzzle that pays when solved.
- **The Commission Board:** a new medallion after the first Fitting. Three requests at a time from Pim, the valley and Ottilie's notes, each paying a Music Box and Craft. Hallmarks, little secrets of the tree, are listed there once found.
- **The Night Visitor:** the first winter after the second Thaw ring, the glass frosts over and something lands on the roof. Keep the tree ticking until it backs away. It leaves a page behind. It comes back now and then until Act III.
- **Easy hands:** Settings > Gameplay. Any hold is a Clean Strike that never jams (no run bonus), and Sap drops and blossoms gather themselves.
- **Lessons:** each new system gets a short lesson from Pim the first time it appears, with the gold ring from 0.0.1.03, and a small gift (a splash of that branch's Yield, the first request half done, a Tin box for the first tree event). Skipping the lessons still gives the gifts.
- **Story:** Ottilie's note now has a torn bottom and a new line about the orchard; a new page, "Sketched from the frosted glass", comes from the Night Visitor.
- **Fixes:** boosts show their real strength (x1.25, not x1); the Audio tab no longer errors on a computer with no audio devices listed.
- **Pacing (tests/bot.gd, True Seasons):** a keeper who never uses the new actions prunes at about 21 min and reaches the first Thaw ring at about 43 min, as before. A keeper who uses them all prunes at 18 min and thaws at 29 min, about 1.5x faster, which is the limit in docs/active-play.md. Nothing in active play runs while the game is closed.
- **Tests:** the smoke test holds the mainspring for a Clean Strike, overwinds it into a jam, taps the Sap drop and catches a Gilded Gear with the mouse, and does the new lessons' gold-ring steps.

## Pre Release Beta 0.0.1.03

Windows file version 0.0.1.3. From Rob's playtest of 0.0.1.02.

- **Skill costs rise per wheel:** each wheel in the Movement now costs more as it fills: 1, 1, 2, 3, 3 Jewels for ranks 1 to 5. The outer ring of wheels costs 1 more per Jewel (2, 2). This replaces the old per-path cost.
- **More branches in the Movement:** 40 wheels, up from 24. Each path now has an outer ring: every middle wheel leads out to one more wheel once it has 2 Jewels. New wheels: Fusee Chain, Still Condenser, Jewelled Pivots, Remontoire (Tinkering); Pollen Brush, Long Summer, Early Shoots, Clean Cuts (Gardening); Hourglass Sand, Compensated Pendulum, Power Reserve, Blued Hairspring (Timekeeping); Lamplighter, Warming Pan, Banked Fire, Hearth Glow (Wardcraft). All inner wheels have 5 ranks, middle wheels 3, outer wheels 2.
- **Each skill is weaker:** most skills give about 40% less per rank (for example Strong Wrist +18% instead of +30%, Green Thumb +5% instead of +8%). Steady Hands, the Torque skill, is 20% weaker (+8% instead of +10%), because it carries the early game.
- **Jewels:** each Keeper Level now gives 7 Jewels instead of 1 (Rob's call), so by the end of the story (about level 30) you can fill about all four paths. The whole Movement costs 208 Jewels. Act I runs faster with this (tests/bot.gd, True Seasons: first Prune at 18.4 min, was 20.8; first Thaw ring at 30.2 min, was 42.5). To be balanced later.
- **Branch notes name their branch:** the branch card now says what the next Ring adds, in that branch's own words, and what the next milestone Ring does. For example "Next Ring: the Refinery cooks 0.4 more Oil per tick." and "At Ring 20, the Refinery cooks 1.5× the Oil." Skill and Fitting texts also name the branch they work on ("The Sap Tap draws 15% more Sap").
- **Guided lessons:** each lesson step now guides the player through it. A gold ring turns round whatever Pim is talking about (the trunk's gear, a bud, the Grow button, a Fitting, the Satchel, the Workbench, the Movement, the shears), the rest of the screen dims, and only the ringed thing can be clicked until the step is done. A gold line under Pim's words says what to do, with a count where it takes several clicks ("Click the Trunk's big gear (2 of 5)"). Pim moves on by himself once it's done. The ring follows along: if the step is "press Grow on the Sap Tap", it first rings the Sap Tap's bud, then the Grow button once its card is open. Lessons that point at something without asking for a click (the Chime watch, the Year dial) ring it without locking. Pim now asks for each step when it can be paid for, so the player is never locked to a button they can't afford yet. As a safety net, if a ringed button stays greyed out for 15 seconds, the lock lifts (the ring stays). Esc and the pause menu always work. Pruning is never forced: the lesson only asks the player to open the shears. Skipping the lessons at the start skips all of this, as before.
- **Tests:** the smoke test now plays through every guided step by clicking inside the ring, and checks that clicks outside it are held back.

## Pre Release Beta 0.0.1.02

Windows file version 0.0.1.2.

- **Music:** the five act tracks were remade. The old ones were distorted. The new ones use the Original Theme's music-box note and catchier tunes: Winding Up (a lilting waltz), The Thaw (bright and bouncy), Deep Roots (a wistful waltz), Beneath (low and mysterious) and Heartwood (tender, with falling snow). They are mastered clean, with no clipping or limiting.
- **Original Theme:** the music-box note is now made at 44.1 kHz, so it stays clean when it is pitched up. The theme has four voices of its own, so notes can't pile up and distort. It plays at the same loudness as the act tracks.
- **Loudness:** effects were turned down to sit under the music. A new test, tests/loudness.gd, plays every track and a pile of effects at once with every slider on full. The loudest peak on Master is -3.4 dBFS, so nothing reaches the top. It reads the game's own mix, so it works with the computer muted.
- **Tree growth:** growing a branch no longer stutters. The tree used to redraw in 25 steps a second; now it grows smoothly every frame and only moves the parts that are growing. A new test, tests/perf.gd, grows the tree about four times a second for 24 seconds and fails if any frame takes over 20 ms. Worst frame before: 15.1 ms (uncapped) and 18.4 ms (60 fps cap). After: 11.2 ms and 18.1 ms. The 99th percentile fell from 10.0 to 8.8 ms.
- **The Movement:** 24 skills, up from 8. Each path starts with two wheels. Each wheel forks into two more once it has 2 Jewels. The new wheels give bigger steps than the ones they grow from. Each path costs more the further you take it. The first five Jewels on a path cost 1 each; after that, each costs 1.6x as much for every two more ranks on that path (1, 1, 1, 1, 1, 2, 2, 3, 3, 4, 5, 7, 8, 10 ...). The early ranks stay cheap, so Act I pacing is unchanged: the bot still prunes at 20.8 min and thaws at 42.5 min on True Seasons. The panel is redrawn as an open watch movement. It has brass gear wheels with an engraved mark for each path, glowing jewel sockets for set ranks, and brass rods that light up when the wheel past them turns. Locked wheels hang on loose chains. Clock parts drift behind, set a Jewel and the wheel flares, and pointing at a wheel shows what it does now, what the next Jewel adds and what it costs.
- **Branch notes:** "Ring 10 makes this branch 1.5× as strong." replaces "half as strong again". The strength is still 1.5x every 10 Rings.
- **Portraits:** every expression of Pim, Marrow and Ottilie is re-cropped from colour-balanced art, so the expressions of each character match in brightness and saturation.
- **Pause menu:** the build name is shown, small, in the top-left corner.

## Pre Release Beta 0.0.1.01

The first named build. Windows file version 0.0.1.1, because Windows wants plain numbers.

- **Music:** five new tracks, one for each act: Winding Up, The Thaw, Deep Roots, Beneath and Heartwood. Settings > Audio > Music track picks one, or "Follow the story" (the default) plays the act you're in, and Winding Up on the main menu. Tracks open as their act is reached. In this demo all of them are open. The first music box tune is kept as "Original Theme". Tracks crossfade over 2 seconds.
- **Tempo:** once chosen, a Tempo can only be eased, never hastened. Lowering is still allowed at any time. Raising is no longer allowed at a Prune.
- **Chime Clock:** the Next Chime watch is now a 3D brass clock: an engraved case with a beaded bezel, crown and bow, a cream enamel dial with roman numerals, domed glass, a window showing the gears, blued hands, and a bell and hammer that strike when a Chime rings.
- **Frame rate:** the game no longer slows down when its window is behind others or minimised. The frame rate cap in Settings applies the same in front and behind.
- **Pim:** a much more detailed 3D model, matched to the portraits: engraved brass plates, goggle-ringed teal glass eyes, a flame-coloured crest, a cream ruff, a glass chest window with turning gears, layered wings, brass legs and talons, a bigger wind-up key and a gear to perch on. Pim now ruffles his feathers now and then.

## Before that

- Main menu, three save slots, pause menu and settings.
- The Apprentice's Ledger (name and identity), Pim's Lessons and the Tempo.
- The Act I prototype.
