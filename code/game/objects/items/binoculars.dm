/obj/item/binoculars
	name = "binoculars"
	desc = "A pair of binoculars."
	icon = 'icons/obj/items/binoculars.dmi'
	icon_state = "binoculars"
	worn_icon_list = list(
		slot_l_hand_str = 'icons/mob/inhands/equipment/binoculars_left.dmi',
		slot_r_hand_str = 'icons/mob/inhands/equipment/binoculars_right.dmi',
	)
	atom_flags = CONDUCT
	force = 5
	w_class = WEIGHT_CLASS_SMALL
	throwforce = 5
	throw_range = 15
	throw_speed = 3
	zoom_tile_offset = 11
	zoom_viewsize = 12

/obj/item/binoculars/attack_self(mob/user)
	if(user.interactee && istype(user.interactee, /obj/machinery/deployable))
		to_chat(user, span_warning("You can't use this right now!"))
		return
	if(!zoom && !(user.client.eye == user) && !(user.client.eye == user.loc))
		to_chat(user, span_warning("You're looking through something else right now."))
		return
	zoom(user)

#define MODE_CAS 0
#define MODE_RAILGUN 1
#define MODE_ORBITAL 2
#define MODE_RANGE_FINDER 3

/obj/item/binoculars/tactical
	name = "pair of tactical binoculars"
	desc = "A pair of binoculars, with a laser targeting function."
	icon_state = "range_finders"
	///The cooldown after we use
	var/laser_cooldown = 0
	///Used for setting laser_cooldown on laser_target deletion
	var/cooldown_duration = 20 SECONDS
	///The laser target on which all the shit lands
	var/obj/effect/overlay/temp/laser_target/laser
	///Time for which you initiate the laser target
	var/target_acquisition_delay = 10 SECONDS
	///The mode binoculars start with
	var/mode = MODE_CAS
	///If set to FALSE, you can't toggle the modes
	var/changeable = TRUE
	/// If the user has fired the OB
	var/ob_fired = FALSE
	/// The target turf, used for OBs
	var/turf/current_turf
	///Last stored turf targetted by rangefinders
	var/turf/target_atom
	///Linked mortar for remote targeting.
	var/list/obj/machinery/deployable/mortar/linked_mortars = list()

/obj/item/binoculars/tactical/Initialize(mapload)
	. = ..()
	update_icon()

/obj/item/binoculars/tactical/unique_action(mob/user)
	. = ..()
	toggle_mode(user)
	return TRUE

/obj/item/binoculars/tactical/examine(mob/user)
	. = ..()
	switch(mode)
		if(MODE_CAS)
			. += span_notice("They are currently set to CAS marking mode.")
		if(MODE_RANGE_FINDER)
			. += span_notice("They are currently set to range finding mode.")
		if(MODE_RAILGUN)
			. += span_notice("They are currently set to railgun targeting mode.")
		if(MODE_ORBITAL)
			. += span_notice("They are currently set to orbital bombardment mode.")
	. += span_notice("Use on an artillery piece to link it for remote targeting.")
	if(length(linked_mortars))
		. += span_notice("They are currently linked to [length(linked_mortars)] artillery piece(s).")
		. += span_notice("Targeting all linked pieces simultaneously.")
	else
		. += span_notice("They are not linked to any artillery piece(s).")
	if(ishuman(user))
		. += ""
		. += span_danger("Unique action to toggle mode.")
		. += span_danger("Ctrl + Click when using to target something.")
		. += span_danger("Shift + Click to get coordinates.")
		if(changeable && mode == MODE_ORBITAL) // we don't want the range-finders to have this message, so it doesn't confuse anyone
			. += span_danger("Ctrl + Shift + Click to fire OB when lasing in OB mode.")

/obj/item/binoculars/tactical/Destroy()
	if(laser)
		QDEL_NULL(laser)
	return ..()

/obj/item/binoculars/tactical/InterceptClickOn(mob/user, params, atom/object)
	var/list/pa = params2list(params)
	if(!pa.Find("ctrl") && !pa.Find("shift"))
		return FALSE
	object = get_turf_on_clickcatcher(object, user, params, TRUE)
	if(!object)
		return FALSE
	if(!pa.Find("ctrl") && pa.Find("shift"))
		acquire_coordinates(object, user)
		return TRUE

	if(pa.Find("ctrl") && !pa.Find("shift"))
		acquire_target(object, user)
		return TRUE

	if(pa.Find("ctrl") && pa.Find("shift"))
		try_fire_ob(object, user)
		return TRUE
	return FALSE

/obj/item/binoculars/tactical/onzoom(mob/living/user)
	. = ..()
	user.reset_perspective(src)
	user.update_sight()
	user.client.click_intercept = src

/obj/item/binoculars/tactical/on_unzoomed(mob/living/user)
	. = ..()

	QDEL_NULL(laser)

	if(!user?.client)
		return

	user.client.click_intercept = null
	user.reset_perspective(user)
	user.update_sight()

/obj/item/binoculars/tactical/update_remote_sight(mob/living/user)
	user.lighting_cutoff = LIGHTING_CUTOFF_HIGH
	user.sync_lighting_plane_cutoff()
	return TRUE

/obj/item/binoculars/tactical/update_overlays()
	. = ..()
	switch(mode)
		if(MODE_CAS)
			. += "binoculars_cas"
		if(MODE_RANGE_FINDER)
			. += "binoculars_range"
		if(MODE_RAILGUN)
			. += "binoculars_railgun"
		if(MODE_ORBITAL)
			. += "binoculars_orbital"

/obj/item/binoculars/tactical/verb/toggle_mode(mob/user)
	set category = "IC.Object"
	set name = "Toggle Laser Mode"
	if(!user && isliving(loc))
		user = loc
	if(laser)
		to_chat(user, span_warning("You can't switch mode while targeting"))
		return
	if(!changeable)
		to_chat(user, span_warning("These binoculars only have one mode."))
		return
	mode += 1
	if(mode > MODE_RANGE_FINDER)
		mode = MODE_CAS
	switch(mode)
		if(MODE_CAS)
			to_chat(user, span_notice("You switch [src] to CAS marking mode."))
		if(MODE_RAILGUN)
			to_chat(user, span_notice("You switch [src] to railgun targeting mode."))
		if(MODE_ORBITAL)
			to_chat(user, span_notice("You switch [src] to orbital bombardment targeting mode."))
		if(MODE_RANGE_FINDER)
			to_chat(user, span_notice("You switch [src] to range finding mode."))
	update_icon()
	playsound(user, 'sound/items/binoculars.ogg', 15, 1, SUPPRESSED_SOUND_RANGE)

/obj/item/binoculars/proc/acquire_coordinates(atom/target, mob/living/carbon/human/user)
	var/turf/target_turf = get_turf(target)
	if(!target_turf || (target_turf.z != user.z && !can_see_target(target, user)))
		return
	to_chat(user, span_notice("COORDINATES: LONGITUDE [target_turf.x]. LATITUDE [target_turf.y]. Z: [target_turf.z]."))
	playsound(src, 'sound/effects/binoctarget.ogg', 35, FALSE, SHORT_SOUND_RANGE)

/obj/item/binoculars/tactical/proc/acquire_target(atom/target, mob/living/carbon/human/user)
	set waitfor = 0
	if(user.do_actions)
		balloon_alert_to_viewers("Busy")
		return
	if(laser)
		to_chat(user, span_warning("You're already targeting something."))
		return

	if(world.time < laser_cooldown)
		to_chat(user, span_warning("[src]'s laser battery is recharging."))
		return

	var/turf/TU = get_turf(target)
	var/zoom_screen_size = zoom_tile_offset + zoom_viewsize + 1
	if(!TU || max(abs(TU.x - user.x), abs(TU.y - user.y)) > zoom_screen_size)
		to_chat(user, span_warning("You can't focus properly through \the [src] while looking through something else."))
		return

	if(!user.mind)
		return
	var/datum/squad/S = user.assigned_squad
	var/laz_name = "[user.get_paygrade()] [user.name][S ? " ([S.name])" : null]"
	var/area/targ_area = get_area(target)
	if(!istype(TU))
		return
	var/is_outside = FALSE
	if(is_ground_level(TU.z) && (targ_area.ceiling <= CEILING_OBSTRUCTED))
		is_outside = TRUE
	if(!is_outside)
		to_chat(user, span_warning("DEPTH WARNING: Target too deep for ordnance."))
		return
	if(!can_see_target(target, user))
		balloon_alert_to_viewers("No clear view")
		return
	playsound(src, 'sound/effects/nightvision.ogg', 35, FALSE, SHORT_SOUND_RANGE)
	if(mode != MODE_RANGE_FINDER)
		to_chat(user, span_notice("INITIATING LASER TARGETING. Stand still."))
		if(!do_after(user, max(1.5 SECONDS, target_acquisition_delay - (2.5 SECONDS * user.skills.getRating(SKILL_LEADERSHIP))), NONE, TU, BUSY_ICON_GENERIC, extra_checks = CALLBACK(src, PROC_REF(can_see_target), target, user)) || world.time < laser_cooldown || laser)
			return
	if(targ_area.area_flags & OB_CAS_IMMUNE)
		to_chat(user, span_warning("Our payload won't reach this target!"))
		return
	switch(mode)
		if(MODE_CAS)
			to_chat(user, span_notice("TARGET ACQUIRED. LASER TARGETING IS ONLINE. DON'T MOVE."))
			log_game("[key_name(user)] has begun lasing a CAS mission at [AREACOORD(TU)].")
			var/obj/effect/overlay/temp/laser_target/cas/CS = new (TU, 0, laz_name, S)
			laser = CS
			playsound(src, 'sound/effects/binoctarget.ogg', 35, FALSE, SHORT_SOUND_RANGE)
			while(laser)
				if(!do_after(user, 5 SECONDS, NONE, laser, BUSY_ICON_GENERIC, extra_checks = CALLBACK(src, PROC_REF(can_see_target), target, user)))
					QDEL_NULL(laser)
					break
		if(MODE_RANGE_FINDER)
			if(!length(linked_mortars))
				to_chat(user, span_notice("No linked artillery found."))
				return
			target_atom = TU
			var/linked_count = 0
			playsound(src, 'sound/effects/binoctarget.ogg', 35, FALSE, SHORT_SOUND_RANGE)
			for(var/obj/machinery/deployable/mortar/mortar AS in linked_mortars.Copy())
				if(QDELETED(mortar))
					linked_mortars -= mortar
					continue
				if(mortar.recieve_target(TU, user))
					linked_count++
			to_chat(user, span_notice("COORDINATES SENT TO [linked_count] LINKED ARTILLERY: LONGITUDE [TU.x]. LATITUDE [TU.y]. Z: [TU.z]."))
			log_game("[key_name(user)] has lased a mortar mission at [AREACOORD(TU)] to [linked_count] artillery piece(s).")
			return
		if(MODE_RAILGUN)
			if(SSticker?.mode?.round_type_flags & MODE_DISALLOW_RAILGUN)
				to_chat(user, span_notice("ERROR. NO LINKED RAILGUN DETECTED. UNABLE TO FIRE."))
				return
			to_chat(user, span_notice("ACQUIRING TARGET. RAILGUN TRIANGULATING. DON'T MOVE."))
			if((GLOB.rail_gun?.last_firing + COOLDOWN_RAILGUN_FIRE) > world.time)
				to_chat(user, "[icon2html(src, user)] [span_warning("The Rail Gun hasn't cooled down yet!")]")
			else if(!targ_area)
				to_chat(user, "[icon2html(src, user)] [span_warning("No target detected!")]")
			else
				var/obj/effect/overlay/temp/laser_target/RGL = new (TU, 0, laz_name, S)
				laser = RGL
				playsound(src, 'sound/effects/binoctarget.ogg', 35, FALSE, SHORT_SOUND_RANGE)
				if(!do_after(user, 2 SECONDS, NONE, user, BUSY_ICON_GENERIC, extra_checks = CALLBACK(src, PROC_REF(can_see_target), target, user)))
					QDEL_NULL(laser)
					return
				to_chat(user, span_notice("TARGET ACQUIRED. RAILGUN IS FIRING. DON'T MOVE."))
				log_game("[key_name(user)] has lased a railgun mission at [AREACOORD(TU)].")
				while(laser)
					GLOB.rail_gun?.fire_rail_gun(TU,user)
					if(!do_after(user, 3 SECONDS, NONE, laser, BUSY_ICON_GENERIC, extra_checks = CALLBACK(src, PROC_REF(can_see_target), target, user)))
						QDEL_NULL(laser)
						break
		if(MODE_ORBITAL)
			to_chat(user, span_notice("ACQUIRING TARGET. ORBITAL CANNON TRIANGULATING. DON'T MOVE."))
			log_game("[key_name(user)] has begun to laze an Orbital Bombardment mission at [AREACOORD(TU)].")
			if(!targ_area)
				to_chat(user, "[icon2html(src, user)] [span_warning("No target detected!")]")
			else
				var/obj/effect/overlay/temp/laser_target/ob/OBL = new (TU, 0, laz_name, S)
				laser = OBL
				playsound(src, 'sound/effects/binoctarget.ogg', 35, FALSE, SHORT_SOUND_RANGE)
				if(!do_after(user, 15 SECONDS, NONE, user, BUSY_ICON_GENERIC, extra_checks = CALLBACK(src, PROC_REF(can_see_target), target, user)))
					QDEL_NULL(laser)
					return
				to_chat(user, span_notice("TARGET ACQUIRED. ORBITAL CANNON IS READY TO FIRE."))
				// Wait for that ALT click to fire
				current_turf = TU
				ob_fired = FALSE // Reset the fired state
				while(laser && !ob_fired)
					if(!do_after(user, 5 SECONDS, NONE, laser, BUSY_ICON_GENERIC, extra_checks = CALLBACK(src, PROC_REF(can_see_target), target, user)))
						QDEL_NULL(laser)
						break
				current_turf = null

///Checks if we can draw LOS to the target
/obj/item/binoculars/proc/can_see_target(atom/target, mob/living/user)
	if(QDELETED(target))
		return FALSE
	if(target.z != user.z)
		return multiz_ability_sight(get_turf(user), get_turf(target), zoom_tile_offset + zoom_viewsize + 1)
	if(!(user in viewers(zoom_tile_offset + zoom_viewsize + 1, target)))
		return FALSE
	return TRUE

/obj/item/binoculars/tactical/proc/try_fire_ob(atom/target, mob/living/carbon/human/user)
	if(mode != MODE_ORBITAL)
		return
	if(!laser || !current_turf || (target != laser && get_turf(target) != current_turf))
		return // Gotta click on a laser target
	ob_fired = TRUE
	var/x_offset = rand(-2,2) //Little bit of randomness.
	var/y_offset = rand(-2,2)
	var/turf/target_turf = locate(current_turf.x + x_offset,current_turf.y + y_offset,current_turf.z)
	GLOB.orbital_cannon?.fire_ob_cannon(target_turf, user)
	var/warhead_type = GLOB.orbital_cannon.tray.warhead.name
	for(var/mob/living/silicon/ai/AI AS in GLOB.ai_list)
		to_chat(AI, span_warning("NOTICE - Orbital bombardment triggered by ground operator. Warhead type: [warhead_type]. Target: [AREACOORD_NO_Z(current_turf)]"))
		playsound(AI,'sound/machines/triple_beep.ogg', 25, TRUE, LOUD_SOUND_RANGE)
	to_chat(user, span_notice("FIRING REQUEST RECIEVED. CLEAR TARGET AREA"))
	log_attack("[key_name(user)] fired a [warhead_type] in [AREACOORD(current_turf)].")
	message_admins("[ADMIN_TPMONTY(user)] fired a [warhead_type] in [ADMIN_VERBOSEJMP(current_turf)].")
	QDEL_NULL(laser)

///Sets or unsets the binocs linked mortar.
/obj/item/binoculars/tactical/proc/set_mortar(obj/machinery/deployable/mortar/mortar)
	if(mortar in linked_mortars)
		UnregisterSignal(mortar, COMSIG_QDELETING)
		linked_mortars -= mortar
		LAZYREMOVE(mortar.linked_struct_binoculars, src)
		return FALSE
	linked_mortars += mortar
	LAZYADD(mortar.linked_struct_binoculars, src)
	RegisterSignal(mortar, COMSIG_QDELETING, PROC_REF(clean_refs))
	return TRUE

///Proc called when linked_mortar is deleted.
/obj/item/binoculars/tactical/proc/clean_refs(datum/source)
	SIGNAL_HANDLER
	say("NOTICE: Connection lost with linked artillery.")
	linked_mortars -= source

/obj/item/binoculars/tactical/scout
	name = "scout tactical binoculars"
	desc = "A modified version of tactical binoculars with an advanced laser targeting function."
	cooldown_duration = 8 SECONDS
	target_acquisition_delay = 3 SECONDS

//For events
/obj/item/binoculars/tactical/range
	name = "range-finder"
	desc = "A pair of binoculars designed to find coordinates, and aim linked artillery pieces."
	changeable = FALSE
	mode = MODE_RANGE_FINDER

#undef MODE_CAS
#undef MODE_RANGE_FINDER
#undef MODE_RAILGUN
#undef MODE_ORBITAL
