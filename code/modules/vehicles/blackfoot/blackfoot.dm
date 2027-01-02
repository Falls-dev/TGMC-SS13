// AD-71E, adapted from RU-CMSS13's vehicles/blackfoot for TGMC vehicle controls.
#define BF_STOWED "Stowed"
#define BF_DEPLOYED "Deployed"
#define BF_IDLE "Idling"
#define BF_TAKEOFF "Taking off"
#define BF_HOVER "Hover"
#define BF_FLIGHT "Forward flight"
#define BF_LANDING "Landing"

/obj/vehicle/sealed/blackfoot
	name = "\improper AD-71E Blackfoot"
	desc = "Twin tilt-jet VTOL. Drag yourself onto the hull to board. A veteran vehicle operator can fly from the cockpit."
	icon = 'icons/obj/vehicles/blackfoot.dmi'
	icon_state = "stowed"
	pixel_x = -64
	pixel_y = -64
	anchored = TRUE
	move_resist = INFINITY
	layer = ABOVE_MOB_LAYER
	max_integrity = 500
	max_occupants = 9
	hitbox = /obj/hitbox
	soft_armor = list(BULLET = 40, BOMB = 30, MELEE = 0, ACID = 0, FIRE = 30)
	var/datum/interior/blackfoot/cabin
	var/flight_state = BF_STOWED
	var/fuel = 600
	var/battery = 600
	var/sensor_mode
	var/targeting = FALSE
	var/rear_open = FALSE
	var/obj/effect/blackfoot_line/line
	var/obj/blackfoot_shadow/shadow
	var/obj/effect/blackfoot_wash/wash
	var/obj/item/blackfoot_module/engine/engine
	var/obj/item/blackfoot_module/sensors/sensors
	var/obj/item/blackfoot_module/primary/primary
	var/obj/item/blackfoot_module/cabin/bay
	var/next_turn = 0
	var/next_altitude_change = 0
	var/next_sound = 0
	var/next_hud = 0
	var/crashing = FALSE
	var/obj/structure/blackfoot_tug/tug
	var/list/radar_blips = list()

/obj/vehicle/sealed/blackfoot/transport
	bay = /obj/item/blackfoot_module/cabin/transport

/obj/vehicle/sealed/blackfoot/pararescue
	bay = /obj/item/blackfoot_module/cabin/rescue

/obj/vehicle/sealed/blackfoot/minigun
	bay = /obj/item/blackfoot_module/cabin/minigun

/obj/vehicle/sealed/blackfoot/Initialize(mapload)
	. = ..()
	engine = new(src)
	sensors = new(src)
	primary = new(src)
	bay = bay ? new bay(src) : new /obj/item/blackfoot_module/cabin(src)
	cabin = new(src, CALLBACK(src, PROC_REF(disembark)))
	update_appearance()

/obj/vehicle/sealed/blackfoot/Destroy()
	STOP_PROCESSING(SSfastprocess, src)
	QDEL_LIST(radar_blips)
	QDEL_NULL(wash)
	QDEL_NULL(line)
	QDEL_NULL(shadow)
	if(tug)
		tug.forceMove(get_turf(src))
		tug = null
	if(cabin && !QDELETED(cabin))
		qdel(cabin)
	cabin = null
	QDEL_NULL(engine)
	QDEL_NULL(sensors)
	QDEL_NULL(primary)
	QDEL_NULL(bay)
	return ..()

/obj/vehicle/sealed/blackfoot/proc/airborne()
	return flight_state == BF_HOVER || flight_state == BF_FLIGHT || flight_state == BF_LANDING

/obj/vehicle/sealed/blackfoot/proc/qualified(mob/living/user)
	return ishuman(user) && user.skills.getRating(SKILL_LARGE_VEHICLE) >= SKILL_LARGE_VEHICLE_VETERAN

/obj/vehicle/sealed/blackfoot/proc/pilot_ready(mob/living/user)
	return qualified(user) && is_driver(user) && !user.incapacitated() && !crashing

/obj/vehicle/sealed/blackfoot/update_icon_state()
	. = ..()
	icon_state = flight_state == BF_STOWED ? "stowed" : (flight_state == BF_HOVER || flight_state == BF_LANDING ? "vtol" : "flight")

/obj/vehicle/sealed/blackfoot/update_overlays()
	. = ..()
	for(var/obj/item/blackfoot_module/module in list(engine, sensors, primary, bay))
		if(module.overlay_prefix)
			. += mutable_appearance(icon, "[module.overlay_prefix]_[icon_state]")
	if(airborne() || flight_state == BF_IDLE || flight_state == BF_TAKEOFF)
		. += mutable_appearance(icon, "[icon_state]_lights")
		. += mutable_appearance(icon, "[icon_state]_thrust")
	if(obj_integrity < max_integrity * 0.5)
		. += mutable_appearance(icon, "damage")
	if(tug)
		. += mutable_appearance(icon, "tug_underlay")

/obj/vehicle/sealed/blackfoot/proc/set_flight_state(new_state)
	flight_state = new_state
	QDEL_NULL(line)
	QDEL_NULL(wash)
	if(!airborne())
		QDEL_NULL(shadow)
		targeting = FALSE
	if(airborne() || flight_state == BF_IDLE || flight_state == BF_TAKEOFF)
		START_PROCESSING(SSfastprocess, src)
	else
		STOP_PROCESSING(SSfastprocess, src)
		set_sensor(null)
	update_appearance()
	update_shadow()
	for(var/mob/crew AS in occupants)
		to_chat(crew, span_notice("Blackfoot: [flight_state]."))

/// Check the whole 3x3 footprint, including intermediate floors and the touchdown surface.
/obj/vehicle/sealed/blackfoot/proc/landing_site(turf/column)
	var/turf/site = overhead_impact_turf(column)
	if(!site || !is_ground_level(site.z) || site.x < 2 || site.y < 2 || site.x >= world.maxx || site.y >= world.maxy)
		return
	for(var/turf/tile in RANGE_TURFS(1, site))
		var/area/zone = get_area(tile)
		if(tile.density || isgroundlessturf(tile) || zone.ceiling >= CEILING_METAL || overhead_impact_turf(tile) != tile)
			return
		var/turf/check = tile
		while(check)
			for(var/atom/movable/blocker in check)
				if(blocker.density && blocker != src && blocker != hitbox && !isobserver(blocker))
					return
			check = GET_TURF_ABOVE(check)
	return site

/obj/vehicle/sealed/blackfoot/proc/toggle_altitude(mob/living/pilot)
	if(!pilot_ready(pilot) || !(flight_state in list(BF_IDLE, BF_HOVER)) || !engine || !fuel)
		return
	var/turf/site = landing_site(get_turf(src))
	if(!site || (flight_state == BF_IDLE && site != loc))
		to_chat(pilot, span_warning("A clear, level 3×3 landing zone with open sky is required."))
		return
	var/taking_off = flight_state == BF_IDLE
	set_flight_state(taking_off ? BF_TAKEOFF : BF_LANDING)
	wash = new(site)
	playsound(site, taking_off ? 'sound/vehicles/vtol/takeoff.ogg' : 'sound/vehicles/vtol/landing.ogg', 60)
	addtimer(CALLBACK(src, PROC_REF(finish_altitude), site, taking_off), taking_off ? 21 SECONDS : 18 SECONDS)

/obj/vehicle/sealed/blackfoot/proc/finish_altitude(turf/site, taking_off)
	if(flight_state != (taking_off ? BF_TAKEOFF : BF_LANDING))
		return
	if(!site || landing_site(get_turf(src)) != site || !engine || !fuel)
		set_flight_state(taking_off ? BF_IDLE : BF_HOVER)
		return
	playsound(site, 'sound/vehicles/vtol/mechanical.ogg', 55)
	if(taking_off)
		pass_flags |= Z_FLYING
		hitbox.pass_flags |= Z_FLYING
		density = FALSE
		hitbox.density = FALSE
		forceMove(get_highest_turf(site))
		set_flight_state(BF_HOVER)
	else
		forceMove(site)
		density = TRUE
		hitbox.density = TRUE
		pass_flags &= ~Z_FLYING
		hitbox.pass_flags &= ~Z_FLYING
		set_flight_state(BF_DEPLOYED)
	for(var/mob/crew AS in occupants)
		crew.reset_perspective(src)

/obj/vehicle/sealed/blackfoot/relaymove(mob/living/user, direction)
	if(!pilot_ready(user))
		return FALSE
	if(direction == UP || direction == DOWN)
		return change_altitude(user, direction)
	if(!(direction in GLOB.cardinals))
		return FALSE
	if(flight_state == BF_STOWED || flight_state == BF_DEPLOYED || flight_state == BF_IDLE)
		var/turf/destination = get_step(src, direction)
		if(world.time < lastmove || !destination || destination.x <= 1 || destination.y <= 1 || destination.x >= world.maxx || destination.y >= world.maxy)
			return FALSE
		for(var/turf/tile in RANGE_TURFS(1, destination))
			if(tile.density || isgroundlessturf(tile) || isspaceturf(tile))
				return FALSE
			for(var/atom/movable/blocker in tile)
				if(blocker.density && blocker != hitbox && blocker != src)
					return FALSE
		setDir(direction)
		lastmove = world.time + (tug ? 0.7 SECONDS : 1 SECONDS)
		forceMove(destination)
		return TRUE
	if(flight_state == BF_FLIGHT)
		if(world.time < next_turn || direction == REVERSE_DIR(dir))
			return FALSE
		next_turn = world.time + 1 SECONDS
		setDir(direction)
		update_shadow()
		return TRUE
	if(flight_state == BF_HOVER)
		return fly_step(direction)
	return FALSE

/// Check the entire hull before moving. A lower flight level must stay clear of buildings.
/obj/vehicle/sealed/blackfoot/proc/clear_airspace(turf/destination, vertical_dir = NONE)
	if(!destination || destination.x <= 1 || destination.y <= 1 || destination.x >= world.maxx || destination.y >= world.maxy)
		return FALSE
	for(var/turf/tile in RANGE_TURFS(1, destination))
		var/area/zone = get_area(tile)
		var/turf/above = GET_TURF_ABOVE(tile)
		if(isspaceturf(tile) || zone.ceiling >= CEILING_UNDERGROUND || (tile.density && (above || GET_TURF_BELOW(tile))))
			return FALSE
		if(above && (!isopenspaceturf(above) || zone.ceiling >= CEILING_METAL))
			return FALSE
		if(vertical_dir)
			var/turf/origin = locate(tile.x, tile.y, z)
			if(get_step_multiz(origin, vertical_dir) != tile || !origin.zPassOut(vertical_dir) || !tile.zPassIn(vertical_dir))
				return FALSE
		if(above || vertical_dir)
			for(var/obj/blocker in tile)
				if(blocker.density && blocker != hitbox && blocker != src)
					return FALSE
		for(var/obj/hitbox/other in tile)
			if(other != hitbox && istype(other.root, /obj/vehicle/sealed/blackfoot))
				return FALSE
	return TRUE

/obj/vehicle/sealed/blackfoot/proc/change_altitude(mob/living/pilot, direction)
	if((flight_state != BF_HOVER && flight_state != BF_FLIGHT) || world.time < next_altitude_change)
		return FALSE
	var/turf/destination = get_step_multiz(src, direction)
	if(!clear_airspace(destination, direction))
		balloon_alert(pilot, "no clear flight level")
		return FALSE
	QDEL_NULL(line)
	next_altitude_change = world.time + 1 SECONDS
	forceMove(destination)
	for(var/mob/crew AS in occupants)
		crew.reset_perspective(src)
		balloon_alert(crew, "altitude: Z[z]")
	return TRUE

/obj/vehicle/sealed/blackfoot/proc/fly_step(direction)
	if(world.time < lastmove)
		return FALSE
	var/turf/destination = get_step(src, direction)
	if(!clear_airspace(destination))
		return FALSE
	QDEL_NULL(line)
	setDir(direction)
	lastmove = world.time + (flight_state == BF_FLIGHT ? 2 : 4)
	forceMove(destination)
	return TRUE

/obj/vehicle/sealed/blackfoot/Moved(atom/old_loc, movement_dir, forced, list/old_locs)
	. = ..()
	update_shadow()

/obj/vehicle/sealed/blackfoot/proc/update_shadow()
	if(!airborne())
		return
	var/turf/surface = overhead_impact_turf(get_turf(src))
	if(!surface || surface == loc)
		QDEL_NULL(shadow)
		return
	if(!shadow)
		shadow = new(surface)
		shadow.aircraft = src
	else
		shadow.forceMove(surface)
	shadow.setDir(dir)
	shadow.icon_state = "[icon_state]_shadow"

/obj/vehicle/sealed/blackfoot/process(delta_time)
	if(flight_state == BF_FLIGHT && world.time >= lastmove && !fly_step(dir))
		set_flight_state(BF_HOVER)
	if(airborne())
		fuel = max(0, fuel - delta_time * (flight_state == BF_FLIGHT ? 1 : 3))
		if(!fuel || !engine)
			crash()
			return
	if(sensor_mode)
		battery = max(0, battery - delta_time)
		if(!battery)
			set_sensor(null)
	if(world.time >= next_sound)
		next_sound = world.time + 4 SECONDS
		playsound(loc, airborne() ? 'sound/vehicles/vtol/exteriorflight.ogg' : 'sound/vehicles/vtol/engineidle.ogg', 30)
		update_shadow()
		if(sensor_mode == "Radar")
			scan_contacts()
	if(world.time >= next_hud)
		next_hud = world.time + 1 SECONDS
		for(var/mob/crew AS in occupants)
			var/obj/structure/bed/chair/blackfoot/station = crew.buckled
			if(istype(station))
				station.refresh_hud()

/obj/vehicle/sealed/blackfoot/obj_destruction(damage_amount, damage_type, damage_flag)
	if(airborne())
		crash()
		return
	return ..()

/obj/vehicle/sealed/blackfoot/proc/crash()
	if(crashing)
		return
	crashing = TRUE
	var/turf/impact = overhead_impact_turf(get_turf(src)) || get_turf(src)
	forceMove(impact)
	playsound(impact, 'sound/effects/metal_crash.ogg', 90)
	qdel(src)
	cell_explosion(impact, 400, 50)

/obj/vehicle/sealed/blackfoot/projectile_hit(atom/movable/projectile/proj, cardinal_move, uncrossing)
	if(proj.shot_from == src || is_occupant(proj.firer))
		return FALSE
	if(proj.original_target == src)
		return TRUE
	return ..()

/obj/blackfoot_shadow
	name = "Blackfoot shadow"
	desc = "Shoot the shadow to hit the aircraft overhead."
	icon = 'icons/obj/vehicles/blackfoot.dmi'
	icon_state = "vtol_shadow"
	pixel_x = -64
	pixel_y = -64
	anchored = TRUE
	obj_flags = CAN_BE_HIT
	resistance_flags = RESIST_ALL
	var/obj/vehicle/sealed/blackfoot/aircraft

/obj/blackfoot_shadow/projectile_hit(atom/movable/projectile/proj, cardinal_move, uncrossing)
	return aircraft && proj.original_target == src && proj.shot_from != aircraft

/obj/blackfoot_shadow/bullet_act(atom/movable/projectile/proj)
	SHOULD_CALL_PARENT(FALSE)
	return aircraft?.bullet_act(proj)

/obj/blackfoot_shadow/Destroy()
	aircraft = null
	return ..()

/obj/effect/blackfoot_wash
	icon = 'icons/obj/vehicles/blackfoot.dmi'
	icon_state = "downwash"
	pixel_x = -64
	pixel_y = -64
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/obj/vehicle/sealed/blackfoot/generate_actions()
	initialize_controller_action_type(/datum/action/vehicle/blackfoot, VEHICLE_CONTROL_DRIVE)
	initialize_controller_action_type(/datum/action/vehicle/blackfoot/flight, VEHICLE_CONTROL_DRIVE)
	initialize_controller_action_type(/datum/action/vehicle/blackfoot/targeting, VEHICLE_CONTROL_DRIVE)

/datum/action/vehicle/blackfoot
	name = "Blackfoot flight controls"
	action_icon = 'icons/obj/vehicles/blackfoot_hardpoints.dmi'
	action_icon_state = "engines"

/datum/action/vehicle/blackfoot/action_activate()
	var/obj/vehicle/sealed/blackfoot/craft = vehicle_target
	if(craft?.pilot_ready(owner))
		craft.controls(owner)

/datum/action/vehicle/blackfoot/flight
	name = "Toggle hover / forward flight"
	action_icon_state = "transport-module"

/datum/action/vehicle/blackfoot/flight/action_activate()
	var/obj/vehicle/sealed/blackfoot/craft = vehicle_target
	if(!craft?.pilot_ready(owner) || !(craft.flight_state in list(BF_HOVER, BF_FLIGHT)))
		return
	craft.set_flight_state(craft.flight_state == BF_HOVER ? BF_FLIGHT : BF_HOVER)
	playsound(craft, 'sound/vehicles/vtol/flight_transition.ogg', 55)

/datum/action/vehicle/blackfoot/targeting
	name = "Toggle Blackfoot targeting"
	action_icon = 'icons/obj/vehicles/blackfoot_hud.dmi'
	action_icon_state = "targeting-reticle"

/datum/action/vehicle/blackfoot/targeting/action_activate()
	var/obj/vehicle/sealed/blackfoot/craft = vehicle_target
	if(!craft?.pilot_ready(owner) || !craft.airborne())
		return
	craft.targeting = !craft.targeting
	to_chat(owner, span_notice("Primary targeting [craft.targeting ? "enabled" : "disabled"]."))

/obj/vehicle/sealed/blackfoot/proc/controls(mob/living/user)
	var/list/options = list("Toggle rear ramp")
	switch(flight_state)
		if(BF_STOWED)
			options += tug ? "Disconnect tug" : "Deploy wings"
		if(BF_DEPLOYED)
			options += list("Stow wings", "Start engines")
		if(BF_IDLE)
			options += list("Stop engines", "Take off")
		if(BF_HOVER)
			options += "Land"
			if(istype(bay, /obj/item/blackfoot_module/cabin/rescue))
				options += "Toggle winch"
	if(airborne() || flight_state == BF_IDLE)
		options += list("Radar", "Night vision", "Sensors off")
	var/current = flight_state
	var/choice = tgui_input_list(user, "[current] | Fuel [round(fuel)] | Battery [round(battery)] | [sensor_mode || "Sensors off"] | [primary]: [primary?.rounds] | [bay]: [bay?.rounds]", name, options)
	if(!choice || QDELETED(src) || !pilot_ready(user) || current != flight_state)
		return
	playsound(cabin.aisle, 'sound/vehicles/vtol/buttonpress.ogg', 30)
	switch(choice)
		if("Disconnect tug")
			var/turf/park = get_step(get_step(src, dir), dir)
			if(tug && park && !is_blocked_turf(park) && !isgroundlessturf(park))
				tug.forceMove(park)
				tug = null
				update_appearance()
		if("Deploy wings", "Stow wings")
			if(tug)
				return
			set_flight_state(current == BF_STOWED ? BF_DEPLOYED : BF_STOWED)
			playsound(src, 'sound/vehicles/vtol/mechanical.ogg', 45)
		if("Start engines", "Stop engines")
			if(!engine || !fuel)
				return
			set_flight_state(current == BF_IDLE ? BF_DEPLOYED : BF_IDLE)
			playsound(src, current == BF_IDLE ? 'sound/vehicles/vtol/engineshutdown.ogg' : 'sound/vehicles/vtol/enginestartup.ogg', 55)
		if("Take off", "Land")
			toggle_altitude(user)
		if("Toggle rear ramp")
			toggle_ramp()
		if("Toggle winch")
			if(line)
				QDEL_NULL(line)
			else
				deploy_line()
		if("Radar", "Night vision")
			if(sensors && battery)
				set_sensor(choice)
		if("Sensors off")
			set_sensor(null)

/obj/vehicle/sealed/blackfoot/proc/set_sensor(mode)
	QDEL_LIST(radar_blips)
	radar_blips = list()
	for(var/mob/living/pilot AS in return_drivers())
		if(sensor_mode == "Night vision")
			REMOVE_TRAIT(pilot, TRAIT_SEE_IN_DARK, REF(src))
		if(mode == "Night vision")
			ADD_TRAIT(pilot, TRAIT_SEE_IN_DARK, REF(src))
		pilot.update_sight()
	sensor_mode = mode

/obj/vehicle/sealed/blackfoot/proc/scan_contacts()
	QDEL_LIST(radar_blips)
	radar_blips = list()
	for(var/mob/living/carbon/xenomorph/contact AS in GLOB.alive_xeno_list)
		if(!isturf(contact.loc) || !is_on_connected_level(src, contact) || (contact.x - x) ** 2 + (contact.y - y) ** 2 > 45 ** 2)
			continue
		var/obj/effect/blackfoot_contact/blip = new(contact.loc)
		radar_blips += blip
		SSminimaps.add_marker(blip, MINIMAP_FLAG_MARINE, image('icons/UI_icons/map_blips.dmi', null, "xenominion", MINIMAP_BLIPS_LAYER))
		if(length(radar_blips) >= 12)
			break
	for(var/mob/pilot AS in return_drivers())
		pilot.playsound_local(get_turf(pilot), 'sound/vehicles/vtol/radaractive.ogg', 20)

/obj/effect/blackfoot_contact
	name = "AQ-133 radar contact"
	invisibility = INVISIBILITY_ABSTRACT
	anchored = TRUE
	pass_flags = Z_FLYING
