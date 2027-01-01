SUBSYSTEM_DEF(modularmapping)
	name = "Modular Mapping"
	init_order = INIT_ORDER_MODULARMAPPING
	flags = SS_NO_FIRE
	var/list/obj/effect/spawner/modularmap/markers = list()

/datum/controller/subsystem/modularmapping/Initialize()
	load_modular_maps()
	return SS_INIT_SUCCESS

///Loads any pending modular map files
/datum/controller/subsystem/modularmapping/proc/load_modular_maps()
	for(var/obj/effect/spawner/modularmap/map AS in markers)
		map.load_modularmap()
	markers.Cut()
	// One flood fill can visit several room areas. Share visited tiles for
	// this load only, so subsequent runtime maps can still be discovered.
	var/list/exterior_seen = list()
	for(var/area/zone AS in GLOB.areas)
		if(zone.exterior_levels)
			zone.detect_exteriors(exterior_seen)
	require_area_resort() //adds all the modular map areas to the list
