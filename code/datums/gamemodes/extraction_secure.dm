/// Secure container: carried outside of the equipment slots, its contents survive death.
/datum/extraction_account
	var/obj/item/storage/raid_secure/secure
	/// Snapshots of the contents, see stash_entry().
	var/list/secure_items = list()

/obj/item/storage/raid_secure
	name = "\proper защищённый контейнер"
	desc = "Его содержимое остаётся у вас даже после смерти."
	icon = 'icons/obj/items/storage/briefcase.dmi'
	icon_state = "lockbox"
	w_class = WEIGHT_CLASS_BULKY
	resistance_flags = RESIST_ALL
	storage_type = /datum/storage/raid_secure
	var/datum/extraction_account/account
	var/mob/living/carbon/human/owner
	var/datum/game_mode/extraction/raid

/datum/storage/raid_secure
	storage_slots = 4

/datum/storage/raid_secure/New(atom/parent)
	. = ..()
	// Containers would bypass the limit, and quest items are never saved.
	set_holdable(cant_hold_list = list(/obj/item/storage, /obj/item/raid_quest))

/obj/item/storage/raid_secure/Destroy()
	if(account?.secure == src)
		account.secure = null //the last snapshot is restored on the next spawn
	account = null
	owner = null
	raid = null
	return ..()

/obj/item/storage/raid_secure/Entered(atom/movable/arrived, atom/old_loc)
	. = ..()
	contents_changed()

/obj/item/storage/raid_secure/Exited(atom/movable/gone, direction)
	. = ..()
	contents_changed()

/obj/item/storage/raid_secure/proc/contents_changed()
	if(!QDELING(src) && account)
		addtimer(CALLBACK(account, TYPE_PROC_REF(/datum/extraction_account, save_account)), 1 SECONDS, TIMER_UNIQUE)

/obj/item/storage/raid_secure/proc/snapshot()
	. = list()
	for(var/obj/item/item in src)
		var/list/entry = raid.stash_entry(item)
		if(entry)
			. += list(entry)

/// Moves the container to a new body. It has only one owner at a time.
/obj/item/storage/raid_secure/proc/attach(mob/living/carbon/human/new_owner)
	if(owner)
		UnregisterSignal(owner, list(COMSIG_MOB_DEATH, COMSIG_QDELETING, COMSIG_MOB_REVIVE))
	owner = new_owner
	forceMove(owner)
	RegisterSignal(owner, COMSIG_MOB_DEATH, PROC_REF(leave_body))
	RegisterSignal(owner, COMSIG_QDELETING, PROC_REF(forget_body))
	RegisterSignal(owner, COMSIG_MOB_REVIVE, PROC_REF(return_to_body))

/obj/item/storage/raid_secure/proc/leave_body(mob/source)
	SIGNAL_HANDLER
	storage_datum.close(source)
	moveToNullspace()

/obj/item/storage/raid_secure/proc/forget_body(mob/source)
	SIGNAL_HANDLER
	leave_body(source)
	owner = null

/obj/item/storage/raid_secure/proc/return_to_body(mob/source)
	SIGNAL_HANDLER
	forceMove(source)

/datum/game_mode/extraction/proc/give_secure(mob/living/carbon/human/raider, datum/extraction_account/account)
	if(!account.secure)
		var/obj/item/storage/raid_secure/secure = new
		for(var/list/entry AS in account.secure_items)
			var/obj/item/item = restore_equipment(entry)
			if(item)
				secure.storage_datum.handle_item_insertion(item, TRUE)
			else
				account.stash += list(entry) //keep what cannot be restored now
		secure.account = account
		secure.raid = src
		account.secure = secure
	account.secure.attach(raider)
