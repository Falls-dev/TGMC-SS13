/// Reusable personal rope. The hook needs a clear vertical run beside a roof.
/obj/item/climbing_rope
	name = "climbing rope"
	desc = "A coiled climbing line with a folding hook. Stand beside a building, face the wall and use the rope in hand to climb up to two floors."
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

/obj/item/climbing_rope/proc/find_ledge(mob/living/user)
	if(!isturf(user.loc) || user.buckled || length(user.buckled_mobs) || user.anchored || user.incapacitated() || user.lying_angle || user.restrained())
		return
	if(user.get_active_held_item() != src || !user.dextrous || ISDIAGONALDIR(user.dir))
		return
	var/turf/column = user.loc
	for(var/level in 1 to 2)
		column = user.can_z_move(UP, column, null, ZMOVE_INCAPACITATED_CHECKS)
		if(!column || !isopenspaceturf(column) || !user.check_blocked_turf(column))
			return
		var/turf/ledge = get_step(column, user.dir)
		if(!istype(ledge, /turf/open/floor/roof))
			continue
		if(LinkBlocked(column, ledge))
			return
		for(var/mob/living/occupant in ledge)
			if(occupant.density)
				return
		return ledge

/obj/item/climbing_rope/attack_self(mob/living/user)
	var/turf/ledge = find_ledge(user)
	if(!ledge)
		balloon_alert(user, "face a clear roof edge")
		return
	var/turf/start = user.loc
	user.visible_message(span_notice("[user] hooks [src] onto the roof edge."), span_notice("You hook the line and start climbing."))
	playsound(start, 'sound/effects/rappel.ogg', 40, TRUE)
	if(!do_after(user, 2 SECONDS * (ledge.z - start.z), NONE, src, BUSY_ICON_GENERIC))
		return
	if(user.loc != start || find_ledge(user) != ledge)
		balloon_alert(user, "climb blocked")
		return
	user.stop_pulling()
	if(user.looking_holder)
		user.end_look()
	user.forceMove(ledge)
