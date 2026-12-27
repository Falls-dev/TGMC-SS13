/// Барон: the scavs' chief on LV-624. Weaker than the bruiser, but shoots and never walks alone.
/datum/species/human/raid_bruiser/chief
	name = "Raid Chief"
	brute_mod = 0.35
	burn_mod = 0.35
	slowdown = 0

/datum/job/som/ert/raid_chief
	title = "Raid Chief"
	paygrade = ""
	outfit = /datum/outfit/job/raid_chief

/datum/outfit/job/raid_chief
	name = "Raid chief"
	jobtype = /datum/job/som/ert/raid_chief
	id = /obj/item/card/id/dogtag/som
	w_uniform = /obj/item/clothing/under/overalls
	wear_suit = /obj/item/clothing/suit/storage/marine/icc/guard
	shoes = /obj/item/clothing/shoes/marine/clf
	gloves = /obj/item/clothing/gloves/marine/black
	head = /obj/item/clothing/head/ushanka
	mask = /obj/item/clothing/mask/balaclava
	back = /obj/item/storage/backpack/satchel
	r_hand = /obj/item/weapon/gun/rifle/mpi_km/black
	backpack_contents = list(/obj/item/ammo_magazine/rifle/mpi_km = 3)

/datum/ai_behavior/human/raid_patrol/chief
	target_distance = 12
	minimum_health = 0.15
	new_move_chat = list("За мной, не растягиваться.", "Здесь всё моё.", "Глядите в оба.")
	new_target_chat = list("Кто пустил?!", "Мужики, вали его!", "За вход платят!", "С живого не слезем!")
	retreating_chat = list("Прикройте, черти!", "Ещё поквитаемся!")

/// His guards are scavs with better guns.
/datum/job/som/ert/raid_scav/guard
	title = "Raid Scav Guard"
	outfit = /datum/outfit/job/raid_scav/guard

/datum/outfit/job/raid_scav/guard
	name = "Raid scav guard"
	jobtype = /datum/job/som/ert/raid_scav/guard

/datum/outfit/job/raid_scav/guard/pre_equip(mob/living/carbon/human/H, visualsOnly = FALSE)
	. = ..()
	wear_suit = /obj/item/clothing/suit/armor/bulletproof
	mask = /obj/item/clothing/mask/balaclava
	var/static/list/guns = list(
		/obj/item/weapon/gun/smg/ppsh = /obj/item/ammo_magazine/smg/ppsh,
		/obj/item/weapon/gun/rifle/mpi_km = /obj/item/ammo_magazine/rifle/mpi_km,
	)
	r_hand = pick(guns)
	var/magazine = guns[r_hand]
	container_list["slot_in_back"] = list((magazine) = 3)

/datum/game_mode/extraction/proc/spawn_chief(turf/site)
	var/list/squad = spawn_npc_squad(site, list(/datum/job/som/ert/raid_chief), /datum/ai_behavior/human/raid_patrol/chief)
	var/mob/living/carbon/human/chief = squad[1]
	chief.set_species("Raid Chief")
	chief.gender = MALE
	chief.regenerate_icons()
	chief.fully_replace_character_name(chief.real_name, "Барон")
	patrols += chief
	track_contract_target(chief)
	mark_salvage(chief.wear_suit)
	mark_salvage(locate(/obj/item/weapon/gun/rifle/mpi_km/black) in chief)
	for(var/i in 1 to 3)
		var/obj/item/loot = create_product(pick_product(list(/obj/item/attachable, /obj/item/clothing/glasses, /obj/item/reagent_containers), 3), site)
		mark_salvage(loot)
		chief.back.storage_datum.handle_item_insertion(loot, TRUE)
	for(var/i in 1 to 3)
		var/mob/living/carbon/human/guard = spawn_scav(site, /datum/job/som/ert/raid_scav/guard)
		var/datum/component/ai_controller/controller = guard.GetComponent(/datum/component/ai_controller)
		controller.ai_behavior.set_escorted_atom(null, chief) //on his death they go their own ways
	return chief
