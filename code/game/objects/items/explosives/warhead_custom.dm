//Custom rocket warhead, ported from CM-SS13 (warhead.dm /obj/item/explosive/warhead/rocket + explosive.dm customizable casing).
//Same as the other custom casings the logic is written on the type itself. Only a detonator is needed (no sensors), the rocket fires it.
//Adaptations: hit_angle from the rocket turns into the nearest direction for the shrapnel cone.
//Also holds the 80mm mortar warhead; the camera warhead is not ported (the TGMC mortar has its own impact camera).

/obj/item/explosive/warhead
	name = "warhead"
	icon = 'icons/obj/items/ot_warhead.dmi'
	w_class = WEIGHT_CLASS_NORMAL
	var/creator
	var/obj/item/assembly_holder/detonator
	var/list/obj/containers = list()
	var/list/allowed_sensors = list() //We only need a detonator
	var/list/allowed_containers = list(/obj/item/reagent_containers/glass)
	var/max_container_volume = 210
	var/current_container_volume = 0
	var/assembly_stage = ASSEMBLY_EMPTY
	var/list/reaction_limits = list()
	var/has_blast_wave_dampener = TRUE

/obj/item/explosive/warhead/rocket
	name = "84mm rocket warhead"
	desc = "A custom warhead meant for 84mm rocket shells."
	icon_state = "warhead_rocket"
	max_container_volume = 210
	shrapnel_spread = 90
	reaction_limits = list("max_ex_power" = 220, "base_ex_falloff" = 160, "max_ex_shards" = 80,
							"max_fire_rad" = 4, "max_fire_int" = 45, "max_fire_dur" = 48,
							"min_fire_rad" = 2, "min_fire_int" = 4, "min_fire_dur" = 5
	)

/obj/item/explosive/warhead/mortar
	name = "80mm mortar warhead"
	desc = "A custom warhead meant for 80mm mortar shells."
	icon = 'icons/obj/items/ot_warhead_mortar.dmi'
	icon_state = "warhead_mortar"
	max_container_volume = 240
	reaction_limits = list("max_ex_power" = 360, "base_ex_falloff" = 130, "max_ex_shards" = 200,
							"max_fire_rad" = 8, "max_fire_int" = 45, "max_fire_dur" = 48,
							"min_fire_rad" = 3, "min_fire_int" = 5, "min_fire_dur" = 5
	)

/// Warheads hold the chemistry only; the rocket / mortar shell that carries it calls prime() on impact
/obj/item/explosive/warhead/Initialize(mapload)
	. = ..()
	create_reagents(1000)
	for(var/limit in reaction_limits)
		reagents.vars[limit] = reaction_limits[limit]
	if(has_blast_wave_dampener)
		verbs += /obj/item/explosive/warhead/proc/toggle_blast_dampener_verb

/obj/item/explosive/warhead/Destroy()
	creator = null
	QDEL_NULL(detonator)
	QDEL_LIST(containers)
	return ..()

/// Shows the container/detonator count in the description
/obj/item/explosive/warhead/proc/update_description()
	desc = initial(desc) + "\n Contains [length(containers)] containers[detonator ? " and detonator" : ""]"

/obj/item/explosive/warhead/AltClick(mob/user)
	if(!has_blast_wave_dampener || !user.Adjacent(src) || user.incapacitated())
		return ..()
	toggle_blast_dampener(user)
	return TRUE

/// Icon follows the assembly stage
/obj/item/explosive/warhead/update_icon_state()
	var/base = initial(icon_state)
	switch(assembly_stage)
		if(ASSEMBLY_UNLOCKED)
			icon_state = detonator ? "[base]_ass" : base
		if(ASSEMBLY_LOCKED)
			icon_state = "[base]_locked"
		else
			icon_state = base

/// Unlocked: takes the detonator or containers back out
/obj/item/explosive/warhead/attack_self(mob/user)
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

/// Assembling the warhead: igniter detonator, screwdriver locks/unlocks, containers go in while unlocked
/obj/item/explosive/warhead/attackby(obj/item/W, mob/user, params)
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

/// Called by the rocket when it hits: the chemicals go off
/obj/item/explosive/warhead/proc/prime()
	if(assembly_stage < ASSEMBLY_LOCKED)
		return
	var/has_reagents = FALSE
	for(var/obj/item/reagent_containers/glass/G in containers)
		if(G.reagents.total_volume)
			has_reagents = TRUE
			break
	if(!has_reagents)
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
		log_game("[key_name(cause_mob)] detonated a custom warhead (REAGENTS: [reagent_list_text]) at [AREACOORD(src)]")

	for(var/obj/item/reagent_containers/glass/G in containers)
		G.reagents.trans_to(src, G.reagents.total_volume)
	reagents.handle_volatiles()

	if(!QDELETED(src))
		invisibility = INVISIBILITY_MAXIMUM
		QDEL_IN(src, 5 SECONDS) //To make sure all reagents can work correctly before deleting the warhead.

/// Verb wrapper so the blast dampener can be toggled from the Weapons tab
/obj/item/explosive/warhead/proc/toggle_blast_dampener_verb()
	set category = "Weapons"
	set name = "Toggle Blast Wave Dampener"
	set desc = "Enable/Disable the Explosive Blast Wave Dampener."
	set src in usr

	toggle_blast_dampener(usr)

/// Switches the blast falloff between linear (wide) and exponential (limited radius). Needs combat engineer skill
/obj/item/explosive/warhead/proc/toggle_blast_dampener(mob/living/carbon/human/H)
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
