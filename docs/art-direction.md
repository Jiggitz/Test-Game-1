# Clockwork Orchard: art direction

Version 0.3, December 2026. **The game is fully 3D.** This replaces the 2D direction in version 0.1, after Rob's review of the first concept art: keep the steampunk theme, but go to real 3D with rich animation and a new layout.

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

## Characters: high-quality 2D over the 3D world

Decided by Rob: the world is 3D, but **characters are high-quality 2D illustrations** layered over it, like a painted storybook cast.
- **Ottilie, the villagers and Aldous** appear as illustrated portraits when they speak, with a few expressions each (for example neutral, happy, worried, determined), sliding in at the edge of the screen. Journal pages use illustrated sketches in the same style.
- **Pim** has a small 3D body in the world (made in code, as in the concept) so it can hop around the tree, plus a matching 2D portrait set for dialogue.
- **Style:** warm painted illustration, clean readable faces, brass and copper details on clothing, lit to match the golden-hour 3D scene so they don't look pasted on.
- This saves 3D character modeling and rigging entirely, and puts that budget into fewer, better illustrations.

## What gets made, and where it comes from

Being honest about the work: 3D is much more art and animation than 2D, so we mix four sources, choosing the cheapest one that still looks great for each piece.

| Source | What it's good for | Used for |
|---|---|---|
| **Procedural (made in code)** | Anything mechanical or repeating. Free, endlessly varied, and it can grow during play. | The tree's branches and growth, every gear, glass leaves, fruit, the glasshouse frame, roots in the Underworks, particles, seasonal changes. The concept scene is built entirely this way. |
| **Asset packs** (Godot Asset Library, itch.io, Fab, Sketchfab CC0 and similar) | Props and environment pieces, sold or free with a game-use licence. | Valley terrain pieces, cottages, rocks, furniture for the workshop, skyboxes, some textures. Check each licence. |
| **Commissioned 2D illustration** (freelance illustrator) | The characters, which need to be high quality and consistent. | Portraits and expressions for Ottilie, Pim, the villagers and Aldous; journal page sketches; store page key art. Get quotes once the prototype is fun. |
| **Commissioned 3D art** (freelance 3D artist) | The few non-character hero pieces that need to be unique. | The Regulator, the Music Boxes, the Heartwood chamber. Optional; procedural may be enough. |
| **AI 3D tools** (text or image to 3D) | Fast rough drafts. | Concept and blockout only. Steam requires disclosure of AI-generated content and some players avoid it, so final art should be made or commissioned by people. |

### Animation

- **Procedural animation** for most motion: gear rotation, swaying, falling fruit, growth, frost spreading, the camera. This is how the concept animates, and it costs no animator time.
- **Keyframed animation** for set pieces (the hatch opening, a Music Box lid, the Regulator winding down). Made in Blender by the commissioned artist, or simple ones by us.
- No 3D character animation is needed at all, since characters are 2D portraits. Portraits get light motion (sliding in, a gentle breathing sway, expression swaps).

## What this changes for the engine and scope

- **Engine: still Godot 4.** Its Forward+ renderer has everything this look needs: PBR metals, glow (bloom), volumetric fog, real-time global illumination and soft shadows. It is free and exports a Windows .exe. Unity 6 would also work, with a bigger asset store. Unreal 5 has the highest fidelity but is heavy for an idle game that runs for hours and much harder to learn, so it isn't recommended.
- **Performance matters more than usual.** Idle games stay open for hours, often in the background. The game needs a frame-rate cap, a "quiet mode" that drops to a few frames per second when the window isn't focused or is minimized, and graphics settings (low to ultra) so it runs on modest PCs.
- **Scope grows.** Expect the art side to take noticeably longer than the 2D plan. To control it: build the systems with procedural art first (which already looks good, as the concept shows), buy environment packs, and commission only the hero pieces.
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
- Vertical slice: one tree and the glasshouse at final quality, with Pim's and Ottilie's portraits commissioned, for screenshots and the store page.
- Full game: each species and the Underworks in 3D.
