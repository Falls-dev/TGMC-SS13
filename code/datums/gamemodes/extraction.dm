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
		/obj/item/stack/sheet/metal/large_stack = 50,
		/obj/item/stack/sandbags/large_stack = 40,
		/obj/item/storage/backpack/marine/standard = 40,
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
		/obj/item/stack/sheet/plasteel/medium_stack = 90,
		/obj/item/weapon/gun/sentry/mini/combat_patrol = 220,
		/obj/item/ammo_magazine/minisentry = 40,
		/obj/item/storage/backpack/marine/tech = 70,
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
		/obj/item/weapon/gun/sentry/basic/raid = 400,
		/obj/item/ammo_magazine/sentry = 60,
		/obj/item/implanter/skill/engineer = 150,
		/obj/item/implanter/skill/medical = 150,
		/obj/item/implanter/skill/firearms = 200,
		/obj/item/reagent_containers/hypospray/autoinjector/neuraline = 90,
		/obj/item/storage/backpack/commando = 160,
	)
	var/list/tier_rep = list(0, 2, 5)
	var/list/cache_pools
	var/list/loot_rarity = list()
	var/list/patrols = list()
	/// Level of the location where it is night, the others have daylight.
	var/night_z
	var/wave_interval = 5 MINUTES
	var/next_wave
	var/loot_interval = 20 MINUTES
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
	priority_announce("Экипажи Kestrel и Jackal, через полтора часа заработает радиовышка: удержите её, и «Нормандия» заберёт вас домой. До тех пор победит команда, которая наберёт больше очков за добычу и жетоны противника. На борту «Петрела» действует перемирие. Оружие, патроны, медицину и задания дают торговцы на борту, у каждого своё. Выбором локации и высадкой заведует интендант. Вражеские подкрепления прибывают каждые пять минут, а добыча в ящиках и на земле обновляется каждые двадцать. На обеих локациях бродят Дикие. На Big Red не подпускайте к себе Сварщика, на LV-624 правит Барон со свитой. Один раз за операцию на карту упадёт груз с редким оружием, о месте сообщат всем. Сейчас ночь на [SSmapping.z_list[night_z].name]: возьмите фонарь, но помните, что с ним вас видно издалека. Для эвакуации найдите ближайший зелёный маяк по вкладке Status, нажмите на него пустой рукой и удерживайте позицию 10 секунд. Вернувшись на корабль, сдайте добычу интенданту.", title = "Операция «Эвакуация»", type = ANNOUNCEMENT_PRIORITY, sound = 'sound/AI/crash_start.ogg', color_override = "red")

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

/// Whether nobody alive is around a turf.
/datum/game_mode/extraction/proc/is_quiet(turf/site, distance)
	for(var/mob/living/carbon/human/nearby in range(distance, site))
		if(nearby.stat != DEAD)
			return FALSE
	return TRUE

/datum/game_mode/extraction/proc/reinforce(datum/raid_location/location)
	location.patrol_limit = min(24, location.patrol_limit + 1)
	var/remaining = clamp(location.patrol_limit - count_on(location, patrols), 0, 3)
	var/new_scavs = clamp(scav_limit - count_on(location, scavs), 0, 3)
	for(var/turf/site AS in shuffle(location.patrol_sites))
		if(!remaining && !new_scavs)
			break
		if(is_blocked_turf(site) || get_dist(site, nearest(site, beacons)) < 12 || !is_quiet(site, 12))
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

/// Distance and direction for the Status tab.
/proc/raid_bearing(atom/origin, atom/target)
	return "[get_dist(origin, target)] tiles [dir2text(get_dir(origin, target))]"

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

/// Lands user at a random quiet site of their location with the rest of the team next to them, or everyone in a car if somebody paid for one.
/datum/game_mode/extraction/proc/deploy(mob/living/carbon/human/user, list/team = list(user))
	var/datum/raid_location/location = chosen_location(user.ckey)
	var/datum/extraction_account/owner = car_owner(team)
	if(owner && !car_allowed(user.faction))
		owner = null
		for(var/mob/raider AS in team)
			to_chat(raider, span_warning("У экипажа уже слишком много машин на земле. Высаживаетесь пешком, купленная машина ждёт следующего раза."))
	for(var/turf/site AS in shuffle(location.drop_sites))
		if(is_blocked_turf(site) || get_dist(site, nearest(site, beacons)) < 15 || !is_quiet(site, 10))
			continue
		var/obj/vehicle/sealed/armored/multitile/warthog/car
		if(owner)
			var/direction = car_direction(site)
			if(!direction)
				continue
			car = spawn_car(site, direction, user.faction)
			owner.car = FALSE
			owner.save_account()
		var/list/spots = list()
		for(var/turf/open/floor/spot in orange(1, site))
			if(!is_blocked_turf(spot))
				spots += spot
		for(var/mob/living/carbon/human/raider AS in team)
			raider.stop_pulling()
			SStgui.close_user_uis(raider, GLOB.raid_map)
			raider.forceMove(car || raider == user || !length(spots) ? site : pick_n_take(spots))
			if(car && !car.mob_enter(raider, TRUE))
				raider.forceMove(car.exit_location(raider))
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
		items += "Сброс груза: [airdrop_status()][airdrop_site.z == source.z ? ", [raid_bearing(source, airdrop_site)]" : ""]"
	var/atom/destination = nearest(source, is_ground_level(source.z) ? beacons : traders)
	if(destination)
		items += "[destination.name]: [raid_bearing(source, destination)] ([get_area(destination)])"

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
