/// The finale: once the operation time is up a radio tower shows up. Raiders capture it, hold it against waves of guards and get evacuated.
/datum/game_mode/extraction
	var/obj/structure/raid_tower/tower
	/// When the round ends if nobody holds the tower.
	var/tower_deadline
	/// How long the tower must be held.
	var/defence_time = 15 MINUTES
	/// When the Normandy arrives. Null while nobody holds the tower.
	var/defence_end
	/// When a raider was last seen at the tower during the defence.
	var/last_defended
	var/next_assault
	/// Guards sent at the tower and when they were put on the map.
	var/list/attackers = list()
	/// Names of the raiders who made it aboard the Normandy, null until the tower is held to the end.
	var/list/evacuated

/obj/structure/raid_tower
	name = "радиовышка"
	desc = "Дальняя связь. Если запустить передатчик и удержать вышку, «Нормандия» придёт за вами. Щёлкните пустой рукой."
	icon = 'icons/obj/structures/comm_tower2.dmi'
	icon_state = "comm_tower_off"
	layer = ABOVE_ALL_MOB_LAYER
	density = TRUE
	anchored = TRUE
	resistance_flags = RESIST_ALL
	allow_pass_flags = PASS_PROJECTILE|PASS_AIR
	light_range = 9 //night guards notice whoever is lit
	light_color = COLOR_ORANGE
	/// Guards gather here.
	var/obj/effect/ai_node/node

/obj/structure/raid_tower/interact(mob/living/carbon/human/user)
	var/datum/game_mode/extraction/raid = SSticker.mode
	if(istype(raid))
		capture(user, raid)
	return TRUE

/obj/structure/raid_tower/proc/capture(mob/living/carbon/human/user, datum/game_mode/extraction/raid)
	if(!ishuman(user) || !user.ckey || !istype(user.job, /datum/job/raider))
		return
	if(raid.defence_end)
		balloon_alert(user, "Уже передаёт")
		return
	if(!do_after(user, 10 SECONDS, target = src) || raid.defence_end || raid.round_finished)
		return
	raid.start_defence(user)

/datum/game_mode/extraction/proc/raise_tower()
	for(var/datum/raid_location/location AS in shuffle(locations))
		for(var/turf/site AS in shuffle(location.drop_sites))
			if(is_blocked_turf(site) || get_dist(site, nearest(site, beacons)) < 20)
				continue
			var/room = 0
			for(var/turf/open/floor/spot in RANGE_TURFS(3, site))
				room += !is_blocked_turf(spot)
			if(room < 35)
				continue
			//not on the AI node itself, or it could not be reached
			for(var/turf/open/floor/spot in orange(1, site))
				if(!is_blocked_turf(spot))
					return place_tower(spot, locate(/obj/effect/ai_node) in site)

/datum/game_mode/extraction/proc/place_tower(turf/site, obj/effect/ai_node/node)
	tower = new(site)
	tower.node = node
	tower_deadline = world.time + 30 MINUTES
	priority_announce("Новое задание «Сигнал домой». На [SSmapping.z_list[site.z].name] заработала радиовышка, место: [get_area(site)]. Захватите её и удерживайте 15 минут, тогда за вами придёт «Нормандия». Экипажи Kestrel и Jackal спасаются вместе. Направление смотрите во вкладке Status. На захват у вас полчаса.", title = "Радиовышка", type = ANNOUNCEMENT_PRIORITY, sound = 'sound/AI/crash_start.ogg', color_override = "orange")
	return tower

/// Conscious raiders at the tower.
/datum/game_mode/extraction/proc/defenders()
	. = list()
	for(var/mob/living/carbon/human/raider in GLOB.player_list)
		if(raider.stat == CONSCIOUS && raider.z == tower.z && get_dist(raider, tower) <= 15 && istype(raider.job, /datum/job/raider))
			. += raider

/datum/game_mode/extraction/proc/start_defence(mob/living/user)
	get_asset_datum(/datum/asset/simple/raid_ending)
	defence_end = world.time + defence_time
	last_defended = world.time
	next_assault = world.time + 20 SECONDS
	tower.icon_state = "comm_tower"
	tower.set_light_color(COLOR_GREEN)
	for(var/client/player AS in GLOB.clients) //the film is big, so it is sent long before it is needed
		SSassets.transport.send_assets(player, list("raid_ending.mp4"))
	priority_announce("[user.real_name] запускает передатчик. «Нормандия» будет через 15 минут, но сигнал слышат и враги. Держитесь у вышки: если она останется без защиты на минуту, передача оборвётся.", title = "Оборона радиовышки", type = ANNOUNCEMENT_PRIORITY, sound = 'sound/effects/dropship_sonic_boom.ogg', color_override = "green")

/datum/game_mode/extraction/proc/lose_tower()
	defence_end = null
	tower_deadline = max(tower_deadline, world.time + 10 MINUTES)
	tower.icon_state = "comm_tower_off"
	tower.set_light_color(COLOR_ORANGE)
	priority_announce("У радиовышки никого не осталось, передача оборвалась. Захватите её заново, оборона начнётся сначала.", title = "Вышка потеряна", type = ANNOUNCEMENT_PRIORITY, color_override = "red")

/datum/game_mode/extraction/proc/process_tower()
	if(evacuated)
		return
	if(!tower)
		if(world.time >= SSticker.round_start_time + operation_duration)
			raise_tower()
		return
	if(!defence_end)
		return
	var/list/defenders = defenders()
	if(length(defenders))
		last_defended = world.time
	else if(world.time >= last_defended + 1 MINUTES)
		lose_tower()
		return
	if(world.time >= defence_end)
		evacuate(defenders)
		return
	if(world.time >= next_assault)
		next_assault = world.time + 45 SECONDS
		INVOKE_ASYNC(src, PROC_REF(assault), length(defenders))

/// One wave. It grows with the number of defenders and in the second half of the defence.
/datum/game_mode/extraction/proc/assault(defender_count)
	for(var/mob/living/guard AS in attackers)
		if(QDELETED(guard) || guard.stat == DEAD)
			attackers -= guard
	var/list/sites = assault_sites()
	//those who got stuck on the way try from another side
	for(var/mob/living/guard AS in attackers)
		if(length(sites) && world.time > attackers[guard] + 90 SECONDS && get_dist(guard, tower) > 15 && !raider_within(guard, 15))
			attackers[guard] = world.time
			guard.forceMove(pick(sites))
	var/wave = min(2 + min(defender_count, 6) + (defence_end - world.time < defence_time * 0.5), 24 - length(attackers))
	for(var/i in 1 to wave)
		if(!defence_end || !length(sites))
			return
		spawn_attacker(pick(sites))
		sleep(1 SECONDS)

/// Where attackers may appear: near the tower, but out of sight.
/datum/game_mode/extraction/proc/assault_sites()
	. = list()
	for(var/datum/raid_location/location AS in locations)
		if(location.z != tower.z)
			continue
		for(var/turf/site AS in location.patrol_sites)
			var/distance = get_dist(site, tower)
			if(distance >= 18 && distance <= 35 && !is_blocked_turf(site) && !raider_within(site, 14))
				. += site

/datum/game_mode/extraction/proc/raider_within(atom/center, distance)
	for(var/mob/living/raider in GLOB.player_list)
		if(raider.stat != DEAD && raider.z == center.z && get_dist(raider, center) <= distance)
			return TRUE
	return FALSE

/datum/game_mode/extraction/proc/spawn_attacker(turf/site)
	var/list/squad = spawn_npc_squad(site, list(pick(35; /datum/job/som/ert/recruit, 45; /datum/job/som/ert/standard, 20; /datum/job/som/ert/veteran)), /datum/ai_behavior/human/raid_patrol)
	var/mob/living/carbon/human/guard = squad[1]
	patrols += guard
	attackers[guard] = world.time
	track_contract_target(guard)
	var/datum/component/ai_controller/controller = guard.GetComponent(/datum/component/ai_controller)
	controller?.ai_behavior?.set_goal_node(new_goal_node = tower.node)
	return guard

/datum/game_mode/extraction/proc/evacuate(list/survivors)
	evacuated = list()
	QDEL_LIST(attackers) //nobody should be shot at behind the film
	for(var/mob/living/carbon/human/raider AS in survivors)
		evacuated += raider.real_name
		raider.status_flags |= GODMODE //already aboard, the round only waits for the film
		var/datum/extraction_account/account = get_account(raider.ckey)
		account.extractions++
		account.credits += 500
		account.reputation += 3
		account.save_account()
	for(var/client/player AS in GLOB.clients)
		SStgui.close_user_uis(player.mob) //the film uses the same browser as the other raid screens
		INVOKE_ASYNC(src, TYPE_PROC_REF(/datum, ui_interact), player.mob)
	addtimer(VARSET_CALLBACK(src, round_finished, "Radio tower held"), 50 SECONDS) //the film takes 40

/datum/asset/simple/raid_ending
	assets = list("raid_ending.mp4" = 'icons/UI_Icons/tgui/raid_ending.mp4')

/datum/game_mode/extraction/ui_state(mob/user)
	return GLOB.always_state

/datum/game_mode/extraction/ui_assets(mob/user)
	return list(get_asset_datum(/datum/asset/simple/raid_ending))

/datum/game_mode/extraction/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		var/client/player = user?.client
		if(!player || !evacuated)
			return
		ui = new(user, src, "RaidEnding", "Эвакуация")
		ui.open(player.tgui_windows["raid_menu"] || new /datum/tgui_window/raid_menu(player, "raid_menu"))

/datum/game_mode/extraction/ui_static_data(mob/user)
	return list("evacuated" = evacuated)

/datum/game_mode/extraction/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	switch(action)
		if("playing") //browsers only start a muted video on their own
			SEND_SOUND(ui.user, sound(null, channel = CHANNEL_LOBBYMUSIC))
			SEND_SOUND(ui.user, sound('sound/effects/raid_ending.ogg', channel = CHANNEL_CINEMATIC, volume = 60))
		if("close")
			SEND_SOUND(ui.user, sound(null, channel = CHANNEL_CINEMATIC))
			ui.close()

/// Label and value of the main timer.
/datum/game_mode/extraction/proc/phase()
	if(!tower)
		return "До сигнала с радиовышки"
	return defence_end ? "До прилёта «Нормандии»" : "На захват радиовышки"

/datum/game_mode/extraction/proc/tower_status(mob/user)
	if(!tower)
		return
	. = "[SSmapping.z_list[tower.z].name], [get_area(tower)]"
	if(defence_end)
		. += length(defenders()) ? " (держим)" : " (без защиты, связь оборвётся через [max(0, round((last_defended + 1 MINUTES - world.time) / 10))] с)"
	else
		. += " (захватите её)"
	if(user?.z == tower.z)
		. += ", [get_dist(user, tower)] tiles [dir2text(get_dir(user, tower))]"
