/proc/get_step_multiz(ref, dir)
	var/turf/us = get_turf(ref)
	if(dir & UP)
		dir &= ~UP
		return get_step(GET_TURF_ABOVE(us), dir)
	if(dir & DOWN)
		dir &= ~DOWN
		return get_step(GET_TURF_BELOW(us), dir)
	return get_step(ref, dir)

/proc/get_dir_multiz(turf/us, turf/them)
	us = get_turf(us)
	them = get_turf(them)
	if(!us || !them)
		return NONE
	if(us.z == them.z)
		return get_dir(us, them)
	else
		var/turf/T = GET_TURF_ABOVE(us)
		var/dir = NONE
		if(T && (T.z == them.z))
			dir = UP
		else
			T = GET_TURF_BELOW(us)
			if(T && (T.z == them.z))
				dir = DOWN
			else
				return get_dir(us, them)
		return (dir | get_dir(us, them))

///Whether two atoms are on the same z-level, or on related stacked z-levels
/proc/is_on_connected_level(atom/first, atom/second)
	var/turf/first_turf = get_turf(first)
	var/turf/second_turf = get_turf(second)
	if(!first_turf || !second_turf)
		return FALSE
	return first_turf.z == second_turf.z || (second_turf.z in SSmapping.get_connected_levels(first_turf.z))

/proc/get_lowest_turf(atom/ref)
	var/turf/us = get_turf(ref)
	var/turf/next = GET_TURF_BELOW(us)
	while(next)
		us = next
		next = GET_TURF_BELOW(us)
	return us

// I wish this was lisp
/proc/get_highest_turf(atom/ref)
	var/turf/us = get_turf(ref)
	var/turf/next = GET_TURF_ABOVE(us)
	while(next)
		us = next
		next = GET_TURF_ABOVE(us)
	return us

/// Trace incoming ordnance from the sky, including scatter over a roof edge.
/// Only follow mapped vertical links. An intact deck (including glass) stops it.
/proc/overhead_impact_turf(turf/column)
	if(!column)
		return
	var/turf/surface = get_highest_turf(column)
	while(surface && (isopenspaceturf(surface) || isspaceturf(surface)))
		surface = GET_TURF_BELOW(surface)
	return surface

/// Cargo needs a solid, exposed landing on a ground-map floor.
/proc/valid_supply_landing(turf/target)
	return target && is_ground_level(target.z) && !target.density && !isgroundlessturf(target) && overhead_impact_turf(target) == target

///Returns the turf above or below from_turf if a projectile can pass between them
/proc/get_multiz_shot_step(turf/from_turf, direction)
	var/turf/next_turf = get_step_multiz(from_turf, direction)
	if(next_turf && from_turf.zPassOut(direction) && next_turf.zPassIn(direction))
		return next_turf

/// A click on empty air aims at the first reachable surface. Keep explicit
/// targets (including airborne mobs and upward projections) on their own level.
/proc/resolve_open_aim(atom/target, turf/origin)
	if(!istype(target, /turf/open/openspace) || target.z != origin?.z)
		return target
	var/turf/surface = target
	while(istype(surface, /turf/open/openspace))
		var/turf/below = get_multiz_shot_step(surface, DOWN)
		if(!below)
			break
		surface = below
	return surface

/// Return the aiming tile on the launch floor only for an unobstructed
/// column down to the requested floor. Movement still checks each step.
/proc/open_descent_target(atom/source, turf/destination)
	if(!destination || destination.z >= source.z)
		return
	var/turf/column = locate(destination.x, destination.y, source.z)
	var/turf/current = column
	while(current && current.z > destination.z)
		current = get_multiz_shot_step(current, DOWN)
	if(current == destination)
		return column

/// Sight from a rooftop to the column above a lower target, or from the
/// column above the caster to a rooftop. Never trace through a solid deck.
/proc/multiz_ability_sight(turf/start, turf/target, max_range)
	if(!start || !target || !is_on_connected_level(start, target))
		return FALSE
	if(start.z == target.z)
		return line_of_sight(start, target, max_range)
	var/direction = target.z > start.z ? UP : DOWN
	var/turf/column = direction == UP ? start : locate(target.x, target.y, start.z)
	if(direction == DOWN && !line_of_sight(start, column, max_range))
		return FALSE
	while(column.z != target.z)
		column = get_multiz_shot_step(column, direction)
		if(!column || IS_OPAQUE_TURF(column))
			return FALSE
	return direction == UP ? line_of_sight(column, target, max_range) : column == target

/**
 * Returns the turf on the target's z level that a projectile fired from source will start from.
 * Returns source's turf if they are on the same z level, or null if the projectile can't reach the target's z level.
 * Arguments
 * * source - The atom firing the projectile
 * * target - The atom being fired at
 */
/proc/get_multiz_shot_origin(atom/source, atom/target)
	var/turf/source_turf = get_turf(source)
	var/turf/target_turf = get_turf(target)
	if(!source_turf || !target_turf)
		return null
	if(source_turf.z == target_turf.z)
		return source_turf
	if(!(target_turf.z in SSmapping.get_connected_levels(source_turf.z)))
		return null
	var/direction = target_turf.z > source_turf.z ? UP : DOWN
	var/turf/origin = get_multiz_shot_step(source_turf, direction)
	if(!origin && direction == DOWN)
		var/direction_ahead = get_dir(source_turf, target_turf) //get_dir ignores z level
		var/turf/turf_ahead = direction_ahead ? get_step(source_turf, direction_ahead) : null
		if(turf_ahead)
			origin = get_multiz_shot_step(turf_ahead, DOWN)
	while(origin && origin.z != target_turf.z)
		origin = get_multiz_shot_step(origin, direction)
	return origin
