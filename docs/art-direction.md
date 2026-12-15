# Art direction: premium visuals phase

Short notes for whoever works on the look next. The rules for new art are in
`.claude/skills/game-art-director/SKILL.md`.

## What this phase changed

- **Benchmarks only**: Cox's Bazar Marine Drive (car) and Tanguar Haor (boat)
  got the new scenery. The other places keep their old look until they are
  brought up to the same level one by one
  (`scripts/world/benchmark_scenery.gd` is the recipe).
- **Marine Drive**: palm avenue on both sides, red and white kerbs, grass
  verge into sand, flower beds, round trees, krishnachura and radhachura,
  rocks on the far side, clouds. Road grain and kerb stripes move with the
  road (`RoadFX.set_scroll`).
- **Haor**: turquoise water with soft white wave crests and a lighter far
  colour, lily pads with pink shapla, fish that leap with a splash.
- **Cars**: the jeep, the small car and the sports car are open toy cars
  from Kenney's Toy Car Kit, so the hero shows; the body colour is the
  garage colour. The CNG and pickup stay code-built.
- **Letter tiles**: thin bevelled tiles with a lane-coloured edge, a white
  inlay line, a cream face and a soft shadow.
- **Home**: a living 3D picture (`showcase_world.gd`): the child's hero in
  the chosen vehicle (or running), the place gliding past, a slow camera.
  Changing the mode changes the place with a soft flash.
- **Garage**: a 3D showroom (`showroom_world.gd`) with a studio cove, a
  podium with a glowing gold ring, bunting, rim lights and sparkles. A finger
  turns the vehicle.

## Still open

- Bikes, the CNG, the pickup and the boats are code-built.
- Tea garden, village road and guava canal keep the old scenery.
- The road is straight; winding roads need the chunk system to bend.
- Hero models are the existing ones.
