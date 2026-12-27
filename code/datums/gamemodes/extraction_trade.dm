//store primitive account data and server-created item snapshots, never live objects.
/datum/extraction_account/proc/load_account(path)
	save_path = path
	if(!fexists(path))
		return
	var/savefile/file = new(path)
	file["credits"] >> credits
	file["reputation"] >> reputation
	file["stash"] >> stash
	file["secure"] >> secure_items
	secure_items ||= list() //missing in older saves
	file["quests_done"] >> quests_done
	file["quest_active"] >> quest_active
	file["quest_kills"] >> quest_kills
	quests_done ||= 0 //missing in older saves
	quest_kills ||= 0

/datum/extraction_account/proc/save_account()
	if(secure)
		secure_items = secure.snapshot()
	if(!save_path)
		return
	var/savefile/file = new(save_path)
	file["credits"] << credits
	file["reputation"] << reputation
	file["stash"] << stash
	file["secure"] << secure_items
	file["quests_done"] << quests_done
	file["quest_active"] << quest_active
	file["quest_kills"] << quest_kills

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
	var/list/contracts = list(/obj/item/binoculars, /obj/item/cell/high, /obj/item/disk/colony_records, /obj/item/weapon/gun/pistol/m1911, /obj/item/weapon/gun/smg/uzi, /obj/item/clothing/suit/armor/bulletproof, /obj/item/reagent_containers/hypospray/autoinjector/combat)
	var/mob/living/carbon/human/officer
	var/list/combat_rewards = list("captain" = 200, "patrol" = 150, "mixed" = 125)
	var/list/recent_shooters = list()
	//bind the body to its account at spawn, before character key transfer.
	var/list/raider_keys = list()

/datum/extraction_account
	//contracts belong to the current operation, including across respawns.
	var/obj/item/recovery
	var/combat
	var/kills = 0
	var/kill_goal

/datum/game_mode/extraction/proc/roll_contracts(datum/extraction_account/account)
	if(!account.recovery)
		account.recovery = pick(contracts)
	if(!account.combat)
		account.combat = pick(combat_rewards)
		account.kill_goal = account.combat == "captain" ? 1 : 5

/datum/game_mode/extraction/proc/combat_objective(datum/extraction_account/account)
	switch(account.combat)
		if("captain")
			if(account.kills)
				return "Patrol captain eliminated"
			if(QDELETED(officer) || officer.stat == DEAD)
				return "Eliminate the next patrol captain (awaiting reinforcements)"
			return "Eliminate [officer.real_name] near [get_area(officer)]"
		if("patrol")
			return "Eliminate SOM patrol troops"
		if("mixed")
			return "Eliminate SOM troops or rival raiders"

/datum/game_mode/extraction/proc/track_contract_target(mob/living/carbon/human/target, player_key)
	if(player_key)
		raider_keys[target] = player_key
	RegisterSignal(target, COMSIG_LIVING_PROJECTILE_DAMAGE, PROC_REF(record_shooter))
	RegisterSignal(target, COMSIG_MOB_DEATH, PROC_REF(contract_death))
	RegisterSignal(target, COMSIG_QDELETING, PROC_REF(forget_shooter))

/datum/game_mode/extraction/proc/forget_shooter(mob/living/target)
	SIGNAL_HANDLER
	recent_shooters -= target
	raider_keys -= target

/datum/game_mode/extraction/proc/record_shooter(mob/living/target, atom/movable/projectile/shot)
	SIGNAL_HANDLER
	recent_shooters[target] = list(shot.firer, world.time)

/datum/game_mode/extraction/proc/contract_death(mob/living/carbon/human/victim)
	SIGNAL_HANDLER
	if(istype(victim.job, /datum/job/raider))
		mark_tag(victim)
	//a revived body cannot be farmed. Projectile processing may have no usr.
	UnregisterSignal(victim, list(COMSIG_MOB_DEATH, COMSIG_LIVING_PROJECTILE_DAMAGE))
	var/list/hit = recent_shooters[victim]
	recent_shooters -= victim
	var/mob/living/carbon/human/killer = victim.last_damage_source
	if((!ishuman(killer) || killer == victim) && hit && world.time <= hit[2] + 15 SECONDS)
		killer = hit[1]
	if(!ishuman(killer) || !raider_keys[killer] || !is_ground_level(victim.z) || victim.faction == killer.faction)
		return
	var/is_patrol = (victim in patrols)
	var/is_scav = (victim in scavs)
	if(!is_patrol && !is_scav && (!raider_keys[victim] || raider_keys[victim] == raider_keys[killer]))
		return
	var/datum/extraction_account/account = accounts[raider_keys[killer]]
	if(!account)
		return
	account.report?.kills += list(account.report.describe(victim))
	if(is_scav)
		return
	count_quest_kill(killer, account, victim == officer)
	if(!advance_contract(account, is_patrol, victim == officer))
		return
	to_chat(killer, span_boldnotice("Contract: [account.kills]/[account.kill_goal]. [account.kills == account.kill_goal ? "Claim your reward aboard the Petrel." : ""]"))

/datum/game_mode/extraction/proc/advance_contract(datum/extraction_account/account, is_patrol, is_officer)
	if(account.kills >= account.kill_goal || (account.combat == "captain" && !is_officer) || (account.combat == "patrol" && !is_patrol))
		return FALSE
	account.kills++
	return TRUE

/datum/game_mode/extraction/proc/claim_combat(datum/extraction_account/account)
	if(!combat_rewards[account.combat] || account.kills < account.kill_goal)
		return FALSE
	account.credits += combat_rewards[account.combat]
	account.reputation++
	account.kills = 0
	var/list/choices = combat_rewards.Copy()
	choices -= account.combat
	account.combat = pick(choices)
	account.kill_goal = account.combat == "captain" ? 1 : 5
	account.save_account()
	return TRUE

/datum/game_mode/extraction/proc/deliver(mob/living/user, datum/extraction_account/account, obj/item/offered)
	if(QDELETED(offered) || offered.type != account.recovery || offered != user.get_inactive_held_item())
		return FALSE
	var/price = salvage[offered]
	if(!price || !user.dropItemToGround(offered))
		return FALSE
	account.reputation++
	account.recovery = pick(contracts - account.recovery)
	account.credits += price + 50
	if(user.faction in score)
		score[user.faction] += price
	qdel(offered)
	account.save_account()
	return TRUE

//record each physical item once, slot and chamber indices refer to its children.
/datum/game_mode/extraction/proc/stash_entry(obj/item/item, depth = 0)
	if(QDELETED(item) || depth > 12 || istype(item, /obj/item/grab) || istype(item, /obj/item/raid_quest) || (istype(item, /obj/item/explosive) && item.active))
		return
	var/list/children = list()
	var/list/entry = list("type" = item.type, "name" = item.name, "salvage" = !!salvage[item], "children" = children)
	var/list/indices = list()
	for(var/atom/movable/child in item)
		if(ismob(child))
			return
		if(!isitem(child))
			continue
		var/list/saved = stash_entry(child, depth + 1)
		if(!saved)
			return
		children += list(saved)
		indices[child] = length(children)
	var/datum/component/attachment_handler/handler = item.GetComponent(/datum/component/attachment_handler)
	for(var/slot in handler?.slots)
		var/obj/item/attachment = handler.slots[slot]
		if(!attachment)
			continue
		if(!indices[attachment])
			return
		children[indices[attachment]]["slot"] = slot
	if(istype(item, /obj/item/weapon/gun))
		var/obj/item/weapon/gun/gun = item
		var/list/chambers = list()
		for(var/obj/loaded AS in gun.chamber_items)
			if(loaded && !indices[loaded])
				return
			chambers += loaded ? indices[loaded] : 0
		entry["chambers"] = chambers
		entry["position"] = gun.current_chamber_position
		entry["ammo"] = gun.ammo_datum_type
		entry["rounds"] = gun.rounds
		if(istype(gun.in_chamber, /atom/movable/projectile))
			var/atom/movable/projectile/shot = gun.in_chamber
			entry["projectile"] = shot.ammo.type
		else if(gun.in_chamber)
			if(!indices[gun.in_chamber])
				return
			entry["loaded"] = indices[gun.in_chamber]
	if(istype(item, /obj/item/stack))
		var/obj/item/stack/stack = item
		entry["amount"] = stack.amount
	if(istype(item, /obj/item/ammo_magazine))
		var/obj/item/ammo_magazine/mag = item
		entry["rounds"] = mag.current_rounds
		entry["ammo"] = mag.default_ammo
		entry["caliber"] = mag.caliber
		entry["capacity"] = mag.max_rounds
	if(istype(item, /obj/item/cell))
		var/obj/item/cell/cell = item
		entry["charge"] = cell.charge
	if(item.reagents)
		var/list/chemicals = list()
		for(var/datum/reagent/reagent AS in item.reagents.reagent_list)
			chemicals[reagent.type] = reagent.volume
		entry["chemicals"] = chemicals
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
	if(!ispath(product, /obj/item))
		return FALSE
	var/obj/item/item = restore_equipment(entry)
	if(!item)
		to_chat(user, span_warning("Equipment could not be restored. Your stash slot has been kept."))
		return FALSE
	if(!user.put_in_active_hand(item))
		qdel(item)
		return FALSE
	account.stash.Cut(index, index + 1)
	account.save_account()
	return TRUE

//nullspace suppresses default attachments, older saves have no children field.
/datum/game_mode/extraction/proc/restore_equipment(list/entry, obj/item/existing, depth = 0)
	var/product = entry["type"]
	if(!ispath(product, /obj/item) || depth > 12)
		return
	var/obj/item/item
	if(existing)
		item = existing
	else if(ispath(product, /obj/item/weapon/gun) && (entry["empty"] || islist(entry["children"])))
		item = new product(null, TRUE)
	else
		item = create_product(product, null)
	if(QDELETED(item))
		return
	if(islist(entry["children"]) && !restore_contents(item, entry, depth))
		qdel(item)
		return
	if(istype(item, /obj/item/stack) && entry["amount"])
		var/obj/item/stack/stack = item
		stack.amount = entry["amount"]
	if(istype(item, /obj/item/ammo_magazine))
		var/obj/item/ammo_magazine/mag = item
		if(ishandful(mag))
			mag.generate_handful(entry["ammo"], entry["caliber"], entry["rounds"], entry["capacity"])
		else
			mag.current_rounds = entry["rounds"]
			if(entry["ammo"])
				mag.default_ammo = entry["ammo"]
	if(istype(item, /obj/item/cell))
		var/obj/item/cell/cell = item
		cell.charge = entry["charge"]
	var/list/chemicals = entry["chemicals"]
	if(islist(chemicals) && item.reagents)
		item.reagents.clear_reagents()
		for(var/chemical in chemicals)
			item.reagents.add_reagent(chemical, chemicals[chemical], no_react = TRUE)
	item.update_icon()
	if(entry["salvage"] && loot_values[product])
		mark_salvage(item)
	return item

/datum/game_mode/extraction/proc/restore_contents(obj/item/item, list/entry, depth)
	var/list/restored = list()
	var/list/defaults = list()
	for(var/obj/item/part in item)
		defaults += part
	var/datum/component/attachment_handler/handler = item.GetComponent(/datum/component/attachment_handler)
	for(var/list/saved AS in entry["children"])
		//reuse built-in parts (e.g. NVG batteries) so their owner references remain valid.
		var/obj/item/existing
		if(!item.storage_datum && !saved["slot"])
			for(var/obj/item/part AS in defaults)
				if(part.type == saved["type"])
					existing = part
					defaults -= part
					break
		var/obj/item/child = restore_equipment(saved, existing, depth + 1)
		if(!child)
			return FALSE
		restored += child
		if(saved["slot"])
			handler?.handle_attachment(child, null, TRUE)
			if(!handler || QDELETED(child) || handler.slots[saved["slot"]] != child)
				qdel(child)
				return FALSE
		else if(item.storage_datum)
			item.storage_datum.handle_item_insertion(child, TRUE)
			if(child.loc != item)
				qdel(child)
				return FALSE
		else if(!existing)
			child.forceMove(item)
	for(var/obj/item/extra AS in defaults)
		qdel(extra)
	if(isgun(item))
		var/obj/item/weapon/gun/gun = item
		gun.chamber_items = list()
		for(var/idx in entry["chambers"])
			gun.chamber_items.Add(idx ? restored[idx] : null)
		gun.current_chamber_position = entry["position"]
		gun.ammo_datum_type = entry["ammo"]
		if(entry["loaded"])
			gun.in_chamber = restored[entry["loaded"]]
		else if(entry["projectile"])
			var/datum/ammo/ammo = GLOB.ammo_list[entry["projectile"]]
			if(!ammo)
				return FALSE
			var/shot_type = (ammo.ammo_behavior_flags & AMMO_HITSCAN) ? /atom/movable/projectile/hitscan : /atom/movable/projectile
			var/atom/movable/projectile/shot = new shot_type(null, ammo.hitscan_effect_icon)
			shot.generate_bullet(ammo)
			gun.in_chamber = shot
		gun.update_ammo_count()
	return TRUE

/obj/structure/raid_trader/ui_state(mob/user)
	return GLOB.human_adjacent_state

/// Whether user is a raider who can deal with this character aboard the Petrel.
/obj/structure/proc/can_use_raid_npc(mob/living/user)
	return istype(SSticker.mode, /datum/game_mode/extraction) && !SSticker.mode.round_finished && ishuman(user) && user.ckey && istype(user.job, /datum/job/raider) && !user.incapacitated() && !user.buckled && isturf(user.loc) && user.Adjacent(src) && is_mainship_level(user.z)

/obj/structure/raid_trader/ui_interact(mob/user, datum/tgui/ui)
	if(!can_use_raid_npc(user))
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "RaidTrader", "Petrel | Quartermaster")
		ui.open()

/obj/structure/raid_trader/ui_data(mob/living/user)
	if(!can_use_raid_npc(user))
		return list()
	var/datum/game_mode/extraction/raid = SSticker.mode
	var/datum/extraction_account/account = raid.get_account(user.ckey)
	var/obj/item/offered = user.get_inactive_held_item()
	var/obj/item/target = account.recovery
	var/list/products = list()
	for(var/obj/item/product AS in raid.stock)
		var/tier = raid.product_tier(product)
		var/label = raid.product_labels[product] || initial(product.name)
		products += list(list("name" = label, "price" = raid.stock[product], "tier" = tier, "index" = length(products) + 1))
	var/list/items = list()
	for(var/list/entry AS in account.stash)
		var/obj/item/product = entry["type"]
		if(!ispath(product, /obj/item))
			items += list(list("name" = "Unavailable equipment"))
			continue
		items += list(list("name" = entry["name"] || raid.product_labels[product] || initial(product.name), "salvage" = entry["salvage"], "empty" = entry["empty"], "rounds" = entry["rounds"]))
	return list(
		"credits" = account.credits,
		"rep" = account.reputation,
		"crew" = user.job.comm_title,
		"squad" = raid.squad_data(user),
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
		"combat" = raid.combat_objective(account),
		"kills" = account.kills,
		"goal" = account.kill_goal,
		"bounty" = raid.combat_rewards[account.combat],
		"reward" = raid.loot_values[target] + 50,
		"canDeliver" = offered?.type == target && !!raid.salvage[offered],
	)

/obj/structure/raid_trader/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	var/mob/living/user = ui.user
	if(. || !can_use_raid_npc(user))
		return
	var/datum/game_mode/extraction/raid = SSticker.mode
	var/datum/extraction_account/account = raid.get_account(user.ckey)
	var/obj/item/offered = user.get_inactive_held_item()
	var/index = params["index"]
	if(action in list("sell", "deliver", "deposit"))
		if(!offered || REF(offered) != params["ref"])
			return FALSE
	switch(action)
		if("claim")
			return raid.claim_combat(account)
		if("invite")
			INVOKE_ASYNC(raid, TYPE_PROC_REF(/datum/game_mode/extraction, invite), user, locate(params["ref"]) in GLOB.human_mob_list)
			return TRUE
		if("leave")
			account.squad?.remove(user.ckey)
			return TRUE
		if("deploy")
			if(account.squad)
				account.squad.toggle_ready(user.ckey)
				return TRUE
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
