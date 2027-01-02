/// Reusable personal rope. The hook needs a clear vertical run beside a ledge.
/obj/item/climbing_rope
	name = "climbing rope"
	desc = "Hold in your active hand and face a ledge. Use in hand or press Page Up to climb. Face outward and press Page Down to rappel. Reaches two floors."
	icon = 'icons/obj/power.dmi'
	icon_state = "coil"
	color = "#D6AE70"
	worn_icon_list = list(
		slot_l_hand_str = 'icons/mob/inhands/equipment/tools_left.dmi',
		slot_r_hand_str = 'icons/mob/inhands/equipment/tools_right.dmi',
	)
	worn_icon_state = "coil"
	w_class = WEIGHT_CLASS_NORMAL
	equip_slot_flags = ITEM_SLOT_BELT

/// Ascend in the user's column, or step over the lip and descend in the
/// adjacent column. Never skip a solid landing on the way down.
/obj/item/climbing_rope/proc/find_ledge(mob/living/user, direction = UP)
	if(!isturf(user.loc) || user.buckled || length(user.buckled_mobs) || user.anchored || user.incapacitated() || user.lying_angle || user.restrained())
		return
	if(user.get_active_held_item() != src || !user.dextrous)
		return
	var/turf/column = user.loc
	var/facing = user.dir
	if(ISDIAGONALDIR(facing) || !facing)
		return
	if(direction == DOWN)
		var/turf/edge = get_step(column, facing)
		if(!isfloorturf(column) || !isopenspaceturf(edge) || LinkBlocked(column, edge) || !user.check_blocked_turf(edge))
			return
		column = edge
	for(var/level in 1 to 2)
		column = user.can_z_move(direction, column, null, ZMOVE_INCAPACITATED_CHECKS)
		if(!column || !user.check_blocked_turf(column))
			return
		var/turf/ledge = column
		if(direction == UP)
			if(!isopenspaceturf(column))
				return
			ledge = get_step(column, facing)
			if(!isfloorturf(ledge))
				continue
			if(LinkBlocked(column, ledge) || !user.check_blocked_turf(ledge))
				return
		else if(isopenspaceturf(column))
			continue
		if(!isopenturf(ledge) || isgroundlessturf(ledge))
			return
		for(var/mob/living/occupant in ledge)
			if(occupant.density)
				return
		return ledge

/obj/item/climbing_rope/attack_self(mob/living/user)
	return climb(user, UP)

/obj/item/climbing_rope/proc/climb(mob/living/user, direction)
	var/turf/ledge = find_ledge(user, direction)
	if(!ledge)
		balloon_alert(user, "need a clear adjacent ledge")
		return
	var/turf/start = user.loc
	user.visible_message(span_notice("[user] hooks [src] onto the ledge."), span_notice("You hook the line and start [direction == UP ? "climbing" : "rappelling"]."))
	playsound(start, 'sound/effects/rappel.ogg', 40, TRUE)
	if(!do_after(user, 2 SECONDS * abs(ledge.z - start.z), NONE, src, BUSY_ICON_GENERIC))
		return
	if(user.loc != start || find_ledge(user, direction) != ledge)
		balloon_alert(user, "climb blocked")
		return
	user.stop_pulling()
	if(user.looking_holder)
		user.end_look()
	return user.forceMove(ledge)
