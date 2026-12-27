/// A timed operation with repeat deployments and persistent player accounts.
/datum/game_mode/extraction
	name = "Extraction"
	config_tag = "Extraction"
	whitelist_ground_maps = list(MAP_BIG_RED)
	blacklist_ground_maps = null
	whitelist_ship_maps = list(MAP_PETREL)
	valid_job_types = list(/datum/job/raider = -1, /datum/job/raider/jackal = -1)
	factions = list(FACTION_TERRAGOV, FACTION_ICC)
	squads_max_number = 0
	var/list/crews = list()
	var/list/score = list(FACTION_TERRAGOV = 0, FACTION_ICC = 0)
	allow_persistence_save = FALSE
	respawn_time = 2 MINUTES
	/// Time until the radio tower shows up, see extraction_tower.dm.
	var/operation_duration = 90 MINUTES
	/// Per-ckey accounts survive death and reconnects.
	var/list/accounts = list()
	var/list/traders = list()
	var/list/beacons = list()
	/// Only these specific objects have resale value, even if the ship supplies the same model.
	var/list/salvage = list()
	var/list/loot_values = list(
		/obj/item/disk/colony_records = 90,
		/obj/item/binoculars = 25,
		/obj/item/cell/high = 35,
		/obj/item/weapon/gun/pistol/m1911 = 30,
		/obj/item/weapon/gun/smg/uzi = 60,
		/obj/item/clothing/suit/armor/bulletproof = 55,
		/obj/item/reagent_containers/hypospray/autoinjector/combat = 20,
		/obj/item/clothing/head/welding/advanced/tagilla = 250,
		/obj/item/weapon/twohanded/sledgehammer = 80,
		/obj/item/weapon/gun/rifle/mpi_km/black = 180,
		/obj/item/weapon/gun/rifle/som = 220,
		/obj/item/ammo_magazine/rifle/som/ap = 25,
		/obj/item/weapon/gun/rifle/icc_sharpshooter = 250,
		/obj/item/ammo_magazine/rifle/icc_sharpshooter = 25,
		/obj/item/weapon/gun/smg/m25/elite = 200,
		/obj/item/ammo_magazine/smg/m25/ap = 20,
		/obj/item/weapon/gun/shotgun/som/burst = 230,
	)
	var/list/stock = list(
		/obj/item/weapon/gun/pistol/m1911 = 40,
		/obj/item/ammo_magazine/pistol/m1911 = 8,
		/obj/item/weapon/gun/smg/uzi = 95,
		/obj/item/ammo_magazine/smg/uzi = 15,
		/obj/item/weapon/gun/shotgun/pump/bolt = 75,
		/obj/item/ammo_magazine/rifle/bolt = 15,
		/obj/item/weapon/gun/revolver/standard_revolver = 50,
		/obj/item/ammo_magazine/revolver/standard_revolver = 10,
		/obj/item/clothing/suit/armor/vest = 35,
		/obj/item/clothing/suit/armor/bulletproof = 100,
		/obj/item/storage/backpack/satchel = 15,
		/obj/item/stack/medical/heal_pack/gauze = 8,
		/obj/item/stack/medical/heal_pack/ointment = 8,
		/obj/item/stack/medical/splint = 10,
		/obj/item/reagent_containers/hypospray/autoinjector/tricordrazine = 10,
		/obj/item/reagent_containers/pill/doctor_delight = 8,
		/obj/item/storage/box/tgmc_mre = 10,
		/obj/item/flashlight = 5,
		/obj/item/storage/belt/utility/full = 30,
		/obj/item/storage/belt/marine = 25,
		/obj/item/storage/belt/shotgun = 25,
		/obj/item/storage/pouch/magazine = 15,
		/obj/item/storage/pouch/medkit = 15,
		/obj/item/healthanalyzer = 15,
		/obj/item/attachable/flashlight = 10,
		/obj/item/attachable/bayonetknife = 15,
		/obj/item/attachable/compensator = 20,
		/obj/item/explosive/grenade/incendiary/molotov = 20,
	)
	var/list/tier_two = list(
		/obj/item/weapon/gun/rifle/ar12 = 150,
		/obj/item/ammo_magazine/rifle/ar12 = 20,
		/obj/item/weapon/gun/rifle/ar18 = 175,
		/obj/item/ammo_magazine/rifle/ar18 = 25,
		/obj/item/weapon/gun/rifle/mpi_km = 160,
		/obj/item/ammo_magazine/rifle/mpi_km = 22,
		/obj/item/weapon/gun/shotgun/pump/standard = 125,
		/obj/item/ammo_magazine/shotgun/buckshot = 15,
		/obj/item/weapon/gun/pistol/p14 = 65,
		/obj/item/ammo_magazine/pistol/p14 = 12,
		/obj/item/weapon/gun/smg/mp19 = 120,
		/obj/item/ammo_magazine/smg/mp19 = 18,
		/obj/item/weapon/gun/smg/ppsh = 135,
		/obj/item/ammo_magazine/smg/ppsh = 20,
		/obj/item/clothing/suit/storage/marine/icc/guard = 145,
		/obj/item/clothing/head/helmet/marine/icc/guard = 45,
		/obj/item/reagent_containers/hypospray/autoinjector/bicaridine = 15,
		/obj/item/reagent_containers/hypospray/autoinjector/kelotane = 15,
		/obj/item/reagent_containers/hypospray/autoinjector/tramadol = 15,
		/obj/item/reagent_containers/hypospray/autoinjector/combat = 25,
		/obj/item/attachable/magnetic_harness = 35,
		/obj/item/attachable/verticalgrip = 25,
		/obj/item/attachable/angledgrip = 25,
		/obj/item/attachable/reddot = 25,
		/obj/item/attachable/suppressor = 35,
		/obj/item/attachable/extended_barrel = 30,
		/obj/item/stack/medical/heal_pack/advanced/bruise_pack = 20,
		/obj/item/stack/medical/heal_pack/advanced/burn_pack = 20,
		/obj/item/explosive/grenade = 45,
		/obj/item/explosive/grenade/flashbang = 25,
		/obj/item/explosive/grenade/smokebomb = 20,
	)
	var/list/tier_three = list(
		/obj/item/weapon/gun/rifle/sr81 = 300,
		/obj/item/ammo_magazine/rifle/sr81 = 40,
		/obj/item/weapon/gun/rifle/sr127 = 400,
		/obj/item/ammo_magazine/rifle/sr127 = 55,
		/obj/item/weapon/gun/rifle/mg60 = 320,
		/obj/item/ammo_magazine/mg60 = 60,
		/obj/item/weapon/gun/smg/icc_pdw = 240,
		/obj/item/ammo_magazine/smg/icc_pdw = 30,
		/obj/item/weapon/gun/shotgun/pump/trenchgun = 230,
		/obj/item/weapon/gun/energy/lasgun/lasrifle/standard_marine_rifle = 275,
		/obj/item/weapon/gun/energy/lasgun/lasrifle/standard_marine_mlaser = 350,
		/obj/item/cell/lasgun/lasrifle = 40,
		/obj/item/weapon/gun/launcher/rocket/som = 400,
		/obj/item/ammo_magazine/rocket/som/heat = 100,
		/obj/item/weapon/gun/hmg08 = 450,
		/obj/item/ammo_magazine/hmg08 = 90,
		/obj/item/weapon/gun/standard_minigun = 550,
		/obj/item/ammo_magazine/heavy_minigun = 120,
		/obj/item/clothing/suit/storage/marine/icc/guard/heavy = 240,
		/obj/item/clothing/head/helmet/marine/icc/guard/heavy = 80,
		/obj/item/clothing/glasses/night_vision = 120,
		/obj/item/reagent_containers/hypospray/autoinjector/russian_red = 65,
		/obj/item/reagent_containers/pill/meralyne = 30,
		/obj/item/reagent_containers/pill/dermaline = 30,
		/obj/item/reagent_containers/hypospray/autoinjector/oxycodone = 30,
		/obj/item/reagent_containers/hypospray/autoinjector/quickclot = 25,
		/obj/item/attachable/scope/mini = 60,
		/obj/item/attachable/scope = 90,
		/obj/item/attachable/lasersight = 40,
		/obj/item/weapon/gun/grenade_launcher/underslung = 100,
	)
	var/list/tier_rep = list(0, 2, 5)
	var/list/cache_pools
	var/list/loot_rarity = list()
	var/list/patrols = list()
	/// Level of the location where it is night, the others have daylight.
	var/night_z
	var/wave_interval = 5 MINUTES
	var/next_wave
	var/loot_interval = 15 MINUTES
	var/next_loot
	/// Turfs where loose salvage appears.
	var/list/salvage_sites = list()
	var/obj/vehicle/sealed/armored/multitile/raid_boss/boss

/datum/game_mode/extraction/New()
	. = ..()
	cache_pools = list(stock.Copy(), tier_two, tier_three)
	stock += tier_two
	stock += tier_three
	for(var/product in loot_values)
		var/value = loot_values[product]
		loot_rarity[product] = value >= 60 ? "Rare" : (value >= 35 ? "Uncommon" : "Common")
	var/list/rarities = list("Common", "Uncommon", "Rare")
	for(var/product in stock)
		if(!loot_values[product])
			loot_values[product] = max(1, round(stock[product] * 0.5))
			loot_rarity[product] = rarities[product_tier(product)]

/datum/game_mode/extraction/proc/product_tier(product)
	if(tier_three[product])
		return 3
	return tier_two[product] ? 2 : 1

/datum/game_mode/extraction/can_start(bypass_checks = FALSE)
	if(!(SSmapping.configs[GROUND_MAP].map_name in whitelist_ground_maps) || !(SSmapping.configs[SHIP_MAP].map_name in whitelist_ship_maps))
		to_chat(world, span_warning("Extraction requires the Petrel and Big Red."))
		return FALSE
	return ..()

/datum/game_mode/extraction/announce()
	to_chat(world, span_round_header("The current maps are - [SSmapping.ground_map_names()]!"))
	priority_announce("Экипажи Kestrel и Jackal, через полтора часа заработает радиовышка: удержите её, и «Нормандия» заберёт вас домой. До тех пор победит команда, которая наберёт больше очков за добычу и жетоны противника. На борту «Петрела» действует перемирие. Оружие, патроны, медицину и задания дают торговцы на борту, у каждого своё. Выбором локации и высадкой заведует интендант. Вражеские подкрепления прибывают каждые пять минут, а добыча в ящиках и на земле обновляется каждые пятнадцать. На обеих локациях бродят Дикие. На Big Red не подпускайте к себе Сварщика, на LV-624 правит Барон со свитой. Один раз за операцию на карту упадёт груз с редким оружием, о месте сообщат всем. Сейчас ночь на [SSmapping.z_list[night_z].name]: возьмите фонарь, но помните, что с ним вас видно издалека. Для эвакуации найдите ближайший зелёный маяк по вкладке Status, нажмите на него пустой рукой и удерживайте позицию 10 секунд. Вернувшись на корабль, сдайте добычу интенданту.", title = "Операция «Эвакуация»", type = ANNOUNCEMENT_PRIORITY, sound = 'sound/AI/crash_start.ogg', color_override = "red")

/datum/game_mode/extraction/pre_setup()
	var/list/spawns = GLOB.spawns_by_job[/datum/job/raider]
	if(!length(spawns) || !length(GLOB.spawns_by_job[/datum/job/raider/jackal]))
		return FALSE
	for(var/obj/structure/raid_trader/quartermaster/trader in range(20, spawns[1]))
		traders += trader
	if(!length(traders))
		return FALSE
	// Outdoor roads are suitable for insertion and extraction. Patrols
	// and loot can also use indoor nodes, including those in modular buildings.
	var/list/locations_by_z = list()
	for(var/z in SSmapping.levels_by_trait(ZTRAIT_GROUND))
		locations_by_z["[z]"] = new /datum/raid_location(SSmapping.z_list[z].name, z)
	for(var/obj/effect/ai_node/node in GLOB.all_nodes)
		var/datum/raid_location/location = locations_by_z["[node.z]"]
		if(!location || !length(node.adjacent_nodes))
			continue
		var/turf/site = get_turf(node)
		if(!istype(site, /turf/open/floor) || is_blocked_turf(site))
			continue
		location.patrol_sites |= site
		if(is_road(site))
			location.drop_sites |= site
	for(var/z in locations_by_z)
		var/datum/raid_location/location = locations_by_z[z]
		if(length(location.drop_sites) < 6 || length(location.patrol_sites) < 20)
			log_world("Extraction: too few connected ground sites for deployment on [location.name].")
		else
			locations += location
	if(!length(locations))
		return FALSE
	. = ..()
	// Raiders deploy directly and never trigger a dropship landing at either LZ.
	SEND_GLOBAL_SIGNAL(COMSIG_GLOB_OPEN_TIMED_SHUTTERS_CRASH)
	convert_furniture()
	var/datum/raid_location/dark = pick(locations)
	night_z = dark.z
	for(var/datum/raid_location/location AS in shuffle(locations)) //the captain is on the first one
		populate(location)

/// Whether a turf is an outdoor road or path.
/datum/game_mode/extraction/proc/is_road(turf/site)
	if(istype(site, /turf/open/floor/asteroidfloor))
		return TRUE
	var/area/zone = site.loc
	return istype(site, /turf/open/floor/plating/ground/dirt) && zone.ceiling == CEILING_NONE

/// Puts beacons, enemies and loot on a location. Raiders split between locations, so each gets half of their share.
/datum/game_mode/extraction/proc/populate(datum/raid_location/location)
	var/list/sites = location.patrol_sites.Copy()
	var/list/exits = list()
	for(var/turf/site AS in shuffle(location.drop_sites))
		if(length(exits) >= 3)
			break
		if(length(exits) && get_dist(site, nearest(site, exits)) < 35)
			continue
		exits += new /obj/structure/extraction_beacon(site)
		location.drop_sites -= site
		location.patrol_sites -= site
		sites -= site
	beacons += exits
	if(location.z != night_z)
		location.daylight()

	var/list/weather = SSweather.eligible_zlevels["[location.z]"]
	weather?.Remove(/datum/weather/ash_storm/sand) //kills everyone outdoors, the harmless sandfall stays

	location.patrol_limit = clamp(12 + round(length(GLOB.ready_players) / 6), 12, 20)
	for(var/i in 1 to min(location.patrol_limit, length(sites)))
		spawn_patrol(pick_n_take(sites))
	if(location.name == "LV624")
		spawn_chief(pick_n_take(sites))
	else
		spawn_bruiser(pick_n_take(sites))
	for(var/i in 1 to min(scav_limit, length(sites)))
		spawn_scav(pick_n_take(sites))
	for(var/i in 1 to min(length(sites), 60 + round(1.5 * length(GLOB.ready_players))))
		var/turf/site = pick_n_take(sites)
		if(!(i % 3) || !spawn_container(site))
			spawn_salvage(site)
			salvage_sites += site

/datum/game_mode/extraction/proc/spawn_patrol(turf/site)
	var/special = QDELETED(officer) || officer.stat == DEAD
	var/guard = special ? /datum/job/som/ert/veteran : pick(40; /datum/job/som/ert/recruit, 45; /datum/job/som/ert/standard, 15; /datum/job/som/ert/veteran)
	var/list/squad = spawn_npc_squad(site, list(guard), /datum/ai_behavior/human/raid_patrol)
	for(var/mob/living/carbon/human/patrol AS in squad)
		patrols += patrol
		if(special)
			officer = patrol
			officer.fully_replace_character_name(officer.real_name, "Captain [pick("Rook", "Viper", "Flint", "Wolf")]")
		track_contract_target(patrol)

/datum/game_mode/extraction/process()
	. = ..()
	if(isnull(next_wave))
		next_wave = SSticker.round_start_time + wave_interval
		next_loot = SSticker.round_start_time + loot_interval
		next_airdrop = SSticker.round_start_time + rand(12, 20) MINUTES
	if(round_finished)
		return
	for(var/datum/raid_squad/squad AS in squads)
		squad.try_deploy()
		squad.redraw()
	process_tower()
	if(world.time >= next_loot)
		next_loot = world.time + loot_interval
		INVOKE_ASYNC(src, PROC_REF(refresh_loot))
	if(next_airdrop && world.time >= next_airdrop)
		call_airdrop()
	if(world.time < next_wave)
		return
	next_wave = world.time + wave_interval
	INVOKE_ASYNC(src, PROC_REF(reinforce_patrols))

/datum/game_mode/extraction/proc/reinforce_patrols()
	for(var/mob/living/guard AS in patrols + scavs)
		if(QDELETED(guard) || guard.stat == DEAD)
			patrols -= guard
			scavs -= guard
	for(var/datum/raid_location/location AS in shuffle(locations))
		reinforce(location)

/// How many of these mobs are on a location.
/datum/game_mode/extraction/proc/count_on(datum/raid_location/location, list/guards)
	. = 0
	for(var/mob/guard AS in guards)
		if(guard.z == location.z)
			.++

/datum/game_mode/extraction/proc/reinforce(datum/raid_location/location)
	location.patrol_limit = min(24, location.patrol_limit + 1)
	var/remaining = clamp(location.patrol_limit - count_on(location, patrols), 0, 3)
	var/new_scavs = clamp(scav_limit - count_on(location, scavs), 0, 3)
	for(var/turf/site AS in shuffle(location.patrol_sites))
		if(!remaining && !new_scavs)
			break
		if(is_blocked_turf(site) || get_dist(site, nearest(site, beacons)) < 12)
			continue
		var/occupied = FALSE
		for(var/mob/living/carbon/human/nearby in range(12, site))
			if(nearby.stat != DEAD)
				occupied = TRUE
				break
		if(occupied)
			continue
		if(remaining)
			spawn_patrol(site)
			remaining--
		else
			spawn_scav(site)
			new_scavs--
		sleep(1 SECONDS) //making one takes a whole tick, a row of them is a visible stutter

/datum/game_mode/extraction/proc/spawn_salvage(atom/location)
	var/loot_type
	switch(rand(1, 100))
		if(1 to 60)
			loot_type = pick(/obj/item/binoculars, /obj/item/weapon/gun/pistol/m1911, /obj/item/reagent_containers/hypospray/autoinjector/combat)
		if(61 to 90)
			loot_type = pick(/obj/item/cell/high, /obj/item/clothing/suit/armor/bulletproof)
		else
			loot_type = pick(/obj/item/disk/colony_records, /obj/item/weapon/gun/smg/uzi)
	mark_salvage(new loot_type(location))

/datum/game_mode/extraction/proc/mark_salvage(obj/item/loot)
	var/value = loot_values[loot.type]
	var/tier = loot_rarity[loot.type]
	salvage[loot] = value
	loot.desc += " [tier] salvage. The quartermaster offers [value] credits."
	RegisterSignal(loot, COMSIG_QDELETING, PROC_REF(remove_salvage))

/datum/job/som/ert/recruit
	title = "SOM Patrol Recruit"
	paygrade = "SOM_E3"
	outfit = /datum/outfit/job/raid_recruit

/datum/outfit/job/raid_recruit
	name = "Patrol recruit"
	jobtype = /datum/job/som/ert/recruit
	id = /obj/item/card/id/dogtag/som
	w_uniform = /obj/item/clothing/under/som/webbing
	shoes = /obj/item/clothing/shoes/marine/som
	r_hand = /obj/item/weapon/gun/pistol/m1911
	back = /obj/item/storage/backpack/satchel
	backpack_contents = list(/obj/item/ammo_magazine/pistol/m1911 = 3)

/datum/game_mode/extraction/proc/remove_salvage(obj/item/source)
	SIGNAL_HANDLER
	salvage -= source

/datum/game_mode/extraction/proc/nearest(atom/origin, list/locations)
	var/atom/closest
	for(var/atom/location AS in locations)
		if(location.z != origin.z)
			continue
		if(!closest || get_dist(origin, location) < get_dist(origin, closest))
			closest = location
	return closest

/datum/extraction_account
	var/credits = 120
	var/extractions = 0
	var/reputation = 0
	var/list/stash = list()
	var/save_path

/datum/game_mode/extraction/proc/get_account(player_key)
	if(!accounts[player_key])
		var/datum/extraction_account/account = new
		if(src == SSticker.mode && ckey(player_key) == player_key && !findtext(player_key, "guest", 1, 6))
			account.load_account("data/extraction/[player_key].sav")
		roll_contracts(account)
		accounts[player_key] = account
	return accounts[player_key]

/// Recheck the item and funds after the trader menu closes.
/datum/game_mode/extraction/proc/sell(mob/living/user, datum/extraction_account/account, obj/item/offered)
	if(QDELETED(offered) || offered != user.get_inactive_held_item())
		return FALSE
	var/price = offer_price(user, offered)
	if(!price || !user.dropItemToGround(offered))
		return FALSE
	account.credits += price
	if(user.faction in score)
		score[user.faction] += price
	account.save_account()
	qdel(offered)
	return TRUE

/datum/game_mode/extraction/proc/buy(mob/living/user, datum/extraction_account/account, product)
	var/cost = stock[product]
	if(!cost || cost > account.credits || tier_rep[product_tier(product)] > account.reputation)
		return FALSE
	account.credits -= cost
	account.save_account()
	user.put_in_hands(create_product(product, get_turf(user)))
	return TRUE

/// Keep the mini scope's exact type for weapon attachment compatibility.
/datum/game_mode/extraction/proc/create_product(product, atom/site)
	var/obj/item/item = new product(site)
	if(product_labels[product])
		item.name = product_labels[product]
	if(product == /obj/item/attachable/scope/mini)
		item.zoom_tile_offset = WORLD_VIEW_NUM
		item.desc += " Doubles forward viewing range from 7 to 14 tiles."
	return item

/// Lands user at a random quiet site of their location with the rest of the team next to them.
/datum/game_mode/extraction/proc/deploy(mob/living/carbon/human/user, list/team = list(user))
	var/datum/raid_location/location = chosen_location(user.ckey)
	for(var/turf/site AS in shuffle(location.drop_sites))
		if(is_blocked_turf(site) || get_dist(site, nearest(site, beacons)) < 15)
			continue
		var/occupied = FALSE
		for(var/mob/living/carbon/human/nearby in range(10, site))
			if(nearby.stat != DEAD)
				occupied = TRUE
				break
		if(occupied)
			continue
		var/list/spots = list()
		for(var/turf/open/floor/spot in orange(1, site))
			if(!is_blocked_turf(spot))
				spots += spot
		for(var/mob/living/carbon/human/raider AS in team)
			raider.stop_pulling()
			SStgui.close_user_uis(raider, GLOB.raid_map)
			raider.forceMove(raider == user || !length(spots) ? site : pick_n_take(spots))
			var/datum/extraction_account/account = get_account(raider.ckey)
			hide_quest_items(raider, account)
			QDEL_NULL(account.report)
			account.report = new(raider, src)
			to_chat(raider, span_boldnotice("Deployed at [location.name], [get_area(site)]. Check Status for the nearest extraction beacon.[location.z == night_z ? " It is night here, guards only notice you up close or in the light." : ""]"))
		return
	for(var/mob/raider AS in team)
		to_chat(raider, span_warning("No clear landing site. Try again shortly."))

/datum/game_mode/extraction/game_end_countdown()
	return gameTimestamp("hh:mm:ss", max(0, (defence_end || tower_deadline || SSticker.round_start_time + operation_duration) - world.time))

/datum/game_mode/extraction/get_status_tab_items(datum/dcs, mob/source, list/items)
	. = ..()
	if(!ishuman(source) || !source.ckey)
		return
	var/datum/extraction_account/account = get_account(source.ckey)
	items += "Credits: [account.credits] | Extractions: [account.extractions]"
	items += "Kestrel [score[FACTION_TERRAGOV]] : [score[FACTION_ICC]] Jackal"
	items += "[combat_objective(account)] ([account.kills]/[account.kill_goal])"
	var/obj/item/recovery = account.recovery
	items += "Recover: [initial(recovery.name)]"
	items += quest_status(source, account)
	if(tower)
		items += "Задание «Сигнал домой»: [tower_status(source)]"
	if(airdrop_site)
		items += "Сброс груза: [airdrop_status()][airdrop_site.z == source.z ? ", [get_dist(source, airdrop_site)] tiles [dir2text(get_dir(source, airdrop_site))]" : ""]"
	var/atom/destination = nearest(source, is_ground_level(source.z) ? beacons : traders)
	if(destination)
		items += "[destination.name]: [get_dist(source, destination)] tiles [dir2text(get_dir(source, destination))] ([get_area(destination)])"

/datum/game_mode/extraction/check_finished()
	//no tower after the time is up means the map had no room for it
	if(!round_finished && !defence_end && world.time >= (tower_deadline || SSticker.round_start_time + operation_duration + 1 MINUTES))
		round_finished = "Extraction window closed"
	return round_finished || ..()

/datum/game_mode/extraction/declare_completion()
	to_chat(world, span_round_header("[evacuated ? "«Нормандия» забрала выживших: [english_list(evacuated, "никого", " и ")]" : "Extraction window closed"]"))
	var/result = "Draw"
	if(score[FACTION_TERRAGOV] != score[FACTION_ICC])
		result = score[FACTION_TERRAGOV] > score[FACTION_ICC] ? "Kestrel wins" : "Jackal wins"
	to_chat(world, span_boldnotice("[result] — Kestrel [score[FACTION_TERRAGOV]] : [score[FACTION_ICC]] Jackal"))
	for(var/mob/player in GLOB.player_list)
		var/datum/extraction_account/account = accounts[player.ckey]
		if(account)
			to_chat(player, span_boldnotice("Successful extractions: [account.extractions]. Final balance: [account.credits] credits."))
	return ..()

/obj/item/disk/colony_records
	name = "colony records"
	desc = "A data disk containing colony shipping manifests."
	w_class = WEIGHT_CLASS_SMALL

/obj/structure/extraction_beacon
	name = "extraction beacon"
	desc = "Click with an empty hand and stay here for ten seconds to return to the ship."
	icon = 'icons/obj/items/npc_beacon.dmi'
	icon_state = "beacon_deployed_on"
	pixel_w = -8
	anchored = TRUE
	density = FALSE
	resistance_flags = RESIST_ALL
	light_range = 5
	light_color = COLOR_GREEN

/obj/structure/extraction_beacon/interact(mob/living/user)
	var/datum/game_mode/extraction/raid = SSticker.mode
	if(!istype(raid) || !ishuman(user) || !user.ckey || !user.Adjacent(src) || user.incapacitated() || user.buckled || !length(raid.traders))
		return
	to_chat(user, span_notice("Extraction requested. Hold position for ten seconds."))
	if(!do_after(user, 10 SECONDS, target = src) || !can_interact(user) || user.buckled || !user.ckey || raid.round_finished)
		return
	for(var/obj/item/explosive/grenade/grenade in user.GetAllContents())
		if(grenade.active)
			to_chat(user, span_warning("Extraction aborted: armed grenade detected."))
			return
	user.stop_pulling()
	user.forceMove(get_turf(pick(raid.traders)))
	raid.protect_raider(user)
	var/datum/extraction_account/account = raid.get_account(user.ckey)
	account.extractions++
	QDEL_NULL(account.report)
	account.save_account()
	to_chat(user, span_boldnotice("Extraction complete. Hold salvage in your other hand and click the quartermaster to sell it."))

/datum/ai_behavior/human/raid_patrol
	base_action = MOVING_TO_NODE
	/// Frozen in place to save server time, as no raider is around to notice.
	var/asleep = FALSE

/// Whether a living player is close. The distance is well beyond any scope, so guards are up before they are seen.
/datum/ai_behavior/human/raid_patrol/proc/raider_near()
	for(var/mob/living/raider in GLOB.player_list)
		var/turf/site = get_turf(raider)
		if(raider.stat != DEAD && site?.z == mob_parent.z && get_dist(site, mob_parent) <= 30)
			return TRUE
	return FALSE

/// At night guards only notice what is close or lit, so a flashlight gives raiders away.
/datum/ai_behavior/human/raid_patrol/proc/can_spot(atom/target)
	var/datum/game_mode/extraction/raid = SSticker.mode
	if(!istype(raid) || raid.night_z != mob_parent.z || get_dist(mob_parent, target) <= 5)
		return TRUE
	var/turf/site = get_turf(target)
	return site.get_lumcount() + site.dynamic_lumcount > 0.2

/datum/ai_behavior/human/raid_patrol/process()
	//those sent somewhere sleep only once they are there
	if(!combat_target && (!goal_node || get_dist(mob_parent, goal_node) <= 8) && !should_hold() && !raider_near())
		if(!asleep)
			asleep = TRUE
			deltimer(anti_stuck_timer)
			SSadvanced_pathfinding.tile_pathfinding_to_do -= src
		return
	if(asleep)
		asleep = FALSE
		change_action(current_action) //restarts the anti-stuck timer
		if(!registered_for_move)
			scheduled_move()
	return ..()

/datum/ai_behavior/human/raid_patrol/scheduled_move()
	if(asleep)
		registered_for_move = FALSE
		return
	return ..()

/datum/ai_behavior/human/raid_patrol/set_escort()
	return FALSE

/datum/ai_behavior/human/raid_patrol/look_for_new_state(atom/next_target)
	if(next_target && !can_spot(next_target)) //shortcut: only checks the nearest enemy, look at them all if lit raiders behind a hidden one matter
		next_target = null
	. = ..(next_target)
	if(current_action == ESCORTING_ATOM && !escorted_atom && !combat_target && !interact_target && !should_hold())
		look_for_next_node()

/datum/ai_behavior/human/raid_patrol/finished_node_move()
	if(goal_node || !length(current_node?.adjacent_nodes))
		return ..()
	set_current_node(current_node.get_best_adj_node())
	change_action(MOVING_TO_NODE, current_node)
	return COMSIG_MAINTAIN_POSITION

ADMIN_VERB(extraction_tank, R_FUN, "Spawn tank boss", "Deploy a hostile Banteng at your current ground location.", ADMIN_CATEGORY_FUN)
	var/datum/game_mode/extraction/raid = SSticker.mode
	var/turf/site = get_turf(user.mob)
	if(!istype(raid) || raid.round_finished || !site || !is_ground_level(site.z))
		to_chat(user, span_warning("Stand on a ground map during Extraction."))
		return
	if(!QDELETED(raid.boss))
		to_chat(user, span_warning("A tank boss is already active."))
		return
	var/list/footprint = RANGE_TURFS(1, site)
	if(length(footprint) != 9)
		return
	for(var/turf/tile AS in footprint)
		if(!istype(tile, /turf/open/floor) || is_blocked_turf(tile) || locate(/mob/living) in tile)
			to_chat(user, span_warning("Choose an empty 3x3 area as a ghost."))
			return
	raid.boss = new(site)
	message_admins("[key_name_admin(user)] deployed an Extraction tank boss at [AREACOORD(site)].")
	log_admin("[key_name(user)] deployed an Extraction tank boss at [AREACOORD(site)].")

/obj/vehicle/sealed/armored/multitile/raid_boss
	name = "Banteng autonomous assault tank"
	desc = "An unmanned patrol tank. Move away when the turret locks onto your position."
	interior = null
	armored_flags = ARMORED_HAS_PRIMARY_WEAPON|ARMORED_HAS_UNDERLAY|ARMORED_HAS_HEADLIGHTS
	light_on = FALSE
	idle_loop = null
	idle_inside_loop = null
	drive_inside_loop = null
	max_integrity = 1000
	soft_armor = list(MELEE = 80, BULLET = 85, LASER = 85, ENERGY = 70, BOMB = 35, BIO = 100, FIRE = 80, ACID = 60)
	var/turf/aim_point
	var/next_shot = 0
	var/list/patrol_route = list()
	var/turf/last_stop

/obj/vehicle/sealed/armored/multitile/raid_boss/Initialize(mapload)
	. = ..()
	var/obj/item/armored_weapon/cannon = new(src)
	cannon.attach(src, TRUE)
	START_PROCESSING(SSprocessing, src)

/obj/vehicle/sealed/armored/multitile/raid_boss/Destroy()
	STOP_PROCESSING(SSprocessing, src)
	return ..()

/obj/vehicle/sealed/armored/multitile/raid_boss/enter_checks(mob/entering_mob, loc_override = FALSE)
	return FALSE

// Autonomous movement bypasses the driver relay that normally starts the engine.
/obj/vehicle/sealed/armored/multitile/raid_boss/after_move(direction)
	. = ..()
	if(!light_on)
		armored_flags |= ARMORED_LIGHTS_ON
		set_light_on(TRUE)
	drive_loop.start()

/obj/vehicle/sealed/armored/multitile/raid_boss/crowbar_act(mob/living/user, obj/item/I)
	balloon_alert(user, "cannon is welded in place")
	return TRUE

/// Search nearby roads for a reachable patrol node. Infantry routes can pass
/// through single doors, so check the three tiles ahead of each simulated step.
/obj/vehicle/sealed/armored/multitile/raid_boss/proc/plan_patrol()
	var/turf/start = get_turf(src)
	var/list/queue = list(start)
	var/list/parents = list()
	parents[start] = start
	var/list/goals = list()
	var/list/fallback = list()
	var/index = 1
	while(index <= length(queue) && index <= 300)
		var/turf/current = queue[index++]
		if(get_dist(start, current) >= 5 && (!last_stop || get_dist(last_stop, current) > 3))
			fallback += current
			if(locate(/obj/effect/ai_node) in current)
				goals += current
		for(var/direction in GLOB.cardinals)
			var/turf/step_tile = get_step(current, direction)
			if(!step_tile || parents[step_tile])
				continue
			var/turf/front = get_step(step_tile, direction)
			if(!front)
				continue
			var/clear = TRUE
			for(var/turf/tile AS in hitbox.get_bump_turfs(front, direction))
				if(!istype(tile, /turf/open/floor) || (get_dist(start, tile) > 1 && is_blocked_turf(tile)))
					clear = FALSE
					break
			if(clear)
				parents[step_tile] = current
				queue += step_tile
	if(!length(goals))
		goals = fallback
	if(!length(goals))
		last_stop = null
		if(length(queue) < 2)
			return
		goals = queue.Copy(2)
	var/turf/goal = pick(goals)
	last_stop = start
	while(goal != start)
		patrol_route += goal
		goal = parents[goal]

/obj/vehicle/sealed/armored/multitile/raid_boss/proc/patrol_step()
	if(!length(patrol_route))
		plan_patrol()
	if(!length(patrol_route))
		return
	var/turf/destination = patrol_route[length(patrol_route)]
	var/old_dir = dir
	vehicle_move(null, get_dir(src, destination))
	if(loc == destination)
		patrol_route.len--
	else if(dir == old_dir) // Turning in place also consumes a movement tick.
		patrol_route.Cut()

/obj/vehicle/sealed/armored/multitile/raid_boss/process()
	. = ..()
	// The armored vehicle process stops the drive loop after movement ceases.
	if(light_on && !drive_loop.timer_id)
		armored_flags &= ~ARMORED_LIGHTS_ON
		set_light_on(FALSE)
	if(!is_ground_level(z) || !istype(SSticker.mode, /datum/game_mode/extraction) || SSticker.mode.round_finished)
		return
	if(aim_point)
		var/turf/muzzle = hitbox.get_projectile_loc(primary_weapon)
		var/atom/movable/projectile/shell = new(muzzle)
		shell.generate_bullet(GLOB.ammo_list[primary_weapon.ammo.default_ammo])
		flick("[primary_weapon.icon_state]_fire", turret_overlay.primary_overlay)
		playsound(muzzle, pick(primary_weapon.fire_sound), GUN_FIRE_SOUND_VOLUME, TRUE, FIREARM_SOUND_RANGE)
		shell.fire_at(aim_point, null, src, get_dist(muzzle, aim_point), shell.projectile_speed, loc_override = muzzle)
		aim_point = null
		next_shot = world.time + 6 SECONDS
		return
	var/mob/living/target
	for(var/mob/living/candidate in view(14, src))
		if(candidate.stat == DEAD || !isturf(candidate.loc))
			continue
		if(!target || get_dist(src, candidate) < get_dist(src, target))
			target = candidate
	if(!target)
		patrol_step()
		return
	patrol_route.Cut()
	var/direction = angle2dir_cardinal(Get_Angle(src, target))
	if(get_dist(src, target) <= 1)
		vehicle_move(null, direction)
		return
	if(world.time >= next_shot)
		turret_overlay.setDir(direction)
		aim_point = get_turf(target)
		playsound(src, 'sound/vehicles/tankswivel.ogg', 80, TRUE)
		to_chat(target, span_userdanger("The Banteng locks onto your position! Move!"))
	else if(get_dist(src, target) > 10 || get_dist(src, target) <= 3)
		vehicle_move(null, direction)
