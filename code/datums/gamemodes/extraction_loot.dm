/// Holds loot for the raid inventory. All clicks go to the container, which identifies items over time.
/datum/storage/raid_container
	storage_slots = 14
	max_w_class = WEIGHT_CLASS_GIGANTIC
	max_storage_space = 200

/datum/storage/raid_container/register_storage_signals(atom/parent)
	. = ..()
	UnregisterSignal(parent, list(
		COMSIG_ATOM_ATTACKBY,
		COMSIG_ATOM_ATTACK_HAND,
		COMSIG_ATOM_ATTACK_HAND_ALTERNATE,
		COMSIG_CLICK_ALT,
		COMSIG_CLICK_ALT_RIGHT,
		COMSIG_CLICK_CTRL,
		COMSIG_ATOM_ATTACK_GHOST,
		COMSIG_MOUSEDROP_ONTO,
	))

/// Lootable container of the Extraction map. Contents are generated when it is first opened.
/obj/structure/raid_container
	name = "ящик снабжения"
	desc = "Щёлкните, чтобы обыскать."
	icon = 'icons/obj/structures/crates.dmi'
	icon_state = "closed_supply"
	density = TRUE
	anchored = TRUE
	coverage = 20
	resistance_flags = RESIST_ALL
	/// Icon state once opened.
	var/icon_searched = "open_supply"
	/// Time to identify one item.
	var/search_time = 1.5 SECONDS
	/// Whether loot was generated.
	var/searched = FALSE
	/// Items nobody has identified yet.
	var/list/unseen = list()
	/// Mobs identifying items right now.
	var/list/searchers = list()
	/// Types of trader goods found here.
	var/list/theme = list(/obj/item/clothing, /obj/item/storage, /obj/item/flashlight)
	var/min_products = 1
	var/max_products = 2
	/// Chance of an extra colony item, the kind contracts ask for.
	var/salvage_chance = 60
	/// Fixed type of the colony item, random if null.
	var/salvage_type
	/// Lowest trader tier of the goods.
	var/min_tier = 1

/obj/structure/raid_container/Initialize(mapload)
	. = ..()
	create_storage(/datum/storage/raid_container)
	GLOB.raid_containers += src

/obj/structure/raid_container/Destroy()
	GLOB.raid_containers -= src
	return ..()

/obj/structure/raid_container/examine(mob/user)
	. = ..()
	if(searched && !length(unseen))
		. += span_notice("Уже обыскано.")

/obj/structure/raid_container/interact(mob/living/user)
	search(user)
	return TRUE

/obj/structure/raid_container/attackby(obj/item/I, mob/user, params)
	search(user)
	return TRUE

/// Opens the container right away, its items then show up one by one.
/obj/structure/raid_container/proc/search(mob/living/carbon/human/user)
	if(!ishuman(user) || !user.client)
		return
	var/datum/game_mode/extraction/raid = SSticker.mode
	if(!istype(raid))
		return
	if(!searched)
		fill(raid)
	raid.find_quest_items(src, raid.get_account(user.ckey))
	if(!length(contents))
		balloon_alert(user, "Пусто")
	user.raid_corpse = null
	storage_datum.open(user)
	INVOKE_ASYNC(src, PROC_REF(identify_items), user)

/// Identifies hidden items for as long as the user keeps the container open.
/obj/structure/raid_container/proc/identify_items(mob/living/carbon/human/user)
	if(user in searchers) //reopening does not speed it up
		return
	searchers += user
	while(length(unseen) && user.active_storage == storage_datum)
		playsound(src, SFX_RUSTLE, 15, TRUE, 4)
		sleep(search_time)
		if(user.active_storage != storage_datum)
			break
		if(user.incapacitated() || !user.CanReach(src))
			storage_datum.close(user)
			break
		if(length(unseen))
			unseen.Cut(1, 2)
			SStgui.try_update_ui(user, GLOB.raid_inventory)
	searchers -= user

/obj/structure/raid_container/Exited(atom/movable/gone, direction)
	. = ..()
	unseen -= gone

/obj/structure/raid_container/proc/fill(datum/game_mode/extraction/raid)
	searched = TRUE
	icon_state = icon_searched
	if(prob(salvage_chance))
		if(salvage_type)
			raid.mark_salvage(new salvage_type(src))
		else
			raid.spawn_salvage(src)
	for(var/i in 1 to rand(min_products, max_products))
		raid.mark_salvage(raid.create_product(raid.pick_product(theme, min_tier), src))
	unseen = contents.Copy()

/// Empties the container so that the next search finds new loot.
/obj/structure/raid_container/proc/restock()
	if(!searched || length(storage_datum.can_see_content()) || (locate(/obj/item/raid_quest) in GetAllContents()))
		return
	for(var/obj/item/loot in contents)
		qdel(loot)
	searched = FALSE
	icon_state = initial(icon_state)

/// New loot in searched containers, and loose salvage where it was picked up.
/datum/game_mode/extraction/proc/refresh_loot()
	for(var/obj/structure/raid_container/container AS in GLOB.raid_containers)
		container.restock()
		CHECK_TICK
	for(var/turf/site AS in salvage_sites)
		if(!is_blocked_turf(site) && !(locate(/obj/item) in site))
			spawn_salvage(site)
		CHECK_TICK

/obj/structure/raid_container/weapons
	name = "оружейный ящик"
	icon_state = "closed_weapons"
	icon_searched = "open_weapons"
	search_time = 2.5 SECONDS
	theme = list(/obj/item/weapon/gun, /obj/item/attachable)
	salvage_chance = 25

/obj/structure/raid_container/ammo
	name = "ящик с боеприпасами"
	icon_state = "closed_ammo"
	icon_searched = "open_ammo"
	search_time = 1 SECONDS
	theme = list(/obj/item/ammo_magazine, /obj/item/cell/lasgun, /obj/item/explosive)
	min_products = 2
	max_products = 4
	salvage_chance = 0

/obj/structure/raid_container/medical
	name = "медицинский ящик"
	icon_state = "closed_medical"
	icon_searched = "open_medical"
	search_time = 1 SECONDS
	theme = list(/obj/item/stack/medical, /obj/item/reagent_containers)
	max_products = 3
	salvage_chance = 0

/obj/structure/raid_container/shelf
	name = "полка"
	icon = 'icons/obj/objects.dmi'
	icon_state = "rack"
	icon_searched = "rack"
	layer = TABLE_LAYER
	search_time = 1 SECONDS
	theme = list(/obj/item/storage, /obj/item/flashlight, /obj/item/stack/medical, /obj/item/ammo_magazine)
	min_products = 0
	max_products = 1
	salvage_chance = 35

/obj/structure/raid_container/cabinet
	name = "картотечный шкаф"
	icon = 'icons/obj/structures/misc.dmi'
	icon_state = "filingcabinet"
	icon_searched = "filingcabinet-open"
	min_products = 0
	max_products = 0
	salvage_chance = 70

/// Random trader product of the given types, better tiers are rarer.
/datum/game_mode/extraction/proc/pick_product(list/theme, min_tier = 1)
	for(var/tier in max(min_tier, pick(60; 1, 30; 2, 10; 3)) to 1 step -1)
		var/list/options = list()
		for(var/product in cache_pools[tier])
			for(var/kind in theme)
				if(ispath(product, kind))
					options += product
					break
		if(length(options))
			return pick(options)

/// Puts random trader goods of the given types into a guard's backpack.
/datum/game_mode/extraction/proc/fill_bag(mob/living/carbon/human/guard, amount, list/theme, min_tier = 1)
	for(var/i in 1 to amount)
		var/obj/item/loot = create_product(pick_product(theme, min_tier), guard.loc)
		mark_salvage(loot)
		guard.back.storage_datum.handle_item_insertion(loot, TRUE)

/// Free tile by a wall near origin where a container leaves room to walk around it.
/datum/game_mode/extraction/proc/container_site(turf/origin)
	for(var/turf/open/floor/site in shuffle(RANGE_TURFS(4, origin)))
		if(is_blocked_turf(site) || (locate(/obj/effect/ai_node) in site) || (locate(/obj/machinery/door) in site) || (locate(/obj/structure/ladder) in site))
			continue
		var/by_door = FALSE
		var/list/walls = list()
		for(var/direction in GLOB.cardinals)
			var/turf/neighbor = get_step(site, direction)
			if(isclosedturf(neighbor))
				walls += direction
			else if(!neighbor || (locate(/obj/machinery/door) in neighbor))
				by_door = TRUE
		if(by_door)
			continue
		for(var/wall in walls)
			var/clear = TRUE
			for(var/angle in list(90, 135, 180, 225, 270))
				var/turf/around = get_step(site, turn(wall, angle))
				if(!around || is_blocked_turf(around))
					clear = FALSE
					break
			if(clear)
				return site

/// Places a random container near origin. Returns FALSE if there is no room.
/datum/game_mode/extraction/proc/spawn_container(turf/origin)
	var/turf/site = container_site(origin)
	if(!site)
		return FALSE
	var/container = pick(30; /obj/structure/raid_container, 15; /obj/structure/raid_container/weapons, 20; /obj/structure/raid_container/ammo, 15; /obj/structure/raid_container/medical, 20; /obj/structure/raid_container/shelf, 12; /obj/structure/raid_container/safe)
	if((container in list(/obj/structure/raid_container/shelf, /obj/structure/raid_container/safe)) && is_road(site)) //no furniture on the road
		container = /obj/structure/raid_container
	new container(site)
	return TRUE

/// Turns the map's own racks, filing cabinets and safes into lootable ones.
/datum/game_mode/extraction/proc/convert_furniture()
	for(var/obj/structure/furniture in world)
		var/container
		if(istype(furniture, /obj/structure/rack))
			container = /obj/structure/raid_container/shelf
		else if(istype(furniture, /obj/structure/filingcabinet))
			container = /obj/structure/raid_container/cabinet
		else if(istype(furniture, /obj/structure/safe))
			container = /obj/structure/raid_container/safe
		if(!container || !isturf(furniture.loc) || !is_ground_level(furniture.z))
			continue
		new container(furniture.loc)
		qdel(locate(/obj/item/paper/safe_key) in furniture.loc)
		qdel(furniture)
