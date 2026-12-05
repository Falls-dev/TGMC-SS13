//Custom chemical plastic explosive, ported from CM-SS13 (plastic.dm /obj/item/explosive/plastic/custom + explosive.dm customizable casing).
//Same as the custom grenade: the customization logic is written on this type, the stock TGMC plastique is untouched.
//Adaptations: planting follows the TGMC plastique (vis_contents, pixel offset), TGMC assembly API, skills, typepath reagents, explosion and fire from ordnance_volatiles.dm.
//Not ported: CM antigrief check and the wall/window/door breaching of the plain plastic (the custom one only does the chemical blast + the extra 60/30 blast like CM).

/obj/item/explosive/plastique/custom
	name = "custom plastic explosive"
	desc = "A custom plastic explosive."
	icon = 'icons/obj/items/ot_plastic.dmi'
	icon_state = "custom_plastic_explosive"
	var/creator
	/// The assembly (igniter + sensor) that sets the charge off
	var/obj/item/assembly_holder/detonator
	var/list/obj/containers = list()
	var/list/allowed_sensors = list(/obj/item/assembly/prox_sensor, /obj/item/assembly/signaler, /obj/item/assembly/timer)
	var/list/allowed_containers = list(/obj/item/reagent_containers/glass/beaker, /obj/item/reagent_containers/glass/bottle)
	var/max_container_volume = 180
	var/current_container_volume = 0
	var/assembly_stage = ASSEMBLY_EMPTY
	var/list/reaction_limits = list("max_ex_power" = 280, "base_ex_falloff" = 120, "max_ex_shards" = 100,
									"max_fire_rad" = 4, "max_fire_int" = 50, "max_fire_dur" = 20,
									"min_fire_rad" = 2, "min_fire_int" = 4, "min_fire_dur" = 5
	)
	var/has_blast_wave_dampener = TRUE

/obj/item/explosive/plastique/custom/Initialize(mapload)
	. = ..()
	create_reagents(1000)
	for(var/limit in reaction_limits)
		reagents.vars[limit] = reaction_limits[limit]
	if(has_blast_wave_dampener)
		verbs += /obj/item/explosive/plastique/custom/proc/toggle_blast_dampener_verb

/obj/item/explosive/plastique/custom/Destroy()
	creator = null
	QDEL_NULL(detonator)
	QDEL_LIST(containers)
	return ..()

/obj/item/explosive/plastique/custom/proc/update_description()
	desc = initial(desc) + "\n Contains [length(containers)] containers[detonator ? " and detonator" : ""]"

/obj/item/explosive/plastique/custom/AltClick(mob/user)
	if(!has_blast_wave_dampener || !user.Adjacent(src) || user.incapacitated())
		return ..()
	toggle_blast_dampener(user)
	return TRUE

/// Icon follows the assembly stage and whether the charge is planted
/obj/item/explosive/plastique/custom/update_icon_state()
	if(armed)
		icon_state = (detonator && (istimer(detonator.a_left) || istimer(detonator.a_right))) ? "custom_plastic_explosive_active" : "custom_plastic_explosive_sensing"
		return
	switch(assembly_stage)
		if(ASSEMBLY_UNLOCKED)
			icon_state = detonator ? "custom_plastic_explosive_ass" : "custom_plastic_explosive"
		if(ASSEMBLY_LOCKED)
			icon_state = "custom_plastic_explosive_locked"
		else
			icon_state = "custom_plastic_explosive"

/// Unlocked: takes the detonator or containers back out. Locked: sets the timer / arms it like the stock plastique
/obj/item/explosive/plastique/custom/attack_self(mob/user)
	if(user.skills.getRating(SKILL_ENGINEER) < SKILL_ENGINEER_METAL)
		to_chat(user, span_warning("You don't seem to know how to use [src]..."))
		return
	if(assembly_stage <= ASSEMBLY_UNLOCKED)
		if(detonator)
			detonator.master = null
			user.put_in_hands(detonator)
			detonator = null
			assembly_stage = ASSEMBLY_EMPTY
		else if(length(containers))
			for(var/obj/B in containers)
				containers -= B
				user.put_in_hands(B)
			current_container_volume = 0
		update_description()
		update_icon()
		return
	//locked: the timer of the detonator is set through the assembly
	if(detonator && (istimer(detonator.a_left) || istimer(detonator.a_right)))
		detonator.attack_self(user)

/// Assembling the charge: detonator, screwdriver locks/unlocks, containers go in while unlocked. Needs master engineer skill like the grenade
/obj/item/explosive/plastique/custom/attackby(obj/item/W, mob/user, params)
	if(armed)
		return ..()
	if(user.skills.getRating(SKILL_ENGINEER) < SKILL_ENGINEER_MASTER)
		to_chat(user, span_warning("You do not know how to tinker with [name]."))
		return
	if(istype(W, /obj/item/assembly_holder) && (!assembly_stage || assembly_stage == ASSEMBLY_UNLOCKED))
		var/obj/item/assembly_holder/det = W
		if(detonator)
			to_chat(user, span_danger("This casing already has a detonator."))
			return
		if(!isigniter(det.a_left) && !isigniter(det.a_right))
			to_chat(user, span_danger("Assembly must contain one igniter."))
			return
		if((!is_type_in_list(det.a_left, allowed_sensors) && !isigniter(det.a_left)) || (!is_type_in_list(det.a_right, allowed_sensors) && !isigniter(det.a_right)))
			to_chat(user, span_danger("Assembly contains a sensor that is incompatible with this type of casing."))
			return
		if(!user.transferItemToLoc(det, src))
			return
		to_chat(user, span_notice("You add [W] to the [name]."))
		playsound(loc, 'sound/items/screwdriver2.ogg', 25, FALSE, 6)
		det.master = src
		detonator = det
		assembly_stage = ASSEMBLY_UNLOCKED
		update_description()
		update_icon()
	else if(W.tool_behaviour == TOOL_SCREWDRIVER)
		if(assembly_stage == ASSEMBLY_UNLOCKED)
			if(length(containers))
				to_chat(user, span_notice("You lock the assembly."))
			else
				to_chat(user, span_notice("You lock the empty assembly."))
			playsound(loc, 'sound/items/screwdriver.ogg', 25, FALSE, 6)
			creator = user
			assembly_stage = ASSEMBLY_LOCKED
		else if(assembly_stage == ASSEMBLY_LOCKED)
			to_chat(user, span_notice("You unlock the assembly."))
			playsound(loc, 'sound/items/screwdriver.ogg', 25, FALSE, 6)
			update_description()
			assembly_stage = ASSEMBLY_UNLOCKED
		update_icon()
	else if(is_type_in_list(W, allowed_containers) && (!assembly_stage || assembly_stage == ASSEMBLY_UNLOCKED))
		if(current_container_volume >= max_container_volume)
			to_chat(user, span_danger("The [name] can not hold more containers."))
			return
		if(!W.reagents.total_volume)
			to_chat(user, span_danger("\The [W] is empty."))
			return
		if(W.reagents.maximum_volume + current_container_volume > max_container_volume)
			to_chat(user, span_danger("\The [W] is too large for [name]."))
			return
		if(user.transferItemToLoc(W, src))
			to_chat(user, span_notice("You add \the [W] to the assembly."))
			containers += W
			current_container_volume += W.reagents.maximum_volume
			assembly_stage = ASSEMBLY_UNLOCKED
			update_description()
	else
		return ..()

/// Starts the sensors of the detonator, the igniter fires when they pulse
/obj/item/explosive/plastique/custom/proc/activate_sensors()
	if(!detonator || assembly_stage < ASSEMBLY_LOCKED)
		return
	if(!isigniter(detonator.a_right) && !issignaler(detonator.a_right))
		detonator.a_right.activate()
	if(!isigniter(detonator.a_left) && !issignaler(detonator.a_left))
		detonator.a_left.activate()

/// Plants the charge on a target (follows the TGMC plastique: vis_contents + pixel offset) and starts the sensors
/obj/item/explosive/plastique/custom/afterattack(atom/target, mob/user, flag)
	if(!flag)
		return FALSE
	if(assembly_stage < ASSEMBLY_LOCKED)
		return FALSE
	if(armed)
		return FALSE
	if(istype(target, /obj/item))
		return FALSE
	if(target.resistance_flags & INDESTRUCTIBLE)
		return FALSE
	if(user.skills.getRating(SKILL_ENGINEER) < SKILL_ENGINEER_METAL)
		to_chat(user, span_warning("You don't seem to know how to use [src]..."))
		return FALSE

	user.visible_message(span_warning("[user] is trying to plant [name] on [target]!"),
	span_warning("You are trying to plant [name] on [target]!"))
	if(ismob(target))
		to_chat(target, span_userdanger("[user] is trying to plant [name] on you!"))

	if(!do_after(user, 5 SECONDS, NONE, target, BUSY_ICON_HOSTILE))
		return

	user.drop_held_item()
	creator = creator || user
	var/user_turf = get_turf(user)
	if(isturf(target) && user_turf != (get_turf(target)))
		forceMove(user_turf)
		var/direction_to_target = get_dir(user_turf, target)
		switch(direction_to_target)
			if(NORTH)
				pixel_y = 32
			if(SOUTH)
				pixel_y = -32
			if(EAST)
				pixel_x = 32
			if(WEST)
				pixel_x = -32
			if(NORTHEAST)
				pixel_x = 32
				pixel_y = 32
			if(NORTHWEST)
				pixel_x = -32
				pixel_y = 32
			if(SOUTHEAST)
				pixel_x = 32
				pixel_y = -32
			if(SOUTHWEST)
				pixel_x = -32
				pixel_y = -32
	else
		forceMove(target)
	armed = TRUE
	plant_target = target
	log_bomber(user, "planted", src, "on [target]", message_admins = TRUE)
	user.visible_message(span_warning("[user] plants [name] on [target]!"),
	span_warning("You plant [name] on [target]!"))
	if(ismovableatom(plant_target))
		var/atom/movable/mover = plant_target
		mover.vis_contents += src
		layer = ABOVE_ALL_MOB_LAYER
	activate_sensors()
	update_icon()

/// A signaller sets it off remotely, the other sensors pulse the igniter
/obj/item/explosive/plastique/custom/receive_signal()
	if(!armed)
		return
	if(issignaler(detonator?.a_right) || issignaler(detonator?.a_left))
		overlays += new /obj/effect/overlay/danger
		addtimer(CALLBACK(src, PROC_REF(prime)), 3 SECONDS)
		return
	prime()

/// Defuses a planted charge with a multitool (same as the stock plastique)
/obj/item/explosive/plastique/custom/multitool_act(mob/living/user, obj/item/I)
	if(!armed)
		return
	if(!do_after(user, 3 SECONDS, NONE, plant_target, BUSY_ICON_FRIENDLY))
		return
	if(!armed)
		return
	if(ismovableatom(plant_target))
		var/atom/movable/T = plant_target
		T.vis_contents -= src
		layer = initial(layer)
	forceMove(get_turf(user))
	pixel_x = 0
	pixel_y = 0
	//the sensors toggle back
	if(detonator)
		if(!isigniter(detonator.a_right) && !issignaler(detonator.a_right))
			detonator.a_right.activate()
		if(!isigniter(detonator.a_left) && !issignaler(detonator.a_left))
			detonator.a_left.activate()
	user.visible_message(span_notice("[user] disarmed [src]."), span_notice("You disarmed [src]."))
	armed = FALSE
	plant_target = null
	update_icon()
	return TRUE

/// Mixes the containers and lets handle_volatiles blow it up; adds the CM extra blast on the planted target
/obj/item/explosive/plastique/custom/proc/prime()
	if(!armed || !detonator)
		return
	overlays.Cut()
	var/turf/target_turf = get_turf(plant_target || src)
	if(ismovableatom(plant_target))
		var/atom/movable/T = plant_target
		T.vis_contents -= src
	forceMove(target_turf)

	var/has_reagents = FALSE
	for(var/obj/item/reagent_containers/glass/G in containers)
		if(G.reagents.total_volume)
			has_reagents = TRUE
			break
	if(!has_reagents)
		update_icon()
		playsound(loc, 'sound/items/screwdriver2.ogg', 25, TRUE)
		return

	playsound(loc, 'sound/effects/bamf.ogg', 50, TRUE)
	var/reagent_list_text = ""
	for(var/obj/item/reagent_containers/glass/G in containers)
		for(var/datum/reagent/R in G.reagents.reagent_list)
			reagent_list_text += " [R.volume] [R.name], "
	var/mob/cause_mob = creator
	if(ismob(cause_mob))
		reagents.source_mob = WEAKREF(cause_mob)
		log_game("[key_name(cause_mob)] detonated a custom plastic explosive (REAGENTS: [reagent_list_text]) at [AREACOORD(src)]")

	for(var/obj/item/reagent_containers/glass/G in containers)
		G.reagents.trans_to(src, G.reagents.total_volume)
	reagents.handle_volatiles()

	if(!QDELETED(src))
		//CM: the charge adds its own small blast on top of the chemicals
		cell_explosion(target_turf, 60, 30, EXPLOSION_FALLOFF_SHAPE_LINEAR)
		qdel(src)

/// Verb wrapper so the blast dampener can be toggled from the Weapons tab
/obj/item/explosive/plastique/custom/proc/toggle_blast_dampener_verb()
	set category = "Weapons"
	set name = "Toggle Blast Wave Dampener"
	set desc = "Enable/Disable the Explosive Blast Wave Dampener."
	set src in usr

	toggle_blast_dampener(usr)

/// Switches the blast falloff between linear (wide) and exponential (limited radius). Needs combat engineer skill
/obj/item/explosive/plastique/custom/proc/toggle_blast_dampener(mob/living/carbon/human/H)
	if(!istype(H))
		to_chat(usr, span_danger("This is beyond your understanding..."))
		return
	if(H.skills.getRating(SKILL_ENGINEER) < SKILL_ENGINEER_ENGI)
		to_chat(usr, span_danger("You have no idea how to use this..."))
		return
	if(falloff_mode == EXPLOSION_FALLOFF_SHAPE_LINEAR)
		falloff_mode = EXPLOSION_FALLOFF_SHAPE_EXPONENTIAL
		to_chat(usr, span_notice("You enable [src]'s blast wave dampener, limiting the blast radius."))
	else
		falloff_mode = EXPLOSION_FALLOFF_SHAPE_LINEAR
		to_chat(usr, span_notice("You disable [src]'s blast wave dampener, restoring the blast radius to full."))
	playsound(loc, 'sound/items/screwdriver2.ogg', 25, FALSE, 6)
