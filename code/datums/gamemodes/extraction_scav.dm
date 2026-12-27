/// Дикие: colony locals gone feral. Badly armed loners with junk in their bags, at peace with the patrols and the boss.
/datum/job/som/ert/raid_scav
	title = "Raid Scav"
	paygrade = ""
	skills_type = /datum/skills/civilian/survivor
	outfit = /datum/outfit/job/raid_scav

/datum/outfit/job/raid_scav
	name = "Raid scav"
	jobtype = /datum/job/som/ert/raid_scav
	id = /obj/item/card/id/dogtag/som
	back = /obj/item/storage/backpack/satchel

/datum/outfit/job/raid_scav/pre_equip(mob/living/carbon/human/H, visualsOnly = FALSE)
	w_uniform = pick(/obj/item/clothing/under/colonist, /obj/item/clothing/under/overalls, /obj/item/clothing/under/rank/miner, /obj/item/clothing/under/color/grey)
	wear_suit = pick(null, /obj/item/clothing/suit/storage/hazardvest, /obj/item/clothing/suit/storage/snow_suit, /obj/item/clothing/suit/armor/vest)
	shoes = pick(/obj/item/clothing/shoes/black, /obj/item/clothing/shoes/marine/clf)
	head = pick(null, /obj/item/clothing/head/beanie, /obj/item/clothing/head/ushanka, /obj/item/clothing/head/hardhat, /obj/item/clothing/head/flatcap)
	mask = pick(null, /obj/item/clothing/mask/balaclava, /obj/item/clothing/mask/bandanna, /obj/item/clothing/mask/rebreather/scarf)
	r_hand = pick(
		35; /obj/item/weapon/gun/pistol/m1911,
		20; /obj/item/weapon/gun/shotgun/pump/bolt,
		15; /obj/item/weapon/gun/smg/uzi,
		15; /obj/item/weapon/baseballbat,
		15; /obj/item/weapon/twohanded/fireaxe,
	)
	var/static/list/ammo = list(
		/obj/item/weapon/gun/pistol/m1911 = /obj/item/ammo_magazine/pistol/m1911,
		/obj/item/weapon/gun/shotgun/pump/bolt = /obj/item/ammo_magazine/rifle/boltclip, //AI cannot load from boxes
		/obj/item/weapon/gun/smg/uzi = /obj/item/ammo_magazine/smg/uzi,
	)
	var/magazine = ammo[r_hand]
	container_list["slot_in_back"] = magazine ? list((magazine) = 3) : null

/datum/ai_behavior/human/raid_patrol/scav
	new_move_chat = list("Тихо как-то...", "Где бы пожрать.", "Чё там шуршит?", "Хабар сам себя не найдёт.", "Пойду гляну.")
	new_target_chat = list("Э, стоять!", "Рейдер! Вали его!", "Чё, попался?", "Моё! Всё моё!", "Мужики, тут чужой!", "Снимай рюкзак!")
	retreating_chat = list("Ай, зацепили!", "Мужики, помогите!", "Не стреляй, свой!", "Валю отсюда!", "Кровища-то!")
	reloading_chat = list("Ща, заряжу!", "Пусто!", "Погоди, перезаряжаюсь!")

/datum/game_mode/extraction
	/// Дикие on all locations. Kept apart from patrols, so they neither count for patrol contracts nor hold back reinforcements.
	var/list/scavs = list()
	/// For one location.
	var/scav_limit = 10

/datum/game_mode/extraction/proc/spawn_scav(turf/site, role = /datum/job/som/ert/raid_scav)
	var/list/squad = spawn_npc_squad(site, list(role), /datum/ai_behavior/human/raid_patrol/scav)
	var/mob/living/carbon/human/scav = squad[1]
	scav.gender = MALE //so are the names
	scav.regenerate_icons()
	scav.fully_replace_character_name(scav.real_name, "[pick("Васян", "Толян", "Гоша", "Серый", "Миха", "Лёха", "Жека", "Саныч", "Колян", "Димон")] [pick("Гвоздь", "Сапог", "Тушёнка", "Ржавый", "Хмурый", "Кирпич", "Болт", "Чайник", "Штырь", "Фуфайка")]")
	scavs += scav
	track_contract_target(scav)
	for(var/i in 1 to rand(1, 2))
		var/obj/item/loot = create_product(pick_product(list(/obj/item/attachable, /obj/item/stack/medical, /obj/item/reagent_containers)), site)
		mark_salvage(loot)
		scav.back.storage_datum.handle_item_insertion(loot, TRUE)
	return scav
