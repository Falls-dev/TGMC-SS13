/// Quick slots: items bound to keys in the raid inventory.
#define RAID_QUICK_SLOTS 7

/mob/living/carbon/human
	/// Weakrefs of items by quick slot, null until something is bound.
	var/list/quick_slots
	/// Where the item of every quick slot was taken from, as a destination for move_item().
	var/list/quick_origins

/mob/living/carbon/human/proc/on_quick_item_changed(obj/item/source)
	SIGNAL_HANDLER
	// Items pass through the floor while they change hands or containers, look once they arrived.
	addtimer(CALLBACK(GLOB.raid_inventory, TYPE_PROC_REF(/datum/raid_inventory, update_quick_slots), src), 1, TIMER_UNIQUE)

/datum/hud
	/// Quick slot buttons, only made in Extraction.
	var/list/quick_slots = list()

/atom/movable/screen/quick_slot
	name = "быстрый слот"
	icon_state = "template"
	alpha = 0
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	mouse_over_pointer = MOUSE_HAND_POINTER
	maptext_x = 3
	maptext_y = 20
	var/slot

/atom/movable/screen/quick_slot/Click()
	if(ishuman(usr))
		GLOB.raid_inventory.use_quick_slot(usr, slot)

/// Shows an item with its key, or hides the button.
/atom/movable/screen/quick_slot/proc/show_item(obj/item/item, key)
	cut_overlays()
	alpha = item ? 255 : 0
	mouse_opacity = item ? MOUSE_OPACITY_ICON : MOUSE_OPACITY_TRANSPARENT
	if(!item)
		return
	name = item.name
	maptext = MAPTEXT(key)
	var/mutable_appearance/look = new(item.appearance)
	look.plane = FLOAT_PLANE
	look.layer = FLOAT_LAYER
	look.pixel_x = 0
	look.pixel_y = 0
	add_overlay(look)

/// The item itself if user still carries it.
/datum/raid_inventory/proc/carried_item(mob/living/carbon/human/user, obj/item/item)
	if(QDELETED(item) || (item.loc != user && !(item.loc?.storage_datum in worn_storages(user))))
		return
	return item

/datum/raid_inventory/proc/quick_item(mob/living/carbon/human/user, slot)
	var/datum/weakref/bound = user.quick_slots?[slot]
	return carried_item(user, bound?.resolve())

/// Keys of the quick slots in the player's settings.
/datum/raid_inventory/proc/quick_keys(client/player)
	. = new /list(RAID_QUICK_SLOTS)
	var/static/list/slot_by_bind
	if(!slot_by_bind)
		slot_by_bind = list()
		for(var/i in 1 to RAID_QUICK_SLOTS)
			slot_by_bind["quick_slot_[i]"] = i
	for(var/key in player?.prefs.key_bindings)
		for(var/bind in player.prefs.key_bindings[key])
			var/slot = slot_by_bind[bind]
			if(slot)
				.[slot] ||= key

/// Binds an item, or frees the slot if it already holds this item.
/datum/raid_inventory/proc/bind_quick_slot(mob/living/carbon/human/user, ref, slot)
	if(!(slot in 1 to RAID_QUICK_SLOTS))
		return
	var/obj/item/item = ref && carried_item(user, find_item(user, ref))
	if(ref && !item)
		to_chat(user, span_warning("В быстрый слот можно назначить только вещь, которая у вас с собой."))
		return
	var/obj/item/old = quick_item(user, slot)
	clear_quick_slot(user, slot)
	if(item && item != old)
		user.quick_slots ||= new /list(RAID_QUICK_SLOTS)
		user.quick_origins ||= new /list(RAID_QUICK_SLOTS)
		for(var/i in 1 to RAID_QUICK_SLOTS)
			if(quick_item(user, i) == item)
				clear_quick_slot(user, i)
		user.quick_slots[slot] = WEAKREF(item)
		user.RegisterSignals(item, list(COMSIG_MOVABLE_MOVED, COMSIG_QDELETING), TYPE_PROC_REF(/mob/living/carbon/human, on_quick_item_changed))
	update_quick_slots(user)

/datum/raid_inventory/proc/clear_quick_slot(mob/living/carbon/human/user, slot)
	var/datum/weakref/bound = user.quick_slots?[slot]
	if(!bound)
		return
	user.quick_slots[slot] = null
	user.quick_origins[slot] = null
	var/obj/item/item = bound.resolve()
	if(item)
		user.UnregisterSignal(item, list(COMSIG_MOVABLE_MOVED, COMSIG_QDELETING))

/// Frees slots of items that are gone and redraws the buttons.
/datum/raid_inventory/proc/update_quick_slots(mob/living/carbon/human/user)
	if(QDELETED(user))
		return
	var/list/keys = quick_keys(user.client)
	var/shown = 0
	for(var/i in 1 to RAID_QUICK_SLOTS)
		var/obj/item/item = quick_item(user, i)
		if(!item)
			clear_quick_slot(user, i)
		if(i > length(user.hud_used?.quick_slots))
			continue
		var/atom/movable/screen/quick_slot/button = user.hud_used.quick_slots[i]
		button.show_item(item, keys[i])
		if(item)
			button.screen_loc = ui_quick_slot(shown++)

/// Returns FALSE if the slot is empty, so that its key keeps its usual function.
/datum/raid_inventory/proc/use_quick_slot(mob/living/carbon/human/user, slot)
	var/obj/item/item = quick_item(user, slot)
	if(!item)
		return FALSE
	if(!user.do_actions && !user.incapacitated() && !user.restrained() && user.next_move <= world.time)
		INVOKE_ASYNC(src, PROC_REF(use_quick_item), user, item, slot)
	return TRUE

/// Puts the held item back where its quick slot took it from, or anywhere else it fits.
/datum/raid_inventory/proc/return_quick_item(mob/living/carbon/human/user, obj/item/item, origin)
	if(origin)
		move_item(user, REF(item), origin)
	if(user.get_active_held_item() == item && !user.equip_to_appropriate_slot(item, FALSE))
		user.balloon_alert(user, "Некуда убрать")
		return
	if(!user.get_active_held_item() && user.get_inactive_held_item())
		user.swap_hand() //back to what was held before

/// Takes the item in hand, or puts it back if it is there. Medicine is used at once and put back.
/datum/raid_inventory/proc/use_quick_item(mob/living/carbon/human/user, obj/item/item, slot)
	var/obj/item/held = user.get_active_held_item()
	if(item == held)
		return_quick_item(user, item, user.quick_origins[slot])
		SStgui.try_update_ui(user, src)
		return
	if(item == user.get_inactive_held_item())
		user.swap_hand()
		return
	var/wielded = held && (held.item_flags & WIELDED)
	if(held)
		if(user.get_inactive_held_item() && !wielded)
			user.balloon_alert(user, "Руки заняты")
			return
		user.swap_hand() //also lets go of a two-handed grip
	var/origin
	if(item.loc == user)
		for(var/key in slots)
			if(user.get_item_by_slot(slots[key]) == item)
				origin = key
	else
		origin = REF(item.loc.storage_datum)
	move_item(user, REF(item), user.hand ? "l_hand" : "r_hand")
	var/taken = user.get_active_held_item() == item
	if(taken && !is_medicine(item))
		user.quick_origins[slot] = origin
		return
	if(taken)
		item.attack_self(user)
		if(user.next_move > world.time)
			sleep(user.next_move - world.time)
		if(!QDELETED(item) && user.get_active_held_item() == item)
			if(!istype(item, /obj/item/stack) && !item.reagents?.total_volume)
				for(var/i in 1 to RAID_QUICK_SLOTS)
					if(quick_item(user, i) == item)
						bind_quick_slot(user, null, i)
			move_item(user, REF(item), origin)
	if(held && !user.get_active_held_item() && user.get_inactive_held_item() == held)
		user.swap_hand()
		if(wielded)
			held.wield(user)
	update_quick_slots(user)
	SStgui.try_update_ui(user, src)

/datum/raid_inventory/proc/is_medicine(obj/item/item)
	return istype(item, /obj/item/stack/medical) || istype(item, /obj/item/reagent_containers/pill) || istype(item, /obj/item/reagent_containers/hypospray/autoinjector)

/// Uses the quick slot among these keybindings, if it has an item.
/client/proc/use_quick_slot(list/binds)
	var/mob/living/carbon/human/user = mob
	if(!ishuman(user) || !user.quick_slots)
		return FALSE
	for(var/i in 1 to RAID_QUICK_SLOTS)
		if(("quick_slot_[i]" in binds) && GLOB.raid_inventory.use_quick_slot(user, i))
			return TRUE
	return FALSE
