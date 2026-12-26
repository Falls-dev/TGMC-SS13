/obj/machinery/fob/equipment/terminal
	name = "UE-09 service terminal"
	desc = "Monitors ADS power, deployed weapons and their cameras. Runs on standby power. Deploy with a wrench."
	icon = 'icons/obj/machines/fob/service_terminal.dmi'
	icon_state = "terminal_undeployed"
	interaction_flags = INTERACT_MACHINE_TGUI|INTERACT_POWERLOADER_PICKUP_ALLOWED
	accepts_standby = TRUE
	critical_particles = /particles/fob_sparks
	/// Each operator can monitor a different platform.
	var/list/atom/movable/screen/map_view/camera/fob/feeds = list()

/obj/machinery/fob/equipment/terminal/Destroy()
	SStgui.close_uis(src)
	return ..()

/obj/machinery/fob/equipment/terminal/refresh_grid()
	. = ..()
	if(repair_step || !anchored || !isturf(loc))
		SStgui.close_uis(src)
	else if(!grid_powered)
		for(var/mob/user as anything in feeds)
			feeds[user].update_feed(null)

/obj/machinery/fob/equipment/terminal/update_icon_state()
	. = ..()
	icon_state = anchored ? (grid_powered ? "terminal" : "terminal_off") : initial(icon_state)

/obj/machinery/fob/equipment/terminal/ui_status(mob/user, datum/ui_state/state)
	. = ..()
	// A disabled UI would otherwise keep rendering the last camera's turfs.
	if(. == UI_DISABLED || repair_step || !anchored || !isturf(loc))
		return UI_CLOSE

/obj/machinery/fob/equipment/terminal/ui_interact(mob/user, datum/tgui/ui)
	if(repair_step)
		balloon_alert(user, "repair terminal first")
		return
	if(!anchored || !isturf(loc))
		balloon_alert(user, "deploy with a wrench")
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(ui)
		return
	var/atom/movable/screen/map_view/camera/fob/feed = new
	feed.generate_view("ads_[REF(feed)]_map")
	feed.show_camera_static()
	feeds[user] = feed
	ui = new(user, src, "FobTerminal", name)
	if(!ui.open())
		feeds -= user
		qdel(feed)
		return
	feed.display_to(user, ui.window)

/obj/machinery/fob/equipment/terminal/ui_close(mob/user)
	. = ..()
	var/atom/movable/screen/map_view/camera/fob/feed = feeds[user]
	feeds -= user
	feed?.hide_from(user)
	qdel(feed)

/obj/machinery/fob/equipment/terminal/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(. || !grid_powered || action != "camera")
		return
	var/atom/movable/screen/map_view/camera/fob/feed = feeds[ui.user]
	if(!feed)
		return
	// Only references matched against the local, active platforms in ui_data can supply a view.
	feed.selected_ref = params["ref"]
	return TRUE

/obj/machinery/fob/equipment/terminal/ui_data(mob/user)
	var/list/generators = list()
	for(var/obj/machinery/fob/source/backup/generator in GLOB.fob_sources)
		if(generator.z == z && isturf(generator.loc))
			generators += list(generator.terminal_report())
	if(GLOB.fob_generator_losses["[z]"])
		generators += GLOB.fob_generator_losses["[z]"]
	var/atom/movable/screen/map_view/camera/fob/feed = feeds[user]
	var/obj/machinery/fob/source/supply = fob_power_source(src, allow_standby = TRUE)
	// TGUI merges updates, so clear the previous source and camera when power fails.
	if(!grid_powered || !supply)
		return list(
			"generators" = generators,
			"source" = null,
			"platforms" = list(),
			"selected" = null,
			"mapRef" = feed?.assigned_map,
		)
	var/source_name = supply.name
	if(istype(supply, /obj/machinery/fob/source/backup))
		var/obj/machinery/fob/source/backup/backup = supply
		source_name += " #[backup.serial_number]"
	var/remaining = supply.shutdown_timer ? timeleft(supply.shutdown_timer) : null
	var/sensor_count = 0
	for(var/obj/machinery/fob/equipment/sensor/sensor AS in GLOB.fob_sensors)
		if(supply.covers(sensor))
			sensor_count++

	var/obj/machinery/fob/equipment/platform/selected
	var/list/platforms = list()
	for(var/obj/machinery/fob/equipment/platform/platform AS in GLOB.fob_platforms)
		if(!supply.covers(platform))
			continue
		var/obj/machinery/fob/module/weapon = platform.installed
		var/active = platform.grid_powered && !isnull(weapon)
		if(active && feed?.selected_ref == REF(platform))
			selected = platform
		platforms += list(list(
			"ref" = REF(platform),
			"location" = "[get_area_name(platform)] ([platform.x], [platform.y])",
			"weapon" = weapon?.name,
			"active" = active,
			"integrity" = platform.obj_integrity,
			"maxIntegrity" = platform.max_integrity,
			"rounds" = weapon?.rounds,
			"capacity" = weapon?.capacity,
			"reload" = weapon?.reload_timer ? CEILING(timeleft(weapon.reload_timer) / (1 SECONDS), 1) : 0,
			"repair" = platform.repair_step ? platform.repair_tools[platform.repair_step] : null,
		))
	feed?.update_feed(selected)
	return list(
		"generators" = generators,
		"source" = source_name,
		"radius" = supply.power_radius,
		"standby" = supply.standby,
		"reserve" = supply.shutdown_timer && istype(supply, /obj/machinery/fob/source/transformer),
		"runtime" = isnull(remaining) ? null : gameTimestamp("mm:ss", remaining),
		"charge" = isnull(remaining) ? null : remaining / supply.reserve_capacity,
		"sensors" = sensor_count,
		"platforms" = platforms,
		"mapRef" = feed?.assigned_map,
		"selected" = feed?.selected_ref,
	)

/atom/movable/screen/map_view/camera/fob
	var/selected_ref

/atom/movable/screen/map_view/camera/fob/proc/update_feed(obj/machinery/fob/equipment/platform/platform)
	if(!platform)
		if(selected_ref || length(vis_contents))
			selected_ref = null
			show_camera_static()
		return
	// Recheck sight lines as doors open and close.
	var/list/visible_turfs = list()
	for(var/turf/tile in view(7, platform))
		visible_turfs += tile
	if(!length(visible_turfs))
		show_camera_static()
		return
	var/list/bounds = get_bbox_of_atoms(visible_turfs)
	show_camera(visible_turfs, bounds[3] - bounds[1] + 1, bounds[4] - bounds[2] + 1)
