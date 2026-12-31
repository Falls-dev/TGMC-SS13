/// Inventory screen that replaces the worn item HUD in Extraction.
GLOBAL_DATUM_INIT(raid_inventory, /datum/raid_inventory, new)

/datum/raid_inventory
	/// Interface slot key to equipment slot.
	var/list/slots = list(
		"head" = SLOT_HEAD,
		"mask" = SLOT_WEAR_MASK,
		"ears" = SLOT_EARS,
		"eyes" = SLOT_GLASSES,
		"id" = SLOT_WEAR_ID,
		"suit" = SLOT_WEAR_SUIT,
		"uniform" = SLOT_W_UNIFORM,
		"gloves" = SLOT_GLOVES,
		"shoes" = SLOT_SHOES,
		"s_store" = SLOT_S_STORE,
		"belt" = SLOT_BELT,
		"l_store" = SLOT_L_STORE,
		"r_store" = SLOT_R_STORE,
		"back" = SLOT_BACK,
		"l_hand" = SLOT_L_HAND,
		"r_hand" = SLOT_R_HAND,
	)

/mob/living/carbon/human
	/// Worn items that raid_doll was drawn with.
	var/raid_doll_key
	/// Base64 picture of the character in the raid inventory.
	var/raid_doll

/client/verb/raid_inventory()
	set name = "Raid-Inventory"
	set hidden = TRUE

	if(mob?.hud_used?.gear_shown == FALSE)
		GLOB.raid_inventory.toggle(mob)
	else
		winset(src, null, "command=[SSinput.macro_set["Tab"]]")

/// Makes Tab open the raid inventory instead of moving focus to the input bar.
/client/proc/set_raid_macro()
	if(isextractiongamemode(SSticker.mode))
		winset(src, "default-[REF("Tab")]", "command=Raid-Inventory")

/datum/raid_inventory/proc/toggle(mob/user)
	var/datum/tgui/ui = SStgui.get_open_ui(user, src)
	if(ui)
		ui.close()
	else
		ui_interact(user)

/datum/raid_inventory/ui_state(mob/user)
	return GLOB.not_incapacitated_state

/datum/raid_inventory/ui_status(mob/user, datum/ui_state/state)
	if(!ishuman(user))
		return UI_CLOSE
	return ..()

/datum/raid_inventory/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		var/client/player = user.client
		if(!player)
			return
		SStgui.close_user_uis(user, GLOB.raid_map) //both use the same browser
		ui = new(user, src, "RaidInventory", "Инвентарь")
		ui.open(player.raid_window())

/datum/raid_inventory/ui_close(mob/user)
	. = ..()
	user?.active_storage?.close(user)
	var/mob/living/carbon/human/looter = user
	if(istype(looter))
		looter.raid_corpse = null

/// Worn containers, storage datum to the worn item it belongs to.
/datum/raid_inventory/proc/worn_storages(mob/living/carbon/human/user)
	. = list()
	for(var/key in slots)
		var/obj/item/worn = user.get_item_by_slot(slots[key])
		if(!worn || worn == user.l_hand || worn == user.r_hand)
			continue
		if(worn.storage_datum)
			.[worn.storage_datum] = worn
		else if(isclothing(worn))
			var/obj/item/clothing/clothes = worn
			for(var/slot in clothes.attachments_by_slot)
				var/obj/item/module = clothes.attachments_by_slot[slot]
				if(module?.storage_datum)
					.[module.storage_datum] = worn
	var/obj/item/storage/raid_secure/secure = locate() in user
	if(secure)
		.[secure.storage_datum] = secure

/// Whether contents are listed. Containers with their own rules for opening must be opened first.
/datum/raid_inventory/proc/is_open(datum/storage/storage, mob/user)
	if(user.active_storage == storage)
		return TRUE
	if(corpse_of(storage, user))
		return !istype(storage, /datum/storage/lockbox) && !istype(storage.parent, /obj/item/storage/secure)
	var/static/list/opened_by_hand = typecacheof(list(
		/datum/storage/backpack/duffelbag,
		/datum/storage/backpack/dispenser,
		/datum/storage/reagent_tank,
		/datum/storage/lockbox,
		/datum/storage/box/visual,
		/datum/storage/ai2,
	))
	return !opened_by_hand[storage.type] && !istype(storage.parent, /obj/item/storage/secure)

/// Items of a lootable container or a body's bag that are not identified yet.
/datum/raid_inventory/proc/unseen_items(datum/storage/storage, mob/user)
	var/obj/structure/raid_container/container = storage.parent
	if(istype(container))
		return container.unseen
	var/list/hidden = corpse_of(storage, user)?.raid_unseen
	if(!length(hidden))
		return
	. = list()
	for(var/obj/item/item in storage.parent)
		if(REF(item) in hidden)
			. += item

/// Loose items within reach.
/datum/raid_inventory/proc/ground_items(mob/living/carbon/human/user)
	. = list()
	for(var/obj/item/item in view(1, user))
		if(!isturf(item.loc) || item.anchored || !item.mouse_opacity || item.invisibility > user.see_invisible || !user.CanReach(item))
			continue
		. += item
		if(length(.) >= 60) // shortcut: shows 60 items at most, add paging if piles get bigger
			return

/// Finds an item by the reference a client sent, only among those the client can see and reach.
/datum/raid_inventory/proc/find_item(mob/living/carbon/human/user, ref)
	var/obj/item/item = locate(ref)
	if(!istype(item))
		return
	var/mob/living/carbon/human/corpse = looted_corpse(user)
	if(item.loc == user || (corpse && item.loc == corpse))
		var/mob/living/carbon/human/wearer = item.loc
		for(var/key in slots)
			if(wearer.get_item_by_slot(slots[key]) == item)
				return item
		return
	if(isturf(item.loc))
		return (item in ground_items(user)) ? item : null
	var/datum/storage/storage = item.loc?.storage_datum
	if(!storage || !(item.item_flags & IN_STORAGE) || !is_open(storage, user) || (item in unseen_items(storage, user)))
		return
	if((storage in worn_storages(user)) || (storage == user.active_storage && user.CanReach(storage.parent)) || (corpse && (storage in body_storages(corpse))))
		return item

/// Moves an item to a slot key, a container reference or "ground".
/datum/raid_inventory/proc/move_item(mob/living/carbon/human/user, ref, destination)
	var/obj/item/item = find_item(user, ref)
	if(!item || user.incapacitated() || user.restrained() || user.next_move > world.time)
		return
	var/slot = slots[destination]
	var/datum/storage/target
	if(slot || destination != "ground")
		var/obj/item/occupant = slot && user.get_item_by_slot(slot)
		if(slot && !occupant)
			if(user.lying_angle && (slot == SLOT_L_HAND || slot == SLOT_R_HAND))
				return
			if(!item.mob_can_equip(user, slot))
				to_chat(user, span_warning("[item] сюда не надеть."))
				return
		else
			var/list/storages = worn_storages(user)
			if(user.active_storage && user.CanReach(user.active_storage.parent))
				storages[user.active_storage] = user.active_storage.parent
			for(var/datum/storage/storage AS in storages)
				if(occupant ? storages[storage] == occupant : REF(storage) == destination)
					target = storage
					break
			if(!target || item.loc == target.parent || !target.can_be_inserted(item, user))
				return
			for(var/atom/holder = target.parent, holder && !isturf(holder), holder = holder.loc)
				if(holder == item)
					return
	else if(isturf(item.loc))
		return

	var/mob/living/carbon/human/victim = looted_corpse(user)
	if(victim && (item.loc == victim || (item.loc.storage_datum in body_storages(victim))) && !strip_item(user, victim, item))
		return

	if(slot && !target && slot != SLOT_L_HAND && slot != SLOT_R_HAND && item.equip_delay_self)
		if(!do_after(user, item.equip_delay_self, NONE, item, BUSY_ICON_FRIENDLY) || find_item(user, ref) != item || !item.mob_can_equip(user, slot))
			return

	if(item.item_flags & IN_STORAGE)
		if(!item.loc.storage_datum.remove_from_storage(item, user.loc, user) || item.loc != user.loc)
			return
	else if(ishuman(item.loc) && item.loc != user)
		var/mob/living/carbon/human/corpse = item.loc
		if(!corpse.dropItemToGround(item))
			to_chat(user, span_warning("[item] не снять."))
			return
	if(item.loc == user)
		if(destination == "ground")
			user.dropItemToGround(item)
			return
		if(!user.temporarilyRemoveItemFromInventory(item))
			return
	else if(destination != "ground")
		item.pickup(user)

	if(target)
		// The container may have filled up or left while the item was being taken out.
		if(target.can_be_inserted(item, user) && user.CanReach(target.parent) && target.handle_item_insertion(item, FALSE, user))
			return
	else
		switch(slot)
			if(null)
				return
			if(SLOT_L_HAND)
				if(user.put_in_l_hand(item))
					return
			if(SLOT_R_HAND)
				if(user.put_in_r_hand(item))
					return
			else
				if(user.equip_to_slot_if_possible(item, slot))
					return
	if(!QDELETED(item) && (item.loc == user || item.loc == user.loc))
		user.put_in_hands(item)

/// Clicks an item as if it was on the HUD.
/datum/raid_inventory/proc/click_item(mob/living/carbon/human/user, ref, list/params)
	var/obj/item/item = find_item(user, ref)
	if(!item)
		return
	if(!params["shift"] && (item.loc == looted_corpse(user) || (item.loc.storage_datum && corpse_of(item.loc.storage_datum, user))))
		take_from_corpse(user, item)
		return
	var/list/modifiers = list()
	for(var/modifier in list("shift", "ctrl", "alt", "right"))
		if(params[modifier])
			modifiers[modifier] = "1"
	if(!modifiers["right"])
		modifiers["left"] = "1"
	else if(item.storage_datum)
		modifiers["alt"] = "1" //opens a container that lies inside another one
	user.ClickOn(item, null, list2params(modifiers))

/datum/raid_inventory/proc/click_slot(mob/living/carbon/human/user, key)
	var/slot = slots[key]
	if(!slot || user.get_item_by_slot(slot) || user.next_move > world.time || user.incapacitated(TRUE))
		return
	if(slot == SLOT_L_HAND || slot == SLOT_R_HAND)
		user.activate_hand(key == "l_hand" ? "l" : "r")
	else
		user.attack_ui(slot)

/// Base64 icon of an item, drawn once per look.
/datum/raid_inventory/proc/item_icon(obj/item/item)
	var/static/list/icons = list()
	var/plain = isfile(item.icon) && length("[item.icon]") && !length(item.overlays) && !length(item.underlays) && !item.color
	var/key = plain ? "[item.icon]:[item.icon_state]" : item.appearance
	. = icons[key]
	if(!.)
		if(length(icons) >= 2000)
			icons.Cut()
		. = icon2base64(plain ? icon(item.icon, item.icon_state, SOUTH, 1) : icon(getFlatIcon(item), "", SOUTH, 1))
		icons[key] = .

/datum/raid_inventory/proc/item_data(obj/item/item)
	var/count
	if(istype(item, /obj/item/stack))
		var/obj/item/stack/stack = item
		count = stack.amount
	else if(istype(item, /obj/item/ammo_magazine))
		var/obj/item/ammo_magazine/magazine = item
		count = magazine.current_rounds
	return list(
		"ref" = REF(item),
		"name" = item.name,
		"icon" = item_icon(item),
		"size" = item.w_class,
		"count" = count,
	)

/datum/raid_inventory/proc/storage_data(datum/storage/storage, mob/user)
	var/open = is_open(storage, user)
	var/list/items = list()
	var/used = 0
	var/list/unseen = unseen_items(storage, user)
	if(open)
		for(var/obj/item/item in storage.parent)
			if(!(item in unseen))
				items += list(item_data(item))
			used += storage.storage_slots ? 1 : item.w_class
	return list(
		"ref" = REF(storage),
		"name" = storage.parent.name,
		"open" = open,
		"slotted" = !!storage.storage_slots,
		"used" = used,
		"capacity" = storage.storage_slots || storage.max_storage_space,
		"items" = items,
		"unseen" = length(unseen),
	)

/datum/raid_inventory/proc/draw_doll(mob/living/carbon/human/user)
	var/list/worn = list()
	for(var/key in slots)
		var/obj/item/item = user.get_item_by_slot(slots[key])
		worn += item ? "[REF(item)][item.icon_state]" : "-"
	var/key = worn.Join()
	if(user.raid_doll_key != key)
		var/mutable_appearance/body = new(user.appearance)
		body.dir = SOUTH
		body.transform = matrix() //upright, also when dead
		for(var/image/overlay AS in body.overlays)
			if(overlay.icon == 'icons/mob/OnFire.dmi')
				body.overlays -= overlay
		user.raid_doll = icon2base64(icon(getFlatIcon(body), "", SOUTH, 1)) //the browser shows all frames of an animation side by side
		user.raid_doll_key = key
	return user.raid_doll

/// Everything a mob wears, as seen by user.
/datum/raid_inventory/proc/gear_data(mob/living/carbon/human/wearer, mob/user)
	var/list/slot_items = list()
	for(var/key in slots)
		var/obj/item/item = wearer.get_item_by_slot(slots[key])
		if(item)
			slot_items[key] = item_data(item)
	var/list/storages = worn_storages(wearer)
	var/list/containers = list()
	for(var/datum/storage/storage AS in storages)
		for(var/key in slots)
			if(wearer.get_item_by_slot(slots[key]) == storages[storage])
				containers[key] = storage_data(storage, user)
	return list(
		"name" = wearer.real_name,
		"doll" = draw_doll(wearer),
		"slots" = slot_items,
		"containers" = containers,
	)

/datum/raid_inventory/ui_data(mob/living/carbon/human/user)
	. = gear_data(user, user)
	var/list/containers = .["containers"]
	var/obj/item/storage/raid_secure/secure = locate() in user
	if(secure)
		containers["secure"] = storage_data(secure.storage_datum, user)
	var/list/ground = list()
	for(var/obj/item/item AS in ground_items(user))
		ground += list(item_data(item))
	var/list/keys = quick_keys(user.client)
	var/list/quick = list()
	for(var/i in 1 to length(keys))
		var/obj/item/item = quick_item(user, i)
		quick += list(list("key" = keys[i], "item" = item && item_data(item)))
	.["quick"] = quick
	.["active_hand"] = user.hand ? "l_hand" : "r_hand"
	.["loot"] = (user.active_storage && !(user.active_storage in worn_storages(user)) && user.CanReach(user.active_storage.parent)) ? storage_data(user.active_storage, user) : null
	.["corpse"] = corpse_data(user)
	.["ground"] = ground

/datum/raid_inventory/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(. || !ishuman(ui.user))
		return
	switch(action)
		if("close")
			ui.close()
		if("close_loot")
			ui.user.active_storage?.close(ui.user)
			return TRUE
		if("close_corpse")
			var/mob/living/carbon/human/looter = ui.user
			looter.raid_corpse = null
			return TRUE
		if("bind")
			bind_quick_slot(ui.user, params["ref"], params["slot"])
			return TRUE
		if("move", "click", "slot")
			INVOKE_ASYNC(src, PROC_REF(handle_input), ui.user, action, params)

/// Runs an input that may wait for a progress bar and shows its result.
/datum/raid_inventory/proc/handle_input(mob/living/carbon/human/user, action, list/params)
	switch(action)
		if("move")
			move_item(user, params["ref"], params["to"])
		if("click")
			click_item(user, params["ref"], params)
		if("slot")
			click_slot(user, params["slot"])
	SStgui.try_update_ui(user, src)
