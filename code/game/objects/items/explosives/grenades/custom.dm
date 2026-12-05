//Custom chemical grenades, ported from CM-SS13 (explosive.dm customizable casing + grenades/chem_grenade.dm).
//In CM the customization logic sits on /obj/item/explosive; here it lives on the custom grenade type itself so the stock TGMC explosives are untouched.
//Adaptations: TGMC assembly holder API (master / a_left / a_right), TGMC skills, typepath reagents, explosion and fire from ordnance_volatiles.dm.

//Assembly stages of a casing:
//EMPTY    - nothing inside, can be filled
//UNLOCKED - parts are inside but can still be taken out (attack_self) or added
//LOCKED   - screwed shut, can be armed and thrown; only a screwdriver reopens it
#define ASSEMBLY_EMPTY 0
#define ASSEMBLY_UNLOCKED 1
#define ASSEMBLY_LOCKED 2

/obj/item/explosive/grenade/custom
	name = "custom grenade"
	icon = 'icons/obj/items/ordnance_grenades.dmi'
	icon_state = "grenade_custom"
	worn_icon_state = "grenade"
	desc = "A custom chemical grenade with an M40 casing. This one is made to fit into underslung grenade launchers, but can also be thrown by hand."
	w_class = WEIGHT_CLASS_SMALL
	force = 2
	dangerous = TRUE
	overlay_type = null
	/// Mob that locked/armed the grenade, blamed in the logs when it goes off
	var/creator
	/// The assembly (igniter + sensor) that sets the grenade off
	var/obj/item/assembly_holder/detonator
	/// Beakers/bottles with the reagents, all mixed together at detonation
	var/list/obj/containers = list()
	var/list/allowed_sensors = list(/obj/item/assembly/timer)
	var/list/allowed_containers = list(/obj/item/reagent_containers/glass/beaker, /obj/item/reagent_containers/glass/bottle)
	/// Total capacity (sum of container maximum_volume) the casing can hold
	var/max_container_volume = 120
	var/current_container_volume = 0
	var/assembly_stage = ASSEMBLY_EMPTY
	/// Caps copied into the reagent holder in Initialize: they limit how strong the explosion / fire from this casing can get.
	/// Keys are the var names on /datum/reagents (see ordnance_volatiles.dm)
	var/list/reaction_limits = list("max_ex_power" = 180, "base_ex_falloff" = 80, "max_ex_shards" = 40,
									"max_fire_rad" = 5, "max_fire_int" = 25, "max_fire_dur" = 24,
									"min_fire_rad" = 1, "min_fire_int" = 3, "min_fire_dur" = 3
	)
	/// Whether the casing can be toggled between different falloff modes
	var/has_blast_wave_dampener = TRUE

/obj/item/explosive/grenade/custom/Initialize(mapload)
	. = ..()
	base_icon_state = initial(icon_state)
	create_reagents(1000)
	for(var/limit in reaction_limits)
		reagents.vars[limit] = reaction_limits[limit]
	if(has_blast_wave_dampener)
		verbs += /obj/item/explosive/grenade/custom/proc/toggle_blast_dampener_verb

/obj/item/explosive/grenade/custom/Destroy()
	creator = null
	QDEL_NULL(detonator)
	QDEL_LIST(containers)
	return ..()

/obj/item/explosive/grenade/custom/proc/update_description()
	desc = initial(desc) + "\n Contains [length(containers)] containers[detonator ? " and detonator" : ""]"

/obj/item/explosive/grenade/custom/AltClick(mob/user)
	if(!has_blast_wave_dampener || !user.Adjacent(src) || user.incapacitated())
		return ..()
	toggle_blast_dampener(user)
	return TRUE

/obj/item/explosive/grenade/custom/attack_self(mob/user)
	if(assembly_stage <= ASSEMBLY_UNLOCKED)
		if(detonator)
			detonator.master = null
			user.put_in_hands(detonator)
			detonator = null
			assembly_stage = ASSEMBLY_EMPTY
			icon_state = base_icon_state
		else if(length(containers))
			for(var/obj/B in containers)
				containers -= B
				user.put_in_hands(B)
			current_container_volume = 0
		update_description()
		return
	return ..()

/obj/item/explosive/grenade/custom/update_icon_state()
	. = ..()
	if(active)
		icon_state = base_icon_state + "_active"
		return
	switch(assembly_stage)
		if(ASSEMBLY_UNLOCKED)
			icon_state = detonator ? base_icon_state + "_ass" : base_icon_state
		if(ASSEMBLY_LOCKED)
			icon_state = base_icon_state + "_locked"
		else
			icon_state = base_icon_state

/obj/item/explosive/grenade/custom/attackby(obj/item/W, mob/user, params)
	if(active)
		return
	if(user.skills.getRating(SKILL_ENGINEER) < SKILL_ENGINEER_MASTER)
		to_chat(user, span_warning("You do not know how to tinker with [name]."))
		return
	if(istype(W, /obj/item/assembly_holder) && (!assembly_stage || assembly_stage == ASSEMBLY_UNLOCKED))
		var/obj/item/assembly_holder/det = W
		if(detonator)
			to_chat(user, span_danger("This casing already has a detonator."))
			return
		//the assembly must have an igniter on one side; the other side is a sensor (timer for the stock casings)
		if(!isigniter(det.a_left) && !isigniter(det.a_right))
			to_chat(user, span_danger("Assembly must contain one igniter."))
			return
		//is_type_in_list instead of the exact CM `.type in` check: the lathe prints /unsecured subtypes of the sensors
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

/// Ported from CM: makes this grenade a copy of another one (the demolitions simulator detonates copies)
/obj/item/explosive/grenade/custom/proc/make_copy_of(obj/item/explosive/grenade/custom/other)
	assembly_stage = other.assembly_stage
	falloff_mode = other.falloff_mode
	for(var/obj/item/reagent_containers/glass/other_container in other.containers)
		var/obj/item/reagent_containers/glass/new_container = new other_container.type()
		other_container.reagents.copy_to(new_container, other_container.reagents.total_volume)
		containers += new_container

/// Starts the sensors of the detonator, the igniter fires when they pulse
/obj/item/explosive/grenade/custom/proc/activate_sensors()
	if(!detonator || assembly_stage < ASSEMBLY_LOCKED)
		return
	//the igniter is passive and signalers are armed separately, so only the other part gets started
	for(var/obj/item/assembly/part in list(detonator.a_left, detonator.a_right))
		if(isigniter(part) || istype(part, /obj/item/assembly/signaler))
			continue
		part.activate()

/obj/item/explosive/grenade/custom/activate(mob/user)
	if(active)
		return
	if(assembly_stage < ASSEMBLY_LOCKED)
		return
	if(user?.client)
		log_bomber(user, "primed", src)
	creator = creator || user
	active = TRUE
	playsound(loc, pick(arm_sound), 30, TRUE, SHORT_SOUND_RANGE)
	update_icon()
	activate_sensors()
	notify_ai_hazard()
	return TRUE

/// Called by the assembly holder when the detonator pulses
/obj/item/explosive/grenade/custom/receive_signal()
	prime()

/obj/item/explosive/grenade/custom/prime()
	if(assembly_stage < ASSEMBLY_LOCKED)
		return
	overlays.Cut()
	active = FALSE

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
	var/mob/cause_mob = creator
	if(ismob(cause_mob))
		//the reagent list is only needed for the log, so only build it when there is someone to blame
		var/reagent_list_text = ""
		for(var/obj/item/reagent_containers/glass/G in containers)
			for(var/datum/reagent/R in G.reagents.reagent_list)
				reagent_list_text += " [R.volume] [R.name], "
		reagents.source_mob = WEAKREF(cause_mob)
		log_game("[key_name(cause_mob)] detonated a custom grenade (REAGENTS: [reagent_list_text]) at [AREACOORD(src)]")

	//mix every container into the grenade's own holder; handle_volatiles then reacts / explodes / burns the mixture
	for(var/obj/item/reagent_containers/glass/G in containers)
		G.reagents.trans_to(src, G.reagents.total_volume)
	reagents.handle_volatiles()

	if(!QDELETED(src))
		if(ismob(loc))//drop dat grenade if it goes off in your hand
			var/mob/M = loc
			M.dropItemToGround(src)
		invisibility = INVISIBILITY_MAXIMUM
		QDEL_IN(src, 5 SECONDS) //To make sure all reagents can work correctly before deleting the grenade.

/obj/item/explosive/grenade/custom/proc/toggle_blast_dampener_verb()
	set category = "Weapons"
	set name = "Toggle Blast Wave Dampener"
	set desc = "Enable/Disable the Explosive Blast Wave Dampener."
	set src in usr

	toggle_blast_dampener(usr)

/obj/item/explosive/grenade/custom/proc/toggle_blast_dampener(mob/living/carbon/human/H)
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

/obj/item/explosive/grenade/custom/large
	name = "large custom grenade"
	desc = "A custom chemical grenade with an M15 casing. This casing has a higher explosive capacity than the M40 variant."
	icon_state = "large_grenade_custom"
	allowed_containers = list(/obj/item/reagent_containers/glass)
	max_container_volume = 180
	reaction_limits = list("max_ex_power" = 220, "base_ex_falloff" = 120, "max_ex_shards" = 80,
							"max_fire_rad" = 6, "max_fire_int" = 30, "max_fire_dur" = 32,
							"min_fire_rad" = 1, "min_fire_int" = 3, "min_fire_dur" = 3
	)
	w_class = WEIGHT_CLASS_NORMAL

//Ready made variants. The detonator is a timer + igniter assembly built with the unsecured parts, attach() secures them.
/obj/item/explosive/grenade/custom/proc/make_detonator(timer_seconds = 5)
	var/obj/item/assembly/timer/unsecured/timer = new
	var/obj/item/assembly/igniter/unsecured/igniter = new
	timer.time = timer_seconds
	timer.saved_time = timer_seconds
	var/obj/item/assembly_holder/holder = new(src)
	holder.assemble(timer, igniter)
	holder.master = src
	detonator = holder

/obj/item/explosive/grenade/custom/proc/add_container(obj/item/reagent_containers/glass/container, list/reagent_amounts)
	for(var/reagent_type in reagent_amounts)
		container.reagents.add_reagent(reagent_type, reagent_amounts[reagent_type])
	containers += container

/obj/item/explosive/grenade/custom/metal_foam
	name = "metal-foam grenade"
	desc = "Used for emergency sealing of air breaches."
	assembly_stage = ASSEMBLY_LOCKED
	dangerous = FALSE //TGMC's own flag for "harmless" grenades (CM harmful = FALSE)
	has_blast_wave_dampener = FALSE

/obj/item/explosive/grenade/custom/metal_foam/Initialize(mapload)
	. = ..()
	add_container(new /obj/item/reagent_containers/glass/beaker(src), list(/datum/reagent/aluminum = 30))
	add_container(new /obj/item/reagent_containers/glass/beaker(src), list(/datum/reagent/foaming_agent = 10, /datum/reagent/toxin/acid/polyacid = 10))
	make_detonator()
	update_icon()

/obj/item/explosive/grenade/custom/incendiary
	name = "incendiary grenade"
	desc = "Used for clearing rooms of living things."
	assembly_stage = ASSEMBLY_LOCKED
	has_blast_wave_dampener = FALSE

/obj/item/explosive/grenade/custom/incendiary/Initialize(mapload)
	. = ..()
	add_container(new /obj/item/reagent_containers/glass/beaker(src), list(/datum/reagent/aluminum = 15, /datum/reagent/fuel = 40))
	add_container(new /obj/item/reagent_containers/glass/beaker(src), list(/datum/reagent/toxin/phoron = 15, /datum/reagent/toxin/acid = 15))
	make_detonator()
	update_icon()

/obj/item/explosive/grenade/custom/ied
	name = "improvised explosive device"
	desc = "An improvised chemical explosive grenade. Designed to kill through fragmentation."
	assembly_stage = ASSEMBLY_LOCKED
	has_blast_wave_dampener = FALSE

/obj/item/explosive/grenade/custom/ied/Initialize(mapload)
	. = ..()
	add_container(new /obj/item/reagent_containers/glass/beaker(src), list(/datum/reagent/cyclonite = 40, /datum/reagent/iron = 20))
	add_container(new /obj/item/reagent_containers/glass/beaker(src), list(/datum/reagent/cyclonite = 20, /datum/reagent/anfo = 20, /datum/reagent/iron = 20))
	make_detonator(2)
	update_icon()

/obj/item/explosive/grenade/custom/ied_incendiary
	name = "improvised explosive device (incendiary)"
	desc = "An improvised chemical explosive grenade. Designed to spray incendiary shrapnel across a wide area."
	assembly_stage = ASSEMBLY_LOCKED
	has_blast_wave_dampener = FALSE

/obj/item/explosive/grenade/custom/ied_incendiary/Initialize(mapload)
	. = ..()
	add_container(new /obj/item/reagent_containers/glass/beaker(src), list(/datum/reagent/octogen = 10, /datum/reagent/iron = 50))
	add_container(new /obj/item/reagent_containers/glass/beaker(src), list(/datum/reagent/octogen = 10, /datum/reagent/iron = 10, /datum/reagent/consumable/ethanol = 30, /datum/reagent/toxin/phoron = 10))
	make_detonator(2)
	update_icon()

//Ready made flare / cleaner / teargas variants ported from CM chem_grenade.dm
//Not ported: the faction clash replacement of the teargas by a flashbang
/obj/item/explosive/grenade/custom/flare
	name = "\improper M40-F flare grenade"
	desc = "Chemical flare in a grenade form, designed for compatibility with most standard issue launchers."
	assembly_stage = ASSEMBLY_LOCKED
	has_blast_wave_dampener = FALSE

/obj/item/explosive/grenade/custom/flare/Initialize(mapload)
	. = ..()
	add_container(new /obj/item/reagent_containers/glass/beaker/vial(src), list(/datum/reagent/aluminum = 30))
	add_container(new /obj/item/reagent_containers/glass/beaker/vial(src), list(/datum/reagent/potassium = 30))
	add_container(new /obj/item/reagent_containers/glass/beaker/vial(src), list(/datum/reagent/sulfur = 30))
	make_detonator()
	update_icon()

/obj/item/explosive/grenade/custom/large/flare
	name = "\improper M15-F flare grenade"
	desc = "Chemical flare in a grenade form, expanded variant. The casing is too large to fit most launchers."
	assembly_stage = ASSEMBLY_LOCKED
	has_blast_wave_dampener = FALSE

/obj/item/explosive/grenade/custom/large/flare/Initialize(mapload)
	. = ..()
	add_container(new /obj/item/reagent_containers/glass/beaker(src), list(/datum/reagent/aluminum = 60))
	add_container(new /obj/item/reagent_containers/glass/beaker(src), list(/datum/reagent/potassium = 60))
	add_container(new /obj/item/reagent_containers/glass/beaker(src), list(/datum/reagent/sulfur = 60))
	make_detonator()
	update_icon()

/obj/item/explosive/grenade/custom/cleaner
	name = "cleaner grenade"
	desc = "BLAM!-brand foaming space cleaner. In a special applicator for rapid cleaning of wide areas."
	assembly_stage = ASSEMBLY_LOCKED
	dangerous = FALSE
	has_blast_wave_dampener = FALSE

/obj/item/explosive/grenade/custom/cleaner/Initialize(mapload)
	. = ..()
	add_container(new /obj/item/reagent_containers/glass/beaker(src), list(/datum/reagent/fluorosurfactant = 40))
	add_container(new /obj/item/reagent_containers/glass/beaker(src), list(/datum/reagent/water = 40, /datum/reagent/space_cleaner = 10))
	make_detonator()
	update_icon()

/obj/item/explosive/grenade/custom/teargas
	name = "\improper M66 teargas grenade"
	desc = "Tear gas grenade used for nonlethal riot control. Please wear adequate gas protection."
	assembly_stage = ASSEMBLY_LOCKED
	dangerous = FALSE
	has_blast_wave_dampener = FALSE

/obj/item/explosive/grenade/custom/teargas/Initialize(mapload)
	. = ..()
	add_container(new /obj/item/reagent_containers/glass/beaker(src), list(/datum/reagent/consumable/capsaicin/condensed = 25, /datum/reagent/potassium = 25))
	add_container(new /obj/item/reagent_containers/glass/beaker(src), list(/datum/reagent/phosphorus = 25, /datum/reagent/consumable/sugar = 25))
	make_detonator(4) //~4 second timer
	update_icon()

/obj/item/explosive/grenade/custom/teargas/attack_self(mob/user)
	if(user.skills.getRating(SKILL_POLICE) < SKILL_POLICE_MP)
		to_chat(user, span_warning("You don't seem to know how to use [src]..."))
		return
	return ..()
