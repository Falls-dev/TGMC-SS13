#define FOB_ROCKET_FLIGHT_TIME (3 SECONDS)

GLOBAL_LIST_EMPTY(fob_platforms)

/obj/machinery/fob/module
	anchored = FALSE
	interaction_flags = INTERACT_MACHINE_DEFAULT|INTERACT_POWERLOADER_PICKUP_ALLOWED
	pixel_x = -16
	//ammunition and reload timers stay with the module when it is moved.
	var/rounds
	var/capacity
	var/reload_duration
	var/reload_timer

/obj/machinery/fob/module/Initialize(mapload)
	. = ..()
	rounds = capacity

/obj/machinery/fob/module/proc/spend_round()
	if(!rounds)
		return FALSE
	rounds--
	if(!rounds)
		reload_timer = addtimer(CALLBACK(src, PROC_REF(finish_reload)), reload_duration, TIMER_STOPPABLE)
		loc?.balloon_alert_to_viewers("reloading...")
	return TRUE

/obj/machinery/fob/module/proc/finish_reload()
	reload_timer = null
	rounds = capacity

/obj/machinery/fob/module/proc/ammo_status()
	if(reload_timer)
		return "[name] is reloading ([DisplayTimeText(timeleft(reload_timer))] remaining)."
	return "[name]: [rounds]/[capacity] rounds loaded."

/obj/machinery/fob/module/examine(mob/user)
	. = ..()
	. += ammo_status()

/obj/machinery/fob/module/sentry
	name = "UH-46 heavy sentry module"
	desc = "An automatic sentry for a deployed ADS platform. Operates independently of grid sensors."
	icon = 'icons/obj/machines/fob/sentry.dmi'
	icon_state = "sentry_undeployed"
	capacity = 30
	reload_duration = 10 SECONDS

/obj/machinery/fob/module/rocket
	name = "UH-99 smart rocket module"
	desc = "A launcher for a deployed ADS platform. Requires a powered grid sensor to track xenomorphs."
	icon = 'icons/obj/machines/fob/rocket_launcher.dmi'
	icon_state = "rocket_launcher_undeployed"
	pixel_y = -16
	capacity = 4
	reload_duration = 20 SECONDS

/obj/machinery/fob/equipment/platform
	name = "UH-02 systems platform"
	desc = "Deploy with a wrench, then use a powerloader to install or remove a sentry or rocket module."
	icon = 'icons/obj/machines/fob/weapons_platform.dmi'
	icon_state = "platform_undeployed"
	max_integrity = 600
	critical_particles = /particles/overheat_smoke
	pixel_x = -16
	pixel_y = -16
	//module stored inside the platform.
	var/obj/machinery/fob/module/installed
	//invalidates pending shots on removal or loss of power.
	var/fire_cycle = 0
	//earliest time the next volley can begin.
	var/next_volley = 0
	/// Each in-flight rocket has a unique laser marker mapped to its target.
	var/list/rocket_locks

/obj/machinery/fob/equipment/platform/Destroy()
	GLOB.fob_platforms -= src
	clear_rocket_locks()
	QDEL_NULL(installed)
	return ..()

/obj/machinery/fob/equipment/platform/examine(mob/user)
	. = ..()
	if(installed)
		. += installed.ammo_status()

/obj/machinery/fob/equipment/platform/can_toggle_deployment()
	return !installed && ..()

/obj/machinery/fob/equipment/platform/wrench_act(mob/living/user, obj/item/tool)
	if(repair_step)
		balloon_alert(user, "repair the platform first")
		return TRUE
	if(installed)
		balloon_alert(user, "remove the module first")
		return TRUE
	return ..()

/obj/machinery/fob/equipment/platform/attack_powerloader(mob/living/user, obj/item/powerloader_clamp/clamp)
	if(repair_step)
		balloon_alert(user, "repair the platform first")
		return
	if(!anchored)
		return ..()
	if(installed && !clamp.loaded)
		installed.forceMove(clamp.linked_powerloader)
		clamp.loaded = installed
		installed = null
	else if(!installed && istype(clamp.loaded, /obj/machinery/fob/module))
		installed = clamp.loaded
		clamp.loaded = null
		installed.forceMove(src)
	else
		return
	clamp.update_icon()
	playsound(src, 'sound/machines/hydraulics_2.ogg', 40, TRUE)
	refresh_grid()

/obj/machinery/fob/equipment/platform/refresh_grid()
	. = ..()
	if(anchored && isturf(loc))
		GLOB.fob_platforms |= src
	else
		GLOB.fob_platforms -= src
	if(grid_powered && installed)
		start_processing()
	else
		fire_cycle++
		clear_rocket_locks()
		stop_processing()

/obj/machinery/fob/equipment/platform/update_icon_state()
	. = ..()
	icon_state = anchored ? (grid_powered ? "platform" : "platform_off") : initial(icon_state)
	pixel_y = anchored ? 0 : initial(pixel_y)

/obj/machinery/fob/equipment/platform/update_overlays()
	. = ..()
	if(istype(installed, /obj/machinery/fob/module/sentry))
		. += mutable_appearance(installed.icon, "sentry")
	else if(istype(installed, /obj/machinery/fob/module/rocket))
		. += mutable_appearance(installed.icon, grid_powered ? "rocket_launcher" : "rocket_launcher_off")

/obj/machinery/fob/equipment/platform/proc/valid_target(mob/living/carbon/xenomorph/target)
	if(QDELETED(target) || target.stat == DEAD || target.z != z || !isturf(target.loc))
		return FALSE
	if(target.invisibility || (target.status_flags & INCORPOREAL) || HAS_TRAIT(target, TRAIT_STEALTH) || HAS_TRAIT(target, TRAIT_BURROWED))
		return FALSE
	return !(target.xeno_iff_check() & TGMC_LOYALIST_IFF)

/obj/machinery/fob/equipment/platform/process()
	if(!grid_powered || !installed)
		return PROCESS_KILL
	if(world.time < next_volley || !installed.rounds)
		return
	if(istype(installed, /obj/machinery/fob/module/rocket))
		var/list/tracked = list()
		for(var/obj/machinery/fob/equipment/sensor/sensor AS in GLOB.fob_sensors)
			if(sensor.z != z)
				continue
			for(var/mob/living/carbon/xenomorph/target AS in cheap_get_xenos_near(sensor, 7))
				if(valid_target(target) && line_of_sight(sensor, target))
					tracked |= target
		if(!length(tracked))
			return
		next_volley = world.time + FOB_ROCKET_FLIGHT_TIME
		playsound(src, 'sound/weapons/gunship_rocketpod.ogg', 40, TRUE)
		var/volley_size = min(installed.rounds, length(tracked))
		for(var/index in 1 to volley_size)
			var/mob/living/carbon/xenomorph/target = pick_n_take(tracked)
			installed.spend_round()
			new /obj/effect/overlay/temp/fob_rocket(loc, FOB_ROCKET_FLIGHT_TIME, installed.capacity - installed.rounds)
			lock_rocket(target)
			to_chat(target, span_danger("A rocket has locked onto us! Break contact with the grid sensors!"))
			target.balloon_alert(target, "rocket lock!")
		return
	var/list/visible = list()
	for(var/mob/living/carbon/xenomorph/target AS in cheap_get_xenos_near(src, 7))
		if(valid_target(target) && line_of_sight(src, target))
			visible += target
	if(!length(visible))
		return
	next_volley = world.time + 1 SECONDS
	var/mob/living/carbon/xenomorph/chosen = pick(visible)
	for(var/index in 1 to min(4, installed.rounds))
		addtimer(CALLBACK(src, PROC_REF(sentry_shot), chosen, fire_cycle), index * 0.2 SECONDS)

/obj/machinery/fob/equipment/platform/proc/lock_rocket(mob/living/carbon/xenomorph/target)
	var/obj/effect/overlay/blinking_laser/marker = new
	target.vis_contents += marker
	LAZYSET(rocket_locks, marker, target)
	addtimer(CALLBACK(src, PROC_REF(rocket_impact), marker), FOB_ROCKET_FLIGHT_TIME)

/obj/machinery/fob/equipment/platform/proc/is_tracked(mob/living/carbon/xenomorph/target)
	if(!valid_target(target))
		return FALSE
	for(var/obj/machinery/fob/equipment/sensor/sensor AS in GLOB.fob_sensors)
		if(sensor.z == z && line_of_sight(sensor, target))
			return TRUE
	return FALSE

/obj/machinery/fob/equipment/platform/proc/remove_rocket_lock(obj/effect/overlay/blinking_laser/marker)
	var/mob/living/carbon/xenomorph/target = rocket_locks[marker]
	if(!QDELETED(target))
		target.vis_contents -= marker
	LAZYREMOVE(rocket_locks, marker)
	qdel(marker)

/obj/machinery/fob/equipment/platform/proc/clear_rocket_locks(untracked_only = FALSE)
	for(var/obj/effect/overlay/blinking_laser/marker AS in rocket_locks)
		if(!untracked_only || !is_tracked(rocket_locks[marker]))
			remove_rocket_lock(marker)

/obj/machinery/fob/equipment/platform/proc/rocket_impact(obj/effect/overlay/blinking_laser/marker)
	// A replacement sensor cannot revive a rocket that already lost its lock.
	if(QDELETED(marker))
		return
	var/mob/living/carbon/xenomorph/target = rocket_locks[marker]
	remove_rocket_lock(marker)
	if(is_tracked(target))
		cell_explosion(get_turf(target), 199, 199)

/obj/machinery/fob/equipment/platform/proc/sentry_shot(mob/living/carbon/xenomorph/target, cycle)
	if(cycle != fire_cycle || !valid_target(target) || !line_of_sight(src, target))
		return
	if(!installed.spend_round())
		return
	setDir(get_dir(src, target))
	playsound(src, 'sound/weapons/guns/fire/autocannon_1.ogg', 40, TRUE)
	var/atom/movable/projectile/shot = new(loc)
	var/datum/ammo/ammo = GLOB.ammo_list[/datum/ammo/bullet/turret/fob]
	shot.generate_bullet(ammo)
	shot.iff_signal = TGMC_LOYALIST_IFF
	shot.fire_at(target, null, src, ammo.max_range, ammo.shell_speed)

#undef FOB_ROCKET_FLIGHT_TIME
