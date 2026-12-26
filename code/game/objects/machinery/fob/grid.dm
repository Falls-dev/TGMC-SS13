GLOBAL_LIST_EMPTY(fob_sources)
/// Last reports from destroyed generators by level. Never retain the deleted machines.
GLOBAL_LIST_EMPTY(fob_generator_losses)

/// Prefer full output over standby, even when the transformer is on stored power.
/proc/fob_power_source(atom/consumer, include_starting = FALSE, allow_standby = FALSE)
	var/obj/machinery/fob/source/reserve
	var/obj/machinery/fob/source/standby_source
	var/obj/machinery/fob/source/starting
	for(var/obj/machinery/fob/source/supply AS in GLOB.fob_sources)
		if(!supply.covers(consumer))
			continue
		if(!supply.online)
			if(include_starting && supply.startup_timer)
				starting = supply
			continue
		if(supply.standby)
			if(allow_standby)
				standby_source = supply
			continue
		if(!supply.shutdown_timer)
			return supply
		reserve = supply
	if(reserve)
		return reserve
	return standby_source ? standby_source : starting

/obj/machinery/fob
	use_power = NO_POWER_USE
	resistance_flags = XENO_DAMAGEABLE|UNACIDABLE|PLASMACUTTER_IMMUNE
	obj_flags = CAN_BE_HIT
	max_integrity = 250
	density = TRUE

//machinery normally has a random chance to deconstruct outright on explosion.
/obj/machinery/fob/ex_act(severity, direction)
	take_damage(severity, BRUTE, BOMB, FALSE, direction)

/obj/machinery/fob/source
	/// Circular coverage in tiles. Zero supplies the entire level.
	var/power_radius = 0
	/// Maximum timed output, used for the terminal's remaining power gauge.
	var/reserve_capacity
	//true while supplying power, including stored power after sabotage.
	var/online = FALSE
	// Limits output to floodlights, electric fences and service terminals.
	var/standby = FALSE
	//stoppable timer for the startup delay.
	var/startup_timer
	//stoppable timer for exhaustion of stored power.
	var/shutdown_timer

/obj/machinery/fob/source/proc/covers(atom/consumer)
	if(z != consumer.z || !isturf(loc))
		return FALSE
	return !power_radius || get_dist_euclidean_square(src, consumer) <= power_radius ** 2

/obj/machinery/fob/source/Initialize(mapload)
	. = ..()
	GLOB.fob_sources += src
	if(online)
		SEND_GLOBAL_SIGNAL(COMSIG_GLOB_FOB_POWER)
	update_icon()

/obj/machinery/fob/source/Destroy()
	GLOB.fob_sources -= src
	if(online)
		SEND_GLOBAL_SIGNAL(COMSIG_GLOB_FOB_POWER)
	return ..()

/obj/machinery/fob/source/proc/announce_status(message)
	minor_announce(message, "ADS power grid")
	for(var/mob/living/carbon/xenomorph/xeno AS in GLOB.alive_xeno_list)
		if(xeno.z == z)
			to_chat(xeno, span_xenowarning(message))

/obj/machinery/fob/source/proc/begin_startup()
	startup_timer = addtimer(CALLBACK(src, PROC_REF(turn_on)), 30 SECONDS, TIMER_STOPPABLE)
	update_icon()
	announce_status("[name] starting up. Power available in 30 seconds.")

/obj/machinery/fob/source/proc/turn_on()
	startup_timer = null
	if(shutdown_timer)
		deltimer(shutdown_timer)
		shutdown_timer = null
	online = TRUE
	update_icon()
	SEND_GLOBAL_SIGNAL(COMSIG_GLOB_FOB_POWER)
	announce_status(standby ? "[name] on standby. Floodlights, fences and terminals powered." : "[name] online.")

/obj/machinery/fob/source/proc/turn_off()
	shutdown_timer = null
	online = FALSE
	update_icon()
	SEND_GLOBAL_SIGNAL(COMSIG_GLOB_FOB_POWER)
	announce_status("[name] offline.")

/obj/machinery/fob/source/transformer
	name = "HVT-7T high voltage transformer"
	reserve_capacity = 5 MINUTES
	desc = "An independent power source for ADS equipment. A trained engineer can restore it with a welder."
	icon = 'icons/obj/machines/fob/transformer.dmi'
	icon_state = "transformer"
	bound_width = 64
	bound_height = 64
	resistance_flags = RESIST_ALL
	obj_flags = NONE
	//used to cap stored power at the time spent running.
	var/active_since

/obj/machinery/fob/source/transformer/active
	online = TRUE

/obj/machinery/fob/source/transformer/Initialize(mapload)
	. = ..()
	if(online)
		active_since = world.time

/obj/machinery/fob/source/transformer/update_overlays()
	. = ..()
	if(startup_timer || (online && !shutdown_timer))
		. += "marine-captured"
	if(online && !shutdown_timer)
		. += "on-overlay"

/obj/machinery/fob/source/transformer/welder_act(mob/living/user, obj/item/tool)
	if(startup_timer || !isnull(active_since))
		return TRUE
	if(user.skills.getRating(SKILL_ENGINEER) < SKILL_ENGINEER_ENGI)
		balloon_alert(user, "requires engineering training")
		return TRUE
	if(!tool.tool_start_check(user, 1))
		return TRUE
	balloon_alert(user, "repairing transformer...")
	if(tool.use_tool(src, user, 20 SECONDS, 1, 25, user_display = BUSY_ICON_BUILD) && !startup_timer && isnull(active_since))
		begin_startup()
	return TRUE

/obj/machinery/fob/source/transformer/turn_on()
	active_since = world.time
	return ..()

/obj/machinery/fob/source/transformer/attack_alien(mob/living/carbon/xenomorph/xeno, damage_amount = xeno.xeno_caste.melee_damage, damage_type = BRUTE, damage_flag = MELEE, effects = TRUE, armor_penetration = xeno.xeno_caste.melee_ap, isrightclick = FALSE)
	if((isnull(active_since) && !startup_timer) || (xeno.status_flags & INCORPOREAL))
		return
	if(xeno.mob_size < MOB_SIZE_BIG)
		balloon_alert(xeno, "too small to damage the transformer")
		return
	balloon_alert(xeno, "tearing apart the transformer...")
	if(!do_after(xeno, 20 SECONDS, NONE, src, BUSY_ICON_DANGER, BUSY_ICON_HOSTILE))
		return
	if(startup_timer)
		deltimer(startup_timer)
		startup_timer = null
		update_icon()
		announce_status("Transformer startup interrupted.")
		return
	if(isnull(active_since))
		return
	var/reserve_time = min(world.time - active_since, reserve_capacity)
	active_since = null
	if(!reserve_time)
		turn_off()
		return
	shutdown_timer = addtimer(CALLBACK(src, PROC_REF(turn_off)), reserve_time, TIMER_STOPPABLE)
	update_icon()
	announce_status("Transformer damaged. Stored power remaining: [DisplayTimeText(reserve_time)].")

/obj/machinery/fob/source/backup
	name = "UE-11 backup generator"
	max_integrity = 500
	critical_particles = /particles/fob_sparks
	power_radius = 45
	reserve_capacity = 10 MINUTES
	desc = "Deploy with a wrench before starting. Shut down and wrench again to pack up. Standby powers floodlights, fences and terminals indefinitely. After 10 minutes at full power, the generator switches to standby for a 5-minute cooldown. Critical damage restarts the cooldown. Repairing a deployed generator restores standby."
	icon = 'icons/obj/machines/fob/backup_generator.dmi'
	icon_state = "backup_generator"
	anchored = FALSE
	interaction_flags = INTERACT_MACHINE_DEFAULT|INTERACT_POWERLOADER_PICKUP_ALLOWED
	/// Full output stays locked across critical damage and repairs.
	COOLDOWN_DECLARE(full_power_cooldown)
	var/serial_number
	/// Keep loose generators pinned during critical repairs without deploying them.
	var/anchored_before_damage
	/// Hive receiving psychic points while the critical generator is infested.
	var/corrupted

/obj/machinery/fob/source/backup/Initialize(mapload)
	var/static/next_serial = 0
	serial_number = ++next_serial
	. = ..()
	RegisterSignal(src, COMSIG_MOVABLE_MOVED, PROC_REF(on_generator_move))

/obj/machinery/fob/source/backup/deconstruct(disassembled = TRUE, mob/living/blame_mob)
	if(!disassembled && isturf(loc))
		var/list/report = terminal_report()
		report["status"] = "Destroyed"
		report["mode"] = null
		report["timer"] = null
		report["cooldown"] = null
		report["integrity"] = 0
		LAZYADDASSOC(GLOB.fob_generator_losses, "[z]", report)
	return ..()

/obj/machinery/fob/source/backup/on_critical_change()
	if(repair_step)
		anchored_before_damage = anchored
		setAnchored(TRUE)
		if(startup_timer)
			deltimer(startup_timer)
			startup_timer = null
		if(shutdown_timer)
			deltimer(shutdown_timer)
			shutdown_timer = null
		begin_cooling()
	else
		setAnchored(anchored_before_damage)
		if(anchored)
			standby = TRUE
			turn_on()
	update_icon()

/obj/machinery/fob/source/backup/proc/terminal_report()
	var/status = "Offline"
	var/mode
	var/timer
	var/cooldown = COOLDOWN_TIMELEFT(src, full_power_cooldown)
	if(repair_step)
		status = corrupted ? "Corrupted" : "Critical"
	else if(startup_timer || online)
		status = online ? "Online" : "Starting"
		mode = standby ? "Standby" : "Full"
		timer = startup_timer ? startup_timer : shutdown_timer
	return list(
		"id" = serial_number,
		"location" = "[get_area_name(src)] ([x], [y])",
		"status" = status,
		"mode" = mode,
		"repair" = repair_step ? repair_hint() : null,
		"timer" = timer ? gameTimestamp("mm:ss", timeleft(timer)) : null,
		"cooldown" = cooldown ? gameTimestamp("mm:ss", cooldown) : null,
		"integrity" = obj_integrity,
		"maxIntegrity" = max_integrity,
	)

/obj/machinery/fob/source/backup/proc/on_generator_move()
	SIGNAL_HANDLER
	if(online)
		SEND_GLOBAL_SIGNAL(COMSIG_GLOB_FOB_POWER)

/obj/machinery/fob/source/backup/examine(mob/user)
	. = ..()
	. += "Power radius: [power_radius] tiles. Warning, active generator may allure hostile entities."
	. += generator_status()

/obj/machinery/fob/source/backup/proc/generator_status()
	if(corrupted)
		return "Corrupted. The hive is drawing psychic energy from the generator."
	if(repair_step)
		return "Offline until repaired."
	if(!COOLDOWN_FINISHED(src, full_power_cooldown))
		return "[online ? "Standby" : "Offline"]. Full power available in [DisplayTimeText(COOLDOWN_TIMELEFT(src, full_power_cooldown))]."
	if(!anchored)
		return "Packed. Deploy with a wrench."
	if(startup_timer)
		return "Starting in [standby ? "standby" : "full"] mode in [DisplayTimeText(timeleft(startup_timer))]."
	if(shutdown_timer)
		return "Full power. Switching to standby in [DisplayTimeText(timeleft(shutdown_timer))]."
	return online ? "Standby: floodlights, fences and terminals only." : "Deployed and offline."

/obj/machinery/fob/source/backup/can_toggle_deployment()
	return !online && !startup_timer && COOLDOWN_FINISHED(src, full_power_cooldown) && ..()

/obj/machinery/fob/source/backup/wrench_act(mob/living/user, obj/item/tool)
	if(online || startup_timer || !COOLDOWN_FINISHED(src, full_power_cooldown))
		balloon_alert(user, !COOLDOWN_FINISHED(src, full_power_cooldown) ? "still cooling" : "shut down first")
		return TRUE
	toggle_deployment(user, tool)
	return TRUE

/obj/machinery/fob/source/backup/attack_hand(mob/living/user)
	if(!isturf(loc))
		return
	if(repair_step)
		to_chat(user, span_warning(repair_hint()))
		return
	if(!anchored)
		balloon_alert(user, "deploy with a wrench")
		return
	if(startup_timer || shutdown_timer || !COOLDOWN_FINISHED(src, full_power_cooldown))
		to_chat(user, span_notice(generator_status()))
		return
	var/was_online = online
	var/list/options = list(online ? "Off" : "Standby", "Full", "Cancel")
	var/choice = tgui_alert(user, "[desc] Power radius: [power_radius] tiles.", name, options)
	if(!choice || choice == "Cancel" || !user.Adjacent(src) || !anchored)
		return
	if(choice != "Off" && fob_power_source(src, TRUE, allow_standby = !was_online))
		balloon_alert(user, "grid powered or starting up")
		return
	if(!do_after(user, 10 SECONDS, NONE, src, BUSY_ICON_BUILD))
		return
	if(repair_step || !anchored || !isturf(loc) || was_online != online || startup_timer || shutdown_timer || !COOLDOWN_FINISHED(src, full_power_cooldown))
		return
	if(choice == "Off")
		standby = FALSE
		turn_off()
		return
	if(fob_power_source(src, TRUE, allow_standby = !was_online))
		balloon_alert(user, "grid powered or starting up")
		return
	standby = choice == "Standby"
	if(online)
		turn_on()
		return
	begin_startup()

/obj/machinery/fob/source/backup/turn_on()
	if(repair_step || !anchored)
		return
	if(!COOLDOWN_FINISHED(src, full_power_cooldown))
		standby = TRUE
	if(!online)
		SSminimaps.add_marker(src, MINIMAP_FLAG_MARINE|MINIMAP_FLAG_XENO, image('icons/UI_icons/map_blips.dmi', null, "generator_on", MINIMAP_LABELS_LAYER))
	. = ..()
	if(!standby)
		shutdown_timer = addtimer(CALLBACK(src, PROC_REF(begin_cooling)), reserve_capacity, TIMER_STOPPABLE)

/obj/machinery/fob/source/backup/turn_off()
	SSminimaps.remove_marker(src)
	return ..()

/obj/machinery/fob/source/backup/proc/begin_cooling()
	COOLDOWN_START(src, full_power_cooldown, 5 MINUTES)
	if(repair_step)
		standby = FALSE
		if(online)
			turn_off()
		return
	// Drop to standby without interrupting lights, fences, terminals or minimap markers.
	shutdown_timer = null
	standby = TRUE
	turn_on()

/obj/machinery/fob/source/backup/update_icon_state()
	. = ..()
	icon_state = online ? "backup_generator_on" : (repair_step ? "backup_generator_depleted" : initial(icon_state))

/obj/machinery/fob/source/backup/update_overlays()
	. = ..()
	if(corrupted)
		var/mutable_appearance/tendrils = mutable_appearance('icons/turf/geothermal.dmi', "overlay_corrupted")
		tendrils.pixel_x = -2
		tendrils.pixel_y = -2
		. += tendrils

/obj/machinery/fob/source/backup/attack_alien(mob/living/carbon/xenomorph/xeno, damage_amount = xeno.xeno_caste.melee_damage, damage_type = BRUTE, damage_flag = MELEE, effects = TRUE, armor_penetration = xeno.xeno_caste.melee_ap, isrightclick = FALSE)
	if(!repair_step)
		return ..()
	if(corrupted || (xeno.status_flags & INCORPOREAL) || !(xeno.xeno_caste.can_flags & CASTE_CAN_CORRUPT_GENERATOR))
		return
	if(!isturf(loc) || !is_ground_level(z))
		balloon_alert(xeno, "must be on the ground")
		return
	balloon_alert(xeno, "corrupting generator...")
	if(!do_after(xeno, 10 SECONDS, NONE, src, BUSY_ICON_HOSTILE) || !repair_step || corrupted)
		return
	corrupted = xeno.hivenumber
	start_processing()
	update_icon()
	SSminimaps.add_marker(src, MINIMAP_FLAG_MARINE|MINIMAP_FLAG_XENO, image('icons/UI_icons/map_blips.dmi', null, "generator_corrupt", MINIMAP_LABELS_LAYER))
	balloon_alert_to_viewers("generator corrupted")

/obj/machinery/fob/source/backup/process()
	if(!corrupted || !repair_step)
		return PROCESS_KILL
	if(!isturf(loc) || !is_ground_level(z) || !(SSticker.mode?.round_type_flags & MODE_PSY_POINTS) || iscrashgamemode(SSticker.mode))
		return
	// Colony generators receive the round's activation signals even before FOB crates arrive.
	if(length(GLOB.geothermal_generators))
		var/obj/machinery/power/geothermal/colony_generator = GLOB.geothermal_generators[1]
		if(!colony_generator.corruption_on)
			return
	if(length(GLOB.humans_by_zlevel["[z]"]) <= 0.2 * length(GLOB.alive_human_list_faction[FACTION_TERRAGOV]))
		return
	var/amount = GENERATOR_PSYCH_POINT_OUTPUT / max(1, GLOB.generators_on_ground)
	SSpoints.add_psy_points(corrupted, amount)
	GLOB.round_statistics.psypoints_from_generator += amount

/obj/machinery/fob/source/backup/repair_hint()
	if(corrupted)
		return "Burn off the resin with a welder before repairing the generator."
	return ..()

/obj/machinery/fob/source/backup/at_repair_step(step)
	return !corrupted && ..()

/obj/machinery/fob/source/backup/repair_critical(mob/living/user, obj/item/tool)
	if(!corrupted)
		return ..()
	if(tool.tool_behaviour != TOOL_WELDER)
		balloon_alert(user, "weld off the resin first")
		return TRUE
	if(!tool.tool_start_check(user, 2))
		return TRUE
	balloon_alert(user, "burning off resin...")
	var/clean_time = 20 SECONDS - (user.skills.getRating(SKILL_ENGINEER) * 3 SECONDS)
	if(!tool.use_tool(src, user, clean_time, 2, 25, user_display = BUSY_ICON_BUILD) || !corrupted)
		return TRUE
	corrupted = null
	stop_processing()
	SSminimaps.remove_marker(src)
	update_icon()
	balloon_alert_to_viewers("resin removed")
	return TRUE
