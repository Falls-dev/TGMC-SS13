/// One deployment of a raider, shown on the death screen.
/datum/raid_report
	var/player_key
	var/datum/game_mode/extraction/raid
	var/started
	var/list/kills = list()
	/// Last hit by a projectile: name, crew, weapon, distance, zone, time.
	var/list/last_hit
	/// Static data of the screen, filled in on death.
	var/list/result

/datum/extraction_account
	var/datum/raid_report/report

/datum/raid_report/New(mob/living/carbon/human/raider, datum/game_mode/extraction/raid)
	src.raid = raid
	player_key = raider.ckey
	started = world.time
	RegisterSignal(raider, COMSIG_LIVING_PROJECTILE_DAMAGE, PROC_REF(record_hit))
	RegisterSignal(raider, COMSIG_ITEM_ATTEMPT_ATTACK, PROC_REF(record_melee))
	RegisterSignal(raider, COMSIG_MOB_PRE_DEATH, PROC_REF(record_death))
	RegisterSignal(raider, COMSIG_MOB_DEATH, PROC_REF(on_raider_death))

/// Name and side of whoever shot or killed someone.
/datum/raid_report/proc/describe(mob/living/fighter)
	var/crew
	if(istype(fighter.job, /datum/job/raider))
		crew = fighter.job.comm_title
	else if(istype(fighter.job, /datum/job/som/ert/raid_bruiser) || istype(fighter.job, /datum/job/som/ert/raid_chief))
		crew = "босс"
	else if(istype(fighter.job, /datum/job/som/ert/raid_scav))
		crew = "Дикий"
	else if(fighter.faction == FACTION_SOM)
		crew = "патруль SOM"
	return list("name" = fighter.real_name || fighter.name, "crew" = crew)

/datum/raid_report/proc/record_hit(mob/living/target, atom/movable/projectile/shot)
	SIGNAL_HANDLER
	last_hit = isliving(shot.firer) ? describe(shot.firer) : list("name" = shot.shot_from?.name)
	if(isitem(shot.shot_from))
		last_hit["weapon"] = replacetext(shot.shot_from.name, " (Wielded)", "")
	if(shot.starting_turf)
		last_hit["distance"] = get_dist(shot.starting_turf, target)
	last_hit["zone"] = shot.def_zone
	last_hit["time"] = world.time

/// Computer-controlled attackers never set last_damage_source.
/datum/raid_report/proc/record_melee(mob/living/target, mob/living/attacker, obj/item/weapon)
	SIGNAL_HANDLER
	if(attacker == target || attacker.faction == target.faction) //self-treatment and first aid
		return
	last_hit = describe(attacker)
	last_hit["weapon"] = replacetext(weapon.name, " (Wielded)", "")
	last_hit["time"] = world.time

/// Runs before the body drops what it holds.
/datum/raid_report/proc/record_death(mob/living/carbon/human/raider)
	SIGNAL_HANDLER
	if(raider.stat == DEAD)
		return
	var/list/killer = last_hit
	var/mob/living/attacker = raider.last_damage_source
	if(isliving(attacker) && attacker != raider && (!last_hit || last_hit["time"] < world.time - 15 SECONDS))
		killer = describe(attacker)
	else if(last_hit && last_hit["time"] < world.time - 2 MINUTES)
		killer = null

	var/datum/raid_inventory/inventory = GLOB.raid_inventory
	var/list/lost = list()
	var/list/kept = list()
	var/value = 0
	for(var/key in inventory.slots)
		var/obj/item/worn = raider.get_item_by_slot(inventory.slots[key])
		if(worn && !(worn.item_flags & ITEM_ABSTRACT))
			lost += list(inventory.item_data(worn))
			for(var/obj/item/item in list(worn) + worn.GetAllContents())
				value += raid.loot_values[item.type]
	for(var/datum/storage/storage AS in inventory.worn_storages(raider))
		var/list/shown = istype(storage.parent, /obj/item/storage/raid_secure) ? kept : lost
		for(var/obj/item/item in storage.parent)
			shown += list(inventory.item_data(item))
	result = list(
		"name" = raider.real_name,
		"killer" = killer,
		"area" = get_area_name(raider),
		"time" = gameTimestamp("hh:mm:ss", world.time - started),
		"kills" = kills,
		"lost" = lost,
		"kept" = kept,
		"value" = value,
	)

/datum/raid_report/proc/on_raider_death(mob/living/source)
	SIGNAL_HANDLER
	addtimer(CALLBACK(src, PROC_REF(show)), 1.5 SECONDS)

/datum/raid_report/proc/show()
	var/client/player = GLOB.directory[player_key]
	if(!player?.mob)
		return
	SStgui.close_user_uis(player.mob, GLOB.raid_inventory) //both use the same browser
	ui_interact(player.mob)

/// Only for the dead: closes on revival and when a new character is made.
/datum/raid_report/ui_status(mob/user, datum/ui_state/state)
	return user.ckey == player_key && (isobserver(user) || isbrain(user) || (ishuman(user) && user.stat == DEAD)) ? UI_INTERACTIVE : UI_CLOSE

/datum/raid_report/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		var/client/player = user.client
		if(!player)
			return
		ui = new(user, src, "RaidDeath", "Итоги рейда")
		ui.open(player.tgui_windows["raid_menu"] || new /datum/tgui_window/raid_menu(player, "raid_menu"))

/datum/raid_report/ui_static_data(mob/user)
	return result

/datum/raid_report/ui_data(mob/user)
	return list(
		"respawn" = raid.get_respawn_time(user),
		"body" = !isobserver(user),
	)

/datum/raid_report/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	var/mob/user = ui.user
	switch(action)
		if("close")
			ui.close()
		if("ghost")
			ui.close()
			if(!isobserver(user))
				user.ghostize(TRUE)
		if("respawn")
			if(raid.get_respawn_time(user) != 0)
				return
			ui.close()
			INVOKE_ASYNC(user, TYPE_VERB_REF(/mob, respawn))
