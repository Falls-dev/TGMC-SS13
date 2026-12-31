/// Looting other people, dead or alive, through the raid inventory.
/mob/living/carbon/human
	/// Weakref of the body this mob is searching.
	var/datum/weakref/raid_corpse
	/// Whether this mob is going through the bags of a body right now.
	var/raid_searching = FALSE
	/// References of items in the bags of this body that nobody has identified yet, null until it is searched.
	var/list/raid_unseen

/// Whether things are taken off a body at once. The conscious, and anyone alive on the ship, are stripped slowly.
/datum/raid_inventory/proc/is_helpless(mob/living/carbon/human/body)
	return body.stat == DEAD || (body.stat == UNCONSCIOUS && !(body.status_flags & GODMODE))

/// Containers of a body that others can search, the secure one is not among them.
/datum/raid_inventory/proc/body_storages(mob/living/carbon/human/body)
	. = worn_storages(body)
	for(var/datum/storage/raid_secure/secure in .)
		. -= secure

/// Waits until an item is stripped off a body, warns its owner. Returns whether it can be taken.
/datum/raid_inventory/proc/strip_item(mob/living/carbon/human/user, mob/living/carbon/human/body, obj/item/item)
	if(item.loc == body && !item.canStrip(user, body))
		return FALSE
	if(is_helpless(body))
		return TRUE
	if(LAZYACCESS(user.do_actions, body)) //one item at a time
		return FALSE
	body.visible_message(
		span_warning("[user] tries to remove [body]'s [item.name]."),
		span_userdanger("[user] tries to remove your [item.name]."),
		ignored_mob = user,
	)
	body.log_message("[key_name(body)] is being stripped of [item.name] by [key_name(user)]", LOG_ATTACK, color="red")
	user.log_message("[key_name(body)] is being stripped of [item.name] by [key_name(user)]", LOG_ATTACK, color="red", log_globally=FALSE)
	return do_after(user, item.strip_delay, NONE, body, BUSY_ICON_GENERIC) && find_item(user, REF(item)) == item

/// Opens a body in the raid inventory. Returns FALSE where the usual strip menu is used.
/datum/raid_inventory/proc/loot_corpse(mob/living/carbon/human/user, mob/living/carbon/human/corpse)
	if(!ishuman(user) || !ishuman(corpse) || user == corpse || user.hud_used?.gear_shown != FALSE)
		return FALSE
	if(user.incapacitated() || !user.CanReach(corpse))
		return TRUE
	user.active_storage?.close(user)
	user.raid_corpse = WEAKREF(corpse)
	if(!corpse.raid_unseen)
		corpse.raid_unseen = list()
		for(var/datum/storage/storage AS in body_storages(corpse))
			for(var/obj/item/item in storage.parent)
				corpse.raid_unseen += REF(item)
	INVOKE_ASYNC(src, TYPE_PROC_REF(/datum, ui_interact), user)
	if(!user.raid_searching)
		INVOKE_ASYNC(src, PROC_REF(search_corpse), user)
	return TRUE

/// The body a mob is searching, if it still can.
/datum/raid_inventory/proc/looted_corpse(mob/living/carbon/human/user)
	var/mob/living/carbon/human/corpse = user.raid_corpse?.resolve()
	if(corpse && user.CanReach(corpse))
		return corpse

/// The body other than the user that wears a container.
/datum/raid_inventory/proc/corpse_of(datum/storage/storage, mob/user)
	var/atom/holder = storage.parent
	while(holder && !ismob(holder))
		holder = holder.loc
	var/mob/living/carbon/human/corpse = holder
	if(ishuman(corpse) && corpse != user)
		return corpse

/// Identifies items in the bags one by one, follows the user from body to body.
/datum/raid_inventory/proc/search_corpse(mob/living/carbon/human/user)
	user.raid_searching = TRUE
	var/mob/living/carbon/human/corpse = looted_corpse(user)
	while(length(corpse?.raid_unseen))
		var/obj/item/item = locate(corpse.raid_unseen[1])
		if(!istype(item) || !(item.loc?.storage_datum in body_storages(corpse))) //left with its bag
			corpse.raid_unseen.Cut(1, 2)
			continue
		playsound(corpse, SFX_RUSTLE, 15, TRUE, 4)
		sleep(1 SECONDS)
		if(user.incapacitated())
			break
		if(looted_corpse(user) == corpse)
			corpse.raid_unseen -= REF(item)
			SStgui.try_update_ui(user, src)
		corpse = looted_corpse(user)
	user.raid_searching = FALSE

/// Takes an item off a body into a free hand.
/datum/raid_inventory/proc/take_from_corpse(mob/living/carbon/human/user, obj/item/item)
	var/list/hands = user.hand ? list("l_hand", "r_hand") : list("r_hand", "l_hand")
	for(var/hand in hands)
		if(!user.get_item_by_slot(slots[hand]))
			move_item(user, REF(item), hand)
			return
	user.balloon_alert(user, "Руки заняты")

/datum/raid_inventory/proc/corpse_data(mob/living/carbon/human/user)
	var/mob/living/carbon/human/corpse = looted_corpse(user)
	if(!corpse)
		return
	. = gear_data(corpse, user)
	var/datum/game_mode/extraction/raid = SSticker.mode
	var/datum/raid_report/report
	if(istype(raid))
		var/datum/extraction_account/account = raid.accounts[user.ckey]
		report = account?.report
	if(report)
		.["crew"] = report.describe(corpse)["crew"]
