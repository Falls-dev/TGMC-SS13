/mob/living/carbon/xenomorph
	/// Cardinal direction of the supporting wall. Turning to crawl sideways preserves it.
	var/wall_grip = NONE
	var/obj/effect/overlay/wall_shadow/wall_shadow
	var/matrix/pre_grip_transform

/obj/effect/overlay/wall_shadow
	name = "shadow"
	anchored = TRUE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	layer = LOW_OBJ_LAYER
	color = "#000000"

/mob/living/carbon/xenomorph/proc/can_climb_walls()
	return isxenofacehugger(src) || isxenorunner(src) || isxenodrone(src) || isxenohunter(src) || isxenosentinel(src) || isxenospitter(src)

/mob/living/carbon/xenomorph/proc/can_grip_wall(side)
	if(!can_climb_walls() || !isturf(loc) || !side || ISDIAGONALDIR(side))
		return FALSE
	if(incapacitated() || lying_angle || anchored || buckled || length(buckled_mobs) || throwing || pulledby || pulling || HAS_TRAIT(src, TRAIT_BURROWED))
		return FALSE
	return iswallturf(get_step(src, side)) && !DirBlocked(loc, side)

/// Cling beside the next wall segment or pull over its lip onto a clear floor.
/mob/living/carbon/xenomorph/proc/wall_climb_target(side, direction = UP)
	if(wall_grip != side || !can_grip_wall(side))
		return
	if(direction == DOWN)
		var/turf/below = can_z_move(DOWN, loc, null, ZMOVE_INCAPACITATED_CHECKS)
		if(!below || !check_blocked_turf(below))
			return
		if(isopenspaceturf(below) && (!iswallturf(get_step(below, side)) || DirBlocked(below, side)))
			return
		for(var/mob/living/occupant in below)
			if(occupant.density)
				return
		return below
	var/turf/above = can_z_move(UP, loc, null, ZMOVE_INCAPACITATED_CHECKS)
	if(!isopenspaceturf(above) || !check_blocked_turf(above))
		return
	var/turf/ledge = get_step(above, side)
	if(iswallturf(ledge) && !DirBlocked(above, side))
		return above
	if(!isfloorturf(ledge) || LinkBlocked(above, ledge))
		return
	for(var/mob/living/occupant in ledge)
		if(occupant.density)
			return
	return ledge

/mob/living/carbon/xenomorph/proc/climb_wall()
	set name = "Climb Wall (Experimental)"
	set category = "Alien"
	set desc = "Grip the wall you face. Move sideways to crawl, Page Up to climb and Page Down to descend or let go at ground level."

	if(wall_grip)
		return crawl_vertical(UP)
	if(!can_grip_wall(dir) || isopenspaceturf(loc))
		balloon_alert(src, "face an adjacent wall")
		return
	grip_wall(dir)
	to_chat(src, span_notice("We grip the wall. Crawl sideways, climb with Page Up or descend with Page Down."))

/mob/living/carbon/xenomorph/proc/grip_wall(side)
	wall_grip = side
	pre_grip_transform = matrix(transform)
	// Most xeno sprites have transparent space above the head. Pivot at
	// the claws instead of the center of the DMI, with one pixel of overlap.
	var/half_tile = world.icon_size / 2
	var/half_height = get_cached_height() / 2
	var/padding = isxenofacehugger(src) ? 6 : isxenospitter(src) ? 2 : 0
	var/reach = half_tile + 1 - (half_height - padding)
	var/turf/wall = get_step(src, side)
	var/dx = wall.x - x
	var/dy = wall.y - y
	var/shift_x = half_tile - pixel_x - get_cached_width() / 2 + dx * reach
	var/shift_y = half_tile - pixel_y - half_height + dy * reach
	// On horizontal edges use the side profile, keeping east/west movement
	// facing the direction of travel even when hanging upside down.
	if(dy && dir == side)
		setDir(WEST)
	var/matrix/pose = matrix(abs(dy), -dx, shift_x, dx, -dy, shift_y)
	transform = pose.Multiply(pre_grip_transform)
	update_wall_shadow()

/mob/living/carbon/xenomorph/proc/update_wall_shadow()
	var/turf/ground = loc
	while(isopenspaceturf(ground))
		ground = GET_TURF_BELOW(ground)
	if(!ground || ground.density || invisibility || !alpha || HAS_TRAIT(src, TRAIT_STEALTH))
		QDEL_NULL(wall_shadow)
		return
	if(QDELETED(wall_shadow))
		wall_shadow = new(ground)
	else if(wall_shadow.loc != ground)
		wall_shadow.glide_size = glide_size
		wall_shadow.forceMove(ground)
	wall_shadow.icon = icon
	wall_shadow.icon_state = icon_state
	wall_shadow.dir = dir
	// Flatten the actual grip pose about the tile center. DMI origins vary
	// between castes and the normal standing offsets no longer apply here.
	var/matrix/pose = transform
	var/half_tile = world.icon_size / 2
	wall_shadow.pixel_x = half_tile - get_cached_width() / 2
	wall_shadow.pixel_y = half_tile - get_cached_height() / 2
	var/center_x = pixel_x - wall_shadow.pixel_x + pose.c
	var/center_y = pixel_y - wall_shadow.pixel_y + pose.f
	wall_shadow.transform = matrix(0.8 * pose.a, 0.8 * pose.b, center_x, 0.35 * pose.d, 0.35 * pose.e, center_y * 0.35 - 4)
	wall_shadow.alpha = round(alpha * 0.45)

/mob/living/carbon/xenomorph/proc/crawl_vertical(direction)
	if(LAZYACCESS(do_actions, src))
		return
	var/side = wall_grip
	var/turf/start = loc
	var/turf/target = wall_climb_target(side, direction)
	if(!target)
		balloon_alert(src, "no clear route [direction == UP ? "above" : "below"]")
		return
	visible_message(span_notice("[src] starts crawling [direction == UP ? "up" : "down"] [get_step(src, side)]."))
	if(!do_after(src, 1 SECONDS, NONE, src, BUSY_ICON_GENERIC))
		return
	if(loc != start || wall_climb_target(side, direction) != target)
		balloon_alert(src, "climb blocked")
		return
	if(looking_holder)
		end_look()
	// Forced movement clears the old grip in Moved(). Reattach only in open air.
	if(zMove(direction, target, NONE) && loc == target && isopenspaceturf(target))
		grip_wall(side)

/mob/living/carbon/xenomorph/up()
	if(can_climb_walls() && !remote_control && isturf(loc) && !(locate(/obj/structure/ladder) in loc) && (wall_grip || iswallturf(get_step(src, dir))))
		return climb_wall()
	return ..()

/mob/living/carbon/xenomorph/down()
	if(!wall_grip || remote_control)
		return ..()
	if(!isopenspaceturf(loc))
		release_wall()
		return
	crawl_vertical(DOWN)

/// Suppress only gravity beside the supporting wall, never grant flight.
/mob/living/carbon/xenomorph/can_z_move(direction, turf/start, turf/destination, z_move_flags = ZMOVE_FLIGHT_FLAGS, mob/living/rider)
	if(wall_grip && (z_move_flags & ZMOVE_FALL_CHECKS) && start == loc && can_grip_wall(wall_grip))
		return FALSE
	return ..()

/mob/living/carbon/xenomorph/proc/release_wall()
	if(!wall_grip)
		return
	transform = pre_grip_transform
	pre_grip_transform = null
	wall_grip = NONE
	QDEL_NULL(wall_shadow)
	if(isopenspaceturf(loc))
		var/turf/air = loc
		air.zFall(src)
