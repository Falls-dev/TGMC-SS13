# Connected buildings

`exterior_test.dmm` shows manual exterior landmarks. `stack_test.dmm` is a
small runtime test with an L-shaped building, a structural roof and open sky.
`room_test.dmm` checks automatic grouping across area boundaries. Upload it
as a normal map template. Expect three exteriors: Medical and Surgery share
one L-shaped building, the adjacent Garage has its own group, and the isolated
Medical tile stays separate. The courtyard should remain outside the building.

## Mapping without a landmark

Enable rendering on the **lowest storey**, including the perimeter walls.
Keep existing room areas or use `/area/building_exterior`. Enabled areas
sharing an edge form one exterior by default. Leave courtyards disabled.
An existing exterior landmark in the connected patch takes precedence.

To keep a custom area's lighting, power, weather and minimap properties, set
`exterior_levels = -1` on its DM definition. This finds the tallest continuous
stack of solid turfs above the patch. Set a positive number instead to specify
the number of levels above ground, including the roof. Zero disables detection.
The greatest height and support range apply to the entire connected patch.
Give touching buildings different `exterior_group` values to keep them
separate. Use the same group in every room of a building, or leave all
unnamed. Detection runs on map load; it does not repartition a building
during construction.

## Building collapse

Area-generated buildings default to a three-tile support range. Set
`roof_support_range = 0` on every participating area to disable collapse.
Manual landmarks keep their own setting (default zero).
Walls support the storey directly above them.
Support travels horizontally through connected walls, floors and roofing
by cardinal steps. Removing a ground-floor wall can drop the upper wall,
deck and roof together. A nearby surviving wall can keep the span up.
Map supports on every storey. Existing long spans retain their initial
reach; disconnected tiles stay in place until supported. Hull floors and
indestructible tiles remain fixed. Heavy explosions can punch holes directly.

## Loading during a round

1. Use **Debug → Map template - Upload → Normal** with a single `.dmm`.
2. Select it in **Debug → Map template - Place** and confirm **Spawn**.
3. Use the admin message's jump link to inspect the bottom floor.

Use consecutive floors starting at Z1, two to four floors total, within
the running world's width and height. The loader allocates connected away
levels until restart. This does not replace the round's EORD arena. Only
use trusted event maps: machinery, scripted landmarks and other objects
still run their normal initialization.

## Open shafts

Use `/turf/open/openspace` above the landing. Vertical blockers and solid
floors stop propagation. Each smoke or gas step costs one tile of radius.
Flamer fire produces shorter, weaker flames along the shaft. A blast seeds
one weaker wave per connected floor through the first reachable opening.
