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

/// Lights everything under the open sky. Without it these maps are dark.
/datum/raid_location/proc/daylight()
	for(var/area/zone AS in GLOB.areas)
		if(zone.ceiling <= CEILING_GLASS && !isspacearea(zone) && length(zone.get_turfs_by_zlevel(z)))
			zone.set_base_lighting(name == "LV624" ? "#f0f5dc" : "#ffd9b8", 190)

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
		ui.open(player.tgui_windows["raid_menu"] || new /datum/tgui_window/raid_menu(player, "raid_menu"))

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
