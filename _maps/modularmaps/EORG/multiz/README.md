# Multi-floor EORD arenas

Put each finished arena in this directory as one `.dmm` file, or use
`_maps/modularmaps/EORG/<name>_z.dmm` like `cs_mansion_z.dmm`. The server
discovers these files at startup. Each file gets one entry in the draw
alongside the eligible single-floor EORG arenas. No JSON or DM registration
is needed. Keep drafts outside these paths. To test a specific map, uncomment
`EORD_MULTIZ_MAP` in `config/config.txt` and set its path relative to `_maps/`.
Comment it again to restore rotation.

- Start at `(1,1,1)` and use consecutive floors with matching X/Y coordinates.
- Place `/obj/effect/landmark/deathmatch` on safe, walkable spawn tiles.
  Spawns can be on any floor. Use `/area/deathmatch` or your own areas.
- Map stairs or ladders between floors and `/turf/open/openspace` over gaps.
  For projected exteriors, add `/obj/effect/landmark/building_exterior`
  on the southwest corner of each building's ground floor.
- Do not add a modular EORG spawner. The server loads the selected map on
  separate connected CentCom levels, centered independently of the 46x46
  Admin Level slot. If no spawn points register, the original marker loads
  a single-floor arena instead.
