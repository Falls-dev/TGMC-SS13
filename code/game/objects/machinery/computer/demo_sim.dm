//Demolitions simulator, ported from CM-SS13 (machinery/computer/demo_sim.dm + sim_manager/datums/simulator.dm).
//Put a custom grenade into the console, watch the simulation room through it and detonate a copy of the grenade on dummies.
//Adaptations: TGMC computer/TGUI/outfit APIs; the simulator camera landmark itself is the viewpoint (CM uses a camera object on a camera network);
//only the dummy types that exist here: CLF outfit humans and the xeno castes; mobs have no hardcore/can_heal vars here.
//The room itself has to be mapped: one sim_camera landmark and sim_target landmarks where the dummies appear.

#define CLF_MODE "CLF Guerillas"
#define RUNNER_MODE "Xenomorph Runners"
#define SPITTER_MODE "Xenomorph Spitters"
#define DEFENDER_MODE "Xenomorph Defenders"
#define RAVAGER_MODE "Xenomorph Ravagers"
#define CRUSHER_MODE "Xenomorph Crushers"
#define WARRIOR_MODE "Xenomorph Warriors"
#define PRAETORIAN_MODE "Xenomorph Praetorians"
#define BOILER_MODE "Xenomorph Boilers"
#define GRID_CLEARING_SIZE 16

GLOBAL_LIST_EMPTY(simulator_targets)
GLOBAL_LIST_EMPTY(simulator_cameras)

/obj/effect/landmark/sim_target
	name = "simulator_target"
	icon = 'icons/effects/sim_landmarks.dmi'
	icon_state = "sim_target"

/obj/effect/landmark/sim_target/Initialize(mapload)
	. = ..()
	GLOB.simulator_targets += src

/obj/effect/landmark/sim_target/Destroy()
	GLOB.simulator_targets -= src
	return ..()

/obj/effect/landmark/sim_camera
	name = "simulator_camera"
	icon = 'icons/effects/sim_landmarks.dmi'
	icon_state = "sim_cam"

/obj/effect/landmark/sim_camera/Initialize(mapload)
	. = ..()
	GLOB.simulator_cameras += src

/obj/effect/landmark/sim_camera/Destroy()
	GLOB.simulator_cameras -= src
	return ..()

/datum/simulator
	// Necessary to prevent multiple users from simulating at the same time.
	var/static/detonation_cooldown = 0
	var/static/detonation_cooldown_time = 1 MINUTES
	var/static/sim_reboot_state = TRUE

	var/dummy_mode = CLF_MODE
	var/obj/effect/landmark/sim_camera/sim_camera

	// garbage collection
	var/static/list/delete_targets = list()

	// list of users currently inside the simulator
	var/static/list/users_in_sim = list()

	//unarmoured humans are unnecessary clutter as they tend to explode easily and litter the sim room with body parts, best left out.
	var/static/list/target_types = list(
		CLF_MODE = /mob/living/carbon/human,
		RUNNER_MODE = /mob/living/carbon/xenomorph/runner,
		SPITTER_MODE = /mob/living/carbon/xenomorph/spitter,
		DEFENDER_MODE = /mob/living/carbon/xenomorph/defender,
		RAVAGER_MODE = /mob/living/carbon/xenomorph/ravager,
		CRUSHER_MODE = /mob/living/carbon/xenomorph/crusher,
		WARRIOR_MODE = /mob/living/carbon/xenomorph/warrior,
		PRAETORIAN_MODE = /mob/living/carbon/xenomorph/praetorian,
		BOILER_MODE = /mob/living/carbon/xenomorph/boiler,
	)

/datum/simulator/proc/start_watching(mob/living/user)
	if(user in users_in_sim)
		to_chat(user, span_warning("You are already looking at the simulation."))
		return
	if(!sim_camera)
		sim_camera = SAFEPICK(GLOB.simulator_cameras)
	if(!sim_camera)
		to_chat(user, span_warning("GPU damaged! Unable to start simulation."))
		return
	user.reset_perspective(sim_camera)
	users_in_sim += user

/datum/simulator/proc/stop_watching(mob/living/user)
	if(!(user in users_in_sim))
		return
	user.reset_perspective(null)
	users_in_sim -= user

/datum/simulator/proc/sim_turf_garbage_collection()
	// initial grid needs an offset to the bottom left so it can get the most coverage within the users pov.
	var/turf/sim_grid_start_pos = locate(sim_camera.x - 9, sim_camera.y - 9, sim_camera.z)
	if(!sim_grid_start_pos)
		sim_reboot_state = FALSE
		return

	QDEL_LIST(delete_targets)

	// 16x16 grid, clears from left to right, the user's pov should be near the center of the grid.
	for(var/y_pos in 1 to GRID_CLEARING_SIZE)
		for(var/x_pos in 1 to GRID_CLEARING_SIZE)
			var/turf/current_grid = locate(sim_grid_start_pos.x + x_pos, sim_grid_start_pos.y + y_pos, sim_grid_start_pos.z)
			current_grid?.empty(/turf/open/floor/engine)

/datum/simulator/proc/spawn_mobs(mob/living/user)
	if(!sim_reboot_state)
		to_chat(user, span_warning("GPU damaged! Unable to start simulation."))
		return

	COOLDOWN_START(src, detonation_cooldown, detonation_cooldown_time)

	var/spawn_path = target_types[dummy_mode]
	for(var/spawn_loc in GLOB.simulator_targets)
		if(dummy_mode == CLF_MODE)
			var/mob/living/carbon/human/human_dummy = new spawn_path(get_turf(spawn_loc))
			human_dummy.equipOutfit(/datum/outfit/job/clf/standard, TRUE)
			human_dummy.name = "simulated human"
			delete_targets += human_dummy
			continue

		var/mob/living/carbon/xenomorph/xeno_dummy = new spawn_path(get_turf(spawn_loc))
		delete_targets += xeno_dummy

	addtimer(CALLBACK(src, PROC_REF(sim_turf_garbage_collection)), 30 SECONDS, TIMER_STOPPABLE)

/obj/machinery/computer/demo_sim
	name = "demolitions simulator"
	desc = "A powerful simulator that can simulate explosions. Its processors need a cooldown of approximately 1 minute after each simulation."
	icon = 'icons/obj/machines/demo_sim.dmi'
	icon_state = "demo_sim"
	resistance_flags = UNACIDABLE|INDESTRUCTIBLE
	interaction_flags = INTERACT_MACHINE_TGUI
	var/datum/simulator/simulation
	var/turf/sim_location
	var/obj/item/configuration

/obj/machinery/computer/demo_sim/Initialize(mapload)
	. = ..()
	simulation = new

/obj/machinery/computer/demo_sim/Destroy()
	QDEL_NULL(simulation)
	configuration = null
	return ..()

/// Same states as CM: demo_simb when broken, demo_sim0 without power
/obj/machinery/computer/demo_sim/update_icon_state()
	if(machine_stat & BROKEN)
		icon_state = "demo_simb"
	else if(machine_stat & NOPOWER)
		icon_state = "demo_sim0"
	else
		icon_state = "demo_sim"

/obj/machinery/computer/demo_sim/attackby(obj/item/B, mob/living/user, params)
	if(!is_operational())
		return ..()
	if(!istype(B, /obj/item/explosive/grenade/custom))
		return ..()
	if(user.skills.getRating(SKILL_ENGINEER) < SKILL_ENGINEER_METAL)
		to_chat(user, span_warning("You don't know how to configure [src]."))
		return
	if(configuration)
		to_chat(user, span_warning("[src] already has an item for configuration! Eject that first!"))
		return
	if(!user.transferItemToLoc(B, src))
		return
	configuration = B
	to_chat(user, span_notice("You configure \the [src] to simulate [B]."))

/obj/machinery/computer/demo_sim/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "DemoSim", capitalize(name))
		ui.open()

/obj/machinery/computer/demo_sim/ui_state(mob/user)
	return GLOB.physical_state

/obj/machinery/computer/demo_sim/ui_status(mob/user, datum/ui_state/state)
	. = ..()
	if(!is_operational())
		return UI_CLOSE

/obj/machinery/computer/demo_sim/ui_data(mob/user)
	var/list/data = list()
	data["configuration"] = configuration?.name
	data["dummy_mode"] = simulation.dummy_mode
	data["worldtime"] = world.time
	data["nextdetonationtime"] = simulation.detonation_cooldown
	data["detonation_cooldown"] = simulation.detonation_cooldown_time
	return data

/obj/machinery/computer/demo_sim/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	var/mob/living/user = ui.user
	switch(action)
		if("start_watching")
			simulation.start_watching(user)
			return TRUE
		if("stop_watching")
			simulation.stop_watching(user)
			return TRUE
		if("eject")
			if(configuration)
				configuration.forceMove(loc)
				configuration = null
			else
				to_chat(user, span_notice("Nothing to eject."))
			return TRUE
		if("detonate")
			if(!configuration)
				to_chat(user, span_notice("No configuration set."))
				return
			if(!COOLDOWN_FINISHED(simulation, detonation_cooldown))
				return
			simulate_detonation(user)
			return TRUE
		if("switchmode")
			simulation.dummy_mode = tgui_input_list(user, "Select target type to simulate", "Target type", simulation.target_types, timeout = 30 SECONDS)
			if(!simulation.dummy_mode)
				simulation.dummy_mode = CLF_MODE
			return TRUE

/obj/machinery/computer/demo_sim/ui_close(mob/user)
	. = ..()
	simulation.stop_watching(user)

/obj/machinery/computer/demo_sim/proc/simulate_detonation(mob/living/user)
	if(!simulation.sim_camera)
		simulation.sim_camera = SAFEPICK(GLOB.simulator_cameras)
	if(!simulation.sim_camera)
		to_chat(user, span_warning("GPU damaged! Unable to start simulation."))
		return
	simulation.spawn_mobs(user)
	make_and_prime_explosive(configuration)

/obj/machinery/computer/demo_sim/proc/make_and_prime_explosive(obj/item/explosive/grenade/custom/original)
	var/turf/sim_turf = get_turf(simulation.sim_camera)
	var/obj/item/explosive/grenade/custom/copy = new original.type(sim_turf)
	copy.make_copy_of(original)
	copy.prime()
	sim_location = sim_turf
	sim_location.chemexploded = FALSE //Make sure that this actually resets
	QDEL_IN(copy, 1 MINUTES)

#undef GRID_CLEARING_SIZE

/turf/open/floor/engine/simulator_center
	color = "#AAAAAA"

/area/simulation
	name = "Simulated Reality"
	icon_state = "green"
	requires_power = FALSE
	base_lighting_alpha = 255
