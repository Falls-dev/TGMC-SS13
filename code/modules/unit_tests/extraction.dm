/datum/unit_test/extraction_cache/Run()
	var/datum/game_mode/extraction/raid = allocate(/datum/game_mode/extraction)
	for(var/product in raid.stock)
		var/list/pool = raid.cache_pools[raid.product_tier(product)]
		TEST_ASSERT(product in pool, "Missing cache product: [product]")
		TEST_ASSERT(raid.loot_values[product] > 0 && raid.loot_rarity[product], "Missing salvage data: [product]")
	var/obj/structure/closet/crate/cache = allocate(/obj/structure/closet/crate)
	raid.fill_cache(cache)
	var/count = 0
	var/equipment = 0
	for(var/obj/item/item in cache)
		if(!raid.salvage[item])
			continue
		count++
		if(raid.stock[item.type])
			equipment++
	TEST_ASSERT(count >= 2 && count <= 4, "Expected two to four salvage items.")
	TEST_ASSERT(equipment >= 1, "Each cache needs equipment.")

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
	TEST_ASSERT(!raid.stash_entry(splints), "A partial stack cannot be restored as a full stack.")
	TEST_ASSERT(!raid.buy(customer, account, armor), "Reputation locks must be enforced server-side.")
	var/obj/item/binoculars/loot = allocate(/obj/item/binoculars)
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
	var/datum/extraction_account/restored = allocate(/datum/extraction_account)
	restored.load_account(save_path)
	restored.save_path = null
	fdel(save_path)
	TEST_ASSERT_EQUAL(restored.credits, 195, "Save and restore the contract payment.")
	TEST_ASSERT_EQUAL(restored.reputation, 1, "Restore reputation and the next contract.")
	TEST_ASSERT_EQUAL(raid.contract_item(restored), /obj/item/cell/high, "The contract should rotate.")
	TEST_ASSERT(!raid.withdraw(customer, restored, 0), "Reject invalid slots.")
	TEST_ASSERT(raid.withdraw(customer, restored, 1), "Restore stored equipment.")
	mag = customer.get_active_held_item()
	TEST_ASSERT_EQUAL(mag.current_rounds, 3, "Storage must not refill ammunition.")
	TEST_ASSERT_EQUAL(length(restored.stash), 0, "Remove withdrawn equipment.")
	var/obj/item/card/id/dogtag/raider/tag = allocate(/obj/item/card/id/dogtag/raider)
	TEST_ASSERT_EQUAL(raid.offer_price(customer, tag), 0, "Live crew tags have no bounty.")
	tag.fallen_crew = FACTION_ICC
	TEST_ASSERT_EQUAL(raid.offer_price(customer, tag), 0, "Allied tags have no bounty.")
	tag.fallen_crew = FACTION_TERRAGOV
	TEST_ASSERT_EQUAL(raid.offer_price(customer, tag), 50, "An opposing casualty's tag pays a bounty.")
