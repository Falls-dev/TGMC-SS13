// Adapted from Git-Nivrak's FOB defenses (cmss13-devs/cmss13#9293).
GLOBAL_LIST_EMPTY(fob_sources)

/// A starting source reserves the grid for backup activation, but cannot power equipment yet.
/proc/fob_power_source(level, include_starting = FALSE)
	var/obj/machinery/fob/source/reserve
	for(var/obj/machinery/fob/source/supply AS in GLOB.fob_sources)
		if(supply.z != level)
			continue
		if(supply.online && !supply.shutdown_timer)
			return supply
		if(supply.online || (include_starting && supply.startup_timer))
			reserve = supply
	return reserve

/obj/machinery/fob
	use_power = NO_POWER_USE
	resistance_flags = RESIST_ALL
	density = TRUE

/obj/machinery/fob/source
	/// True while supplying power, including stored power after sabotage.
	var/online = FALSE
	/// Stoppable timer for the startup delay.
	var/startup_timer
	/// Stoppable timer for exhaustion of stored power.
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
	minor_announce(message, "FOB power grid")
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
	announce_status("[name] online.")

/obj/machinery/fob/source/proc/turn_off()
	shutdown_timer = null
	online = FALSE
	update_icon()
	SEND_GLOBAL_SIGNAL(COMSIG_GLOB_FOB_POWER)
	announce_status("[name] offline.")

/obj/machinery/fob/source/transformer
	name = "HVT-7T high voltage transformer"
	desc = "An independent power source for FOB equipment. A trained engineer can restore it with a welder."
	icon = 'icons/obj/machines/fob/transformer.dmi'
	icon_state = "transformer"
	bound_width = 64
	bound_height = 64
	/// Used to cap stored power at the time spent running.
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
	desc = "A single-use emergency generator. Provides five minutes of power after a 30-second startup."
	icon = 'icons/obj/machines/fob/backup_generator.dmi'
	icon_state = "backup_generator"
	anchored = FALSE
	interaction_flags = INTERACT_MACHINE_DEFAULT|INTERACT_POWERLOADER_PICKUP_ALLOWED
	/// Permanently consumed once activation succeeds.
	var/spent = FALSE

/obj/machinery/fob/source/backup/attack_hand(mob/living/user)
	if(spent || !isturf(loc))
		return
	if(world.time < SSticker.round_start_time + 35 MINUTES)
		balloon_alert(user, "unlocks 35 minutes into the operation")
		return
	if(fob_power_source(z, TRUE))
		balloon_alert(user, "grid powered or starting up")
		return
	if(tgui_alert(user, "Use this generator's only charge?", name, list("Yes", "No")) != "Yes")
		return
	if(!user.Adjacent(src) || !do_after(user, 10 SECONDS, NONE, src, BUSY_ICON_BUILD))
		return
	if(spent || !isturf(loc) || fob_power_source(z, TRUE))
		return
	spent = TRUE
	setAnchored(TRUE)
	begin_startup()

/obj/machinery/fob/source/backup/turn_on()
	. = ..()
	shutdown_timer = addtimer(CALLBACK(src, PROC_REF(turn_off)), 5 MINUTES, TIMER_STOPPABLE)

/obj/machinery/fob/source/backup/turn_off()
	setAnchored(FALSE)
	return ..()

/obj/machinery/fob/source/backup/update_icon_state()
	. = ..()
	icon_state = online ? "backup_generator_on" : (spent && !startup_timer ? "backup_generator_depleted" : initial(icon_state))
