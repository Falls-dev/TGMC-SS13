/// Supply drop: once a round a crate with weapons no trader sells lands on one of the locations, and everyone is told where.
/datum/game_mode/extraction
	/// When the drop is announced.
	var/next_airdrop
	/// Where it lands. Set from the announcement until somebody opens the crate.
	var/turf/airdrop_site
	/// When it touches down.
	var/airdrop_landing
	/// AI of the patrols sent to guard it.
	var/list/airdrop_guards = list()

/datum/game_mode/extraction/proc/call_airdrop(datum/raid_location/location = pick(locations))
	next_airdrop = INFINITY
	for(var/turf/site AS in shuffle(location.drop_sites))
		if(is_blocked_turf(site) || get_dist(site, nearest(site, beacons)) < 20)
			continue
		//not on the AI node itself, or it could not be reached
		for(var/turf/open/floor/spot in orange(1, site))
			if(!is_blocked_turf(spot))
				airdrop_site = spot
				break
		if(!airdrop_site)
			continue
		airdrop_landing = world.time + 1 MINUTES
		addtimer(CALLBACK(src, PROC_REF(land_airdrop)), 1 MINUTES)
		send_guards(locate(/obj/effect/ai_node) in site)
		priority_announce("Через минуту на [location.name] упадёт груз с редким оружием. Место: [get_area(airdrop_site)]. Точное направление смотрите во вкладке Status. Патрули тоже знают и уже идут туда.", title = "Сброс груза", type = ANNOUNCEMENT_PRIORITY, sound = 'sound/effects/dropship_sonic_boom.ogg', color_override = "orange")
		return TRUE
	return FALSE

/// Sends the nearest patrols of the level to a node, where they stay until the crate is opened.
/datum/game_mode/extraction/proc/send_guards(obj/effect/ai_node/node)
	var/list/distances = list()
	for(var/mob/living/guard AS in patrols)
		if(!QDELETED(guard) && guard.stat != DEAD && guard.z == node.z && !istype(guard.job, /datum/job/som/ert/raid_bruiser) && !istype(guard.job, /datum/job/som/ert/raid_chief))
			distances[guard] = get_dist(guard, node)
	sortTim(distances, GLOBAL_PROC_REF(cmp_numeric_asc), TRUE)
	for(var/i in 1 to min(6, length(distances)))
		var/mob/living/guard = distances[i]
		var/datum/component/ai_controller/controller = guard.GetComponent(/datum/component/ai_controller)
		if(!controller?.ai_behavior)
			continue
		controller.ai_behavior.set_goal_node(new_goal_node = node)
		airdrop_guards += controller.ai_behavior

/datum/game_mode/extraction/proc/land_airdrop()
	var/obj/structure/raid_container/airdrop/crate = new(airdrop_site)
	crate.pixel_z = 480
	animate(crate, pixel_z = 0, time = 1.2 SECONDS, easing = QUAD_EASING|EASE_IN)
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(playsound), crate, 'sound/effects/droppod_impact.ogg', 80, TRUE, 30), 1.2 SECONDS)

/// Location, area and state of the drop, null if there is none.
/datum/game_mode/extraction/proc/airdrop_status()
	if(airdrop_site)
		return "[SSmapping.z_list[airdrop_site.z].name], [get_area(airdrop_site)] ([world.time < airdrop_landing ? "упадёт через [round((airdrop_landing - world.time) / 10)] с" : "на земле"])"

/// Everyone stops looking for the crate once it is opened.
/datum/game_mode/extraction/proc/finish_airdrop()
	airdrop_site = null
	for(var/datum/ai_behavior/guard AS in airdrop_guards)
		if(!QDELETED(guard) && guard.goal_node)
			guard.do_unset_target(guard.goal_node)
	airdrop_guards.Cut()

/obj/structure/raid_container/airdrop
	name = "сброшенный груз"
	desc = "Парашют ещё дымится. Внутри то, чего не купить у торговцев."
	icon_state = "closed_delta"
	icon_searched = "open_delta"
	light_range = 4
	light_color = COLOR_ORANGE
	search_time = 2.5 SECONDS
	theme = list(/obj/item/weapon/gun, /obj/item/attachable, /obj/item/clothing, /obj/item/reagent_containers)
	min_products = 2
	max_products = 3
	min_tier = 3
	salvage_chance = 0
	/// Weapons only found here, with their ammunition.
	var/static/list/weapons = list(
		/obj/item/weapon/gun/rifle/som = /obj/item/ammo_magazine/rifle/som/ap,
		/obj/item/weapon/gun/rifle/icc_sharpshooter = /obj/item/ammo_magazine/rifle/icc_sharpshooter,
		/obj/item/weapon/gun/smg/m25/elite = /obj/item/ammo_magazine/smg/m25/ap,
		/obj/item/weapon/gun/shotgun/som/burst = /obj/item/ammo_magazine/shotgun/buckshot,
	)

/obj/structure/raid_container/airdrop/fill(datum/game_mode/extraction/raid)
	. = ..()
	var/list/choices = weapons.Copy()
	for(var/i in 1 to 2)
		var/gun = pick(choices)
		var/ammo = choices[gun]
		choices -= gun
		for(var/product in list(gun, ammo, ammo))
			raid.mark_salvage(new product(src))
	unseen = contents.Copy()
	raid.finish_airdrop()

/// One drop, one load.
/obj/structure/raid_container/airdrop/restock()
	return
