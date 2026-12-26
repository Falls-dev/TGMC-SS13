GLOBAL_LIST_EMPTY(fob_sensors)

/obj/machinery/fob/equipment
	anchored = FALSE
	interaction_flags = INTERACT_MACHINE_DEFAULT|INTERACT_POWERLOADER_PICKUP_ALLOWED
	//only deployed equipment draws from the FOB grid.
	var/grid_powered = FALSE
	//can run on a backup generator's limited standby output.
	var/accepts_standby = FALSE

/obj/machinery/fob/equipment/Initialize(mapload)
	. = ..()
	RegisterSignal(SSdcs, COMSIG_GLOB_FOB_POWER, PROC_REF(refresh_grid))
	RegisterSignal(src, COMSIG_MOVABLE_MOVED, PROC_REF(refresh_grid))
	refresh_grid()

/obj/machinery/fob/equipment/proc/refresh_grid()
	SIGNAL_HANDLER
	grid_powered = anchored && !(machine_stat & BROKEN) && isturf(loc) && !isnull(fob_power_source(src, allow_standby = accepts_standby))
	update_icon()

/obj/machinery/fob/equipment/on_critical_change()
	refresh_grid()

/obj/machinery/fob/proc/can_toggle_deployment()
	return !repair_step && isturf(loc) && (anchored || (is_ground_level(z) && !isdropshiparea(get_area(src))))

/// Shared wrench action for deployable equipment and backup generators.
/obj/machinery/fob/proc/toggle_deployment(mob/living/user, obj/item/tool)
	if(repair_step)
		balloon_alert(user, "repair first")
		return FALSE
	if(!can_toggle_deployment())
		balloon_alert(user, "deploy on the ground outside the dropship")
		return FALSE
	var/was_anchored = anchored
	balloon_alert(user, anchored ? "packing up..." : "deploying...")
	if(!tool.use_tool(src, user, 5 SECONDS, volume = 25, user_display = BUSY_ICON_BUILD) || anchored != was_anchored || !can_toggle_deployment())
		return FALSE
	setAnchored(!anchored)
	return TRUE

/obj/machinery/fob/equipment/wrench_act(mob/living/user, obj/item/tool)
	if(toggle_deployment(user, tool))
		refresh_grid()
	return TRUE

/obj/machinery/fob/equipment/illuminator
	name = "UE-92 area illuminator"
	accepts_standby = TRUE
	desc = "A large floodlight powered by the ADS grid. Deploy with a wrench."
	icon = 'icons/obj/machines/fob/illuminator.dmi'
	icon_state = "floodlight_undeployed"
	layer = ABOVE_MOB_LAYER
	light_system = STATIC_LIGHT
	light_power = SQRTWO

/obj/machinery/fob/equipment/illuminator/refresh_grid()
	. = ..()
	set_light(grid_powered ? 18 : 0)

/obj/machinery/fob/equipment/illuminator/update_icon_state()
	. = ..()
	icon_state = anchored ? (grid_powered ? "floodlight" : "floodlight_off") : initial(icon_state)

/obj/machinery/fob/equipment/sensor
	name = "UE-04 grid sensor"
	desc = "A blast-proof sensor that reports visible xenomorphs within seven tiles to ADS rocket platforms. Fold with a wrench."
	icon = 'icons/obj/machines/fob/sensor.dmi'
	icon_state = "sensor"
	anchored = TRUE
	density = FALSE
	max_integrity = 160
	resistance_flags = XENO_DAMAGEABLE

// Rockets can detonate directly on their tracking sensor. Ignore blasts even with armor penetration.
/obj/machinery/fob/equipment/sensor/take_damage(damage_amount, damage_type = BRUTE, damage_flag = null, effects = TRUE, attack_dir, armour_penetration = 0, mob/living/blame_mob)
	if(damage_flag == BOMB)
		return 0
	return ..()

/obj/machinery/fob/equipment/sensor/refresh_grid()
	. = ..()
	if(grid_powered)
		GLOB.fob_sensors |= src
	else
		stop_tracking()

/obj/machinery/fob/equipment/sensor/Destroy()
	stop_tracking()
	return ..()

/obj/machinery/fob/equipment/sensor/proc/stop_tracking()
	if(!(src in GLOB.fob_sensors))
		return
	GLOB.fob_sensors -= src
	for(var/obj/machinery/fob/equipment/platform/launcher AS in GLOB.fob_platforms)
		if(length(launcher.rocket_locks))
			launcher.clear_rocket_locks(untracked_only = TRUE)

/obj/machinery/fob/equipment/sensor/wrench_act(mob/living/user, obj/item/tool)
	fold()
	return TRUE

/obj/machinery/fob/equipment/sensor/attack_generic(mob/user, damage_amount = 0, damage_type = BRUTE, damage_flag = MELEE, effects = TRUE, armor_penetration = 0)
	if(!isxeno(user))
		return ..()
	user.changeNext_move(CLICK_CD_MELEE)
	fold()
	return TRUE

/obj/machinery/fob/equipment/sensor/proc/fold()
	new /obj/item/fob_kit(loc)
	qdel(src)

/obj/item/fob_kit
	name = "folded UE-04 grid sensor"
	desc = "Activate in hand to deploy on the tile in front of you."
	icon = 'icons/obj/machines/fob/sensor.dmi'
	icon_state = "sensor_undeployed"

/obj/item/fob_kit/attack_self(mob/user)
	. = ..()
	var/turf/site = prepare_fob_site(src, user)
	if(site)
		new /obj/machinery/fob/equipment/sensor(site)
		qdel(src)

/obj/item/stack/fob_fence
	name = "folded UE-02 electric fences"
	singular_name = "electric fence"
	desc = "Activate in hand to deploy one fence on the tile in front of you."
	icon = 'icons/obj/machines/fob/electric_fence.dmi'
	icon_state = "fence_stack"
	w_class = WEIGHT_CLASS_NORMAL
	max_amount = 10
	merge_type = /obj/item/stack/fob_fence

// Even one folded fence takes up a medium slot.
/obj/item/stack/fob_fence/update_weight()
	return

/obj/item/stack/fob_fence/full
	amount = 10

/obj/item/stack/fob_fence/attack_self(mob/user)
	. = ..()
	var/turf/site = prepare_fob_site(src, user)
	if(site && use(1))
		new /obj/structure/fence/fob(site)

/proc/can_deploy_fob_kit(turf/site)
	return istype(site, /turf/open) && is_ground_level(site.z) && !isdropshiparea(get_area(site)) && !is_blocked_turf(site) && !(locate(/obj/machinery/fob) in site)

//return the site only if it stayed clear and the user still holds the kit.
/proc/prepare_fob_site(obj/item/kit, mob/user)
	var/turf/site = get_step(user, user.dir)
	if(!can_deploy_fob_kit(site))
		kit.balloon_alert(user, "need clear ground ahead")
		return
	if(!do_after(user, 3 SECONDS, NONE, site, BUSY_ICON_BUILD) || QDELETED(kit) || kit.loc != user || !can_deploy_fob_kit(site))
		return
	return site

/obj/structure/fence/fob
	name = "UE-02 electric fence"
	desc = "An engineer can fold this fence with wirecutters. Insulated gloves are required while the fence is live."
	icon = 'icons/obj/machines/fob/electric_fence.dmi'
	icon_state = "fence0_off"
	chance_to_break = 0
	max_integrity = 300
	soft_armor = list(MELEE = 10, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 50, BIO = 0, FIRE = 0, ACID = 0)
	resistance_flags = UNACIDABLE|XENO_DAMAGEABLE
	/// Live sections shock attackers even when the hit breaks the fence.
	var/electrified = FALSE

/obj/structure/fence/fob/examine(mob/user)
	. = ..()
	. += fob_integrity_description(src)
	if(electrified)
		. += span_warning("The fence is live. Striking it will shock and stagger you.")

/obj/structure/fence/fob/Initialize(mapload)
	. = ..()
	RegisterSignal(SSdcs, COMSIG_GLOB_FOB_POWER, PROC_REF(refresh_grid))
	RegisterSignal(src, COMSIG_MOVABLE_MOVED, PROC_REF(refresh_grid))
	refresh_grid()

/obj/structure/fence/fob/proc/refresh_grid()
	SIGNAL_HANDLER
	electrified = !isnull(fob_power_source(src, allow_standby = TRUE))
	set_smoothed_icon_state(smoothing_junction)

/obj/structure/fence/fob/set_smoothed_icon_state(new_junction)
	//this sheet only has the sixteen cardinal connection masks.
	smoothing_junction = new_junction & (NORTH|SOUTH|EAST|WEST)
	icon_state = "fence[smoothing_junction][electrified ? "" : "_off"]"

/// Fence shocks stagger instead of applying the paralysis from electrocute_act.
/obj/structure/fence/fob/proc/shock(mob/living/carbon/victim)
	if(!istype(victim) || (victim.status_flags & GODMODE))
		return
	var/damage = 25
	var/zone
	if(ishuman(victim))
		var/mob/living/carbon/human/human = victim
		zone = pick(BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND)
		damage *= human.get_siemens_coefficient_organ(human.get_limb(check_zone(zone)))
		if(damage < 1)
			return
	victim.apply_damage(damage, BURN, zone, updating_health = TRUE)
	if(damage > 10)
		victim.Stagger(1 SECONDS)
	playsound(victim, SFX_SPARKS, 25, TRUE, MEDIUM_SOUND_RANGE)
	do_sparks(5, TRUE, victim)
	victim.visible_message(span_warning("[src] shocks [victim]!"), span_danger("[src] shocks you!"))

/obj/structure/fence/fob/Bumped(atom/movable/bumper)
	. = ..()
	if(electrified && isxeno(bumper))
		shock(bumper)

/obj/structure/fence/fob/attack_generic(mob/user, damage_amount = 0, damage_type = BRUTE, damage_flag = MELEE, effects = TRUE, armor_penetration = 0)
	if(electrified && isxeno(user))
		shock(user)
	return ..()

/obj/structure/fence/fob/attackby(obj/item/tool, mob/living/user, params)
	if(!electrified)
		return ..()
	shock(user)
	if(user.a_intent == INTENT_HARM)
		return ..()
	return TRUE

/obj/structure/fence/fob/proc/can_fold(mob/living/user)
	if(user.skills.getRating(SKILL_ENGINEER) < SKILL_ENGINEER_ENGI)
		balloon_alert(user, "requires engineering training")
		return FALSE
	if(electrified)
		var/mob/living/carbon/human/engineer = user
		if(!istype(engineer) || !engineer.gloves || engineer.gloves.siemens_coefficient)
			balloon_alert(user, "live fence requires insulated gloves")
			return FALSE
	return TRUE

/obj/structure/fence/fob/wirecutter_act(mob/living/user, obj/item/tool)
	if(!can_fold(user))
		return TRUE
	if(tool.use_tool(src, user, 5 SECONDS, volume = 25, extra_checks = CALLBACK(src, PROC_REF(can_fold), user), user_display = BUSY_ICON_BUILD))
		deconstruct(TRUE)
	return TRUE

/obj/structure/fence/fob/deconstruct(disassembled = TRUE, mob/living/blame_mob)
	SHOULD_CALL_PARENT(FALSE)
	if(disassembled)
		new /obj/item/stack/fob_fence(loc)
	qdel(src)
