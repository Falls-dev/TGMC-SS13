GLOBAL_LIST_EMPTY(fob_sources)

/// Prefer full output over standby, even when the transformer is on stored power.
/proc/fob_power_source(level, include_starting = FALSE, allow_standby = FALSE)
	var/obj/machinery/fob/source/reserve
	var/obj/machinery/fob/source/standby_source
	var/obj/machinery/fob/source/starting
	for(var/obj/machinery/fob/source/supply AS in GLOB.fob_sources)
		if(supply.z != level)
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

/obj/machinery/fob/examine(mob/user)
	. = ..()
	if(!(resistance_flags & INDESTRUCTIBLE))
		. += "Integrity: [obj_integrity]/[max_integrity]."

//machinery normally has a random chance to deconstruct outright on explosion.
/obj/machinery/fob/ex_act(severity, direction)
	take_damage(severity, BRUTE, BOMB, FALSE, direction)

/obj/machinery/fob/welder_act(mob/living/user, obj/item/tool)
	return welder_repair_act(user, tool, skill_required = SKILL_ENGINEER_ENGI)

/obj/machinery/fob/source
	//true while supplying power, including stored power after sabotage.
	var/online = FALSE
	//limits output to floodlights and electric fences.
	var/standby = FALSE
	//stoppable timer for the startup delay.
	var/startup_timer
	//stoppable timer for exhaustion of stored power.
	var/shutdown_timer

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
	announce_status(standby ? "[name] on standby. Floodlights and fences powered." : "[name] online.")

/obj/machinery/fob/source/proc/turn_off()
	shutdown_timer = null
	online = FALSE
	update_icon()
	SEND_GLOBAL_SIGNAL(COMSIG_GLOB_FOB_POWER)
	announce_status("[name] offline.")

/obj/machinery/fob/source/transformer
	name = "HVT-7T high voltage transformer"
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
	var/reserve_time = min(world.time - active_since, 5 MINUTES)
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
	desc = "A emergency generator used to power up automatic defense systems. Utilizes two modes: standby powers floodlights and fences indefinitely. Full power runs all ADS equipment for 10 minutes, followed by 5 minutes offline to cool before returning to standby."
	icon = 'icons/obj/machines/fob/backup_generator.dmi'
	icon_state = "backup_generator"
	anchored = FALSE
	interaction_flags = INTERACT_MACHINE_DEFAULT|INTERACT_POWERLOADER_PICKUP_ALLOWED
	/// While cooling the generator remains anchored and supplies no power.
	var/cooling_timer

/obj/machinery/fob/source/backup/examine(mob/user)
	. = ..()
	. += generator_status()

/obj/machinery/fob/source/backup/proc/generator_status()
	if(cooling_timer)
		return "Cooling down. Standby resumes in [DisplayTimeText(timeleft(cooling_timer))]."
	if(startup_timer)
		return "Starting in [standby ? "standby" : "full"] mode in [DisplayTimeText(timeleft(startup_timer))]."
	if(shutdown_timer)
		return "Full power. Cooling begins in [DisplayTimeText(timeleft(shutdown_timer))]."
	return online ? "Standby: floodlights and fences only." : "Offline."

/obj/machinery/fob/source/backup/attack_hand(mob/living/user)
	if(!isturf(loc))
		return
	if(startup_timer || shutdown_timer || cooling_timer)
		to_chat(user, span_notice(generator_status()))
		return
	var/was_online = online
	var/list/options = list(online ? "Off" : "Standby", "Full", "Cancel")
	var/choice = tgui_alert(user, desc, name, options)
	if(!choice || choice == "Cancel" || !user.Adjacent(src))
		return
	if(choice != "Off" && fob_power_source(z, TRUE, allow_standby = !was_online))
		balloon_alert(user, "grid powered or starting up")
		return
	if(!do_after(user, 10 SECONDS, NONE, src, BUSY_ICON_BUILD))
		return
	if(!isturf(loc) || was_online != online || startup_timer || shutdown_timer || cooling_timer)
		return
	if(choice == "Off")
		setAnchored(FALSE)
		standby = FALSE
		turn_off()
		return
	if(fob_power_source(z, TRUE, allow_standby = !was_online))
		balloon_alert(user, "grid powered or starting up")
		return
	standby = choice == "Standby"
	if(online)
		turn_on()
		return
	setAnchored(TRUE)
	begin_startup()

/obj/machinery/fob/source/backup/turn_on()
	. = ..()
	if(!standby)
		shutdown_timer = addtimer(CALLBACK(src, PROC_REF(begin_cooling)), 10 MINUTES, TIMER_STOPPABLE)

/obj/machinery/fob/source/backup/proc/begin_cooling()
	cooling_timer = addtimer(CALLBACK(src, PROC_REF(resume_standby)), 5 MINUTES, TIMER_STOPPABLE)
	turn_off()

/obj/machinery/fob/source/backup/proc/resume_standby()
	cooling_timer = null
	standby = TRUE
	turn_on()

/obj/machinery/fob/source/backup/update_icon_state()
	. = ..()
	icon_state = online ? "backup_generator_on" : (cooling_timer ? "backup_generator_depleted" : initial(icon_state))
