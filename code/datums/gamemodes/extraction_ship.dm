/area/mainship/petrel
	name = "Petrel ready room"
	requires_power = FALSE
	static_lighting = FALSE
	base_lighting_alpha = 255

/area/mainship/petrel/Entered(atom/movable/arrived, atom/old_loc)
	. = ..()
	var/datum/game_mode/extraction/raid = SSticker.mode
	if(istype(raid) && ishuman(arrived))
		raid.protect_raider(arrived)

/obj/effect/landmark/start/job/kestrel
	job = /datum/job/raider

/obj/effect/landmark/start/job/jackal
	job = /datum/job/raider/jackal

/datum/job/raider
	title = "Kestrel Raider"
	comm_title = "Kestrel"
	faction = FACTION_TERRAGOV
	paygrade = "E1"
	job_category = JOB_CAT_CIVILIAN
	job_flags = JOB_FLAG_ROUNDSTARTJOINABLE|JOB_FLAG_LATEJOINABLE|JOB_FLAG_OVERRIDELATEJOINSPAWN|JOB_FLAG_NOHEADSET
	outfit = /datum/outfit/job/raider
	skills_type = /datum/skills/combat_engineer
	supervisors = "the Kestrel crew"
	selection_color = "#86cafa"
	job_desc = "Kestrel engineer. Recover salvage and compete with Jackal in the colonies."
	html_description = "Extraction only. Repair and breach with engineering skills. Your crew scores for selling recovered salvage."

/datum/job/raider/jackal
	title = "Jackal Raider"
	comm_title = "Jackal"
	faction = FACTION_ICC
	paygrade = "ICCH"
	outfit = /datum/outfit/job/raider/jackal
	skills_type = /datum/skills/combat_medic
	supervisors = "the Jackal crew"
	selection_color = "#ffad80"
	job_desc = "Jackal medic. Recover salvage and compete with Kestrel in the colonies."
	html_description = "Extraction only. Treat injuries with medical skills. Your crew scores for selling recovered salvage."

/datum/outfit/job/raider
	name = "Kestrel Raider"
	jobtype = /datum/job/raider
	id = /obj/item/card/id/dogtag/raider
	w_uniform = /obj/item/clothing/under/marine
	shoes = /obj/item/clothing/shoes/marine
	back = /obj/item/storage/backpack/satchel

/datum/outfit/job/raider/jackal
	name = "Jackal Raider"
	jobtype = /datum/job/raider/jackal
	w_uniform = /obj/item/clothing/under/icc
	shoes = /obj/item/clothing/shoes/marine/icc

/datum/job/raider/special_check_latejoin(client/player)
	var/datum/game_mode/extraction/raid = SSticker.mode
	return istype(raid) && (!raid.crews[player.ckey] || raid.crews[player.ckey] == faction)

/datum/job/raider/after_spawn(mob/living/raider, mob/player, latejoin = FALSE)
	. = ..()
	var/datum/game_mode/extraction/raid = SSticker.mode
	if(!istype(raid))
		return
	raid.crews[player.ckey] = faction
	if(player.ckey)
		raid.give_secure(raider, raid.get_account(player.ckey))
		INVOKE_ASYNC(raid, TYPE_PROC_REF(/datum/game_mode/extraction, offer_starter_kit), raider, player.ckey)
	raid.protect_raider(raider)
	raid.track_contract_target(raider, player.ckey)
	raid.register_tag(raider, player.ckey)
	to_chat(player, span_boldnotice("You belong to [comm_title]. The Petrel is neutral ground. On the ground, fight the rival crew and patrols. Recover an enemy's dog tag after their first death for 50 credits and crew points. Click the traders with an empty hand: each sells their own goods and gives their own quests. The quartermaster hologram also keeps your stash and handles deployment."))

/obj/item/card/id/dogtag/raider
	marine_points = list()
	var/owner_key
	var/fallen_crew

/datum/game_mode/extraction
	var/list/fallen = list()

/datum/game_mode/extraction/proc/register_tag(mob/living/carbon/human/raider, player_key)
	var/obj/item/card/id/dogtag/raider/tag = raider.wear_id
	if(!istype(tag) || !player_key)
		return
	tag.owner_key = player_key

//one bounty per opponent per round. Swapping tags cannot manufacture more.
/datum/game_mode/extraction/proc/mark_tag(mob/living/carbon/human/raider)
	var/obj/item/card/id/dogtag/raider/tag = raider.wear_id
	if(!istype(tag) || !is_ground_level(raider.z) || !raider.ckey || tag.owner_key != raider.ckey || fallen[raider.ckey])
		return
	fallen[raider.ckey] = TRUE
	tag.fallen_crew = raider.faction
	tag.desc += " A rival crew can redeem this tag for 50 credits."

/datum/game_mode/extraction/proc/offer_price(mob/living/user, obj/item/offered)
	if(istype(offered, /obj/item/card/id/dogtag/raider))
		var/obj/item/card/id/dogtag/raider/tag = offered
		return tag.fallen_crew && tag.fallen_crew != user.faction ? 50 : 0
	return offered ? salvage[offered] : 0

//remove only the immunity granted by the ship, including on nonstandard z-transfers.
/datum/game_mode/extraction/proc/protect_raider(mob/living/raider)
	if(raider.status_flags & GODMODE)
		return
	raider.status_flags |= GODMODE
	RegisterSignal(raider, COMSIG_MOVABLE_Z_CHANGED, PROC_REF(leave_ship))
	RegisterSignal(raider, COMSIG_MOB_PRE_DEATH, PROC_REF(prevent_ship_death))
	RegisterSignal(raider, COMSIG_MOB_CLICKON, PROC_REF(prevent_ship_attack))

/datum/game_mode/extraction/proc/prevent_ship_death(mob/living/raider)
	SIGNAL_HANDLER
	if(istype(get_area(raider), /area/mainship/petrel))
		return COMPONENT_CANCEL_DEATH

/datum/game_mode/extraction/proc/prevent_ship_attack(mob/living/raider, atom/target)
	SIGNAL_HANDLER
	if(target != raider && isliving(target) && istype(get_area(raider), /area/mainship/petrel))
		return COMSIG_MOB_CLICK_CANCELED

/datum/game_mode/extraction/proc/leave_ship(mob/living/raider, old_z, new_z)
	SIGNAL_HANDLER
	if(new_z && is_mainship_level(new_z))
		return
	raider.status_flags &= ~GODMODE
	UnregisterSignal(raider, list(COMSIG_MOVABLE_Z_CHANGED, COMSIG_MOB_PRE_DEATH, COMSIG_MOB_CLICKON))

/obj/structure/raid_outfitter
	name = "Petrel clothing dispenser"
	desc = "Free replacement clothing for both crews. No weapons or armor."
	icon = 'icons/obj/machines/vending.dmi'
	icon_state = "clothes"
	anchored = TRUE
	density = TRUE
	resistance_flags = RESIST_ALL
	var/static/list/clothes = list(
		"Marine fatigues" = /obj/item/clothing/under/marine,
		"Colonial fatigues" = /obj/item/clothing/under/icc,
		"Boots" = /obj/item/clothing/shoes/marine,
		"Black gloves" = /obj/item/clothing/gloves/marine/black,
		"Cap" = /obj/item/clothing/head/tgmccap,
	)

/obj/structure/raid_outfitter/interact(mob/living/user)
	if(!istype(user.job, /datum/job/raider))
		return
	var/choice = tgui_input_list(user, "Choose replacement clothing", name, clothes)
	if(!choice || !can_interact(user) || !clothes[choice])
		return
	var/product = clothes[choice]
	user.put_in_hands(new product(get_turf(user)))
