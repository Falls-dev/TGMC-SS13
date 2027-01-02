// Roofing adapted from tgstation/TerraGov-Marine-Corps#18115 (Mojave Sun).

/turf/open/floor/roof
	var/structural = FALSE
	name = "roof"
	desc = "Old roofing."
	mediumxenofootstep = FOOTSTEP_ROOF
	barefootstep = FOOTSTEP_ROOF
	shoefootstep = FOOTSTEP_ROOF
	icon = 'icons/turf/roofs/roof_metal.dmi'
	icon_state = "roof-255"
	base_icon_state = "roof"
	smoothing_flags = SMOOTH_BITMASK
	smoothing_groups = list(SMOOTH_GROUP_TURF_OPEN, SMOOTH_GROUP_ROOF_NORMAL)
	canSmoothWith = list(SMOOTH_GROUP_ROOF_NORMAL, SMOOTH_GROUP_WALLS, SMOOTH_GROUP_OPEN_FLOOR)

/// Minimum pressure for a breach in an exterior deck. Protected decks never fail.
/turf/proc/blast_breach_threshold()
	return INFINITY

/turf/open/floor/blast_breach_threshold()
	if(protected_from_collapse())
		return INFINITY
	var/turf/open/floor/roof/roof = src
	if(istype(roof) && roof.structural)
		return istype(src, /turf/open/floor/roof/wood) ? EXPLODE_MEDIUM : EXPLODE_HEAVY
	if(!is_exterior_upper_floor())
		return INFINITY
	if(istype(src, /turf/open/floor/glass/reinforced))
		return EXPLODE_DEVASTATE
	if(istype(src, /turf/open/floor/glass))
		return EXPLODE_LIGHT
	if(istype(src, /turf/open/floor/roof/wood))
		return EXPLODE_MEDIUM
	if(istype(roof) || type == /turf/open/floor/plating)
		return EXPLODE_HEAVY
	if(type == /turf/open/floor/iron)
		return EXPLODE_DEVASTATE
	return INFINITY

/turf/open/floor/roof/ex_act(severity)
	if(severity >= EXPLODE_MEDIUM && severity >= blast_breach_threshold())
		collapse_roof()
		return
	if(!structural)
		return ..()
	if(severity >= EXPLODE_WEAK)
		break_tile()

/// Restrict breaches to upper storeys of actual buildings. Connected maps
/// can also contain underground terrain, ships and protected admin areas.
/turf/proc/is_exterior_upper_floor()
	if(!GET_TURF_BELOW(src))
		return FALSE
	for(var/obj/effect/landmark/building_exterior/building AS in GLOB.building_exteriors)
		var/height = z - building.z
		if(height < 1 || height > length(building.floors))
			continue
		if(x < building.x || x >= building.x + building.footprint_width || y < building.y || y >= building.y + building.footprint_height)
			continue
		if(!building.footprint_mask || building.footprint_mask[locate(x, y, building.z)])
			return TRUE
	return FALSE

/turf/open/floor/proc/collapse_roof()
	return collapse_building_tile()

/turf/proc/protected_from_collapse()
	return (resistance_flags & INDESTRUCTIBLE) || !GET_TURF_BELOW(src)

/turf/open/floor/protected_from_collapse()
	return hull_floor || ..()

/// Walls and their underlying deck fall together when the span fails.
/turf/proc/collapse_building_tile()
	if((!iswallturf(src) && !isfloorturf(src)) || protected_from_collapse())
		return
	var/turf/open/openspace/hole = ChangeTurf(/turf/open/openspace, list(/turf/open/openspace))
	if(!istype(hole))
		return
	// A ladder blocks downward movement. Unlink it before checking falls;
	// segments mounted on surviving floors keep their other connections.
	for(var/obj/structure/ladder/segment in hole)
		qdel(segment)
	for(var/obj/structure/girder/frame in hole)
		frame.deconstruct(FALSE)
	for(var/atom/movable/occupant in hole.contents.Copy())
		hole.zfall_if_on_turf(occupant)

/turf/open/floor/roof/normal_states()
	return "roof-[smoothing_junction]"

/turf/open/floor/roof/broken_states()
	return icon_state

/turf/open/floor/roof/burnt_states()
	return icon_state

/turf/open/floor/roof/fire_act(burn_level, flame_color)
	return

/turf/open/floor/roof/rusty
	icon = 'icons/turf/roofs/roof_rusty.dmi'

/turf/open/floor/roof/sheet
	icon = 'icons/turf/roofs/roof_sheet.dmi'
	smoothing_groups = list(SMOOTH_GROUP_TURF_OPEN, SMOOTH_GROUP_ROOF_SHEET)
	canSmoothWith = list(SMOOTH_GROUP_ROOF_SHEET, SMOOTH_GROUP_WALLS, SMOOTH_GROUP_OPEN_FLOOR)

/turf/open/floor/roof/sheet/noborder //for holes and stuff
	icon = 'icons/turf/roofs/roof_sheet_noborder.dmi'

/turf/open/floor/roof/asphalt
	mediumxenofootstep = FOOTSTEP_GRAVEL
	barefootstep = FOOTSTEP_GRAVEL
	shoefootstep = FOOTSTEP_GRAVEL
	icon = 'icons/turf/roofs/roof_asphalt.dmi'
	smoothing_groups = list(SMOOTH_GROUP_TURF_OPEN, SMOOTH_GROUP_ROOF_ASPHALT)
	canSmoothWith = list(SMOOTH_GROUP_ROOF_ASPHALT, SMOOTH_GROUP_WALLS, SMOOTH_GROUP_OPEN_FLOOR)

/turf/open/floor/roof/asphalt/noborder //for holes and stuff
	icon = 'icons/turf/roofs/roof_asphalt_noborder.dmi'

/turf/open/floor/roof/wood
	mediumxenofootstep = FOOTSTEP_WOOD
	barefootstep = FOOTSTEP_WOOD
	shoefootstep = FOOTSTEP_WOOD
	icon = 'icons/turf/roofs/roof_wood.dmi'
	smoothing_groups = list(SMOOTH_GROUP_TURF_OPEN, SMOOTH_GROUP_ROOF_WOOD)
	canSmoothWith = list(SMOOTH_GROUP_ROOF_WOOD, SMOOTH_GROUP_WALLS, SMOOTH_GROUP_OPEN_FLOOR)
