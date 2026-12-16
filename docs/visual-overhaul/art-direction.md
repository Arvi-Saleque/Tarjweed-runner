# Two art directions (same places, same assets)

Both modes use the same models and places. Lighting, sky, post effects,
camera, sound and UI make them feel different. Reference games (BBR2,
Asphalt, Animal Crossing, Horizon Chase) are for quality level only, never
copied.

| | Learning Adventure (5-7) | Extreme Adventure (teens, adults) |
|---|---|---|
| Feeling | calm, warm, safe, storybook | fast, dramatic, tense |
| Palette | soft pastels: sky blue, leaf green, warm sand, coral; no pure black | deep blue-grey, wet black asphalt, hot orange, electric cyan accents |
| Sun / time | morning and golden afternoon; soft shadows | late afternoon, dusk, storm, night |
| Sky | Pure Sky HDRI, partly cloudy | overcast, sunset, night HDRI; lightning flashes |
| Post | light bloom, warm tonemap, saturation 1.05, gentle fog | stronger bloom on lights only, filmic tonemap, contrast up, speed vignette, rain fog |
| Materials | soft, rough, slightly glossy toys | glossy car paint, wet road, chrome rims, emissive lights |
| Camera | higher and farther, FOV 60-65, slow follow, no shake | low and close, FOV 70 rising to 85 with speed, small shake on hits |
| Effects | sparkles, butterflies, petals, soft splash | rain streaks, spray from tyres, nitro flame, sparks, light trails |
| Sound | birds, water, soft chimes, no harsh hits | engine by speed, wind, rain, thunder, bass hit on crash; music-free option kept |
| UI | big rounded buttons, icons + voice, cream and pastel | angular dark glass panels, bold numbers, orange/cyan edges |

## Visual plans (what to build, in this order)

1. **Vehicles.** Kenney Car Kit bodies re-shaped in Blender: bevelled edges,
   glass, chrome rims, emissive head and tail lights, painted body slot for
   the garage. CNG, rickshaw, nouka, bikes made in Blender from kit parts
   (not in code). Wheels separate so they spin and steer.
2. **Working headlights (Extreme night and storm).** Two narrow spot lights
   (one in Compatibility if the phone is slow) + an additive beam cone mesh +
   a bright light pool on the road + lens glow sprites. Obstacles caught in
   the beam get a rim highlight. Tail lights and traffic lights glow too.
3. **Wet roads (rain and storm).** Road shader blends to wet: darker,
   glossier, puddle mask, ripple rings, long reflection streaks of headlights
   and lamps. Tyre spray particles. Dries back after the storm.
4. **Water (haor, river, sea).** New shader: depth colour (shallow turquoise,
   deep blue), two scrolling normal maps, sun glints, soft shore foam,
   boat wake. Fallback without depth texture for the phone.
5. **Vegetation.** MegaKit trees, bushes and grass with wind; 3 rows: near
   (full), middle (fewer), far (billboards). Local touches stay (palms,
   krishnachura, shapla, bamboo).
6. **Nature.** Layered hills with Poly Haven rock textures, distance fog to
   join them to the sky, HDRI sky instead of blob clouds.
7. **Weather.** Rain streaks near the camera, splashes on the road, storm
   wind bending trees, lightning that lights the whole scene for a frame.
8. **Nitro.** Orange-to-blue flame using the Kenney Particle Pack textures
   already in the repo, heat shimmer, no white boxes.
9. **Lighting.** One preset per place and time (Learning) and per event
   (Extreme), in `scripts/world/environment_effects.gd`.
10. **Camera composition.** Learning: hero in the lower third, path visible
    to the horizon. Extreme: car in the lower quarter, horizon higher, speed
    lines and FOV kick.

## Rules

- No new primitive or code-built models. Code may only place, colour and
  animate real models.
- Every new file: a line in `CREDITS.md`.
- Gameplay sizes stay: lane width 2 m, collision boxes unchanged. A new
  model is scaled to fit the old box.
