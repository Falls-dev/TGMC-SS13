/// Locations of a raid, one per ground map, and the screen where raiders pick one.
GLOBAL_DATUM_INIT(raid_map, /datum/raid_map, new)

/datum/raid_location
	var/name
	var/z
	/// Outdoor turfs where raiders land, beacons stand on some of them.
	var/list/drop_sites = list()
	/// All connected turfs, indoors too.
	var/list/patrol_sites = list()
	var/patrol_limit
	/// Minimap as base64, made when first shown.
	var/picture

/datum/raid_location/New(name, z)
	src.name = name
	src.z = z

/// How many tiles daylight reaches into dark areas.
#define DAYLIGHT_REACH 6
#define DAYLIGHT_ALPHA 190

/// Lights everything under the open sky. Without it these maps are dark.
/datum/raid_location/proc/daylight()
	var/list/zones = list()
	var/color = name == "LV624" ? "#f0f5dc" : "#ffd9b8"
	for(var/area/zone AS in GLOB.areas)
		if(zone.ceiling <= CEILING_GLASS && !isspacearea(zone) && length(zone.get_turfs_by_zlevel(z)))
			zone.set_base_lighting(color, DAYLIGHT_ALPHA)
			zones[zone] = TRUE
	soften_daylight(zones, color)

/// Fades daylight out over the dark tiles around the lit zones, area lighting alone ends in a hard edge.
/// shortcut: done once, doors opened and walls broken later let no more light in. Redo it around them if that is ever wanted.
/datum/raid_location/proc/soften_daylight(list/zones, color)
	var/list/levels = list() //turf = brightness from 0 to 1, walls are 0: they are lit but let nothing through
	var/list/edge = list()
	for(var/area/zone AS in zones)
		for(var/turf/lit AS in zone.get_turfs_by_zlevel(z))
			if(!IS_OPAQUE_TURF(lit))
				edge += lit
	var/list/reached = list()
	for(var/depth in 1 to DAYLIGHT_REACH)
		var/list/next_edge = list()
		for(var/turf/source AS in edge)
			for(var/direction in GLOB.cardinals)
				var/turf/target = get_step(source, direction)
				if(!target || !isnull(levels[target]) || zones[target.loc])
					continue
				var/area/zone = target.loc
				if(zone.base_lighting_alpha)
					continue
				reached += target
				if(IS_OPAQUE_TURF(target))
					levels[target] = 0
					continue
				levels[target] = 1 - depth / DAYLIGHT_REACH
				next_edge += target
		edge = next_edge

	var/list/channels = rgb2num(color)
	var/red = channels[1] / 255 * DAYLIGHT_ALPHA / 255
	var/green = channels[2] / 255 * DAYLIGHT_ALPHA / 255
	var/blue = channels[3] / 255 * DAYLIGHT_ALPHA / 255
	for(var/turf/target AS in reached)
		var/list/corners = list()
		for(var/corner in list(SOUTHWEST, SOUTHEAST, NORTHWEST, NORTHEAST)) //the order of channels in LIGHTING_ICON
			var/level = levels[target]
			for(var/direction in list(corner, corner & (NORTH|SOUTH), corner & (EAST|WEST)))
				var/turf/neighbor = get_step(target, direction)
				if(neighbor)
					level = max(level, zones[neighbor.loc] ? !IS_OPAQUE_TURF(neighbor) : levels[neighbor])
			corners += list(level * red, level * green, level * blue, 0)
		corners += list(0, 0, 0, 1)
		var/mutable_appearance/light = mutable_appearance(LIGHTING_ICON, null, LIGHTING_PRIMARY_LAYER, appearance_flags = RESET_TRANSFORM|RESET_ALPHA|RESET_COLOR)
		light.blend_mode = BLEND_ADD
		light.color = corners
		SET_PLANE_EXPLICIT(light, LIGHTING_PLANE, target)
		target.daylight_overlay = light
		target.luminosity = 1
		target.add_overlay(light)

#undef DAYLIGHT_REACH
#undef DAYLIGHT_ALPHA

/datum/raid_location/proc/picture()
	if(!picture)
		var/datum/hud_displays/minimap = SSminimaps.minimaps_by_z["[z]"]
		picture = minimap?.hud_image ? icon2base64(minimap.hud_image) : ""
	return picture

/datum/game_mode/extraction
	var/list/locations = list()

/datum/extraction_account
	/// Location picked on the map screen. In a squad only the leader's counts.
	var/datum/raid_location/location

/// Where a player will land: the first location until somebody picks another.
/datum/game_mode/extraction/proc/chosen_location(key)
	var/datum/raid_squad/squad = get_account(key).squad
	return get_account(squad ? squad.members[1] : key).location || locations[1]

/datum/game_mode/extraction/proc/choose_location(key, index)
	var/datum/extraction_account/account = get_account(key)
	if(!isnum(index) || !(index in 1 to length(locations)) || (account.squad && account.squad.members[1] != key))
		return FALSE
	if(chosen_location(key) == locations[index])
		return FALSE
	account.location = locations[index]
	if(account.squad)
		account.squad.ready.Cut() //they agreed to another place
		account.squad.announce("Командир выбрал локацию: [account.location.name].")
	return TRUE

/datum/raid_map

/datum/raid_map/ui_state(mob/user)
	return GLOB.always_state

/datum/raid_map/ui_status(mob/living/user, datum/ui_state/state)
	var/datum/game_mode/extraction/raid = SSticker.mode
	if(!istype(raid) || raid.round_finished || !ishuman(user) || !istype(user.job, /datum/job/raider) || user.incapacitated() || !is_mainship_level(user.z))
		return UI_CLOSE
	return UI_INTERACTIVE

/datum/raid_map/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		var/client/player = user.client
		if(!player || ui_status(user) != UI_INTERACTIVE)
			return
		SStgui.close_user_uis(user, GLOB.raid_inventory) //both use the same browser
		ui = new(user, src, "RaidMap", "Выбор локации")
		ui.open(player.raid_window())

/datum/raid_map/ui_static_data(mob/user)
	var/datum/game_mode/extraction/raid = SSticker.mode
	var/list/locations = list()
	for(var/datum/raid_location/location AS in raid.locations)
		locations += list(list("name" = location.name, "picture" = location.picture(), "night" = location.z == raid.night_z))
	return list("locations" = locations)

/datum/raid_map/ui_data(mob/user)
	var/datum/game_mode/extraction/raid = SSticker.mode
	var/datum/raid_squad/squad = raid.get_account(user.ckey).squad
	return list(
		"selected" = raid.locations.Find(raid.chosen_location(user.ckey)),
		"time" = raid.game_end_countdown(),
		"phase" = raid.phase(),
		"tower" = raid.tower_status(),
		"airdrop" = raid.airdrop_status(),
		"squad" = raid.squad_data(user),
		"can_choose" = !squad || squad.members[1] == user.ckey,
	)

/datum/raid_map/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	var/mob/living/carbon/human/user = ui.user
	var/datum/game_mode/extraction/raid = SSticker.mode
	switch(action)
		if("choose")
			return raid.choose_location(user.ckey, params["index"])
		if("deploy")
			var/datum/raid_squad/squad = raid.get_account(user.ckey).squad
			if(squad)
				squad.toggle_ready(user.ckey)
			else if(!user.buckled && isturf(user.loc))
				raid.deploy(user)
			return TRUE
		if("close")
			ui.close()
