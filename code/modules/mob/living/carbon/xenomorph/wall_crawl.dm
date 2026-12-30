/mob/living/carbon/xenomorph
	/// Cardinal direction of the supporting wall. Turning to crawl sideways preserves it.
	var/wall_grip = NONE
	var/obj/effect/overlay/wall_shadow/wall_shadow
	var/matrix/pre_grip_transform
	/// While rounding an outside corner, reject diagonal movement's cardinal fallback.
	var/turning_wall = FALSE

/// Only crawlers actually shown to this viewer can redirect ranged clicks.
/client/var/list/visible_wall_crawlers

/obj/effect/overlay/wall_shadow
	name = "shadow"
	anchored = TRUE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	layer = LOW_OBJ_LAYER
	appearance_flags = PIXEL_SCALE
	color = "#000000"
	var/mob/living/carbon/xenomorph/climber
	var/image/body
	var/list/body_viewers
	var/height = 0

/obj/effect/overlay/wall_shadow/Initialize(mapload, mob/living/carbon/xenomorph/crawler)
	. = ..()
	if(!crawler)
		return INITIALIZE_HINT_QDEL
	climber = crawler
	glide_size = crawler.glide_size
	appearance_flags |= crawler.appearance_flags & LONG_GLIDE
	RegisterSignal(crawler, COMSIG_ATOM_DIR_CHANGE, PROC_REF(sync_direction))
	RegisterSignal(crawler, COMSIG_MOVABLE_UPDATE_GLIDE_SIZE, PROC_REF(sync_glide))
	RegisterSignals(crawler, list(SIGNAL_ADDTRAIT(TRAIT_STEALTH), SIGNAL_ADDTRAIT(TRAIT_BURROWED)), PROC_REF(conceal))

/obj/effect/overlay/wall_shadow/proc/conceal()
	SIGNAL_HANDLER
	qdel(src)

/obj/effect/overlay/wall_shadow/Destroy()
	clear_body()
	if(climber?.wall_shadow == src)
		climber.wall_shadow = null
	climber = null
	return ..()

/obj/effect/overlay/wall_shadow/proc/hide_body(client/viewer)
	SIGNAL_HANDLER
	viewer.images -= body
	LAZYREMOVE(viewer.visible_wall_crawlers, src)
	body_viewers -= viewer
	UnregisterSignal(viewer, COMSIG_CLIENT_MOB_LOGOUT)

/obj/effect/overlay/wall_shadow/proc/clear_body()
	if(!body)
		return
	STOP_PROCESSING(SSfastprocess, src)
	for(var/client/viewer in body_viewers)
		hide_body(viewer)
	body_viewers = null
	body = null

/// Open air beside the wall is outside the projected roof. Anchor an independent
/// image to the moving shadow so the body and shadow glide on the same tick.
/obj/effect/overlay/wall_shadow/proc/update_body(levels)
	height = levels
	if(!height)
		clear_body()
		return
	var/created = !body
	if(created)
		body = image(loc = src)
		body_viewers = list()
	body.appearance = climber.appearance
	body.dir = climber.dir
	body.render_target = null
	body.appearance_flags &= ~TILE_BOUND
	// The anchor is black, translucent and flattened. None of those transforms
	// belong to the separate body image seen from below.
	body.appearance_flags |= RESET_TRANSFORM | RESET_ALPHA | RESET_COLOR | KEEP_APART
	body.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	body.pixel_y += height * world.icon_size
	body.layer = FLY_LAYER + 0.2
	SET_PLANE(body, ABOVE_LIGHTING_PLANE, loc)
	if(created)
		START_PROCESSING(SSfastprocess, src)
		refresh_viewers()

/obj/effect/overlay/wall_shadow/proc/refresh_viewers()
	for(var/client/viewer AS in GLOB.clients)
		var/turf/eye = get_turf(viewer.eye)
		if(eye?.z != z || !viewer.mob || !body_in_view(viewer, eye))
			if(viewer in body_viewers)
				hide_body(viewer)
			continue
		if(!(viewer in body_viewers))
			body_viewers += viewer
			LAZYADD(viewer.visible_wall_crawlers, src)
			RegisterSignal(viewer, COMSIG_CLIENT_MOB_LOGOUT, PROC_REF(hide_body))
		if(!(body in viewer.images))
			viewer.images += body

/obj/effect/overlay/wall_shadow/proc/body_in_view(client/viewer, turf/eye)
	var/list/size = getviewsize(viewer.view)
	var/center_x = eye.x + round(viewer.pixel_x / world.icon_size)
	var/center_y = eye.y + round(viewer.pixel_y / world.icon_size)
	if(abs(x - center_x) > size[1] / 2 || abs(y + height - center_y) > size[2] / 2)
		return FALSE
	return line_of_sight(eye, loc, INFINITY)

/obj/effect/overlay/wall_shadow/process()
	if(QDELETED(climber) || !climber.wall_grip || climber.invisibility || !climber.alpha)
		qdel(src)
		return PROCESS_KILL
	refresh_viewers()

/obj/effect/overlay/wall_shadow/proc/sync_glide(datum/source, speed)
	SIGNAL_HANDLER
	glide_size = speed

/// setDir signals before writing the new direction, including turns without a step.
/obj/effect/overlay/wall_shadow/proc/sync_direction(datum/source, old_dir, new_dir)
	SIGNAL_HANDLER
	dir = new_dir
	if(body)
		body.dir = new_dir

/mob/living/carbon/xenomorph/proc/can_climb_walls()
	return isxenofacehugger(src) || isxenorunner(src) || isxenodrone(src) || isxenohunter(src) || isxenosentinel(src) || isxenospitter(src)

/mob/living/carbon/xenomorph/proc/can_grip_wall(side, turf/position = loc)
	if(!can_climb_walls() || !isturf(loc) || !side || ISDIAGONALDIR(side))
		return FALSE
	if(incapacitated() || lying_angle || anchored || buckled || length(buckled_mobs) || throwing || pulledby || pulling || HAS_TRAIT(src, TRAIT_BURROWED))
		return FALSE
	return iswallturf(get_step(position, side)) && !DirBlocked(position, side)

/// A sideways step past the last wall goes diagonally around its outside
/// corner. Require a returning wall so doorways and breaches remain gaps.
/mob/living/carbon/xenomorph/proc/round_wall(turf/next, direction)
	var/turf/support = get_step(src, wall_grip)
	var/turf/corner = get_step(next, wall_grip)
	if(!iswallturf(get_step(support, wall_grip)) || (!isopenspaceturf(corner) && !isfloorturf(corner)))
		return
	if(LinkBlocked(loc, next) || LinkBlocked(next, corner) || !can_grip_wall(REVERSE_DIR(direction), corner))
		return
	for(var/mob/living/occupant in corner)
		if(occupant.density)
			return
	return corner

/// Cling beside the next wall segment or pull over its lip onto a clear floor.
/mob/living/carbon/xenomorph/proc/wall_climb_target(side, direction = UP)
	if(!wall_grip && direction == DOWN)
		// Lower over the lip from a solid roof, facing outwards.
		var/turf/edge = get_step(src, REVERSE_DIR(side))
		if(!isfloorturf(loc) || !isopenspaceturf(edge) || LinkBlocked(loc, edge))
			return
		var/turf/drop = can_z_move(DOWN, edge, null, ZMOVE_INCAPACITATED_CHECKS)
		if(!drop || !check_blocked_turf(drop) || !can_grip_wall(side, drop))
			return
		for(var/mob/living/occupant in drop)
			if(occupant.density)
				return
		return drop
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
	set desc = "Grip the wall you face. Move sideways around corners, Page Up to climb, Page Down to descend. To climb down from a roof, face out over the edge and press Page Down."

	if(wall_grip)
		return crawl_vertical(UP)
	if(!can_grip_wall(dir) || isopenspaceturf(loc))
		balloon_alert(src, "face an adjacent wall")
		return
	grip_wall(dir)
	to_chat(src, span_notice("We grip the wall. Crawl sideways, climb with Page Up or descend with Page Down."))

/mob/living/carbon/xenomorph/proc/grip_wall(side)
	if(!wall_grip)
		pre_grip_transform = matrix(transform)
	wall_grip = side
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
	var/levels = 0
	while(isopenspaceturf(ground))
		ground = GET_TURF_BELOW(ground)
		levels++
	if(!ground || ground.density || invisibility || !alpha || HAS_TRAIT(src, TRAIT_STEALTH) || HAS_TRAIT(src, TRAIT_BURROWED))
		QDEL_NULL(wall_shadow)
		return
	if(QDELETED(wall_shadow))
		wall_shadow = new(ground, src)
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
	wall_shadow.update_body(levels)

/mob/living/carbon/xenomorph/proc/crawl_vertical(direction, side = wall_grip)
	if(LAZYACCESS(do_actions, src))
		return
	var/turf/start = loc
	var/turf/target = wall_climb_target(side, direction)
	if(!target)
		balloon_alert(src, "no clear route [direction == UP ? "above" : "below"]")
		return
	visible_message(span_notice("[src] starts crawling [direction == UP ? "up" : "down"] the wall."))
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
	if(!wall_grip && !remote_control && can_climb_walls() && isturf(loc) && !(locate(/obj/structure/ladder) in loc) && !ISDIAGONALDIR(dir) && isopenspaceturf(get_step(src, dir)))
		return crawl_vertical(DOWN, REVERSE_DIR(dir))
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
