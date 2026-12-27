/// Melee boss of the raid. The species makes him tough, everything else is his gear.
/datum/species/human/raid_bruiser
	name = "Raid Bruiser"
	joinable_roundstart = FALSE
	species_flags = HAS_SKIN_TONE|HAS_LIPS|HAS_UNDERWEAR|NO_PAIN|NO_STAMINA|PARALYSE_RESISTANT
	brute_mod = 0.2
	burn_mod = 0.2
	slowdown = -0.3
	inherent_traits = list(TRAIT_STUNIMMUNE, TRAIT_STAGGERIMMUNE, TRAIT_SLOWDOWNIMMUNE, TRAIT_PAIN_IMMUNE, TRAIT_CRIT_IS_DEATH)

/datum/job/som/ert/raid_bruiser
	title = "Raid Bruiser"
	paygrade = ""
	outfit = /datum/outfit/job/raid_bruiser

/datum/outfit/job/raid_bruiser
	name = "Raid bruiser"
	jobtype = /datum/job/som/ert/raid_bruiser
	id = /obj/item/card/id/dogtag/som
	w_uniform = /obj/item/clothing/under/overalls
	wear_suit = /obj/item/clothing/suit/armor/vest
	shoes = /obj/item/clothing/shoes/marine/som
	gloves = /obj/item/clothing/gloves/marine/black
	head = /obj/item/clothing/head/welding/advanced/tagilla
	back = /obj/item/storage/backpack/satchel
	r_hand = /obj/item/weapon/twohanded/sledgehammer

/// Never retreats or heals, only closes in.
/datum/ai_behavior/human/raid_patrol/bruiser
	sidestep_prob = 0
	target_distance = 12
	minimum_health = 0
	human_ai_behavior_flags = HUMAN_AI_USE_WEAPONS|HUMAN_AI_AVOID_HAZARDS
	new_move_chat = list("Где вы, крысы?", "Я вас слышу.", "Пора работать.")
	new_target_chat = list("Убью!", "Иди сюда!", "Кувалдой тебя!", "Сейчас сварю!", "Стоять!")

/datum/game_mode/extraction/proc/spawn_bruiser(turf/site)
	var/list/squad = spawn_npc_squad(site, list(/datum/job/som/ert/raid_bruiser), /datum/ai_behavior/human/raid_patrol/bruiser)
	var/mob/living/carbon/human/bruiser = squad[1]
	bruiser.set_species("Raid Bruiser")
	bruiser.fully_replace_character_name(bruiser.real_name, "Сварщик")
	patrols += bruiser
	track_contract_target(bruiser)
	mark_salvage(bruiser.head)
	mark_salvage(locate(/obj/item/weapon/twohanded/sledgehammer) in bruiser)
	for(var/i in 1 to 3)
		var/obj/item/loot = create_product(pick_product(list(/obj/item/attachable, /obj/item/clothing/glasses, /obj/item/reagent_containers), 3), site)
		mark_salvage(loot)
		bruiser.back.storage_datum.handle_item_insertion(loot, TRUE)
	return bruiser
