# Clockwork Orchard: art direction

Version 0.1, December 2026. Goal: in an idle game players stare at the screen for hours, so the tree itself is the reward. It should be beautiful enough to leave running on a second monitor.

## The look in one sentence

A glowing brass and glass tree in a soft painted world, always gently moving, that gets more intricate and more alive the longer you play.

## Principles

1. **The tree is the hero.** It fills most of the screen. The UI lives in a slim side panel that can be collapsed.
2. **Always in motion, never busy.** Gears turn slowly, sap drips, petals drift, light flickers through glass leaves. Calm movement, nothing flashing.
3. **Growth you can see.** Every upgrade changes the tree: a new cog, a longer branch, a brighter blossom. Players should be able to tell how far along someone is from a screenshot.
4. **Seasons transform the scene.** Spring has fresh green glass and pale light; summer is golden and full; autumn brings amber light and falling copper fruit; in winter frost creeps in from the edges and the tree glows warm against blue.
5. **Contrast of warm and cold.** Warm brass and amber light (life, the tree) against cool grey and blue (the Stillness). This is the story told in color.

## Palette

- Tree: brass, copper, rose gold, aged bronze; green, teal and amber glass.
- World: soft greens and creams in the valley, misty blues in the distance.
- The Stillness: desaturated grey and pale blue frost.
- Light: warm gold glow from inside the tree, stronger at night.

## How we get there without a big art team

- **Godot's lighting and shaders do much of the work:** soft bloom on glowing glass, light shafts, a gentle depth blur on the background, and frost that spreads with a shader. This makes simple shapes look rich.
- **Gears and mechanical parts are built from layered vector shapes** that rotate in code, so they always move smoothly and can be recolored per tree species.
- **Particles** for petals, sap drops, steam puffs, sparks and falling fruit.
- **Painted backgrounds:** a few hand-painted layers (sky, far hills, near valley) with slow parallax. These are the best place to spend money on an artist or a quality asset pack.
- **Day and night cycle** tied to the seasons, for constant small changes.
- **A cozy UI:** brass-framed panels, parchment for journal pages, clear numbers that are easy to read.

A note on AI-generated art: Steam requires games to disclose it, and some players avoid it. If we use any, it should be for concept sketches only, with final art made or commissioned by people.

## Sound (part of the beauty)

Music box and soft strings that change with the seasons, layered ticking that grows richer as the tree grows, chimes when fruit ripens, wind and rain ambience in winter.

## Milestones

- Prototype: placeholder shapes, but with real lighting, motion and seasons, to prove the feel early.
- Vertical slice: one tree at final quality, used for screenshots and the store page.
- Full game: each species with its own look.
