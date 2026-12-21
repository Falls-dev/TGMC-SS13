/// Store only primitive account data and catalog entries, never live objects or client-supplied paths.
/datum/extraction_account/proc/load_account(path)
	save_path = path
	if(!fexists(path))
		return
	var/savefile/file = new(path)
	file["credits"] >> credits
	file["reputation"] >> reputation
	file["stash"] >> stash

/datum/extraction_account/proc/save_account()
	if(!save_path)
		return
	var/savefile/file = new(save_path)
	file["credits"] << credits
	file["reputation"] << reputation
	file["stash"] << stash

/datum/game_mode/extraction
	var/stash_capacity = 24
	var/list/product_labels = list(
		/obj/item/reagent_containers/pill/doctor_delight = "Doctor's Delight pill",
		/obj/item/reagent_containers/pill/meralyne = "Meralyne pill",
		/obj/item/reagent_containers/pill/dermaline = "Dermaline pill",
		/obj/item/reagent_containers/hypospray/autoinjector/russian_red = "Russian Red autoinjector",
		/obj/item/attachable/scope/mini = "2x mini rail scope",
		/obj/item/storage/belt/utility/full = "Stocked tool belt",
	)
	var/list/contracts = list(/obj/item/binoculars, /obj/item/cell/high, /obj/item/disk/colony_records)

/datum/game_mode/extraction/proc/contract_item(datum/extraction_account/account)
	return contracts[1 + (account.reputation % length(contracts))]

/datum/game_mode/extraction/proc/deliver(mob/living/user, datum/extraction_account/account, obj/item/offered)
	if(QDELETED(offered) || offered.type != contract_item(account) || offered != user.get_inactive_held_item())
		return FALSE
	var/price = salvage[offered]
	if(!price || !user.dropItemToGround(offered))
		return FALSE
	account.reputation++
	account.credits += price + 50
	if(user.faction in score)
		score[user.faction] += price
	qdel(offered)
	account.save_account()
	return TRUE

/// Only intact, standard equipment can be reconstructed without duplicating ammo or losing modifications.
/datum/game_mode/extraction/proc/stash_entry(obj/item/item)
	if(!item || (!stock[item.type] && !loot_values[item.type]))
		return
	// Recreating these items could restock their contents or reset an active fuse.
	if(istype(item, /obj/item/storage/box/tgmc_mre) || istype(item, /obj/item/storage/belt/utility/full) || istype(item, /obj/item/clothing/glasses/night_vision))
		return
	if(istype(item, /obj/item/explosive/grenade))
		var/obj/item/explosive/grenade/grenade = item
		if(grenade.active)
			return
	if(istype(item, /obj/item/stack))
		var/obj/item/stack/stack = item
		if(stack.amount != initial(stack.amount))
			return
	var/list/entry = list("type" = item.type, "salvage" = !!salvage[item])
	if(istype(item, /obj/item/weapon/gun))
		var/obj/item/weapon/gun/gun = item
		for(var/slot in gun.attachments_by_slot)
			if(gun.attachments_by_slot[slot])
				return
		if(!length(gun.chamber_items) && !gun.in_chamber)
			entry["empty"] = TRUE
		else
			var/obj/item/ammo_magazine/mag = locate() in gun
			if(!mag || mag.type != gun.default_ammo_type || gun.rounds != mag.max_rounds)
				return
	else if(length(item.contents))
		return
	if(istype(item, /obj/item/ammo_magazine))
		var/obj/item/ammo_magazine/mag = item
		entry["rounds"] = mag.current_rounds
	if(istype(item, /obj/item/cell))
		var/obj/item/cell/cell = item
		entry["charge"] = cell.charge
	if(istype(item, /obj/item/reagent_containers))
		var/obj/item/reagent_containers/med = item
		if(!med.has_initial_reagents())
			return
	return entry

/datum/game_mode/extraction/proc/deposit(mob/living/user, datum/extraction_account/account, obj/item/offered)
	if(QDELETED(offered) || offered != user.get_inactive_held_item() || length(account.stash) >= stash_capacity)
		return FALSE
	var/list/entry = stash_entry(offered)
	if(!entry || !user.dropItemToGround(offered))
		return FALSE
	account.stash += list(entry)
	qdel(offered)
	account.save_account()
	return TRUE

/datum/game_mode/extraction/proc/withdraw(mob/living/user, datum/extraction_account/account, index)
	if(!isnum(index) || index != round(index) || index < 1 || index > length(account.stash) || user.get_active_held_item())
		return FALSE
	var/list/entry = account.stash[index]
	var/product = entry["type"]
	if(!stock[product] && !loot_values[product])
		return FALSE
	account.stash.Cut(index, index + 1)
	account.save_account()
	var/obj/item/item
	if(entry["empty"])
		item = new product(get_turf(user), TRUE)
	else
		item = create_product(product, get_turf(user))
	if(istype(item, /obj/item/ammo_magazine))
		var/obj/item/ammo_magazine/mag = item
		mag.current_rounds = entry["rounds"]
		mag.update_icon()
	if(istype(item, /obj/item/cell))
		var/obj/item/cell/cell = item
		cell.charge = entry["charge"]
		cell.update_icon()
	if(entry["salvage"] && loot_values[product])
		mark_salvage(item)
	user.put_in_hands(item)
	return TRUE

/obj/structure/raid_trader/ui_state(mob/user)
	return GLOB.human_adjacent_state

/obj/structure/raid_trader/proc/available(mob/living/user)
	return istype(SSticker.mode, /datum/game_mode/extraction) && !SSticker.mode.round_finished && ishuman(user) && user.ckey && istype(user.job, /datum/job/raider) && !user.incapacitated() && !user.buckled && isturf(user.loc) && user.Adjacent(src) && is_mainship_level(user.z)

/obj/structure/raid_trader/ui_interact(mob/user, datum/tgui/ui)
	if(!available(user))
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "RaidTrader", "Petrel | Quartermaster")
		ui.open()

/obj/structure/raid_trader/ui_data(mob/living/user)
	if(!available(user))
		return list()
	var/datum/game_mode/extraction/raid = SSticker.mode
	var/datum/extraction_account/account = raid.get_account(user.ckey)
	var/obj/item/offered = user.get_inactive_held_item()
	var/obj/item/target = raid.contract_item(account)
	var/list/products = list()
	for(var/obj/item/product AS in raid.stock)
		var/tier = raid.product_tier(product)
		var/label = raid.product_labels[product] || initial(product.name)
		products += list(list("name" = label, "price" = raid.stock[product], "tier" = tier, "index" = length(products) + 1))
	var/list/items = list()
	for(var/list/entry AS in account.stash)
		var/obj/item/product = entry["type"]
		items += list(list("name" = raid.product_labels[product] || initial(product.name), "salvage" = entry["salvage"], "empty" = entry["empty"], "rounds" = entry["rounds"]))
	return list(
		"credits" = account.credits,
		"rep" = account.reputation,
		"crew" = user.job.comm_title,
		"stock" = products,
		"thresholds" = raid.tier_rep,
		"stash" = items,
		"capacity" = raid.stash_capacity,
		"occupied" = !!user.get_active_held_item(),
		"held" = offered?.name,
		"ref" = offered ? REF(offered) : null,
		"value" = raid.offer_price(user, offered),
		"canStore" = !!raid.stash_entry(offered),
		"contract" = initial(target.name),
		"reward" = raid.loot_values[target] + 50,
		"canDeliver" = offered?.type == target && !!raid.salvage[offered],
	)

/obj/structure/raid_trader/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	var/mob/living/user = ui.user
	if(. || !available(user))
		return
	var/datum/game_mode/extraction/raid = SSticker.mode
	var/datum/extraction_account/account = raid.get_account(user.ckey)
	var/obj/item/offered = user.get_inactive_held_item()
	var/index = params["index"]
	if(action in list("sell", "deliver", "deposit"))
		if(!offered || REF(offered) != params["ref"])
			return FALSE
	switch(action)
		if("deploy")
			ui.close()
			raid.deploy(user)
			return TRUE
		if("buy")
			if(!isnum(index) || index != round(index) || index < 1 || index > length(raid.stock) || user.get_active_held_item())
				return FALSE
			return raid.buy(user, account, raid.stock[index])
		if("sell")
			return raid.sell(user, account, offered)
		if("deliver")
			return raid.deliver(user, account, offered)
		if("deposit")
			return raid.deposit(user, account, offered)
		if("withdraw")
			return raid.withdraw(user, account, index)
