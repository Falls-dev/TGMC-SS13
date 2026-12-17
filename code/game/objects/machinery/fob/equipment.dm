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
	RegisterSignal(src, COMSIG_MOVABLE_Z_CHANGED, PROC_REF(refresh_grid))
	refresh_grid()

/obj/machinery/fob/equipment/proc/refresh_grid()
	SIGNAL_HANDLER
	grid_powered = anchored && !(machine_stat & BROKEN) && isturf(loc) && !isnull(fob_power_source(z, allow_standby = accepts_standby))
	update_icon()

/obj/machinery/fob/equipment/proc/can_toggle_deployment()
	return isturf(loc) && (anchored || (is_ground_level(z) && !isdropshiparea(get_area(src))))

/obj/machinery/fob/equipment/wrench_act(mob/living/user, obj/item/tool)
	if(!can_toggle_deployment())
		balloon_alert(user, "deploy on the ground outside the dropship")
		return TRUE
	var/was_anchored = anchored
	balloon_alert(user, anchored ? "packing up..." : "deploying...")
	if(tool.use_tool(src, user, 5 SECONDS, volume = 25, user_display = BUSY_ICON_BUILD) && anchored == was_anchored && can_toggle_deployment())
		setAnchored(!anchored)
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

/obj/machinery/fob/equipment/terminal
	name = "UE-09 service terminal"
	desc = "Displays the status of the ADS grid. Deploy with a wrench."
	icon = 'icons/obj/machines/fob/service_terminal.dmi'
	icon_state = "terminal_undeployed"

/obj/machinery/fob/equipment/terminal/update_icon_state()
	. = ..()
	icon_state = anchored ? (grid_powered ? "terminal" : "terminal_off") : initial(icon_state)

/obj/machinery/fob/equipment/terminal/attack_hand(mob/living/user)
	if(!anchored)
		balloon_alert(user, "deploy with a wrench")
		return
	var/obj/machinery/fob/source/supply = fob_power_source(z, TRUE)
	if(!supply)
		to_chat(user, span_warning("The ADS grid is offline."))
		return
	if(supply.startup_timer)
		to_chat(user, span_notice("[supply] starts in [DisplayTimeText(timeleft(supply.startup_timer))]."))
	if(supply.shutdown_timer)
		to_chat(user, span_warning("[supply] has [DisplayTimeText(timeleft(supply.shutdown_timer))] of power remaining."))
	else if(supply.online)
		to_chat(user, span_notice("[supply] online. All systems nominal."))

/obj/machinery/fob/equipment/sensor
	name = "UE-04 grid sensor"
	desc = "Reports visible xenomorphs within seven tiles to ADS rocket platforms. Fold with a wrench."
	icon = 'icons/obj/machines/fob/sensor.dmi'
	icon_state = "sensor"
	anchored = TRUE
	density = FALSE
	max_integrity = 160
	resistance_flags = XENO_DAMAGEABLE

/obj/machinery/fob/equipment/sensor/refresh_grid()
	. = ..()
	if(grid_powered)
		GLOB.fob_sensors |= src
	else
		GLOB.fob_sensors -= src

/obj/machinery/fob/equipment/sensor/Destroy()
	GLOB.fob_sensors -= src
	return ..()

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
	max_amount = 10
	merge_type = /obj/item/stack/fob_fence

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
	desc = "Electrified while the ADS grid is online. Use wirecutters when offline to fold it."
	icon = 'icons/obj/machines/fob/electric_fence.dmi'
	icon_state = "fence0_off"
	chance_to_break = 0
	resistance_flags = UNACIDABLE|XENO_DAMAGEABLE
	//powered sections repel attacks instead of taking damage.
	var/electrified = FALSE

/obj/structure/fence/fob/Initialize(mapload)
	. = ..()
	RegisterSignal(SSdcs, COMSIG_GLOB_FOB_POWER, PROC_REF(refresh_grid))
	RegisterSignal(src, COMSIG_MOVABLE_Z_CHANGED, PROC_REF(refresh_grid))
	refresh_grid()

/obj/structure/fence/fob/proc/refresh_grid()
	SIGNAL_HANDLER
	electrified = !isnull(fob_power_source(z, allow_standby = TRUE))
	set_smoothed_icon_state(smoothing_junction)

/obj/structure/fence/fob/set_smoothed_icon_state(new_junction)
	//this sheet only has the sixteen cardinal connection masks.
	smoothing_junction = new_junction & (NORTH|SOUTH|EAST|WEST)
	icon_state = "fence[smoothing_junction][electrified ? "" : "_off"]"

/obj/structure/fence/fob/Bumped(atom/movable/bumper)
	. = ..()
	if(electrified && isxeno(bumper))
		var/mob/living/xeno = bumper
		xeno.electrocute_act(25, src)

/obj/structure/fence/fob/attack_alien(mob/living/carbon/xenomorph/xeno, damage_amount = xeno.xeno_caste.melee_damage, damage_type = BRUTE, damage_flag = MELEE, effects = TRUE, armor_penetration = xeno.xeno_caste.melee_ap, isrightclick = FALSE)
	if(!electrified)
		return ..()
	xeno.electrocute_act(25, src)

/obj/structure/fence/fob/attackby(obj/item/tool, mob/living/user, params)
	if(!electrified)
		return ..()
	user.electrocute_act(25, src)
	return TRUE

/obj/structure/fence/fob/wirecutter_act(mob/living/user, obj/item/tool)
	if(electrified || user.skills.getRating(SKILL_ENGINEER) < SKILL_ENGINEER_ENGI)
		balloon_alert(user, electrified ? "fence is live" : "requires engineering training")
		return TRUE
	if(tool.use_tool(src, user, 5 SECONDS, volume = 25, user_display = BUSY_ICON_BUILD) && !electrified)
		deconstruct(TRUE)
	return TRUE

/obj/structure/fence/fob/deconstruct(disassembled = TRUE, mob/living/blame_mob)
	SHOULD_CALL_PARENT(FALSE)
	new /obj/item/stack/fob_fence(loc)
	qdel(src)
