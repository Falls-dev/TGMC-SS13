//Custom chemical mine (M20 casing), ported from CM-SS13 (mine.dm /obj/item/explosive/mine/custom + explosive.dm customizable casing).
//Built on the TGMC mine (tripwire, planting, multitool disarm); the casing logic is written here like on the custom grenade and the custom plastic explosive.
//As in CM only igniters are allowed as the "sensors" (an assembly of two igniters), the tripwire does the triggering.
//Not ported: the wirecutter sensitivity dial (ignore_small_xeno), TGMC has no xeno size classes for it.

/obj/item/explosive/mine/custom
	name = "custom mine"
	desc = "A custom chemical mine built from an M20 casing."
	icon = 'icons/obj/items/ot_mine.dmi'
	icon_state = "m20_custom"
	var/creator
	/// The assembly (igniter + igniter) that sets the mine off
	var/obj/item/assembly_holder/detonator
	var/list/obj/containers = list()
	var/list/allowed_sensors = list()
	var/list/allowed_containers = list(/obj/item/reagent_containers/glass/beaker, /obj/item/reagent_containers/glass/bottle)
	var/max_container_volume = 120
	var/current_container_volume = 0
	var/assembly_stage = ASSEMBLY_EMPTY
	var/list/reaction_limits = list("max_ex_power" = 100, "base_ex_falloff" = 80, "max_ex_shards" = 40,
									"max_fire_rad" = 4, "max_fire_int" = 20, "max_fire_dur" = 18,
									"min_fire_rad" = 2, "min_fire_int" = 3, "min_fire_dur" = 3
	)
	var/has_blast_wave_dampener = TRUE

/obj/item/explosive/mine/custom/Initialize(mapload)
	. = ..()
	create_reagents(1000)
	for(var/limit in reaction_limits)
		reagents.vars[limit] = reaction_limits[limit]
	shrapnel_spread = 60
	use_dir = TRUE
	if(has_blast_wave_dampener)
		verbs += /obj/item/explosive/mine/custom/proc/toggle_blast_dampener_verb

/obj/item/explosive/mine/custom/Destroy()
	creator = null
	QDEL_NULL(detonator)
	QDEL_LIST(containers)
	return ..()

/// Shows the container/detonator count in the description
/obj/item/explosive/mine/custom/proc/update_description()
	desc = initial(desc) + "\n Contains [length(containers)] containers[detonator ? " and detonator" : ""]"

/obj/item/explosive/mine/custom/AltClick(mob/user)
	if(!has_blast_wave_dampener || !user.Adjacent(src) || user.incapacitated())
		return ..()
	toggle_blast_dampener(user)
	return TRUE

/// Icon follows the assembly stage (empty / with parts / locked) and whether the mine is planted
/obj/item/explosive/mine/custom/update_icon_state()
	if(armed)
		icon_state = "m20_custom_active"
		return
	switch(assembly_stage)
		if(ASSEMBLY_UNLOCKED)
			icon_state = detonator ? "m20_custom_ass" : "m20_custom"
		if(ASSEMBLY_LOCKED)
			icon_state = "m20_custom_locked"
		else
			icon_state = "m20_custom"

/// Unlocked: takes the detonator or containers back out. Otherwise plants the mine like the stock one
/obj/item/explosive/mine/custom/attack_self(mob/living/user)
	if(armed)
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
	return ..()

/// Assembling the mine: detonator (igniters only), screwdriver locks/unlocks, containers go in while unlocked. Needs master engineer skill like the grenade
/obj/item/explosive/mine/custom/attackby(obj/item/W, mob/user, params)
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

/// Only a locked casing may be planted
/obj/item/explosive/mine/custom/deploy_mine(mob/living/user, iff_sig)
	if(assembly_stage < ASSEMBLY_LOCKED)
		return
	creator = creator || user
	return ..()

/// The tripwire (or stepping on the mine) fires the igniter: the chemicals go off, the casing stays and can be refilled (CM: disarm after prime)
/obj/item/explosive/mine/custom/trigger_explosion()
	if(triggered)
		return
	triggered = TRUE
	var/has_reagents = FALSE
	for(var/obj/item/reagent_containers/glass/G in containers)
		if(G.reagents.total_volume)
			has_reagents = TRUE
			break
	if(has_reagents)
		playsound(loc, 'sound/effects/bamf.ogg', 50, TRUE)
		var/reagent_list_text = ""
		for(var/obj/item/reagent_containers/glass/G in containers)
			for(var/datum/reagent/R in G.reagents.reagent_list)
				reagent_list_text += " [R.volume] [R.name], "
		var/mob/cause_mob = creator
		if(ismob(cause_mob))
			reagents.source_mob = WEAKREF(cause_mob)
			log_game("[key_name(cause_mob)] detonated a custom mine (REAGENTS: [reagent_list_text]) at [AREACOORD(src)]")
		for(var/obj/item/reagent_containers/glass/G in containers)
			G.reagents.trans_to(src, G.reagents.total_volume)
		reagents.handle_volatiles()
	else
		playsound(loc, 'sound/items/screwdriver2.ogg', 25, TRUE)
	if(QDELETED(src))
		return
	armed = FALSE
	triggered = FALSE
	tripwire_triggered = FALSE
	anchored = FALSE
	QDEL_NULL(tripwire)
	update_icon()

/// Verb wrapper so the blast dampener can be toggled from the Weapons tab
/obj/item/explosive/mine/custom/proc/toggle_blast_dampener_verb()
	set category = "Weapons"
	set name = "Toggle Blast Wave Dampener"
	set desc = "Enable/Disable the Explosive Blast Wave Dampener."
	set src in usr

	toggle_blast_dampener(usr)

/// Switches the blast falloff between linear (wide) and exponential (limited radius). Needs combat engineer skill
/obj/item/explosive/mine/custom/proc/toggle_blast_dampener(mob/living/carbon/human/H)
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
