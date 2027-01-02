/mob/dead/observer/down()
	change_ghost_floor(get_step_multiz(client?.eye || src, DOWN))

/mob/dead/observer/up()
	change_ghost_floor(get_step_multiz(client?.eye || src, UP))

/mob/dead/observer/verb/ghost_floor_down()
	set name = "Z-Level Down"
	set category = "Ghost.Follow"
	down()

/mob/dead/observer/verb/ghost_floor_up()
	set name = "Z-Level Up"
	set category = "Ghost.Follow"
	up()

/mob/dead/observer/verb/choose_ghost_floor()
	set name = "Choose Z-Level"
	set category = "Ghost.Follow"
	set desc = "Move to the same position on another connected floor."

	var/turf/start = get_turf(client?.eye || src)
	if(!start)
		return
	var/list/choices = list()
	var/turf/floor_tile = get_lowest_turf(start)
	while(floor_tile)
		if(floor_tile != start)
			var/datum/space_level/level = SSmapping.get_level(floor_tile.z)
			choices["Z [floor_tile.z]: [level.name]"] = floor_tile
		floor_tile = GET_TURF_ABOVE(floor_tile)
	if(!length(choices))
		to_chat(src, span_notice("There are no other connected floors here."))
		return
	var/choice = tgui_input_list(src, "Current level: Z [start.z]", "Choose Z-Level", choices)
	if(choice && client && get_turf(client.eye) == start)
		change_ghost_floor(choices[choice])

/// Follow the observed eye's column, then detach so it cannot pull us back.
/mob/dead/observer/proc/change_ghost_floor(turf/destination)
	if(!destination)
		to_chat(src, span_notice("There is no connected floor in that direction."))
		return
	orbiting?.end_orbit(src)
	if(client && (client.eye != src || observetarget))
		reset_perspective(null)
	abstract_move(destination)
	update_parallax_contents()
	to_chat(src, span_notice("Now viewing Z [destination.z]."))

/mob/dead/observer/can_z_move(direction, turf/start, turf/destination, z_move_flags = NONE, mob/living/rider)
	z_move_flags |= ZMOVE_IGNORE_OBSTACLES  //observers do not respect these FLOORS you speak so much of.
	return ..()
