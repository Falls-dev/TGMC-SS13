/particles/fob_sparks
	icon = 'icons/effects/particles/generic_particles.dmi'
	icon_state = "cross"
	color = "#ffcb20"
	width = 80
	height = 80
	count = 12
	spawning = 0.6
	lifespan = 5
	fade = 3
	position = generator(GEN_CIRCLE, 0, 9)
	velocity = generator(GEN_CIRCLE, 1, 4)
	gravity = list(0, -0.5)
	scale = 0.8

/obj/machinery/fob
	/// Set on machines that remain repairable at zero integrity.
	var/critical_particles
	var/obj/effect/abstract/particle_holder/critical_effect
	/// Zero while healthy; otherwise the next step in the critical repair sequence.
	var/repair_step = 0
	var/static/list/repair_tools = list(TOOL_SCREWDRIVER, TOOL_WIRECUTTER, "cable coil", TOOL_WELDER, TOOL_SCREWDRIVER)

/obj/machinery/fob/Destroy()
	QDEL_NULL(critical_effect)
	return ..()

/// Match barricade condition descriptions for FOB machinery and electric fences.
/proc/fob_integrity_description(obj/device)
	switch((device.obj_integrity / device.max_integrity) * 100)
		if(75 to INFINITY)
			return span_info("It appears to be in good shape.")
		if(50 to 75)
			return span_warning("It's slightly damaged, but still very functional.")
		if(25 to 50)
			return span_warning("It's quite beat up, but it's holding together.")
		else
			return span_warning("It's crumbling apart, just a few more blows will tear it apart.")

/obj/machinery/fob/examine(mob/user)
	. = ..()
	if(repair_step)
		. += span_warning("Critical damage! [repair_hint()]")
	else if(!(resistance_flags & INDESTRUCTIBLE))
		. += fob_integrity_description(src)

/obj/machinery/fob/obj_destruction(damage_amount, damage_type, damage_flag, mob/living/blame_mob)
	SHOULD_CALL_PARENT(FALSE)
	if(!critical_particles)
		return ..()
	machine_stat |= BROKEN
	repair_step = 1
	critical_effect = new(src, critical_particles)
	playsound(src, critical_particles == /particles/fob_sparks ? SFX_SPARKS : destroy_sound, 35, TRUE)
	on_critical_change()

/obj/machinery/fob/proc/on_critical_change()
	update_icon()

/obj/machinery/fob/proc/repair_hint()
	return "An engineer must use a [repair_tools[repair_step]] next (step [repair_step]/[length(repair_tools)])."

/obj/machinery/fob/needs_welder_repair(mob/user)
	return !repair_step && ..()

/obj/machinery/fob/welder_act(mob/living/user, obj/item/tool)
	if(repair_step)
		return repair_critical(user, tool)
	return welder_repair_act(user, tool, skill_required = SKILL_ENGINEER_ENGI)

/obj/machinery/fob/screwdriver_act(mob/living/user, obj/item/tool)
	if(repair_step)
		return repair_critical(user, tool)
	return ..()

/obj/machinery/fob/wirecutter_act(mob/living/user, obj/item/tool)
	if(repair_step)
		return repair_critical(user, tool)
	return ..()

/obj/machinery/fob/attackby(obj/item/tool, mob/living/user, params)
	if(repair_step && istype(tool, /obj/item/stack/cable_coil))
		return repair_critical(user, tool)
	return ..()

/obj/machinery/fob/proc/repair_critical(mob/living/user, obj/item/tool)
	if(user.skills.getRating(SKILL_ENGINEER) < SKILL_ENGINEER_ENGI)
		balloon_alert(user, "requires engineering training")
		return TRUE
	var/step = repair_step
	var/is_cable = istype(tool, /obj/item/stack/cable_coil)
	var/tool_used = is_cable ? "cable coil" : tool.tool_behaviour
	if(tool_used != repair_tools[step])
		balloon_alert(user, "use a [repair_tools[step]] next")
		return TRUE
	var/fuel = tool_used == TOOL_WELDER ? 1 : 0
	if(!tool.tool_start_check(user, fuel))
		return TRUE
	balloon_alert(user, "repairing ([step]/[length(repair_tools)])...")
	if(!tool.use_tool(src, user, 3 SECONDS, fuel, 25, CALLBACK(src, PROC_REF(at_repair_step), step), BUSY_ICON_BUILD) || !at_repair_step(step))
		return TRUE
	if(is_cable && !tool.use(1))
		return TRUE
	if(step < length(repair_tools))
		repair_step++
		balloon_alert(user, "use a [repair_tools[repair_step]] next")
		return TRUE
	repair_step = 0
	machine_stat &= ~BROKEN
	repair_damage(max_integrity, user)
	QDEL_NULL(critical_effect)
	on_critical_change()
	balloon_alert_to_viewers("repaired")
	return TRUE

/obj/machinery/fob/proc/at_repair_step(step)
	return repair_step == step
