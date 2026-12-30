/atom/movable/hitscan_projectile_effect
	name = "pew"
	icon = 'icons/obj/items/projectiles.dmi'
	icon_state = ""
	layer = ABOVE_MOB_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	appearance_flags = KEEP_TOGETHER
	move_resist = INFINITY
	light_system = MOVABLE_LIGHT
	light_range = 2
	light_power = 1
	/// Per-eye beam segments last exactly as long as their real counterparts.
	var/list/exterior_segments

/atom/movable/hitscan_projectile_effect/Initialize(mapload, angle_override, p_x, p_y, scaling = 1, effect_icon, laser_color)
	. = ..()
	set_light_color(laser_color)
	set_light_on(TRUE)
	icon_state = effect_icon
	update_appearance(UPDATE_OVERLAYS)
	pixel_x = p_x
	pixel_y = p_y
	var/matrix/M = transform
	M.Turn(angle_override)
	M.Scale(1, scaling)
	transform = M
	// Most tracers expire in two ticks, before the next exterior refresh.
	for(var/obj/effect/landmark/building_exterior/building AS in GLOB.building_exteriors)
		if(!length(building.active_views) || !(loc in building.roof_tiles))
			continue
		for(var/client/viewer in building.active_views)
			var/datum/exterior_cutaway/cut = building.cutaways[viewer]
			if(!cut?.roof_eye || cut.roof_eye.z != z || get_turf(viewer.eye) != cut.origin)
				continue
			var/turf/position = locate(x, y + length(building.floors), building.z)
			if(!position || (position.y >= building.y + building.footprint_height && cut.tiles[position]))
				continue
			if(!cut.clear_ray(cut.roof_eye, loc, TRUE))
				continue
			var/image/base = building.active_views[viewer]
			var/image/segment = image(loc = base.loc, layer = FLY_LAYER + 0.05)
			segment.plane = base.plane
			segment.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
			segment.pixel_x = base.pixel_x
			segment.pixel_y = base.pixel_y
			segment.alpha = base.alpha
			segment.overlays += building.project_movable(src, length(building.floors))
			LAZYSET(exterior_segments, viewer, segment)
			viewer.images += segment

/atom/movable/hitscan_projectile_effect/Destroy()
	for(var/client/viewer in exterior_segments)
		viewer.images -= exterior_segments[viewer]
	exterior_segments = null
	return ..()

/atom/movable/hitscan_projectile_effect/update_overlays()
	. = ..()
	. += emissive_appearance(icon, icon_state, src, layer, reset_transform = FALSE)

///Signal handler to delete this effect
/atom/movable/hitscan_projectile_effect/proc/remove_effect()
	SIGNAL_HANDLER
	qdel(src)
