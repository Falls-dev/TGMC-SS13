/// Starting kits, one per round. Everything in them is also sold by the traders.
/datum/game_mode/extraction
	/// The common kit, then that of every Boosty tier: item type = amount. Worn things go first, so there is room for the rest.
	var/list/starter_kits = list(
		list(
			/obj/item/clothing/suit/armor/vest = 1,
			/obj/item/storage/belt/marine = 1,
			/obj/item/weapon/gun/pistol/m1911 = 1,
			/obj/item/ammo_magazine/pistol/m1911 = 3,
			/obj/item/stack/medical/heal_pack/gauze = 1,
			/obj/item/stack/medical/heal_pack/ointment = 1,
		),
		list(
			/obj/item/clothing/suit/armor/bulletproof = 1,
			/obj/item/storage/belt/marine = 1,
			/obj/item/weapon/gun/smg/uzi = 1,
			/obj/item/ammo_magazine/smg/uzi = 4,
			/obj/item/stack/medical/heal_pack/gauze = 1,
			/obj/item/stack/medical/heal_pack/ointment = 1,
			/obj/item/reagent_containers/hypospray/autoinjector/tricordrazine = 1,
		),
		list(
			/obj/item/clothing/suit/storage/marine/icc/guard = 1,
			/obj/item/clothing/head/helmet/marine/icc/guard = 1,
			/obj/item/storage/belt/marine = 1,
			/obj/item/weapon/gun/rifle/ar12 = 1,
			/obj/item/ammo_magazine/rifle/ar12 = 5,
			/obj/item/stack/medical/heal_pack/advanced/bruise_pack = 1,
			/obj/item/stack/medical/heal_pack/advanced/burn_pack = 1,
			/obj/item/stack/medical/splint = 1,
			/obj/item/reagent_containers/hypospray/autoinjector/tricordrazine = 1,
		),
		list(
			/obj/item/clothing/suit/storage/marine/icc/guard/heavy = 1,
			/obj/item/clothing/head/helmet/marine/icc/guard/heavy = 1,
			/obj/item/storage/belt/marine = 1,
			/obj/item/weapon/gun/rifle/ar18 = 1,
			/obj/item/ammo_magazine/rifle/ar18 = 5,
			/obj/item/stack/medical/heal_pack/advanced/bruise_pack = 1,
			/obj/item/stack/medical/heal_pack/advanced/burn_pack = 1,
			/obj/item/stack/medical/splint = 1,
			/obj/item/reagent_containers/hypospray/autoinjector/combat = 1,
			/obj/item/explosive/grenade = 1,
		),
	)

/datum/extraction_account
	/// Boosty tier of the kit given this round, null before the first. Accounts are loaded anew every round.
	var/kit_tier

/// Sleeps while the Boosty tier is looked up. If the lookup fails, the subscriber gets their own kit at the next spawn.
/datum/game_mode/extraction/proc/offer_starter_kit(mob/living/carbon/human/raider, player_key)
	var/tier = SSdiscord.get_boosty_tier(player_key)
	if(!give_starter_kit(raider, get_account(player_key), tier))
		return
	var/message = tier ? "Спасибо за подписку на Boosty! Вам выдан стартовый набор [tier] уровня." : "Вам выдан стартовый набор. Следующий будет в новом раунде, берегите его."
	to_chat(GLOB.directory[player_key], span_boldnotice(message)) //the body may have no key yet

/datum/game_mode/extraction/proc/give_starter_kit(mob/living/carbon/human/raider, datum/extraction_account/account, tier)
	if((!isnull(account.kit_tier) && account.kit_tier >= tier) || QDELETED(raider) || raider.stat == DEAD)
		return FALSE
	account.kit_tier = tier
	var/list/kit = starter_kits[tier + 1]
	for(var/path in kit)
		for(var/i in 1 to kit[path])
			pack_item(raider, new path(raider.loc))
	return TRUE

/// Wears an item or puts it into the belt, the backpack or a hand. It stays on the floor if there is no room.
/datum/game_mode/extraction/proc/pack_item(mob/living/carbon/human/raider, obj/item/item)
	//anything else would end up in the boots, and quick reloads only look for magazines in the belt
	if((isclothing(item) || istype(item, /obj/item/storage) || isgun(item)) && raider.equip_to_appropriate_slot(item))
		return
	for(var/obj/item/storage/bag in list(raider.belt, raider.back))
		if(bag.storage_datum.can_be_inserted(item, raider, FALSE))
			bag.storage_datum.handle_item_insertion(item, TRUE)
			return
	raider.put_in_hands(item)
