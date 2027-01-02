#define MAX_SUPPLY_DROPS 4

/obj/machinery/computer/supplydrop_console
	name = "supply drop console"
	desc = "used by shipside staff to issue supply drops to squad beacons"
	icon_state = "supplydrop"
	screen_overlay = "supplydrop_screen"
	interaction_flags = INTERACT_MACHINE_TGUI
	circuit = /obj/item/circuitboard/computer/supplydrop
	faction = FACTION_TERRAGOV
	///Time between two supply drops
	var/launch_cooldown = 30 SECONDS
	///The beacon we will send the supplies
	var/datum/supply_beacon/supply_beacon = null
	///The linked supply pad of this console
	var/obj/structure/supply_drop/supply_pad
	///The content sent
	var/list/supplies = list()
	///Координаты для сброса по ним
	var/target_x = 1
	var/target_y = 1
	var/target_z
	///Координаты для сброса по карте
	var/map_target_x
	var/map_target_y
	var/map_target_z
	var/map_target_selected = FALSE
	///Чтобы не открывали несколько окон миникарты на одной консоли
	var/choosing_target = FALSE
	COOLDOWN_DECLARE(next_fire)
	///Reference to the balloon vis obj effect
	var/atom/movable/vis_obj/fulton_balloon/balloon
	var/obj/effect/fulton_extraction_holder/holder_obj

/obj/machinery/computer/supplydrop_console/Initialize(mapload)
	. = ..()
	balloon = new()
	holder_obj = new()
	RegisterSignal(SSdcs, COMSIG_GLOB_SUPPLY_BEACON_CREATED, PROC_REF(ping_beacon))
	return INITIALIZE_HINT_LATELOAD

/obj/machinery/computer/supplydrop_console/LateInitialize()
	. = ..()
	for(var/obj/structure/supply_drop/_supply_pad AS in GLOB.supply_pad_list)
		if(_supply_pad.faction == faction)
			supply_pad = _supply_pad
			return

/// Used to notify of a new beacon target
/obj/machinery/computer/supplydrop_console/proc/ping_beacon()
	SIGNAL_HANDLER
	playsound(src,'sound/machines/terminal_prompt_confirm.ogg', 50, TRUE)

/obj/machinery/computer/supplydrop_console/Destroy()
	supply_beacon = null
	supply_pad = null
	return ..()

/obj/machinery/computer/supplydrop_console/ui_interact(mob/user, datum/tgui/ui)
	. = ..()
	ui = SStgui.try_update_ui(user, src, ui)
	if (!ui)
		ui = new(user, src, "SupplyDropConsole", name)
		ui.open()


/obj/machinery/computer/supplydrop_console/ui_data(mob/user)
	. = ..()
	.["launch_cooldown"] = launch_cooldown
	.["current_beacon"] = list(
		"name" = supply_beacon?.name,
		"x_coords" = supply_beacon?.drop_location.x,
		"y_coords" = supply_beacon?.drop_location?.y,
		"z_coords" = supply_beacon?.drop_location?.z
	)
	.["supplies_count"] = length(supplies)
	.["next_fire"] = COOLDOWN_TIMELEFT(src, next_fire)
	.["target_x"] = target_x
	.["target_y"] = target_y
	var/list/ground_levels = SSmapping.levels_by_trait(ZTRAIT_GROUND)
	.["levels"] = ground_levels
	.["target_z"] = target_z || LAZYACCESS(ground_levels, 1)
	.["max_x"] = world.maxx
	.["max_y"] = world.maxy
	.["map_target_selected"] = map_target_selected
	.["map_target_x"] = map_target_x
	.["map_target_y"] = map_target_y
	.["map_target_z"] = map_target_z


/obj/machinery/computer/supplydrop_console/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return

	switch(action)
		if("select_beacon")
			var/list/beacon_list = GLOB.supply_beacon.Copy()
			for(var/beacon_name in beacon_list)
				var/datum/supply_beacon/beacon = beacon_list[beacon_name]
				if(!valid_supply_landing(beacon.drop_location))
					beacon_list -= beacon_name
					continue
			var/datum/supply_beacon/supply_beacon_choice = beacon_list[tgui_input_list(ui.user, "Select the beacon to send supplies", "Beacon choice", beacon_list)]
			if(!istype(supply_beacon_choice))
				return
			supply_beacon = supply_beacon_choice
			target_z = supply_beacon.drop_location.z
			map_target_selected = FALSE
			RegisterSignal(supply_beacon, COMSIG_QDELETING, PROC_REF(clean_supply_beacon), override = TRUE)
			refresh_pad()
		if("set_x")
			var/new_x = text2num(params["set_x"])
			if(!isnum(new_x))
				return
			target_x = new_x

		if("set_y")
			var/new_y = text2num(params["set_y"])
			if(!isnum(new_y))
				return
			target_y = new_y

		if("set_z")
			var/new_z = text2num(params["set_z"])
			if(new_z in SSmapping.levels_by_trait(ZTRAIT_GROUND))
				target_z = new_z

		if("target_coordinates")
			if(!isnum(target_x) || !isnum(target_y))
				to_chat(ui.user, "[icon2html(src, ui.user)] [span_warning("Enter valid X and Y coordinates first.")]")
				return
			var/map_z = target_z
			if(!map_z)
				var/list/ground_levels = SSmapping.levels_by_trait(ZTRAIT_GROUND)
				map_z = ground_levels[1]
			var/turf/target = locate(target_x, target_y, map_z)
			if(!valid_supply_landing(target))
				to_chat(ui.user, "[icon2html(src, ui.user)] [span_warning("The entered coordinates are not a valid ground target.")]")
				return
			map_target_x = target_x
			map_target_y = target_y
			map_target_z = map_z
			map_target_selected = TRUE

		if("open_map")
			open_map(ui.user)

		if("refresh_pad")
			refresh_pad()

		if("send_beacon")
			if(!COOLDOWN_FINISHED(src, next_fire))
				return

			var/turf/target
			if(map_target_selected)
				if(world.time < SSticker.round_start_time + SSticker.mode.deploy_time_lock)
					to_chat(usr, span_notice("Unable to launch a map-targeted supply drop before the combat area is available."))
					return
				target = locate(map_target_x, map_target_y, map_target_z)
			else if(supply_beacon)
				target = supply_beacon.drop_location
			else
				to_chat(usr, "[icon2html(src, usr)] [span_warning("Select a beacon or choose a target on the map.")]")
				return

			if(!length(supplies))
				to_chat(usr, "[icon2html(src, usr)] [span_warning("There wasn't any supplies found on the squads supply pad. Double check the pad.")]")
				return

			if(!istype(target) || !is_ground_level(target.z))
				to_chat(usr, "[icon2html(src, usr)] [span_warning("The selected target was not detected on the ground.")]")
				return
			if(!valid_supply_landing(target))
				to_chat(usr, "[icon2html(src, usr)] [span_warning("The selected target appears to be obstructed or out of bounds.")]")
				return

			COOLDOWN_START(src, next_fire, launch_cooldown)
			send_supplydrop(supplies, target, map_target_selected)

/obj/machinery/computer/supplydrop_console/proc/open_map(mob/user)
	if(choosing_target)
		return
	if(world.time < SSticker.round_start_time + SSticker.mode.deploy_time_lock)
		to_chat(user, span_notice("Unable to select a target before the combat area is available."))
		return
	var/map_z = target_z
	if(!map_z)
		var/list/ground_levels = SSmapping.levels_by_trait(ZTRAIT_GROUND)
		map_z = ground_levels[1]
	if(!map_z)
		to_chat(user, span_warning("No ground map is available."))
		return

	var/atom/movable/screen/minimap/map = SSminimaps.fetch_minimap_object(map_z, MINIMAP_FLAG_MARINE)
	user.client.screen += map
	choosing_target = TRUE
	var/list/polled_coords = map.get_coords_from_click(user)
	if(user.client)
		user.client.screen -= map
	choosing_target = FALSE

	if(!polled_coords)
		return
	if(!valid_supply_landing(locate(polled_coords[1], polled_coords[2], map_z)))
		to_chat(user, span_warning("Supply drops need solid ground and clear sky overhead."))
		return
	map_target_x = polled_coords[1]
	map_target_y = polled_coords[2]
	map_target_z = map_z
	map_target_selected = TRUE

///Clean up the supply beacon var
/obj/machinery/computer/supplydrop_console/proc/clean_supply_beacon()
	SIGNAL_HANDLER
	supply_beacon = null
	refresh_pad()

///Look for the content on the supply pad
/obj/machinery/computer/supplydrop_console/proc/refresh_pad()
	supplies = list()
	for(var/obj/C in supply_pad.loc)
		if(is_type_in_typecache(C, GLOB.supply_drops) && !C.anchored) //Can only send vendors, crates, unmanned vehicles and large crates
			supplies.Add(C)
		if(length(supplies) > MAX_SUPPLY_DROPS)
			break

///Start the supply drop process
/obj/machinery/computer/supplydrop_console/proc/send_supplydrop(list/supplies, turf/target, map_targeted = FALSE)

	if(!length(supplies) || length(supplies) > MAX_SUPPLY_DROPS)
		stack_trace("Trying to send a supply drop with an invalid amount of items [length(supplies)]")
		return

	if(!map_targeted && QDELETED(supply_beacon))
		stack_trace("Trying to send a supply drop without a supply beacon")
		return

	if(!valid_supply_landing(target))
		stack_trace("Trying to send a supply drop to an invalid turf")
		return

	supply_pad.visible_message(span_boldnotice("The supply drop is now loading into the launch tube! Stand by!"))
	supply_pad.visible_message(span_warning("\The [supply_pad] whirrs as it beings to load the supply drop into a bluespace launch tube. Stand clear!"))
	for(var/obj/C in supplies)
		C.anchored = TRUE //to avoid accidental pushes
	playsound(supply_pad.loc, 'sound/effects/bamf.ogg', 50, TRUE)
	if(map_targeted)
		visible_message("[icon2html(supply_pad, viewers(supply_pad))] [span_boldnotice("The [supply_pad.name] begins to beep toward the selected map target!")]")
	else
		visible_message("[icon2html(supply_beacon, viewers(supply_beacon))] [span_boldnotice("The [supply_pad.name] begins to beep!")]")
	addtimer(CALLBACK(src, PROC_REF(fire_supplydrop), supplies, target, map_targeted, supply_beacon), 10 SECONDS)

///Make the supplies teleport
/obj/machinery/computer/supplydrop_console/proc/fire_supplydrop(list/supplies, turf/target, map_targeted = FALSE, datum/supply_beacon/launch_beacon)
	for(var/obj/C in supplies)
		if(QDELETED(C))
			supplies.Remove(C)
			continue
		if(C.loc != supply_pad.loc) //Crate no longer on pad somehow, abort.
			supplies.Remove(C)
		C.anchored = FALSE //We need to un-anchor the crate after we're finished, even if it fails to send

	if(!map_targeted && (QDELETED(launch_beacon) || launch_beacon.drop_location != target))
		visible_message("[icon2html(supply_pad, usr)] [span_warning("Launch aborted! Supply beacon signal lost.")]")
		return

	if(!valid_supply_landing(target))
		visible_message("[icon2html(supply_pad, usr)] [span_warning("Launch aborted! The target is no longer valid.")]")
		return

	if(!length(supplies))
		visible_message("[icon2html(supply_pad, usr)] [span_warning("Launch aborted! No deployable object detected on the drop pad.")]")
		return

	target.visible_message(span_boldnotice("A supply drop appears suddenly!"))
	playsound(target, 'sound/effects/tadpolehovering.ogg', 30, TRUE)
	playsound(supply_pad.loc,'sound/effects/phasein.ogg', 50, TRUE)
	for(var/obj/C in supplies)
		C.moveToNullspace()
		holder_obj.appearance = C.appearance
		holder_obj.forceMove(target)
		addtimer(CALLBACK(src, PROC_REF(cleanup_delivery), C, target), 3 SECONDS)

	supply_pad.visible_message("[icon2html(supply_pad, viewers(src))] [span_boldnotice("Supply drop teleported! Another launch will be available in [launch_cooldown * 0.1] seconds.")]")

	balloon.icon_state = initial(balloon.icon_state)
	holder_obj.vis_contents += balloon

	flick("fulton_expand", balloon)
	balloon.icon_state = "fulton_balloon"

	holder_obj.pixel_z = 360
	animate(holder_obj, 3 SECONDS, pixel_z = 0)

/obj/machinery/computer/supplydrop_console/proc/cleanup_delivery(atom/movable/C, turf/TC)
	// A roof can be rebuilt or collapse during the balloon animation.
	C.forceMove(valid_supply_landing(TC) ? TC : get_turf(supply_pad))
	holder_obj.moveToNullspace()
	holder_obj.pixel_z = initial(C.pixel_z)
	holder_obj.vis_contents -= balloon
	balloon.icon_state = initial(balloon.icon_state)
