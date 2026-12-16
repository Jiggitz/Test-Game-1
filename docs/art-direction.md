# Clockwork Orchard: art direction

Version 0.4, December 2026. **No artist:** Rob prefers not to hire anyone, so every piece comes from code, licensed packs or tools we run ourselves. **The game is fully 3D.** This replaces the 2D direction in version 0.1, after Rob's review of the first concept art: keep the steampunk theme, but go to real 3D with rich animation and a new layout.

Live 3D concept scene: https://claude.ai/artifact/Wu9kSXRKmY2k6rHc7oArUj (drag to orbit, switch seasons). Screenshots are in `docs/concept/3d/`.

## The look in one sentence

A real-time 3D brass and glass tree in a glasshouse on a hill, lit like golden hour, always gently moving, that grows more intricate and alive the longer you play.

## Principles

1. **The tree is the hero.** It sits in the middle of a 3D glasshouse, and the camera slowly orbits it. Players can drag to look around and scroll to zoom in on branches.
2. **Physically based materials.** Metals that really reflect (polished brass, aged bronze, copper), glass leaves that catch the light and glow, warm wood floors.
3. **Always in motion, never busy.** Every gear turns at its own speed, and meshing gears turn against each other. Leaves sway, fruit falls and bounces, dust motes drift in the light, and Pim fidgets and hops.
4. **Seasons transform the whole scene.** Sky, sunlight, fog, leaf colors and particles all change. In winter the Stillness literally **freezes motion**: outer gears stop turning, leaves stop swaying, and frost motes hang in the air.
5. **Warm against cold.** Warm brass light (life) against blue-grey frost (the Stillness), so the story shows in the lighting.
6. **The valley outside is part of the scene.** Through the glass you see the valley in 3D; the Thaw visibly spreads across it.

## New layout (from the 3D concept)

The old full-height side panel is gone. The screen is the 3D world, with a light interface at the edges:
- **Top left:** Ottilie's Pocket Watch with the next Chime and Keeper Level.
- **Top right:** season controls (the concept uses them as a preview switch).
- **Bottom center:** the Yield ribbon, live counters for each resource.
- **Bottom right:** brass medallions for the Workbench, the Movement, Pim's Satchel and Wren's Archive. Each opens a panel that slides over the scene and closes again.
- **In the world:** click a branch's gear and a small card appears beside it, pinned in 3D, with its Ring, rate and Grow button. Pim's speech bubble floats above Pim. Information sits where it belongs instead of in a list.

## Characters: 2D over the 3D world, with no artist

Decided by Rob: the world is 3D, characters are 2D over it, and **no artist is hired**. Characters (Ottilie, the villagers, Aldous, and Pim's dialogue portrait) appear in a frame at the edge of the screen when they speak. Pim also keeps a small code-made 3D body in the world.

Without an artist there are three honest options for the 2D characters:

| Option | How it looks | Trade-offs |
|---|---|---|
| **A. Brass cameo silhouettes (recommended)** | Victorian-style silhouette portraits in oval brass frames, like cameo brooches or cut-paper shadow portraits. Made in code as vector art, with glowing eyes or details for Pim. Expressions come from pose, props and a colored glow. | Fits the clockwork theme perfectly, fully consistent across the cast, no disclosure, and we own it outright. Not detailed painted faces; the charm comes from style, not detail. |
| **B. AI-generated portraits** | Detailed painted portraits, the most "high quality" look without an artist. | Steam requires an AI disclosure that is shown on the store page for any player-facing AI art, and some players avoid those games. Keeping one character consistent across expressions takes careful work. Ownership of purely AI-made images is uncertain in some countries. |
| **C. Licensed portrait packs** | Painted fantasy or steampunk portraits bought from marketplaces. | Real art at low cost, but a pack won't match our exact characters or style, other games may use the same faces, and extra expressions usually don't exist. |

We can also mix them, for example cameos for the main cast with a licensed pack for minor villagers.

## What gets made, and where it comes from## What gets made, and where it comes from

Being honest about the work: 3D is much more art and animation than 2D, so we mix four sources, choosing the cheapest one that still looks great for each piece.

| Source | What it's good for | Used for |
|---|---|---|
| **Procedural (made in code)** | Anything mechanical or repeating. Free, endlessly varied, and it can grow during play. | The tree's branches and growth, every gear, glass leaves, fruit, the glasshouse frame, roots in the Underworks, particles, seasonal changes. The concept scene is built entirely this way. |
| **Asset packs** (Godot Asset Library, itch.io, Fab, Sketchfab CC0 and similar) | Props and environment pieces, sold or free with a game-use licence. | Valley terrain pieces, cottages, rocks, furniture for the workshop, skyboxes, some textures. Check each licence. |
| **Code-made 2D** | Vector art, frames, icons, silhouettes. | Character cameos (option A), journal page sketches as line drawings, all interface art and icons. |
| **Blender (by us)** | A few one-off 3D pieces too complex for pure code. | The Regulator, Music Boxes, the Heartwood chamber, built from simple shapes and procedural materials. |
| **AI tools** | Fast drafts, and option B for portraits. | If anything AI-made ends up in the shipped game, Steam's disclosure form must say so and the statement appears on the store page. Tools used only during development (like coding help) don't need disclosure. |

### Animation

- **Procedural animation** for most motion: gear rotation, swaying, falling fruit, growth, frost spreading, the camera. This is how the concept animates, and it costs no animator time.
- **Keyframed animation** for set pieces (the hatch opening, a Music Box lid, the Regulator winding down). Made by us, in code or simple Blender animations.
- No 3D character animation is needed at all, since characters are 2D portraits. Portraits get light motion (sliding in, a gentle breathing sway, expression swaps).

## What this changes for the engine and scope

- **Engine: still Godot 4.** Its Forward+ renderer has everything this look needs: PBR metals, glow (bloom), volumetric fog, real-time global illumination and soft shadows. It is free and exports a Windows .exe. Unity 6 would also work, with a bigger asset store. Unreal 5 has the highest fidelity but is heavy for an idle game that runs for hours and much harder to learn, so it isn't recommended.
- **Performance matters more than usual.** Idle games stay open for hours, often in the background. The game needs a frame-rate cap, a "quiet mode" that drops to a few frames per second when the window isn't focused or is minimized, and graphics settings (low to ultra) so it runs on modest PCs.
- **Scope grows.** Expect the art side to take noticeably longer than the 2D plan. To control it: build almost everything procedurally (which already looks good, as the concept shows), buy environment packs, and keep characters 2D.
- **Prototype plan:** the Act I prototype uses the procedural tree and glasshouse from the concept, ported to Godot, with placeholder props. Hero art comes after the first hour is proven fun.

## Palette

- Tree: polished brass, aged bronze, copper; teal-green and amber glass leaves; glowing amber core.
- World: honey and apricot golden-hour sky; green valley; warm wood floor.
- The Stillness: deep navy night, blue-grey frost, pale icy glass.
- Accents: teal (Craft, selection), soft pink (blossoms).

## Sound (part of the beauty)

Music box and soft strings that change with the seasons, layered ticking that grows richer as the tree grows, chimes when fruit ripens, wind and rain in winter, and near silence when the Stillness freezes things.

## Milestones

- Concept: the live 3D scene (done, for review).
- Prototype: Act I in Godot with procedural art, real lighting, seasons and the new layout.
- Vertical slice: one tree and the glasshouse at final quality, with Pim's and Ottilie's portraits in the chosen character style, for screenshots and the store page.
- Full game: each species and the Underworks in 3D.
