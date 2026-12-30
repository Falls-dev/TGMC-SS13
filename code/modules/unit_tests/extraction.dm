/datum/unit_test/extraction_cache/Run()
	var/datum/game_mode/extraction/raid = allocate(/datum/game_mode/extraction)
	for(var/product in raid.stock)
		var/list/pool = raid.cache_pools[raid.product_tier(product)]
		TEST_ASSERT(product in pool, "Missing cache product: [product]")
		TEST_ASSERT(raid.loot_values[product] > 0 && raid.loot_rarity[product], "Missing salvage data: [product]")
	var/mob/living/carbon/human/raider = allocate(/mob/living/carbon/human)
	for(var/container_type in typesof(/obj/structure/raid_container))
		var/obj/structure/raid_container/container = allocate(container_type)
		TEST_ASSERT(!length(container.contents), "[container_type] must stay empty until it is searched.")
		container.salvage_chance = 100
		container.fill(raid)
		TEST_ASSERT(length(container.contents) > container.min_products && (length(container.contents) <= container.max_products + 1 || istype(container, /obj/structure/raid_container/airdrop)), "Wrong amount of loot in [container_type].")
		var/obj/item/loot = container.contents[1]
		for(var/obj/item/item in container)
			TEST_ASSERT(raid.salvage[item], "[item] from [container_type] cannot be sold.")
		TEST_ASSERT(!GLOB.raid_inventory.find_item(raider, REF(loot)), "Loot must not be reachable before the container is opened.")
		raider.active_storage = container.storage_datum
		raider.forceMove(get_turf(container))
		TEST_ASSERT(!GLOB.raid_inventory.find_item(raider, REF(loot)), "Hidden loot must not be reachable.")
		var/list/shown = GLOB.raid_inventory.storage_data(container.storage_datum, raider)
		TEST_ASSERT(!length(shown["items"]) && shown["unseen"] == length(container.contents), "Hidden loot must not be sent to the client.")
		container.search_time = 1
		container.identify_items(raider)
		TEST_ASSERT(!length(container.unseen) && !length(container.searchers), "Every item must be identified in time.")
		TEST_ASSERT_EQUAL(GLOB.raid_inventory.find_item(raider, REF(loot)), loot, "An opened container must give its loot.")
		raider.active_storage = null
		qdel(container)

/datum/unit_test/extraction_safe/Run()
	var/obj/structure/raid_container/safe/safe = allocate(/obj/structure/raid_container/safe)
	safe.combination = list(98, 40, 7)
	TEST_ASSERT(!safe.turn_handle(null, "98") && safe.tries_left == 8, "Only numbers are accepted.")
	safe.turn_handle(null, 28)
	TEST_ASSERT(safe.marks[1]["turn"] == 40 && safe.tries_left == 7, "The handle must show the distance around the dial.")
	TEST_ASSERT(!safe.turn_handle(null, 98), "The handle needs time between tries.")
	safe.handle_cooldown = 0
	safe.turn_handle(null, 1)
	TEST_ASSERT(safe.solved == 1 && !length(safe.marks) && safe.tries_left == 7, "A near hit across zero sets the wheel for free.")
	for(var/i in 1 to 7)
		safe.handle_cooldown = 0
		safe.turn_handle(null, 90)
	TEST_ASSERT(!safe.tries_left && !safe.turn_handle(null, 40), "The lock must jam after the last try.")

	//Follow the hints from every starting distance.
	for(var/answer in 0 to 99)
		safe.reset_lock()
		safe.combination[1] = answer
		safe.handle_cooldown = 0
		safe.turn_handle(null, 0)
		if(!safe.solved)
			var/distance = (100 - safe.marks[1]["turn"]) / 2
			for(var/guess in list(distance, 100 - distance))
				if(!safe.solved)
					safe.handle_cooldown = 0
					safe.turn_handle(null, guess % 100)
		TEST_ASSERT_EQUAL(safe.solved, 1, "Three tries must be enough for [answer].")

	var/datum/game_mode/old_mode = SSticker.mode
	SSticker.mode = allocate(/datum/game_mode/extraction)
	safe.reset_lock()
	for(var/number in safe.combination)
		safe.handle_cooldown = 0
		safe.turn_handle(null, number)
	SSticker.mode = old_mode
	TEST_ASSERT(safe.searched && length(safe.unseen) >= 3, "The last wheel opens the safe.")
	TEST_ASSERT(locate(/obj/item/disk/colony_records) in safe, "Every safe holds colony records.")
	safe.restock()
	TEST_ASSERT(!safe.searched && !safe.solved && safe.icon_state == "safe", "A loot refresh locks the safe again.")

/datum/unit_test/extraction_bruiser/Run()
	var/datum/game_mode/extraction/raid = allocate(/datum/game_mode/extraction)
	var/mob/living/carbon/human/boss = raid.spawn_bruiser(run_loc_floor_bottom_left)
	allocated += boss
	TEST_ASSERT(istype(boss.head, /obj/item/clothing/head/welding/advanced/tagilla) && raid.salvage[boss.head], "The boss wears a mask worth selling.")
	var/obj/item/weapon/twohanded/sledgehammer/hammer = locate() in boss
	TEST_ASSERT(hammer && raid.salvage[hammer], "The boss carries a hammer worth selling.")
	TEST_ASSERT_EQUAL(length(boss.back.contents), 3, "The boss carries loot.")
	TEST_ASSERT(boss in raid.patrols, "Killing the boss counts for contracts.")
	boss.Paralyze(5 SECONDS)
	TEST_ASSERT(!boss.incapacitated(), "The boss cannot be stunned.")
	boss.apply_damage(100, BRUTE, BODY_ZONE_CHEST, updating_health = TRUE)
	TEST_ASSERT_EQUAL(boss.health, 80, "The boss shrugs off most damage.")
	for(var/i in 1 to 8)
		boss.apply_damage(100, BRUTE, BODY_ZONE_CHEST, updating_health = TRUE)
	TEST_ASSERT_EQUAL(boss.stat, DEAD, "The boss dies instead of falling into crit.")

/datum/unit_test/extraction_chief/Run()
	var/datum/game_mode/extraction/raid = allocate(/datum/game_mode/extraction)
	var/mob/living/carbon/human/chief = raid.spawn_chief(run_loc_floor_bottom_left)
	allocated += chief
	TEST_ASSERT((chief in raid.patrols) && raid.salvage[chief.wear_suit] && raid.salvage[chief.r_hand], "The chief counts for contracts and wears loot.")
	TEST_ASSERT_EQUAL(length(chief.back.contents), 6, "The chief carries loot and ammunition.")
	TEST_ASSERT_EQUAL(length(raid.scavs), 3, "The chief has three guards.")
	var/list/guards = raid.scavs.Copy()
	allocated += guards
	for(var/mob/living/carbon/human/guard AS in guards)
		var/datum/component/ai_controller/controller = guard.GetComponent(/datum/component/ai_controller)
		TEST_ASSERT(isgun(guard.r_hand) && controller.ai_behavior.escorted_atom == chief, "Guards are armed and follow the chief.")
	chief.death()
	for(var/mob/living/carbon/human/guard AS in guards)
		var/datum/component/ai_controller/controller = guard.GetComponent(/datum/component/ai_controller)
		TEST_ASSERT(!controller.ai_behavior.escorted_atom, "Guards do not follow a corpse.")

/datum/unit_test/extraction_airdrop/Run()
	var/datum/game_mode/extraction/raid = allocate(/datum/game_mode/extraction)
	var/mob/living/carbon/human/scav = raid.spawn_scav(run_loc_floor_bottom_left)
	allocated += scav
	var/datum/component/ai_controller/controller = scav.GetComponent(/datum/component/ai_controller)
	var/obj/effect/ai_node/node = allocate(/obj/effect/ai_node)
	raid.patrols += scav
	raid.send_guards(node)
	TEST_ASSERT_EQUAL(controller.ai_behavior.goal_node, node, "Patrols go to the drop.")
	raid.airdrop_site = run_loc_floor_bottom_left
	var/obj/structure/raid_container/airdrop/crate = allocate(/obj/structure/raid_container/airdrop)
	crate.fill(raid)
	var/guns = 0
	for(var/product in crate.weapons)
		var/obj/item/gun = locate(product) in crate
		if(gun)
			guns++
			TEST_ASSERT(raid.salvage[gun] && (locate(crate.weapons[product]) in crate), "Weapons are worth points and come with ammunition.")
	TEST_ASSERT_EQUAL(guns, 2, "The drop holds two rare weapons.")
	TEST_ASSERT(!raid.airdrop_site && !controller.ai_behavior.goal_node, "An opened crate is no longer announced or guarded.")

/datum/unit_test/extraction_tower/Run()
	var/datum/game_mode/extraction/raid = allocate(/datum/game_mode/extraction)
	raid.operation_duration = world.time - SSticker.round_start_time + 90 MINUTES
	TEST_ASSERT_EQUAL(raid.game_end_countdown(), "01:30:00", "The countdown must show hours.")
	raid.process_tower()
	TEST_ASSERT(!raid.tower && !raid.check_finished(), "No tower and no end before the time is up.")
	var/obj/effect/ai_node/node = allocate(/obj/effect/ai_node)
	allocated += raid.place_tower(get_step(run_loc_floor_bottom_left, NORTH), node)
	TEST_ASSERT(!raid.check_finished(), "The tower keeps the round going.")
	raid.tower_deadline = world.time
	TEST_ASSERT(raid.check_finished(), "The round ends if nobody takes the tower in time.")
	raid.round_finished = null
	var/mob/living/carbon/human/raider = allocate(/mob/living/carbon/human)
	raider.job = SSjob.GetJobType(/datum/job/raider)
	GLOB.player_list += raider
	raid.start_defence(raider)
	raid.next_assault = INFINITY
	raid.last_defended = 0
	raid.process_tower()
	var/held = raid.defence_end && raid.last_defended == world.time && !raid.check_finished()
	var/mob/living/carbon/human/attacker = raid.spawn_attacker(run_loc_floor_bottom_left)
	allocated += attacker
	var/datum/component/ai_controller/controller = attacker.GetComponent(/datum/component/ai_controller)
	var/sent = controller.ai_behavior.goal_node == node && (attacker in raid.patrols)
	raider.set_stat(UNCONSCIOUS)
	raid.last_defended = world.time - 2 MINUTES
	raid.process_tower()
	var/lost = !raid.defence_end && raid.tower_deadline >= world.time + 10 MINUTES
	raider.set_stat(CONSCIOUS)
	raid.start_defence(raider)
	raid.defence_end = world.time
	raid.process_tower()
	GLOB.player_list -= raider
	TEST_ASSERT(held, "A raider at the tower holds it.")
	TEST_ASSERT(sent, "Attackers go to the tower and count for contracts.")
	TEST_ASSERT(lost, "An abandoned tower must be captured again.")
	TEST_ASSERT((raider.real_name in raid.evacuated) && raid.get_account(raider.ckey).credits == 620, "Defenders are evacuated and paid.")

/datum/unit_test/extraction_kits/Run()
	var/datum/game_mode/extraction/raid = allocate(/datum/game_mode/extraction)
	for(var/tier in BOOSTY_TIER_0 to BOOSTY_TIER_3)
		var/mob/living/carbon/human/raider = allocate(/mob/living/carbon/human)
		var/datum/outfit/outfit = new /datum/outfit/job/raider
		outfit.equip(raider)
		var/datum/extraction_account/account = allocate(/datum/extraction_account)
		TEST_ASSERT(raid.give_starter_kit(raider, account, tier), "Everyone gets a kit.")
		TEST_ASSERT(!raid.give_starter_kit(raider, account, tier), "One kit per round.")
		var/list/carried = raider.GetAllContents()
		var/list/kit = raid.starter_kits[tier + 1]
		for(var/path in kit)
			var/amount = 0
			for(var/obj/item/item in carried)
				amount += item.type == path && (item.loc == raider || item.loc == raider.belt || item.loc == raider.back)
			TEST_ASSERT(amount >= kit[path], "The tier [tier] kit must fit on the raider: [path], [amount] of [kit[path]].")
			TEST_ASSERT(raid.stock[path] || raid.tier_two[path] || raid.tier_three[path], "[path] must also be sold by the traders.")
		TEST_ASSERT(raider.wear_suit && isgun(raider.s_store), "The tier [tier] kit has armor with the gun on it.")
		var/obj/item/weapon/gun/gun = raider.s_store
		TEST_ASSERT(gun.find_belt_ammo(raider.belt), "The tier [tier] gun can be reloaded from the belt.")
		TEST_ASSERT(tier == BOOSTY_TIER_3 || raid.give_starter_kit(raider, account, BOOSTY_TIER_3), "A subscriber whose lookup failed at first still gets their kit.")

/datum/unit_test/extraction_night/Run()
	var/datum/game_mode/old_mode = SSticker.mode
	var/datum/game_mode/extraction/raid = allocate(/datum/game_mode/extraction)
	var/mob/living/carbon/human/scav = raid.spawn_scav(run_loc_floor_bottom_left)
	allocated += scav
	var/datum/component/ai_controller/controller = scav.GetComponent(/datum/component/ai_controller)
	var/datum/ai_behavior/human/raid_patrol/behavior = controller.ai_behavior
	var/turf/far = locate(scav.x + 6, scav.y, scav.z)
	var/turf/near = locate(scav.x + 4, scav.y, scav.z)
	var/dark = far.get_lumcount() + far.dynamic_lumcount <= 0.2
	SSticker.mode = raid
	var/day = behavior.can_spot(far)
	raid.night_z = scav.z
	var/night_near = behavior.can_spot(near)
	var/night_far = behavior.can_spot(far)
	far.dynamic_lumcount += 1
	var/night_lit = behavior.can_spot(far)
	far.dynamic_lumcount -= 1
	SSticker.mode = old_mode
	TEST_ASSERT(day && night_near && night_lit, "Guards see by day, up close and in the light.")
	TEST_ASSERT_EQUAL(night_far, !dark, "Darkness hides raiders.")

/datum/unit_test/extraction_scav/Run()
	var/datum/game_mode/extraction/raid = allocate(/datum/game_mode/extraction)
	var/list/untested = list(/obj/item/weapon/gun/pistol/m1911, /obj/item/weapon/gun/shotgun/pump/bolt, /obj/item/weapon/gun/smg/uzi)
	for(var/i in 1 to 100)
		if(i > 12 && !length(untested))
			break
		var/mob/living/carbon/human/scav = raid.spawn_scav(run_loc_floor_bottom_left)
		allocated += scav
		TEST_ASSERT(scav.w_uniform && scav.shoes && istype(scav.r_hand, /obj/item/weapon), "A scav is dressed and armed.")
		var/sellable = 0
		var/magazines = 0
		for(var/obj/item/item in scav.back)
			sellable += !!raid.salvage[item]
			magazines += istype(item, /obj/item/ammo_magazine)
		TEST_ASSERT(sellable >= 1, "A scav carries something worth selling.")
		TEST_ASSERT_EQUAL(magazines, isgun(scav.r_hand) ? 3 : 0, "Only armed scavs carry ammunition, for [scav.r_hand].")
		var/obj/item/weapon/gun/gun = scav.r_hand
		if(!(gun.type in untested))
			continue
		untested -= gun.type
		var/datum/component/ai_controller/controller = scav.GetComponent(/datum/component/ai_controller)
		var/datum/ai_behavior/human/behavior = controller.ai_behavior
		behavior.gun = gun
		if(gun.reciever_flags & AMMO_RECIEVER_MAGAZINES)
			var/obj/item/ammo_magazine/loaded = gun.chamber_items[1]
			loaded.current_rounds = 0
		else
			gun.chamber_items.Cut()
		QDEL_NULL(gun.in_chamber)
		gun.rounds = 0
		behavior.reload_gun()
		TEST_ASSERT(gun.rounds > 0, "A scav must be able to reload [gun].")
	TEST_ASSERT(!length(untested), "Every scav gun should turn up.")
	TEST_ASSERT(length(raid.scavs) >= 12 && !length(raid.patrols), "Scavs are not patrols.")
	var/mob/living/carbon/human/raider = allocate(/mob/living/carbon/human)
	raid.raider_keys[raider] = "scav hunter"
	var/datum/extraction_account/account = raid.get_account("scav hunter")
	account.combat = "mixed"
	account.report = new(raider, raid)
	var/mob/living/carbon/human/victim = raid.scavs[1]
	victim.faction = FACTION_SOM
	raid.recent_shooters[victim] = list(raider, world.time)
	raid.contract_death(victim)
	TEST_ASSERT_EQUAL(account.kills, 0, "Scavs do not count for contracts.")
	if(is_ground_level(victim.z)) //elsewhere kills are ignored
		TEST_ASSERT(length(account.report.kills) == 1 && account.report.kills[1]["crew"] == "Дикий", "The death screen lists the scav.")

/datum/unit_test/extraction_squad/Run()
	var/datum/game_mode/extraction/raid = allocate(/datum/game_mode/extraction)
	var/list/raiders = list()
	for(var/i in 1 to 4)
		var/mob/living/carbon/human/raider = allocate(/mob/living/carbon/human)
		raider.ckey = "squadmate[i]"
		raiders += raider
	var/mob/living/carbon/human/leader = raiders[1]
	var/mob/living/carbon/human/second = raiders[2]
	TEST_ASSERT(!raid.can_invite(leader, second), "Only connected players are invited.")
	for(var/i in 2 to 4)
		raid.form_squad(leader, raiders[i])
	var/datum/raid_squad/squad = raid.get_account("squadmate1").squad
	TEST_ASSERT_EQUAL(length(squad.members), 3, "A squad holds three.")
	TEST_ASSERT(!raid.get_account("squadmate4").squad, "The fourth stays out.")
	leader.hud_used = allocate(/datum/hud, leader)
	for(var/i in 1 to 3)
		leader.hud_used.raid_squad += allocate(/atom/movable/screen/raid_squad, null, leader.hud_used)
	second.death()
	squad.redraw()
	var/atom/movable/screen/raid_squad/row = leader.hud_used.raid_squad[2]
	TEST_ASSERT(squad.health("squadmate1") == 100 && squad.health("squadmate2") == 0, "Health follows the body.")
	TEST_ASSERT(findtext(row.maptext, "погиб"), "The dead are marked.")
	var/datum/raid_location/here = new("Here", run_loc_floor_bottom_left.z)
	var/datum/raid_location/elsewhere = new("Elsewhere", 0)
	here.drop_sites += run_loc_floor_bottom_left
	raid.locations = list(elsewhere, here)
	squad.ready += "squadmate3"
	TEST_ASSERT(!raid.choose_location("squadmate3", 2), "Only the leader picks the location.")
	TEST_ASSERT(!raid.choose_location("squadmate1", 3) && !raid.choose_location("squadmate1", "2"), "Refuse bad locations.")
	TEST_ASSERT(raid.choose_location("squadmate1", 2) && !length(squad.ready), "A new location asks for readiness again.")
	TEST_ASSERT_EQUAL(raid.chosen_location("squadmate3"), here, "The squad follows its leader.")
	TEST_ASSERT_EQUAL(raid.chosen_location("squadmate4"), elsewhere, "Others keep their own choice.")
	raid.beacons += allocate(/obj/structure/extraction_beacon, locate(world.maxx, world.maxy, run_loc_floor_bottom_left.z))
	for(var/mob/living/carbon/human/raider AS in raiders)
		raider.moveToNullspace()
	raid.deploy(leader, list(leader, raiders[3]))
	var/mob/living/carbon/human/third = raiders[3]
	TEST_ASSERT(leader.loc == run_loc_floor_bottom_left && get_dist(leader, third) == 1, "The squad lands side by side.")
	squad.remove("squadmate1")
	TEST_ASSERT_EQUAL(squad.members[1], "squadmate2", "The next member leads.")
	TEST_ASSERT(!row.maptext, "Leaving clears the bars.")
	squad.remove("squadmate2")
	TEST_ASSERT(!raid.get_account("squadmate3").squad && !length(raid.squads), "A squad of one is dissolved.")
	leader.hud_used = null

/datum/unit_test/extraction_health/Run()
	var/mob/living/carbon/human/raider = allocate(/mob/living/carbon/human)
	var/atom/movable/screen/healths/raid/doll = allocate(/atom/movable/screen/healths/raid)
	var/list/states = icon_states(doll.icon)
	doll.show_body(raider)
	var/healthy = doll.shown
	var/list/parts = doll.part_states(raider)
	for(var/part in parts + list("bleed", "internal", "fracture", "pain", "poison"))
		TEST_ASSERT(part in states, "Missing doll sprite [part].")
	TEST_ASSERT_EQUAL(length(parts), 7, "Hands and feet must join their arm or leg.")
	TEST_ASSERT(!length(doll.ailments(raider)), "A healthy body has no ailments.")
	var/datum/limb/hand = raider.get_limb("l_hand")
	hand.brute_dam = 10
	hand.add_limb_flags(LIMB_BLEEDING|LIMB_BROKEN)
	raider.update_health()
	parts = doll.part_states(raider)
	TEST_ASSERT(parts["l_arm"] < 1 && parts["l_arm"] > 0 && parts["r_arm"] == 1, "A hurt hand must colour only its arm.")
	var/list/icons = doll.ailments(raider)
	TEST_ASSERT(("bleed" in icons) && ("fracture" in icons) && length(icons) == 2, "Show bleeding and the fracture.")
	doll.show_body(raider)
	TEST_ASSERT(doll.shown != healthy && findtext(doll.maptext, "90%"), "Injuries must redraw the doll.")
	hand.limb_status |= LIMB_DESTROYED
	TEST_ASSERT_EQUAL(doll.part_states(raider)["l_arm"], -1, "A lost hand must blacken its arm.")

/datum/unit_test/extraction_loot_refresh/Run()
	var/datum/game_mode/extraction/raid = allocate(/datum/game_mode/extraction)
	var/obj/structure/raid_container/ammo/container = allocate(/obj/structure/raid_container/ammo)
	container.fill(raid)
	var/obj/item/old_loot = container.contents[1]
	var/obj/item/raid_quest/papers/papers = new(container)
	var/turf/site = get_step(run_loc_floor_bottom_left, EAST)
	raid.salvage_sites = list(site)
	raid.next_wave = INFINITY
	raid.next_loot = world.time + 1 MINUTES
	raid.process()
	TEST_ASSERT(!(locate(/obj/item) in site), "Loot must not refresh early.")
	raid.next_loot = world.time
	raid.process()
	TEST_ASSERT(container.searched && !QDELETED(old_loot), "A container with a quest item must stay as it is.")
	TEST_ASSERT_EQUAL(raid.next_loot, world.time + 20 MINUTES, "Schedule the next refresh.")
	sleep(5) //the refresh may spread over several ticks
	var/obj/item/loose = locate() in site
	TEST_ASSERT(raid.salvage[loose], "Loose salvage must return.")
	qdel(papers)
	raid.refresh_loot()
	TEST_ASSERT(QDELETED(old_loot) && !length(container.contents) && !length(container.unseen), "Old loot must be removed.")
	TEST_ASSERT(!container.searched && container.icon_state == "closed_ammo", "The container must close again.")
	var/loose_items = 0
	for(var/obj/item/item in site)
		loose_items++
	TEST_ASSERT_EQUAL(loose_items, 1, "Loose salvage must not pile up.")
	container.fill(raid)
	TEST_ASSERT(length(container.contents) && length(container.unseen) == length(container.contents), "New loot must be hidden again.")
	qdel(loose)

/datum/unit_test/extraction_trade/Run()
	var/datum/game_mode/extraction/raid = allocate(/datum/game_mode/extraction)
	var/mob/living/carbon/human/customer = allocate(/mob/living/carbon/human)
	var/datum/extraction_account/account = raid.get_account("customer")
	var/datum/extraction_account/other = raid.get_account("other")
	var/starting_credits = account.credits
	var/obj/item/disk/colony_records/record = allocate(/obj/item/disk/colony_records)
	customer.put_in_inactive_hand(record)
	TEST_ASSERT(!raid.sell(customer, account, record), "Unmarked items cannot be sold.")
	raid.salvage[record] = 90
	TEST_ASSERT(raid.sell(customer, account, record), "A held salvage item can be sold.")
	TEST_ASSERT(!raid.sell(customer, account, record), "The same item cannot pay twice.")
	TEST_ASSERT_EQUAL(account.credits, starting_credits + 90, "The seller receives the listed price once.")
	TEST_ASSERT_EQUAL(other.credits, starting_credits, "Other players keep their original balance.")
	TEST_ASSERT_EQUAL(raid.get_account("customer"), account, "Rejoining recovers the same account.")

	var/product = /obj/item/weapon/gun/pistol/m1911
	account.credits = raid.stock[product]
	TEST_ASSERT(raid.buy(customer, account, product), "The exact price is enough to buy an item.")
	TEST_ASSERT(istype(customer.get_active_held_item(), product), "Purchased equipment should be in hand.")
	TEST_ASSERT(!raid.buy(customer, account, product), "A zero balance cannot buy another item.")
	TEST_ASSERT_EQUAL(account.credits, 0, "A rejected purchase must leave the balance unchanged.")

/datum/unit_test/extraction_progress/Run()
	var/datum/game_mode/extraction/raid = allocate(/datum/game_mode/extraction)
	var/mob/living/carbon/human/customer = allocate(/mob/living/carbon/human)
	customer.faction = FACTION_ICC
	var/datum/extraction_account/account = raid.get_account("raider")
	var/save_path = "data/raid_test_[world.realtime].sav"
	account.load_account(save_path)
	var/armor = /obj/item/clothing/head/helmet/marine/icc/guard
	TEST_ASSERT_EQUAL(raid.product_tier(/obj/item/clothing/suit/armor/bulletproof), 1, "Bulletproof vests are starting gear.")
	TEST_ASSERT_EQUAL(raid.stock[armor], 45, "Tier two prices must survive catalog assembly.")
	TEST_ASSERT_EQUAL(raid.stock[/obj/item/attachable/lasersight], 40, "Tier three prices must survive catalog assembly.")
	TEST_ASSERT_EQUAL(raid.tier_rep[raid.product_tier(armor)], 2, "Combat armor unlocks after two contracts.")
	TEST_ASSERT_EQUAL(raid.tier_rep[raid.product_tier(/obj/item/attachable/lasersight)], 5, "Laser sights unlock after five contracts.")
	var/obj/item/stack/medical/splint/splints = allocate(/obj/item/stack/medical/splint)
	splints.amount--
	var/obj/item/stack/medical/splint/recovered = raid.restore_equipment(raid.stash_entry(splints))
	TEST_ASSERT_EQUAL(recovered.amount, splints.amount, "Storage must preserve partial stacks.")
	qdel(recovered)
	TEST_ASSERT(!raid.buy(customer, account, armor), "Reputation locks must be enforced server-side.")
	var/obj/item/binoculars/loot = allocate(/obj/item/binoculars)
	account.recovery = loot.type
	customer.put_in_inactive_hand(loot)
	TEST_ASSERT(!raid.deliver(customer, account, loot), "Only marked salvage fulfills a contract.")
	raid.mark_salvage(loot)
	TEST_ASSERT(raid.deliver(customer, account, loot), "The first contract accepts recovered binoculars.")
	TEST_ASSERT_EQUAL(raid.score[FACTION_ICC], 25, "Contract bonuses must not inflate crew scores.")
	TEST_ASSERT_EQUAL(raid.score[FACTION_TERRAGOV], 0, "Rival crews have separate scores.")
	var/obj/item/ammo_magazine/pistol/m1911/mag = allocate(/obj/item/ammo_magazine/pistol/m1911)
	mag.current_rounds = 3
	customer.put_in_inactive_hand(mag)
	TEST_ASSERT(raid.deposit(customer, account, mag), "A partially used magazine can be stored.")
	var/obj/item/storage/backpack/satchel/bag = allocate(/obj/item/storage/backpack/satchel)
	var/obj/item/weapon/gun/rifle/ar12/rifle = allocate(/obj/item/weapon/gun/rifle/ar12)
	var/obj/item/attachable/lasersight/laser = allocate(/obj/item/attachable/lasersight)
	var/datum/component/attachment_handler/handler = rifle.GetComponent(/datum/component/attachment_handler)
	handler.handle_attachment(laser, null, TRUE)
	TEST_ASSERT(laser.loc == rifle, "Install the laser before saving.")
	var/obj/item/ammo_magazine/rifle/ar12/rifle_mag = locate() in rifle
	rifle_mag.current_rounds = 6
	rifle.update_ammo_count()
	var/rounds = rifle.rounds
	bag.storage_datum.handle_item_insertion(rifle, TRUE)
	var/obj/item/tool/wrench/tool = allocate(/obj/item/tool/wrench)
	bag.storage_datum.handle_item_insertion(tool, TRUE)
	var/obj/item/explosive/grenade/grenade = allocate(/obj/item/explosive/grenade)
	bag.storage_datum.handle_item_insertion(grenade, TRUE)
	grenade.active = TRUE
	TEST_ASSERT(!raid.stash_entry(bag), "A bag cannot hide an armed grenade.")
	grenade.active = FALSE
	customer.put_in_inactive_hand(bag)
	TEST_ASSERT(raid.deposit(customer, account, bag), "Store a modified rifle and non-catalog tool in one bag.")
	var/datum/extraction_account/restored = allocate(/datum/extraction_account)
	restored.load_account(save_path)
	restored.save_path = null
	fdel(save_path)
	TEST_ASSERT_EQUAL(restored.credits, 195, "Save and restore the contract payment.")
	TEST_ASSERT_EQUAL(restored.reputation, 1, "Restore reputation and the next contract.")
	TEST_ASSERT(account.recovery != /obj/item/binoculars, "The contract should rotate.")
	TEST_ASSERT(!raid.withdraw(customer, restored, 0), "Reject invalid slots.")
	TEST_ASSERT(raid.withdraw(customer, restored, 1), "Restore stored equipment.")
	mag = customer.get_active_held_item()
	TEST_ASSERT_EQUAL(mag.current_rounds, 3, "Storage must not refill ammunition.")
	TEST_ASSERT(!raid.withdraw(customer, restored, 1), "An occupied hand must not consume the saved bag.")
	customer.dropItemToGround(mag)
	TEST_ASSERT(raid.withdraw(customer, restored, 1), "Withdraw the saved bag.")
	bag = customer.get_active_held_item()
	TEST_ASSERT(locate(/obj/item/tool/wrench) in bag, "Restore non-catalog equipment.")
	rifle = locate() in bag
	TEST_ASSERT(rifle && rifle.rounds == rounds, "Preserve the magazine and chambered round.")
	TEST_ASSERT(istype(rifle.attachments_by_slot[ATTACHMENT_SLOT_UNDER], /obj/item/attachable/lasersight), "Reinstall the laser.")
	TEST_ASSERT_EQUAL(length(restored.stash), 0, "Remove withdrawn equipment.")
	var/obj/item/card/id/dogtag/raider/tag = allocate(/obj/item/card/id/dogtag/raider)
	TEST_ASSERT_EQUAL(raid.offer_price(customer, tag), 0, "Live crew tags have no bounty.")
	tag.fallen_crew = FACTION_ICC
	TEST_ASSERT_EQUAL(raid.offer_price(customer, tag), 0, "Allied tags have no bounty.")
	tag.fallen_crew = FACTION_TERRAGOV
	TEST_ASSERT_EQUAL(raid.offer_price(customer, tag), 50, "An opposing casualty's tag pays a bounty.")
	restored.combat = "captain"
	restored.kill_goal = 1
	TEST_ASSERT(!raid.advance_contract(restored, TRUE, FALSE), "Regular troops cannot fulfill a captain bounty.")
	TEST_ASSERT(raid.advance_contract(restored, TRUE, TRUE), "The captain fulfills the bounty.")
	TEST_ASSERT(raid.claim_combat(restored), "Claim a completed contract.")
	TEST_ASSERT_EQUAL(restored.credits, 395, "Pay the captain bounty once.")
	TEST_ASSERT_EQUAL(restored.reputation, 2, "Combat contracts also grant reputation.")
	TEST_ASSERT(!raid.claim_combat(restored), "No double claims.")
	restored.combat = "patrol"
	TEST_ASSERT(!raid.advance_contract(restored, FALSE, FALSE), "Rival players do not count as patrol troops.")
	restored.combat = "mixed"
	for(var/i in 1 to 5)
		TEST_ASSERT(!raid.claim_combat(restored), "Five eliminations are required.")
		raid.advance_contract(restored, i % 2, FALSE)
	TEST_ASSERT(raid.claim_combat(restored), "Both rival players and patrols count.")

/// Every product has exactly one trader, who also sells the ammunition for their guns.
/datum/unit_test/extraction_traders/Run()
	var/datum/game_mode/extraction/raid = allocate(/datum/game_mode/extraction)
	var/list/traders = list()
	for(var/trader_type in subtypesof(/obj/structure/raid_trader))
		var/obj/structure/raid_trader/trader = allocate(trader_type)
		traders += trader
		TEST_ASSERT(length(GLOB.raid_quests[trader.id]) >= 4, "[trader.name] needs quests.")
		var/list/tiers = list()
		for(var/look in trader.looks)
			TEST_ASSERT(icon_exists(trader.looks[look], look), "[trader.name] has no icon [look].")
		for(var/product in raid.stock)
			if(!trader.wares[product])
				continue
			tiers |= raid.product_tier(product)
			if(!ispath(product, /obj/item/weapon/gun) || ispath(product, /obj/item/weapon/gun/grenade_launcher))
				continue
			var/obj/item/weapon/gun/gun = allocate(product)
			var/has_ammo = FALSE
			for(var/ammo in raid.stock)
				if(trader.wares[ammo] && raid.product_tier(ammo) <= raid.product_tier(product) && ((ammo in gun.allowed_ammo_types) || (ispath(product, /obj/item/weapon/gun/shotgun/pump/bolt) ? ammo == /obj/item/ammo_magazine/rifle/bolt : (ispath(product, /obj/item/weapon/gun/shotgun) && ispath(ammo, /obj/item/ammo_magazine/shotgun)))))
					has_ammo = TRUE
					break
			TEST_ASSERT(has_ammo, "[trader.name] sells [product] without ammunition.")
		TEST_ASSERT(1 in tiers, "[trader.name] has nothing for beginners.")
	TEST_ASSERT_EQUAL(length(GLOB.raid_quests), length(traders), "Every quest line needs a trader.")
	for(var/product in raid.stock)
		var/sellers = 0
		for(var/obj/structure/raid_trader/trader AS in traders)
			sellers += !!trader.wares[product]
		TEST_ASSERT_EQUAL(sellers, 1, "Wrong number of traders sell [product].")

/datum/unit_test/extraction_quests/Run()
	var/datum/game_mode/extraction/raid = allocate(/datum/game_mode/extraction)
	var/mob/living/carbon/human/raider = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/thief = allocate(/mob/living/carbon/human)
	var/datum/extraction_account/account = raid.get_account("raider")
	var/save_path = "data/raid_quest_test_[world.realtime].sav"
	fdel(save_path) //a failed run leaves it behind
	account.load_account(save_path)
	raid.accept_quest(account, "medic") //a second quest must not get in the way
	for(var/trader in GLOB.raid_quests)
		var/datum/raid_progress/progress = account.quests[trader]
		progress.active = FALSE
		for(var/datum/raid_quest/quest AS in GLOB.raid_quests[trader])
			TEST_ASSERT(quest.name && quest.text && quest.giver && (quest.item || quest.kills || quest.goods), "[quest.type] needs a name, a text, a giver and a goal.")
			TEST_ASSERT(!quest.item || quest.container, "[quest.type] must hide its item somewhere.")
			TEST_ASSERT(!quest.item || icon_exists(initial(quest.item.icon), initial(quest.item.icon_state)), "[quest.item] has no icon.")
			TEST_ASSERT(!quest.goods == !quest.goods_amount, "[quest.type] needs an amount of goods.")
			var/credits = account.credits
			var/obj/structure/raid_container/container = allocate(quest.container || /obj/structure/raid_container)
			progress.site = null
			var/obj/item/weapon/weapon
			if(quest.weapons)
				raid.count_quest_kill(raider, account, quest.target)
				var/list/guns = subtypesof(quest.weapons[1])
				weapon = allocate(guns[1])
				raider.put_in_active_hand(weapon)
			TEST_ASSERT(!raid.complete_quest(raider, account, trader), "A quest must be accepted first.")
			raid.count_quest_kill(raider, account, quest.target)
			TEST_ASSERT_EQUAL(progress.kills, 0, "Only accepted quests count eliminations.")
			TEST_ASSERT(raid.accept_quest(account, trader) && !raid.accept_quest(account, trader), "Accept a quest once.")
			raid.count_quest_kill(raider, account, quest.target ? null : "scav")
			TEST_ASSERT_EQUAL(progress.kills, 0, "Only the right enemies count.")
			if(quest.weapons)
				raider.temporarilyRemoveItemFromInventory(weapon, TRUE)
				raid.count_quest_kill(raider, account, quest.target)
				TEST_ASSERT_EQUAL(progress.kills, 0, "Only the right weapon counts.")
				raider.put_in_active_hand(weapon)
			for(var/i in 1 to quest.kills + 1)
				raid.count_quest_kill(raider, account, quest.target)
			TEST_ASSERT_EQUAL(progress.kills, quest.kills, "Eliminations stop at the goal.")
			raider.drop_all_held_items()
			if(quest.goods)
				var/obj/item/storage/backpack/pack = allocate(/obj/item/storage/backpack)
				raider.equip_to_slot_if_possible(pack, SLOT_BACK)
				for(var/i in 1 to quest.goods_amount)
					pack.storage_datum.handle_item_insertion(allocate(quest.goods), TRUE)
				TEST_ASSERT(!raid.complete_quest(raider, account, trader), "Bought goods do not count.")
				for(var/obj/item/found in pack)
					raid.salvage[found] = 1
				var/obj/item/spare = allocate(quest.goods)
				raid.salvage[spare] = 1
				pack.storage_datum.handle_item_insertion(spare, TRUE)
				TEST_ASSERT(raid.complete_quest(raider, account, trader), "Hand over the goods.")
				TEST_ASSERT_EQUAL(length(pack.contents), 1, "Take no more goods than needed.")
				qdel(pack)
			else
				if(quest.item)
					TEST_ASSERT(!raid.complete_quest(raider, account, trader), "The quest item is required.")
					progress.site = container
					raid.find_quest_items(container, raid.get_account("other"))
					TEST_ASSERT(!length(container.contents), "Other players must not find the item.")
					raid.find_quest_items(container, account)
					raid.find_quest_items(container, account)
					TEST_ASSERT_EQUAL(length(container.contents), 1, "The item must be found once.")
					var/obj/item/loot = progress.item
					TEST_ASSERT(istype(loot, quest.item) && (loot in container.unseen), "The item must be searched for like other loot.")
					TEST_ASSERT(!raid.stash_entry(loot) && !raid.offer_price(raider, loot), "Quest items cannot be stashed or sold.")
					thief.put_in_hands(loot)
					TEST_ASSERT(!raid.complete_quest(raider, account, trader), "The item must be brought in person.")
					thief.dropItemToGround(loot)
					raider.put_in_hands(loot)
					raid.hide_quest_items(raider, account)
					TEST_ASSERT(!progress.site && progress.item == loot, "A carried item must not be hidden again.")
				TEST_ASSERT(length(raid.quest_status(raider, account)), "Show accepted quests in the Status tab.")
				TEST_ASSERT(raid.complete_quest(raider, account, trader), "Complete [quest.name].")
			TEST_ASSERT(!progress.item && !raid.complete_quest(raider, account, trader), "A quest pays once and takes its item.")
			TEST_ASSERT_EQUAL(account.credits, credits + quest.credits, "Pay the listed reward.")
			var/turf/spot = raider.loc
			for(var/reward in quest.rewards)
				var/obj/item/given
				for(var/obj/item/found in spot.GetAllContents())
					if(found.type == reward)
						given = found
						break
				TEST_ASSERT(given, "Missing reward [reward].")
				qdel(given)
			raider.drop_all_held_items()
		TEST_ASSERT(!progress.current_quest() && !raid.accept_quest(account, trader), "No quests may be left.")
	var/datum/extraction_account/restored = allocate(/datum/extraction_account)
	restored.load_account(save_path)
	restored.save_path = null
	account.save_path = null
	fdel(save_path)
	for(var/trader in GLOB.raid_quests)
		var/datum/raid_progress/progress = restored.quests[trader]
		TEST_ASSERT_EQUAL(progress.done, length(GLOB.raid_quests[trader]), "Save quest progress.")

	var/savefile/old = new(save_path)
	old["quests_done"] << 2
	old["quest_active"] << TRUE
	old["quest_kills"] << 1
	old = null
	var/datum/extraction_account/veteran = allocate(/datum/extraction_account)
	veteran.load_account(save_path)
	veteran.save_path = null
	fdel(save_path)
	var/datum/raid_progress/fixer = veteran.quests["fixer"]
	TEST_ASSERT(fixer.done == 2 && fixer.active && fixer.kills == 1, "Older saves keep the fixer's quests.")

/datum/unit_test/extraction_menu_choice/Run()
	var/mob/new_player/player = allocate(/mob/new_player)
	var/datum/job/jackal = SSjob.GetJobType(/datum/job/raider/jackal)
	var/old_total = jackal.total_positions
	jackal.total_positions = -1
	player.raid_job = jackal.type
	SSjob.unassigned = list(player)
	SSjob.assign_players_to_occupations(JOBS_PRIORITY_HIGH, list())
	TEST_ASSERT_EQUAL(player.assigned_role, jackal, "The crew picked in the raid menu must be assigned at round start.")
	TEST_ASSERT(!length(SSjob.unassigned), "An assigned raider must leave the unassigned list.")
	jackal.free_job_positions(1)
	jackal.total_positions = old_total

/datum/unit_test/extraction_inventory/Run()
	var/datum/raid_inventory/inventory = GLOB.raid_inventory
	var/mob/living/carbon/human/raider = allocate(/mob/living/carbon/human)
	var/obj/item/storage/backpack/pack = allocate(/obj/item/storage/backpack)
	var/obj/item/tool/wrench/wrench = allocate(/obj/item/tool/wrench)
	inventory.move_item(raider, REF(pack), "back")
	TEST_ASSERT_EQUAL(raider.back, pack, "Equip from the ground.")
	inventory.move_item(raider, REF(wrench), REF(pack.storage_datum))
	TEST_ASSERT_EQUAL(wrench.loc, pack, "Store from the ground.")
	TEST_ASSERT(length(inventory.ui_data(raider)["containers"]["back"]["items"]) == 1, "Show worn container contents.")
	inventory.move_item(raider, REF(wrench), "l_hand")
	TEST_ASSERT_EQUAL(raider.l_hand, wrench, "Take from a container into the left hand.")
	inventory.move_item(raider, REF(wrench), "r_hand")
	TEST_ASSERT(raider.r_hand == wrench && !raider.l_hand, "Swap hands without duplicating the item.")
	inventory.move_item(raider, REF(wrench), "head")
	TEST_ASSERT_EQUAL(raider.r_hand, wrench, "A slot that does not fit keeps the item in place.")
	inventory.move_item(raider, REF(wrench), "back")
	TEST_ASSERT_EQUAL(wrench.loc, pack, "Dropping on a worn container stores the item.")
	inventory.move_item(raider, REF(pack), REF(pack.storage_datum))
	TEST_ASSERT_EQUAL(raider.back, pack, "A container cannot go into itself.")
	inventory.move_item(raider, REF(wrench), "ground")
	TEST_ASSERT(isturf(wrench.loc), "Drop from a container.")
	var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human)
	inventory.move_item(other, REF(pack), "l_hand")
	TEST_ASSERT_EQUAL(raider.back, pack, "Items worn by others are out of reach.")
	wrench.forceMove(get_step(get_step(raider, NORTHEAST), NORTHEAST))
	inventory.move_item(raider, REF(wrench), "l_hand")
	TEST_ASSERT(!raider.l_hand, "Items out of reach cannot be taken.")

/datum/unit_test/extraction_corpse/Run()
	var/datum/raid_inventory/inventory = GLOB.raid_inventory
	var/mob/living/carbon/human/raider = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human)
	var/obj/item/storage/backpack/satchel/pack = allocate(/obj/item/storage/backpack/satchel)
	var/obj/item/clothing/head/beanie/hat = allocate(/obj/item/clothing/head/beanie)
	var/obj/item/tool/wrench/wrench = allocate(/obj/item/tool/wrench)
	victim.equip_to_slot_if_possible(pack, SLOT_BACK)
	victim.equip_to_slot_if_possible(hat, SLOT_HEAD)
	pack.storage_datum.handle_item_insertion(wrench, TRUE)
	TEST_ASSERT(!inventory.loot_corpse(raider, victim), "The living are not looted.")
	raider.raid_corpse = WEAKREF(victim)
	inventory.move_item(raider, REF(hat), "head")
	TEST_ASSERT_EQUAL(victim.head, hat, "Nothing can be taken from the living.")
	victim.death()
	TEST_ASSERT(!inventory.loot_corpse(raider, victim), "Other modes keep the strip menu.")
	raider.hud_used = allocate(/datum/hud, raider)
	raider.hud_used.gear_shown = FALSE
	TEST_ASSERT(inventory.loot_corpse(raider, victim), "The dead are looted.")
	var/list/bag = inventory.corpse_data(raider)["containers"]["back"]
	TEST_ASSERT(bag["unseen"] == 1 && !length(bag["items"]), "Bags start unidentified.")
	inventory.move_item(raider, REF(wrench), "l_hand")
	TEST_ASSERT_EQUAL(wrench.loc, pack, "Unidentified items cannot be taken.")
	sleep(1.5 SECONDS)
	raider.next_move = 0
	inventory.move_item(raider, REF(wrench), "l_hand")
	TEST_ASSERT_EQUAL(raider.l_hand, wrench, "Take an identified item.")
	raider.next_move = 0
	inventory.move_item(raider, REF(hat), "head")
	TEST_ASSERT(raider.head == hat && !victim.head, "Put on what the dead wore.")
	raider.next_move = 0
	inventory.click_item(raider, REF(pack), list())
	TEST_ASSERT(raider.r_hand == pack && !victim.back, "A click takes an item in hand.")
	victim.equip_to_slot_if_possible(pack, SLOT_BACK)
	victim.forceMove(get_step(get_step(raider, NORTHEAST), NORTHEAST))
	raider.next_move = 0
	inventory.move_item(raider, REF(pack), "back")
	TEST_ASSERT(!raider.back && !inventory.corpse_data(raider), "Bodies out of reach cannot be looted.")
	raider.hud_used = null

/datum/unit_test/extraction_quick_slots/Run()
	var/datum/raid_inventory/inventory = GLOB.raid_inventory
	var/mob/living/carbon/human/raider = allocate(/mob/living/carbon/human)
	var/obj/item/storage/backpack/satchel/pack = allocate(/obj/item/storage/backpack/satchel) //no access delay
	raider.equip_to_slot_if_possible(pack, SLOT_BACK)
	raider.equip_to_slot_if_possible(allocate(/obj/item/clothing/under/marine), SLOT_W_UNIFORM) //has the pockets
	var/obj/item/tool/wrench/wrench = allocate(/obj/item/tool/wrench)
	TEST_ASSERT(!inventory.use_quick_slot(raider, 1), "An empty slot must leave the key to its other binds.")
	inventory.bind_quick_slot(raider, REF(wrench), 1)
	TEST_ASSERT(!inventory.quick_item(raider, 1), "Items on the ground cannot be bound.")
	inventory.move_item(raider, REF(wrench), "back")
	inventory.bind_quick_slot(raider, REF(wrench), 1)
	inventory.bind_quick_slot(raider, REF(wrench), 2)
	TEST_ASSERT(!inventory.quick_item(raider, 1) && inventory.quick_item(raider, 2) == wrench, "An item has one slot.")
	inventory.bind_quick_slot(raider, REF(wrench), 99)
	inventory.bind_quick_slot(raider, REF(wrench), 2)
	TEST_ASSERT(!inventory.quick_item(raider, 2), "Binding the same item again frees the slot.")
	inventory.bind_quick_slot(raider, REF(wrench), 2)
	raider.next_move = 0
	TEST_ASSERT(inventory.use_quick_slot(raider, 2), "A filled slot takes the key over.")
	sleep(1 SECONDS)
	TEST_ASSERT_EQUAL(raider.get_active_held_item(), wrench, "Take the bound item in hand.")
	TEST_ASSERT_EQUAL(inventory.quick_item(raider, 2), wrench, "The item stays bound while it is carried.")
	raider.next_move = 0
	inventory.use_quick_slot(raider, 2)
	sleep(2)
	TEST_ASSERT(wrench.loc == pack && inventory.quick_item(raider, 2) == wrench, "The same key puts the item back into its container.")
	inventory.move_item(raider, REF(wrench), "l_store")
	raider.next_move = 0
	inventory.use_quick_slot(raider, 2)
	sleep(2)
	TEST_ASSERT_EQUAL(raider.get_active_held_item(), wrench, "Take the item out of the pocket.")
	raider.next_move = 0
	inventory.use_quick_slot(raider, 2)
	sleep(2)
	TEST_ASSERT_EQUAL(raider.l_store, wrench, "The item returns to the pocket, not to the backpack.")
	raider.next_move = 0
	inventory.use_quick_slot(raider, 2)
	sleep(2)
	var/obj/item/tool/wrench/other = allocate(/obj/item/tool/wrench)
	raider.equip_to_slot_if_possible(other, SLOT_L_STORE)
	raider.next_move = 0
	inventory.use_quick_slot(raider, 2)
	sleep(2)
	TEST_ASSERT(raider.l_store == other && !raider.get_active_held_item() && inventory.quick_item(raider, 2) == wrench, "The item goes elsewhere if its place is taken.")
	raider.put_in_active_hand(wrench)
	raider.dropItemToGround(wrench)
	sleep(2)
	TEST_ASSERT(!raider.quick_slots[2], "Dropping the item frees its slot.")
	var/obj/item/reagent_containers/hypospray/autoinjector/tricordrazine/injector = allocate(/obj/item/reagent_containers/hypospray/autoinjector/tricordrazine)
	raider.next_move = 0
	inventory.move_item(raider, REF(injector), "back")
	inventory.bind_quick_slot(raider, REF(injector), 7)
	raider.next_move = 0
	inventory.use_quick_slot(raider, 7)
	sleep(2 SECONDS)
	TEST_ASSERT_EQUAL(injector.reagents.total_volume, 30, "Medicine is used with one press.")
	TEST_ASSERT(injector.loc == pack && inventory.quick_item(raider, 7) == injector, "Medicine goes back and stays bound.")
	injector.reagents.remove_all(15)
	raider.next_move = 0
	inventory.use_quick_slot(raider, 7)
	sleep(2 SECONDS)
	TEST_ASSERT(!raider.quick_slots[7], "Spent medicine frees its slot.")
	var/obj/item/stack/medical/heal_pack/gauze/gauze = allocate(/obj/item/stack/medical/heal_pack/gauze)
	raider.next_move = 0
	inventory.move_item(raider, REF(gauze), "back")
	inventory.bind_quick_slot(raider, REF(gauze), 1)
	raider.get_limb(raider.zone_selected).brute_dam = 20
	raider.next_move = 0
	inventory.use_quick_slot(raider, 1)
	sleep(5 SECONDS)
	TEST_ASSERT_EQUAL(gauze.amount, 39, "Gauze treats the wound.")
	TEST_ASSERT(gauze.loc == pack && inventory.quick_item(raider, 1) == gauze, "Gauze goes back and stays bound.")

/datum/unit_test/extraction_death/Run()
	var/datum/game_mode/extraction/raid = allocate(/datum/game_mode/extraction)
	var/datum/extraction_account/account = new
	var/turf/site = run_loc_floor_bottom_left
	var/mob/living/carbon/human/raider = allocate(/mob/living/carbon/human)
	raid.give_secure(raider, account)
	var/datum/raid_inventory/inventory = GLOB.raid_inventory
	var/obj/item/storage/raid_secure/secure = account.secure
	var/obj/item/binoculars/binoculars = new(site)
	var/obj/item/cell/high/cell = new(site)
	var/obj/item/storage/pouch/pouch = new(site)
	inventory.move_item(raider, REF(cell), REF(secure.storage_datum))
	TEST_ASSERT_EQUAL(cell.loc, secure, "Store in the secure container.")
	inventory.move_item(raider, REF(pouch), REF(secure.storage_datum))
	TEST_ASSERT(pouch.loc != secure, "Containers do not fit into the secure container.")
	raider.put_in_hands(binoculars)
	account.report = new(raider, raid)
	raider.death()
	TEST_ASSERT(isnull(secure.loc) && cell.loc == secure, "The secure container leaves the body with its contents.")
	var/list/result = account.report.result
	TEST_ASSERT(length(result["kept"]) == 1 && result["value"] >= 25, "Report kept items and the value of what the raider held.")
	raider.set_stat(CONSCIOUS)
	TEST_ASSERT_EQUAL(secure.loc, raider, "Revival returns the secure container.")
	raider.death()
	var/mob/living/carbon/human/next = allocate(/mob/living/carbon/human)
	raid.give_secure(next, account)
	raider.set_stat(CONSCIOUS)
	TEST_ASSERT(secure.loc == next && account.secure == secure, "The container follows the player, not the old body.")
	account.save_account()
	TEST_ASSERT_EQUAL(length(account.secure_items), 1, "Snapshot the contents.")
	qdel(next)
	TEST_ASSERT(!QDELETED(secure) && !QDELETED(cell), "Deleting the body keeps the container.")
	qdel(secure)
	raid.give_secure(raider, account)
	TEST_ASSERT(account.secure != secure && (locate(/obj/item/cell/high) in account.secure), "Restore the contents from a save.")
	qdel(account.secure)
	qdel(account.report)
	qdel(binoculars)
	qdel(pouch)

/datum/unit_test/extraction_ai_sleep/Run()
	var/datum/game_mode/extraction/raid = allocate(/datum/game_mode/extraction)
	var/mob/living/carbon/human/scav = raid.spawn_scav(run_loc_floor_bottom_left)
	allocated += scav
	var/datum/component/ai_controller/controller = scav.GetComponent(/datum/component/ai_controller)
	var/datum/ai_behavior/human/raid_patrol/behavior = controller.ai_behavior
	behavior.process()
	behavior.scheduled_move()
	TEST_ASSERT(behavior.asleep && !behavior.registered_for_move, "Guards sleep without raiders.")
	var/mob/living/carbon/human/raider = allocate(/mob/living/carbon/human)
	GLOB.player_list += raider
	behavior.process()
	var/awake = !behavior.asleep
	raider.death()
	behavior.combat_target = null
	behavior.process()
	var/asleep_again = behavior.asleep
	GLOB.player_list -= raider
	TEST_ASSERT(awake, "A raider wakes guards.")
	TEST_ASSERT(asleep_again, "Dead raiders do not keep guards awake.")

/datum/unit_test/belt_reload/Run()
	var/mob/living/carbon/human/shooter = allocate(/mob/living/carbon/human)
	shooter.set_skills(shooter.skills.setRating(firearms = SKILL_FIREARMS_DEFAULT))
	shooter.equip_to_slot_if_possible(allocate(/obj/item/clothing/under/marine), SLOT_W_UNIFORM)
	var/obj/item/storage/backpack/pack = allocate(/obj/item/storage/backpack)
	shooter.equip_to_slot_if_possible(pack, SLOT_BACK)
	var/obj/item/storage/belt/marine/belt = allocate(/obj/item/storage/belt/marine)
	TEST_ASSERT(shooter.equip_to_slot_if_possible(belt, SLOT_BELT), "Wear the belt.")

	var/obj/item/weapon/gun/rifle/ar12/rifle = allocate(/obj/item/weapon/gun/rifle/ar12)
	shooter.put_in_active_hand(rifle)
	rifle.unload(shooter)
	shooter.drop_all_held_items()
	shooter.put_in_active_hand(rifle)
	pack.storage_datum.handle_item_insertion(allocate(/obj/item/ammo_magazine/rifle/ar12))
	rifle.reload_from_belt(shooter)
	TEST_ASSERT(!length(rifle.chamber_items), "Only the belt may supply ammo.")
	var/obj/item/ammo_magazine/rifle/ar12/partial = allocate(/obj/item/ammo_magazine/rifle/ar12)
	partial.current_rounds = 5
	var/obj/item/ammo_magazine/rifle/ar12/full = allocate(/obj/item/ammo_magazine/rifle/ar12)
	belt.storage_datum.handle_item_insertion(partial)
	belt.storage_datum.handle_item_insertion(full)
	rifle.reload_from_belt(shooter)
	TEST_ASSERT_EQUAL(rifle.chamber_items[1], full, "Load the fullest magazine from the belt.")
	rifle.reload_from_belt(shooter)
	TEST_ASSERT(rifle.chamber_items[1] == full && partial.loc == belt, "Keep a magazine that is fuller than the belt has.")
	belt.storage_datum.remove_from_storage(partial, shooter.loc)
	shooter.drop_all_held_items()

	var/obj/item/weapon/gun/shotgun/pump/t35/shotgun = allocate(/obj/item/weapon/gun/shotgun/pump/t35)
	shooter.put_in_active_hand(shotgun)
	shotgun.unload(shooter)
	shotgun.unload(shooter)
	shotgun.unload(shooter)
	shooter.drop_all_held_items()
	shooter.put_in_active_hand(shotgun)
	var/before = shotgun.rounds
	var/obj/item/ammo_magazine/handful/buckshot/shells = allocate(/obj/item/ammo_magazine/handful/buckshot)
	shells.current_rounds = 2
	belt.storage_datum.handle_item_insertion(shells)
	shotgun.reload_from_belt(shooter)
	TEST_ASSERT_EQUAL(shotgun.rounds, before + 2, "Load every shell the belt has.")
	TEST_ASSERT(!length(belt.contents), "Used shells leave the belt.")
	shooter.drop_all_held_items()

	var/obj/item/weapon/gun/revolver/standard_revolver/revolver = allocate(/obj/item/weapon/gun/revolver/standard_revolver)
	shooter.put_in_active_hand(revolver)
	revolver.unique_action(shooter)
	revolver.unique_action(shooter)
	TEST_ASSERT_EQUAL(revolver.rounds, 0, "Opening the revolver ejects its rounds.")
	belt.storage_datum.handle_item_insertion(allocate(/obj/item/ammo_magazine/revolver/standard_revolver))
	revolver.reload_from_belt(shooter)
	TEST_ASSERT_EQUAL(revolver.rounds, revolver.max_chamber_items, "Fill the revolver with a speedloader.")
	TEST_ASSERT(CHECK_BITFIELD(revolver.reciever_flags, AMMO_RECIEVER_CLOSED), "Close the revolver again.")
