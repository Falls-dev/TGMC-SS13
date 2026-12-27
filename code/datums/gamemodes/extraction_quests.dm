/// Quests of the Petrel's fixer, taken one at a time in this order. Accounts save how many are done, so only add new ones at the end.
GLOBAL_LIST_INIT(raid_quests, list(
	new /datum/raid_quest/papers,
	new /datum/raid_quest/roads,
	new /datum/raid_quest/samples,
	new /datum/raid_quest/voices,
	new /datum/raid_quest/captain,
	new /datum/raid_quest/prototype,
))

/// Every lootable container in the world, quest items are hidden in them.
GLOBAL_LIST_EMPTY(raid_containers)

/datum/raid_quest
	var/name
	/// What the fixer says when offering the quest.
	var/text
	/// Type of the quest item to bring, if any.
	var/obj/item/raid_quest/item
	/// Exact type of the container that hides the item.
	var/obj/structure/raid_container/container
	/// Patrol troops or rival raiders to eliminate.
	var/kills = 0
	/// Whether only patrol captains count.
	var/captain = FALSE
	var/credits = 0
	var/reputation = 1
	/// Types of equipment given on completion.
	var/list/rewards = list()

/datum/raid_quest/papers
	name = "Бумажный след"
	text = "Колония гнала груз мимо таможни, и кто-то аккуратно вёл записи. Найди папку с накладными, пока её не сожгли. Такие вещи хранят в картотеке."
	item = /obj/item/raid_quest/papers
	container = /obj/structure/raid_container/cabinet
	credits = 100

/datum/raid_quest/roads
	name = "Чистая дорога"
	text = "Мои люди не могут пройти: на каждом перекрёстке патруль. Расчисти дорогу. Чужие рейдеры тоже считаются, я не привередлива."
	kills = 5
	credits = 150

/datum/raid_quest/samples
	name = "Холодная цепь"
	text = "В медблоке остались образцы, за которые один человек очень хорошо платит. Ищи среди лекарств и не разбей."
	item = /obj/item/raid_quest/samples
	container = /obj/structure/raid_container/medical
	credits = 150
	rewards = list(/obj/item/reagent_containers/hypospray/autoinjector/combat, /obj/item/reagent_containers/hypospray/autoinjector/combat)

/datum/raid_quest/voices
	name = "Чужие голоса"
	text = "Связист колонии записал переговоры патруля и спрятал диктофон среди снабжения. Принеси запись. И убавь число тех, кто на ней говорит."
	item = /obj/item/raid_quest/recorder
	container = /obj/structure/raid_container
	kills = 3
	credits = 200

/datum/raid_quest/captain
	name = "Без головы"
	text = "Теперь я знаю, кто ими командует. Убери капитана патруля. Если его уже кто-то достал, дождись следующего."
	kills = 1
	captain = TRUE
	credits = 250

/datum/raid_quest/prototype
	name = "Последний груз"
	text = "Вот ради чего всё затевалось: кейс с прототипом. Он лежит в оружейном ящике, и охрана за него будет драться. Вернёшься с ним, и мы в расчёте."
	item = /obj/item/raid_quest/prototype
	container = /obj/structure/raid_container/weapons
	kills = 5
	credits = 400
	reputation = 2
	rewards = list(/obj/item/weapon/gun/rifle/sr81, /obj/item/ammo_magazine/rifle/sr81)

/// Cannot be sold or stashed, and only counts for the player it was hidden for.
/obj/item/raid_quest
	w_class = WEIGHT_CLASS_SMALL
	resistance_flags = RESIST_ALL
	/// Account of the player who found it.
	var/datum/extraction_account/account

/obj/item/raid_quest/Destroy()
	if(account?.quest_item == src)
		account.quest_item = null
	account = null
	return ..()

/obj/item/raid_quest/papers
	name = "папка с накладными"
	desc = "Списки грузов, которых официально не было. Нужна Сойке."
	icon = 'icons/obj/items/paper.dmi'
	icon_state = "folder_red"

/obj/item/raid_quest/samples
	name = "контейнер с образцами"
	desc = "Шесть запечатанных пробирок. Нужен Сойке."
	icon = 'icons/obj/items/storage/vialbox.dmi'
	icon_state = "vialbox6"

/obj/item/raid_quest/recorder
	name = "диктофон связиста"
	desc = "На плёнке голоса патрульных. Нужен Сойке."
	icon = 'icons/obj/device.dmi'
	icon_state = "taperecorderidle"

/obj/item/raid_quest/prototype
	name = "кейс с прототипом"
	desc = "Кодовый замок не тронут. Нужен Сойке."
	icon = 'icons/obj/items/storage/briefcase.dmi'
	icon_state = "secure"

/datum/extraction_account
	/// Number of finished quests, the next one in GLOB.raid_quests is the current one.
	var/quests_done = 0
	/// Whether the current quest was accepted.
	var/quest_active = FALSE
	var/quest_kills = 0
	/// Container that hides the quest item during this deployment.
	var/obj/structure/raid_container/quest_site
	var/obj/item/raid_quest/quest_item

/// The accepted or offered quest, null once all are done.
/datum/extraction_account/proc/current_quest()
	return quests_done < length(GLOB.raid_quests) ? GLOB.raid_quests[quests_done + 1] : null

/datum/extraction_account/proc/carries_quest_item(mob/living/user)
	return quest_item && (quest_item in user.GetAllContents())

/datum/extraction_account/proc/quest_ready(mob/living/user)
	var/datum/raid_quest/quest = current_quest()
	return quest && quest_active && quest_kills >= quest.kills && (!quest.item || carries_quest_item(user))

/datum/game_mode/extraction/proc/accept_quest(datum/extraction_account/account)
	if(account.quest_active || !account.current_quest())
		return FALSE
	account.quest_active = TRUE
	account.save_account()
	return TRUE

/// Hides the quest item in a new place, unless the player still carries it.
/datum/game_mode/extraction/proc/hide_quest_item(mob/living/user, datum/extraction_account/account)
	var/datum/raid_quest/quest = account.current_quest()
	if(!account.quest_active || !quest.item || account.carries_quest_item(user))
		return
	QDEL_NULL(account.quest_item) //lost on an earlier deployment
	var/list/sites = list()
	var/list/other_sites = list()
	for(var/obj/structure/raid_container/container AS in GLOB.raid_containers)
		if(container.z != user.z) //on the location they landed at
			continue
		var/reachable = FALSE
		for(var/direction in GLOB.cardinals)
			var/turf/side = get_step(container, direction)
			if(side && !is_blocked_turf(side))
				reachable = TRUE
				break
		if(!reachable)
			continue
		if(container.type == quest.container)
			sites += container
		else
			other_sites += container
	if(!length(sites)) //the map may lack this kind in some rounds
		sites = other_sites
	account.quest_site = length(sites) ? pick(sites) : null

/// Puts the quest item into its container once the right player opens it.
/datum/game_mode/extraction/proc/find_quest_item(obj/structure/raid_container/container, datum/extraction_account/account)
	if(account.quest_site != container)
		return
	account.quest_site = null
	var/datum/raid_quest/quest = account.current_quest()
	account.quest_item = new quest.item(container)
	account.quest_item.account = account
	container.unseen.Insert(1, account.quest_item)

/datum/game_mode/extraction/proc/count_quest_kill(mob/living/killer, datum/extraction_account/account, is_officer)
	var/datum/raid_quest/quest = account.current_quest()
	if(!account.quest_active || account.quest_kills >= quest.kills || (quest.captain && !is_officer))
		return
	account.quest_kills++
	account.save_account()
	to_chat(killer, span_boldnotice("Задание «[quest.name]»: [account.quest_kills]/[quest.kills]."))

/datum/game_mode/extraction/proc/complete_quest(mob/living/user, datum/extraction_account/account)
	if(!account.quest_ready(user))
		return FALSE
	var/datum/raid_quest/quest = account.current_quest()
	QDEL_NULL(account.quest_item)
	account.quests_done++
	account.quest_active = FALSE
	account.quest_kills = 0
	account.credits += quest.credits
	account.reputation += quest.reputation
	account.save_account()
	for(var/reward in quest.rewards)
		user.put_in_hands(create_product(reward, get_turf(user)))
	return TRUE

/// Line of the Status tab about the accepted quest.
/datum/game_mode/extraction/proc/quest_status(mob/living/user, datum/extraction_account/account)
	if(!account.quest_active)
		return
	var/datum/raid_quest/quest = account.current_quest()
	var/list/goals = list()
	if(account.quest_kills < quest.kills)
		goals += "[quest.captain ? "капитан патруля" : "противники"] [account.quest_kills]/[quest.kills]"
	if(quest.item && !account.carries_quest_item(user))
		var/turf/site = get_turf(account.quest_site || account.quest_item) //the item may be found but left behind
		var/goal = "[initial(quest.item.name)], место узнаете при высадке"
		if(site)
			goal = "[initial(quest.item.name)]: [account.quest_site ? "[account.quest_site.name], " : ""][get_area(site)]"
			if(site.z == user.z)
				goal += ", [get_dist(user, site)] tiles [dir2text(get_dir(user, site))]"
		goals += goal
	return "Задание «[quest.name]»: [length(goals) ? goals.Join("; ") : "вернитесь к Сойке"]"

/obj/structure/raid_fixer
	name = "Сойка"
	desc = "Посредница. Знает, кому в колониях что нужно, и платит за работу. Щёлкните пустой рукой, чтобы поговорить."
	icon = 'icons/mob/human.dmi'
	icon_state = "body_f"
	anchored = TRUE
	density = TRUE
	resistance_flags = RESIST_ALL

/obj/structure/raid_fixer/Initialize(mapload)
	. = ..()
	add_overlay(image('icons/mob/clothing/uniforms/uniform_0.dmi', icon_state = "officer"))
	add_overlay(image('icons/mob/clothing/feet.dmi', icon_state = "marine"))
	add_overlay(image('icons/mob/clothing/suits/suit_0.dmi', icon_state = "detective"))
	add_overlay(image('icons/mob/human_face.dmi', icon_state = "hair_ponytail4_s"))

/obj/structure/raid_fixer/interact(mob/living/user)
	ui_interact(user)

/obj/structure/raid_fixer/ui_state(mob/user)
	return GLOB.human_adjacent_state

/obj/structure/raid_fixer/ui_interact(mob/user, datum/tgui/ui)
	if(!can_use_raid_npc(user))
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "RaidFixer", "Petrel | Сойка")
		ui.open()

/obj/structure/raid_fixer/ui_static_data(mob/user)
	return list("portrait" = icon2base64(getFlatIcon(src, SOUTH)))

/obj/structure/raid_fixer/ui_data(mob/living/user)
	if(!can_use_raid_npc(user))
		return list()
	var/datum/game_mode/extraction/raid = SSticker.mode
	var/datum/extraction_account/account = raid.get_account(user.ckey)
	. = list(
		"done" = account.quests_done,
		"total" = length(GLOB.raid_quests),
		"active" = account.quest_active,
		"ready" = account.quest_ready(user),
		"quest" = null,
	)
	var/datum/raid_quest/quest = account.current_quest()
	if(!quest)
		return
	var/list/goals = list()
	if(quest.item)
		goals += list(list("text" = "Принести: [initial(quest.item.name)] (искать: [initial(quest.container.name)])", "done" = !!account.carries_quest_item(user)))
	if(quest.kills)
		goals += list(list("text" = "[quest.captain ? "Устранить капитана патруля" : "Устранить патрульных или чужих рейдеров"]: [account.quest_kills]/[quest.kills]", "done" = account.quest_kills >= quest.kills))
	var/list/rewards = list("[quest.credits] кредитов", "репутация +[quest.reputation]")
	for(var/obj/item/reward AS in quest.rewards)
		rewards += raid.product_labels[reward] || initial(reward.name)
	.["quest"] = list("name" = quest.name, "text" = quest.text, "goals" = goals, "rewards" = rewards)

/obj/structure/raid_fixer/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	var/mob/living/user = ui.user
	if(. || !can_use_raid_npc(user))
		return
	var/datum/game_mode/extraction/raid = SSticker.mode
	var/datum/extraction_account/account = raid.get_account(user.ckey)
	switch(action)
		if("accept")
			return raid.accept_quest(account)
		if("complete")
			return raid.complete_quest(user, account)
