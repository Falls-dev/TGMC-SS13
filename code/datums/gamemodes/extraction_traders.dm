/// A trader aboard the Petrel. Each has their own goods, taken from the common stock by type, and their own quests.
/obj/structure/raid_trader
	icon = 'icons/mob/human.dmi'
	icon_state = "body_m"
	anchored = TRUE
	density = TRUE
	resistance_flags = RESIST_ALL
	/// Key in GLOB.raid_quests.
	var/id
	var/role
	/// Said when there are no quests left.
	var/farewell
	/// Types of goods on sale. No type of the stock may fit two traders.
	var/list/theme = list()
	/// Typecache of the theme.
	var/list/wares
	/// Icon states drawn over the body and their icon files.
	var/list/looks = list()
	/// Base64 picture for the trade window, drawn once.
	var/portrait

/obj/structure/raid_trader/Initialize(mapload)
	. = ..()
	wares = typecacheof(theme)
	for(var/look in looks)
		add_overlay(image(looks[look], icon_state = look))

/// Runs the ship side of a raid: stash, contracts, squads and deployment.
/obj/structure/raid_trader/quartermaster
	name = "Интендант"
	desc = "Голограмма интенданта. Броня, сумки и припасы, а ещё склад, контракты и высадка. Щёлкните пустой рукой."
	color = "#75eaff"
	alpha = 210
	light_range = 2
	light_color = "#75eaff"
	density = FALSE
	id = "quartermaster"
	role = "Снаряжение и припасы"
	farewell = "Недостач нет. Впервые за всю службу. Бери что нужно и не пропадай."
	theme = list(
		/obj/item/clothing/suit,
		/obj/item/clothing/head,
		/obj/item/storage/backpack,
		/obj/item/storage/belt,
		/obj/item/storage/box,
		/obj/item/storage/pouch/magazine,
		/obj/item/flashlight,
		/obj/item/implanter/skill/firearms,
	)
	looks = list(
		"officer" = 'icons/mob/clothing/uniforms/uniform_0.dmi',
		"marine" = 'icons/mob/clothing/feet.dmi',
		"captain" = 'icons/mob/clothing/headwear/head_0.dmi',
	)

/obj/structure/raid_trader/medic
	name = "Док"
	desc = "Корабельный врач. Торгует медициной и собирает то, что осталось от медблока колонии. Щёлкните пустой рукой."
	id = "medic"
	role = "Медицина"
	farewell = "Ты сделал больше, чем иные врачи. Лекарства на полке, цену знаешь."
	theme = list(
		/obj/item/stack/medical,
		/obj/item/reagent_containers,
		/obj/item/storage/pouch/medkit,
		/obj/item/healthanalyzer,
		/obj/item/implanter/skill/medical,
	)
	looks = list(
		"medical" = 'icons/mob/clothing/uniforms/uniform_0.dmi',
		"black" = 'icons/mob/clothing/feet.dmi',
		"labcoat_open" = 'icons/mob/clothing/suits/suit_0.dmi',
		"hair_balding_s" = 'icons/mob/human_face.dmi',
		"facial_fullbeard_s" = 'icons/mob/human_face.dmi',
		"glasses" = 'icons/mob/clothing/eyes.dmi',
	)

/obj/structure/raid_trader/gunsmith
	name = "Гильза"
	desc = "Оружейница. Пистолеты, пистолеты-пулемёты, дробовики и патроны к ним. Щёлкните пустой рукой."
	icon_state = "body_f"
	id = "gunsmith"
	role = "Пистолеты, ПП и дробовики"
	farewell = "Работы для тебя больше нет. А вот стволы всегда найдутся."
	theme = list(
		/obj/item/weapon/gun/pistol,
		/obj/item/weapon/gun/revolver,
		/obj/item/weapon/gun/smg,
		/obj/item/weapon/gun/shotgun/pump/standard,
		/obj/item/weapon/gun/shotgun/pump/trenchgun,
		/obj/item/ammo_magazine/pistol,
		/obj/item/ammo_magazine/revolver,
		/obj/item/ammo_magazine/smg,
		/obj/item/ammo_magazine/shotgun,
	)
	looks = list(
		"overalls" = 'icons/mob/clothing/uniforms/uniform_0.dmi',
		"black" = 'icons/mob/clothing/feet.dmi',
		"hair_buzzcut_s" = 'icons/mob/human_face.dmi',
		"bandana" = 'icons/mob/clothing/headwear/head_0.dmi',
	)

/obj/structure/raid_trader/officer
	name = "Полкан"
	desc = "Отставной офицер. Винтовки, пулемёты, лазеры и боезапас. Щёлкните пустой рукой."
	id = "officer"
	role = "Винтовки, пулемёты и лазеры"
	farewell = "Служба окончена, рейдер. Вольно. Арсенал для тебя открыт."
	theme = list(
		/obj/item/weapon/gun/rifle,
		/obj/item/weapon/gun/shotgun/pump/bolt,
		/obj/item/weapon/gun/energy,
		/obj/item/ammo_magazine/rifle,
		/obj/item/ammo_magazine/mg60,
		/obj/item/cell/lasgun,
	)
	looks = list(
		"camojump" = 'icons/mob/clothing/uniforms/uniform_0.dmi',
		"marine" = 'icons/mob/clothing/feet.dmi',
		"vest" = 'icons/mob/clothing/suits/suit_0.dmi',
		"facial_neckbeard_s" = 'icons/mob/human_face.dmi',
		"beret" = 'icons/mob/clothing/headwear/head_0.dmi',
	)

/obj/structure/raid_trader/sapper
	name = "Фитиль"
	desc = "Инженер-подрывник. Гранаты, ракеты, турели и материалы для укреплений. Щёлкните пустой рукой."
	id = "sapper"
	role = "Взрывчатка, турели и укрепления"
	farewell = "Всё, что я хотел взорвать, уже взорвано. Но если появятся идеи, заходи."
	theme = list(
		/obj/item/weapon/gun/launcher,
		/obj/item/weapon/gun/grenade_launcher,
		/obj/item/weapon/gun/hmg08,
		/obj/item/weapon/gun/standard_minigun,
		/obj/item/ammo_magazine/rocket,
		/obj/item/ammo_magazine/hmg08,
		/obj/item/ammo_magazine/heavy_minigun,
		/obj/item/explosive,
		/obj/item/weapon/gun/sentry,
		/obj/item/ammo_magazine/sentry,
		/obj/item/ammo_magazine/minisentry,
		/obj/item/stack/sheet,
		/obj/item/stack/sandbags,
		/obj/item/implanter/skill/engineer,
	)
	looks = list(
		"engine" = 'icons/mob/clothing/uniforms/uniform_0.dmi',
		"black" = 'icons/mob/clothing/feet.dmi',
		"hazard" = 'icons/mob/clothing/suits/suit_0.dmi',
		"hair_short_s" = 'icons/mob/human_face.dmi',
		"weldingup" = 'icons/mob/clothing/headwear/head_0.dmi',
	)

/obj/structure/raid_trader/fixer
	name = "Сойка"
	desc = "Посредница. Продаёт прицелы и обвесы, знает, кому в колониях что нужно. Щёлкните пустой рукой."
	icon_state = "body_f"
	id = "fixer"
	role = "Прицелы и обвесы"
	farewell = "Больше ничего для тебя нет. Ты своё отработал сполна."
	theme = list(/obj/item/attachable, /obj/item/clothing/glasses)
	looks = list(
		"officer" = 'icons/mob/clothing/uniforms/uniform_0.dmi',
		"marine" = 'icons/mob/clothing/feet.dmi',
		"detective" = 'icons/mob/clothing/suits/suit_0.dmi',
		"hair_ponytail4_s" = 'icons/mob/human_face.dmi',
	)

/// Shoots at people of other crews, the common model spares humans.
/obj/item/weapon/gun/sentry/basic/raid
	turret_flags = TURRET_HAS_CAMERA|TURRET_ALERTS

/obj/structure/raid_trader/interact(mob/living/user)
	ui_interact(user)

/obj/structure/raid_trader/ui_state(mob/user)
	return GLOB.human_adjacent_state

/// Whether user is a raider who can deal with this character aboard the Petrel.
/obj/structure/raid_trader/proc/can_deal(mob/living/user)
	return istype(SSticker.mode, /datum/game_mode/extraction) && !SSticker.mode.round_finished && ishuman(user) && user.ckey && istype(user.job, /datum/job/raider) && !user.incapacitated() && !user.buckled && isturf(user.loc) && user.Adjacent(src) && is_mainship_level(user.z)

/obj/structure/raid_trader/ui_interact(mob/user, datum/tgui/ui)
	if(!can_deal(user))
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "RaidTrader", "Petrel | [name]")
		ui.open()

/obj/structure/raid_trader/ui_static_data(mob/user)
	portrait ||= icon2base64(getFlatIcon(src, SOUTH))
	return list(
		"portrait" = portrait,
		"name" = name,
		"role" = role,
		"farewell" = farewell,
	)

/obj/structure/raid_trader/ui_data(mob/living/user)
	if(!can_deal(user))
		return list()
	var/datum/game_mode/extraction/raid = SSticker.mode
	var/datum/extraction_account/account = raid.get_account(user.ckey)
	var/obj/item/offered = user.get_inactive_held_item()
	var/list/products = list()
	for(var/i in 1 to length(raid.stock))
		var/obj/item/product = raid.stock[i]
		if(wares[product])
			products += list(list("name" = raid.product_labels[product] || initial(product.name), "price" = raid.stock[product], "tier" = raid.product_tier(product), "index" = i))
	return list(
		"credits" = account.credits,
		"rep" = account.reputation,
		"stock" = products,
		"thresholds" = raid.tier_rep,
		"occupied" = !!user.get_active_held_item(),
		"held" = offered?.name,
		"ref" = offered ? REF(offered) : null,
		"value" = raid.offer_price(user, offered),
		"quests" = quest_data(user, raid, account.quests[id]),
	)

/obj/structure/raid_trader/proc/quest_data(mob/living/user, datum/game_mode/extraction/raid, datum/raid_progress/progress)
	. = list(
		"done" = progress.done,
		"total" = length(GLOB.raid_quests[id]),
		"active" = progress.active,
		"ready" = progress.ready(user, raid),
		"quest" = null,
	)
	var/datum/raid_quest/quest = progress.current_quest()
	if(!quest)
		return
	var/list/goals = list()
	if(quest.item)
		goals += list(list("text" = "Принести: [initial(quest.item.name)] (искать: [initial(quest.container.name)])", "done" = !!progress.carries_item(user)))
	if(quest.goods)
		var/carried = length(progress.carried_goods(user, raid))
		goals += list(list("text" = "Найти в рейде и принести: [initial(quest.goods.name)] [carried]/[quest.goods_amount]", "done" = carried >= quest.goods_amount))
	if(quest.kills)
		goals += list(list("text" = "Устранить: [quest.kill_goal()] [progress.kills]/[quest.kills]", "done" = progress.kills >= quest.kills))
	var/list/rewards = list("[quest.credits] кредитов", "репутация +[quest.reputation]")
	for(var/obj/item/reward AS in quest.rewards)
		rewards += raid.product_labels[reward] || initial(reward.name)
	.["quest"] = list("name" = quest.name, "text" = quest.text, "goals" = goals, "rewards" = rewards, "hidden" = !!quest.item)

/obj/structure/raid_trader/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	var/mob/living/user = ui.user
	if(. || !can_deal(user))
		return
	var/datum/game_mode/extraction/raid = SSticker.mode
	var/datum/extraction_account/account = raid.get_account(user.ckey)
	switch(action)
		if("accept")
			return raid.accept_quest(account, id)
		if("complete")
			return raid.complete_quest(user, account, id)
		if("buy")
			var/index = params["index"]
			if(!isnum(index) || index != round(index) || index < 1 || index > length(raid.stock) || user.get_active_held_item())
				return FALSE
			var/product = raid.stock[index]
			return wares[product] && raid.buy(user, account, product)
		if("sell")
			var/obj/item/offered = user.get_inactive_held_item()
			if(!offered || REF(offered) != params["ref"])
				return FALSE
			return raid.sell(user, account, offered)

/obj/structure/raid_trader/quartermaster/ui_data(mob/living/user)
	. = ..()
	if(!length(.))
		return
	var/datum/game_mode/extraction/raid = SSticker.mode
	var/datum/extraction_account/account = raid.get_account(user.ckey)
	var/obj/item/offered = user.get_inactive_held_item()
	var/obj/item/target = account.recovery
	var/list/items = list()
	for(var/list/entry AS in account.stash)
		var/obj/item/product = entry["type"]
		if(!ispath(product, /obj/item))
			items += list(list("name" = "Unavailable equipment"))
			continue
		items += list(list("name" = entry["name"] || raid.product_labels[product] || initial(product.name), "salvage" = entry["salvage"], "empty" = entry["empty"], "rounds" = entry["rounds"]))
	.["ship"] = list(
		"crew" = user.job.comm_title,
		"squad" = raid.squad_data(user),
		"car" = raid.car_data(account),
		"stash" = items,
		"capacity" = raid.stash_capacity,
		"canStore" = !!raid.stash_entry(offered),
		"contract" = initial(target.name),
		"combat" = raid.combat_objective(account),
		"kills" = account.kills,
		"goal" = account.kill_goal,
		"bounty" = raid.combat_rewards[account.combat],
		"reward" = raid.loot_values[target] + 50,
		"canDeliver" = offered?.type == target && !!raid.salvage[offered],
	)

/obj/structure/raid_trader/quartermaster/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	var/mob/living/user = ui.user
	if(. || !can_deal(user))
		return
	var/datum/game_mode/extraction/raid = SSticker.mode
	var/datum/extraction_account/account = raid.get_account(user.ckey)
	var/obj/item/offered = user.get_inactive_held_item()
	if(action in list("deliver", "deposit"))
		if(!offered || REF(offered) != params["ref"])
			return FALSE
	switch(action)
		if("claim")
			return raid.claim_combat(account)
		if("buy_car")
			return raid.buy_car(account)
		if("buy_car_ammo")
			return raid.buy_car_ammo(user, account)
		if("invite")
			INVOKE_ASYNC(raid, TYPE_PROC_REF(/datum/game_mode/extraction, invite), user, locate(params["ref"]) in GLOB.human_mob_list)
			return TRUE
		if("leave")
			account.squad?.remove(user.ckey)
			return TRUE
		if("deploy")
			ui.close()
			GLOB.raid_map.ui_interact(user)
			return TRUE
		if("deliver")
			return raid.deliver(user, account, offered)
		if("deposit")
			return raid.deposit(user, account, offered)
		if("withdraw")
			return raid.withdraw(user, account, params["index"])
