//shovel dirt types also include grates and other artificial surfaces.
/turf/proc/is_trench_soil()
	var/static/list/soil_types = typecacheof(list(
		/turf/open/ground/grass,
		/turf/open/floor/plating/ground/dirt,
		/turf/open/floor/plating/ground/dirt_alt,
		/turf/open/floor/plating/ground/dirt2,
		/turf/open/floor/plating/ground/dirt_desert,
		/turf/open/floor/plating/ground/snow,
		/turf/open/floor/plating/ground/ice,
		/turf/open/floor/plating/ground/desertdam/desert,
		/turf/open/floor/plating/ground/mars/random/dirt,
		/turf/open/floor/plating/ground/mars/random/sand,
		/turf/open/floor/plating/ground/mars/dirttosand,
	))
	if(type == /turf/open/floor/plating/ground || type == /turf/open/floor/plating/ground/desertdam || type == /turf/open/floor/plating/ground/drought)
		return TRUE
	return is_type_in_typecache(src, soil_types)

/turf/proc/clear_for_trench_work()
	var/area/site_area = loc
	if(site_area.area_flags & NO_CONSTRUCTION)
		return FALSE
	return !density && !(locate(/obj/structure) in src) && !(locate(/obj/machinery) in src)

/turf/open/trench
	name = "trench"
	desc = "The banks provide cover against incoming projectiles. Right-click with a shovel to fill it in."
	icon = 'icons/turf/trenches.dmi'
	icon_state = "earth"
	baseturfs = /turf/open/floor/plating/ground/dirt
	allow_construction = FALSE
	shoefootstep = FOOTSTEP_DIRT
	barefootstep = FOOTSTEP_DIRT
	mediumxenofootstep = FOOTSTEP_DIRT
	minimap_color = MINIMAP_DIRT
	//while a bridge is in place the walking surface is at ground level.
	var/obj/structure/trench_bridge/bridge
	//snow depth can change independently of the mapped turf subtype.
	var/previous_snow_depth

/turf/open/trench/proc/fill_trench()
	var/depth = previous_snow_depth
	var/turf/open/floor/plating/ground/snow/restored = ScrapeAway()
	if(istype(restored) && !isnull(depth) && restored.slayer != depth)
		restored.slayer = depth
		restored.update_appearance()
		restored.update_sides()

/turf/open/trench/is_weedable()
	return FALSE

/turf/open/trench/Initialize(mapload)
	AddElement(/datum/element/submerge)
	. = ..()
	for(var/obj/alien/weeds/weed in src)
		qdel(weed)
	update_appearance(UPDATE_OVERLAYS)
	if(!mapload)
		refresh_trench_banks()

/turf/open/trench/Destroy(force)
	if(bridge)
		var/obj/structure/trench_bridge/old_bridge = bridge
		bridge = null
		qdel(old_bridge)
	else
		RemoveElement(/datum/element/submerge)
	return ..()

/turf/open/trench/ChangeTurf(path, list/new_baseturfs, flags)
	. = ..()
	var/turf/replacement = .
	replacement?.refresh_trench_banks()

/turf/proc/refresh_trench_banks()
	for(var/direction in GLOB.cardinals)
		var/turf/open/trench/neighbor = get_step(src, direction)
		if(istype(neighbor))
			neighbor.update_appearance(UPDATE_OVERLAYS)
	for(var/direction in GLOB.alldirs)
		var/turf/open/floor/plating/ground/snow/snow = get_step(src, direction)
		if(istype(snow))
			snow.update_appearance(UPDATE_OVERLAYS)

/turf/open/trench/update_overlays()
	. = ..()
	for(var/direction in GLOB.cardinals)
		if(!istype(get_step(src, direction), /turf/open/trench))
			. += "bank[direction]"

/turf/open/trench/get_submerge_depth()
	return bridge ? 0 : -8

//only a bank on the incoming edge provides cover, not an open stretch of trench.
/turf/open/trench/proc/provides_cover(mob/living/occupant, atom/movable/projectile/proj, cardinal_move)
	if(bridge || !cardinal_move || !HAS_TRAIT(occupant, TRAIT_SUBMERGED))
		return FALSE
	if(proj.distance_travelled <= proj.point_blank_range || (proj.projectile_behavior_flags & PROJECTILE_ELEVATED))
		return FALSE
	return !istype(get_step(src, REVERSE_DIR(cardinal_move)), /turf/open/trench)

/turf/open/trench/get_submerge_height(turf_only = FALSE)
	return ..() + (bridge ? 0 : 8)

/turf/open/trench/Entered(atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	. = ..()
	if(bridge || !isliving(arrived) || arrived.throwing || HAS_TRAIT(arrived, TRAIT_NOSUBMERGE))
		return
	var/mob/living/walker = arrived
	walker.next_move_slowdown += 0.5

//update anyone already standing on the tile before/after changing its depth.
/turf/open/trench/proc/set_bridge(obj/structure/trench_bridge/new_bridge)
	if(new_bridge)
		RemoveElement(/datum/element/submerge)
	bridge = new_bridge
	if(!bridge)
		AddElement(/datum/element/submerge)
		for(var/atom/movable/occupant AS in src)
			if(!HAS_TRAIT(occupant, TRAIT_NOSUBMERGE))
				occupant.set_submerge_level(src, null)

/turf/open/trench/proc/can_span(direction)
	var/turf/start = get_step(src, direction)
	var/turf/end = get_step(src, turn(direction, 180))
	return start?.is_trench_soil() && end?.is_trench_soil()

/obj/item/trench_bridge
	name = "folding trench bridge"
	desc = "Use on a trench with two opposite banks to lay a wooden crossing."
	icon = 'icons/turf/trenches.dmi'
	icon_state = "kit"
	w_class = WEIGHT_CLASS_BULKY

/obj/item/trench_bridge/afterattack(atom/target, mob/user, proximity)
	if(!proximity || !istype(target, /turf/open/trench) || user.do_actions)
		return
	var/turf/open/trench/site = target
	if(!site.clear_for_trench_work())
		balloon_alert(user, "Something is in the way")
		return
	var/axis = (user.dir & (EAST|WEST)) ? EAST : NORTH
	if(!site.can_span(axis))
		axis = turn(axis, 90)
	if(!site.can_span(axis))
		balloon_alert(user, "Needs two opposite banks")
		return
	balloon_alert(user, "Laying bridge")
	if(!do_after(user, 4 SECONDS, NONE, site, BUSY_ICON_BUILD))
		return
	if(!istype(site) || !site.clear_for_trench_work() || !site.can_span(axis))
		return
	new /obj/structure/trench_bridge(site, axis)
	qdel(src)

/obj/structure/trench_bridge
	name = "wooden trench bridge"
	desc = "Right-click with an empty hand to dismantle it."
	icon = 'icons/turf/trenches.dmi'
	icon_state = "bridge"
	anchored = TRUE
	density = FALSE
	max_integrity = 100

/obj/structure/trench_bridge/Initialize(mapload, axis)
	. = ..()
	var/turf/open/trench/site = loc
	if(!istype(site) || site.bridge)
		return INITIALIZE_HINT_QDEL
	if(axis)
		setDir(axis)
	if(!site.can_span(dir))
		return INITIALIZE_HINT_QDEL
	site.set_bridge(src)
	RegisterSignal(get_step(site, dir), COMSIG_TURF_CHANGE, PROC_REF(bank_changed))
	RegisterSignal(get_step(site, turn(dir, 180)), COMSIG_TURF_CHANGE, PROC_REF(bank_changed))

/obj/structure/trench_bridge/Destroy()
	var/turf/open/trench/site = loc
	if(istype(site) && site.bridge == src)
		site.set_bridge(null)
	return ..()

/obj/structure/trench_bridge/proc/bank_changed(turf/source, path, list/new_baseturfs, flags, list/post_change_callbacks)
	SIGNAL_HANDLER
	post_change_callbacks += CALLBACK(src, PROC_REF(check_support))

/obj/structure/trench_bridge/proc/check_support()
	var/turf/open/trench/site = loc
	if(istype(site) && !site.can_span(dir))
		new /obj/item/trench_bridge(site)
		qdel(src)

/obj/structure/trench_bridge/attack_hand_alternate(mob/living/user)
	if(user.do_actions)
		return
	balloon_alert(user, "Dismantling bridge")
	if(do_after(user, 5 SECONDS, NONE, src, BUSY_ICON_BUILD))
		new /obj/item/trench_bridge(loc)
		qdel(src)
