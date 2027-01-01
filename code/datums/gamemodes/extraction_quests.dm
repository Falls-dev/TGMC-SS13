/// Quests of every trader by trader id, taken one at a time in this order.
/// Accounts save how many are done, so only add new ones at the end of a line.
GLOBAL_LIST_INIT(raid_quests, list(
	"quartermaster" = list(
		new /datum/raid_quest/quartermaster/inventory,
		new /datum/raid_quest/quartermaster/parcel,
		new /datum/raid_quest/quartermaster/looters,
		new /datum/raid_quest/quartermaster/archive,
		new /datum/raid_quest/quartermaster/chief,
	),
	"medic" = list(
		new /datum/raid_quest/medic/injectors,
		new /datum/raid_quest/medic/history,
		new /datum/raid_quest/medic/quarantine,
		new /datum/raid_quest/medic/vaccine,
	),
	"gunsmith" = list(
		new /datum/raid_quest/gunsmith/pistol,
		new /datum/raid_quest/gunsmith/blueprint,
		new /datum/raid_quest/gunsmith/smg,
		new /datum/raid_quest/gunsmith/bruiser,
	),
	"officer" = list(
		new /datum/raid_quest/officer/rifle,
		new /datum/raid_quest/officer/orders,
		new /datum/raid_quest/officer/captains,
		new /datum/raid_quest/officer/war,
	),
	"sapper" = list(
		new /datum/raid_quest/sapper/detonator,
		new /datum/raid_quest/sapper/power,
		new /datum/raid_quest/sapper/noise,
		new /datum/raid_quest/sapper/warhead,
	),
	"fixer" = list(
		new /datum/raid_quest/fixer/papers,
		new /datum/raid_quest/fixer/roads,
		new /datum/raid_quest/fixer/samples,
		new /datum/raid_quest/fixer/voices,
		new /datum/raid_quest/fixer/captain,
		new /datum/raid_quest/fixer/prototype,
	),
))

/// Every lootable container in the world, quest items are hidden in them.
GLOBAL_LIST_EMPTY(raid_containers)

/datum/raid_quest
	var/name
	/// Who to return to, in the dative.
	var/giver
	/// What the trader says when offering the quest.
	var/text
	/// Type of the quest item to bring, if any.
	var/obj/item/raid_quest/item
	/// Exact type of the container that hides the item.
	var/obj/structure/raid_container/container
	/// Type of the items to hand over, only those found in a raid count.
	var/obj/item/goods
	var/goods_amount = 0
	/// Enemies to eliminate.
	var/kills = 0
	/// Which enemies count: "captain", "scav", "boss" or "chief". Patrol troops and rival raiders if null.
	var/target
	/// Types of guns to kill with, any weapon if null.
	var/list/weapons
	/// Name of these guns for the goal.
	var/weapon_name
	var/credits = 0
	var/reputation = 1
	/// Types of equipment given on completion.
	var/list/rewards = list()

/// Text of the elimination goal.
/datum/raid_quest/proc/kill_goal()
	var/static/list/targets = list("captain" = "капитан патруля", "scav" = "Дикие", "boss" = "Сварщик", "chief" = "Барон")
	return "[targets[target] || "патрульные или чужие рейдеры"][weapon_name && " ([weapon_name])"]"

/// Whether an enemy of this kind killed with this type of weapon counts.
/datum/raid_quest/proc/counts(kind, weapon)
	if(target ? kind != target : kind == "scav")
		return FALSE
	if(!weapons)
		return TRUE
	for(var/gun in weapons)
		if(ispath(weapon, gun))
			return TRUE
	return FALSE

/datum/raid_quest/quartermaster
	giver = "Интенданту"

/datum/raid_quest/quartermaster/inventory
	name = "Инвентаризация"
	text = "На складе недостача, а отчёт завтра. Мне нужны два бинокля из колонии, откуда угодно. Своими ящиками я потом поделюсь."
	goods = /obj/item/binoculars
	goods_amount = 2
	credits = 120
	rewards = list(/obj/item/storage/belt/marine)

/datum/raid_quest/quartermaster/parcel
	name = "Потерянная посылка"
	text = "Мой груз ушёл в колонию и не вернулся. Опломбированный пакет лежит где-то среди снабжения. Пломбу не срывать!"
	item = /obj/item/raid_quest/parcel
	container = /obj/structure/raid_container
	credits = 150

/datum/raid_quest/quartermaster/looters
	name = "Мародёры"
	text = "Дикие растаскивают всё, что я ещё не успел списать. Объясни им, что это воровство. Шестерых хватит."
	kills = 6
	target = "scav"
	credits = 200
	rewards = list(/obj/item/clothing/suit/storage/marine/icc/guard)

/datum/raid_quest/quartermaster/archive
	name = "Полный архив"
	text = "Если собрать три диска с записями колонии, можно доказать, что груз пропал не по моей вине. Принеси, и я открою личный запас."
	goods = /obj/item/disk/colony_records
	goods_amount = 3
	credits = 450
	reputation = 2
	rewards = list(/obj/item/clothing/suit/storage/marine/icc/guard/heavy, /obj/item/clothing/head/helmet/marine/icc/guard/heavy)

/datum/raid_quest/quartermaster/chief
	name = "Передел собственности"
	text = "На LV-624 Дикими заправляет Барон. Он считает мой склад своим. Объясни ему, кто здесь интендант. Один он не ходит, так что возьми друзей."
	kills = 1
	target = "chief"
	credits = 400
	reputation = 2
	rewards = list(/obj/item/weapon/gun/rifle/mpi_km, /obj/item/ammo_magazine/rifle/mpi_km, /obj/item/ammo_magazine/rifle/mpi_km)

/datum/raid_quest/medic
	giver = "Доку"

/datum/raid_quest/medic/injectors
	name = "Пустая аптечка"
	text = "Боевые инъекторы кончились, а раненых меньше не стало. Собери в колонии две штуки. Купленные мне не нужны, я сам их продаю."
	goods = /obj/item/reagent_containers/hypospray/autoinjector/combat
	goods_amount = 2
	credits = 100
	rewards = list(/obj/item/storage/pouch/medkit)

/datum/raid_quest/medic/history
	name = "История болезни"
	text = "Местный врач вёл карту первого заболевшего. Мне нужно знать, с чего всё началось. Карты хранят в картотеке."
	item = /obj/item/raid_quest/history
	container = /obj/structure/raid_container/cabinet
	credits = 150

/datum/raid_quest/medic/quarantine
	name = "Карантин"
	text = "Дикие больны, по глазам видно. Вылечить не могу, выпустить тоже. Пятеро. Мне жаль, но так надо."
	kills = 5
	target = "scav"
	credits = 200
	rewards = list(/obj/item/reagent_containers/hypospray/autoinjector/russian_red)

/datum/raid_quest/medic/vaccine
	name = "Последняя доза"
	text = "В карте написано про вакцину. Одна доза ещё в колонии, среди лекарств. Патрули тоже её ищут, поэтому без стрельбы не обойдётся."
	item = /obj/item/raid_quest/vaccine
	container = /obj/structure/raid_container/medical
	kills = 4
	credits = 350
	reputation = 2
	rewards = list(/obj/item/reagent_containers/pill/meralyne, /obj/item/reagent_containers/pill/dermaline, /obj/item/reagent_containers/hypospray/autoinjector/russian_red)

/datum/raid_quest/gunsmith
	giver = "Гильзе"

/datum/raid_quest/gunsmith/pistol
	name = "Пристрелка"
	text = "Пистолет не игрушка, а характер. Покажи свой: три противника, и только из пистолета или револьвера."
	kills = 3
	weapons = list(/obj/item/weapon/gun/pistol, /obj/item/weapon/gun/revolver)
	weapon_name = "из пистолета или револьвера"
	credits = 130
	rewards = list(/obj/item/weapon/gun/revolver/standard_revolver, /obj/item/ammo_magazine/revolver/standard_revolver)

/datum/raid_quest/gunsmith/blueprint
	name = "Чертёж"
	text = "Колонисты переделывали стволы в местной мастерской, и неплохо. Чертёж лежит в оружейном ящике. Хочу посмотреть, до чего они додумались."
	item = /obj/item/raid_quest/blueprint
	container = /obj/structure/raid_container/weapons
	credits = 170

/datum/raid_quest/gunsmith/smg
	name = "Ближний бой"
	text = "Коридоры колонии созданы для пистолета-пулемёта. Четверо, и чтобы без винтовок."
	kills = 4
	weapons = list(/obj/item/weapon/gun/smg)
	weapon_name = "из пистолета-пулемёта"
	credits = 200
	rewards = list(/obj/item/weapon/gun/smg/mp19, /obj/item/ammo_magazine/smg/mp19)

/datum/raid_quest/gunsmith/bruiser
	name = "Сварочные работы"
	text = "Сварщик с кувалдой забил моего друга. Мне всё равно, из чего ты его застрелишь. Главное, чтобы он больше не встал."
	kills = 1
	target = "boss"
	credits = 400
	reputation = 2
	rewards = list(/obj/item/weapon/gun/shotgun/pump/trenchgun, /obj/item/ammo_magazine/shotgun/buckshot)

/datum/raid_quest/officer
	giver = "Полкану"

/datum/raid_quest/officer/rifle
	name = "Боевое крещение"
	text = "Рейдер без винтовки — турист. Возьми нормальный ствол и сними четверых. Пистолеты оставь Гильзе."
	kills = 4
	weapons = list(/obj/item/weapon/gun/rifle, /obj/item/weapon/gun/shotgun/pump/bolt, /obj/item/weapon/gun/energy/lasgun/lasrifle/standard_marine_rifle)
	weapon_name = "из винтовки"
	credits = 150

/datum/raid_quest/officer/orders
	name = "Приказ по форме"
	text = "Патруль держится за колонию не просто так, у них есть письменный приказ. Копия осталась в картотеке. Доставить мне лично."
	item = /obj/item/raid_quest/orders
	container = /obj/structure/raid_container/cabinet
	credits = 170

/datum/raid_quest/officer/captains
	name = "Смена командования"
	text = "Солдат без капитана — просто человек с ружьём. Сними двоих. Нового они присылают с подкреплением."
	kills = 2
	target = "captain"
	credits = 350
	rewards = list(/obj/item/weapon/gun/rifle/ar18, /obj/item/ammo_magazine/rifle/ar18)

/datum/raid_quest/officer/war
	name = "Война на истощение"
	text = "Двенадцать. Мне нужно двенадцать, чтобы они наконец ушли. Вернёшься — получишь машину, с которой я начинал."
	kills = 12
	credits = 500
	reputation = 2
	rewards = list(/obj/item/weapon/gun/rifle/mg60, /obj/item/ammo_magazine/mg60)

/datum/raid_quest/sapper
	giver = "Фитилю"

/datum/raid_quest/sapper/detonator
	name = "Сухой порох"
	text = "Взрывчатка есть, а рвануть нечем. В ящике с боеприпасами лежит коробка детонаторов. Неси бережно и не тряси. Совсем не тряси."
	item = /obj/item/raid_quest/detonator
	container = /obj/structure/raid_container/ammo
	credits = 120
	rewards = list(/obj/item/explosive/grenade)

/datum/raid_quest/sapper/power
	name = "Нужно больше энергии"
	text = "Собираю одну штуку. Какую, не скажу. Нужны две ёмкие батареи из колонии, корабельные мне больше не дают."
	goods = /obj/item/cell/high
	goods_amount = 2
	credits = 170

/datum/raid_quest/sapper/noise
	name = "Отвлекающий манёвр"
	text = "Пока патрули гоняются за тобой, мои ребята работают спокойно. Нашуми как следует: восемь противников."
	kills = 8
	credits = 250
	rewards = list(/obj/item/explosive/grenade, /obj/item/explosive/grenade, /obj/item/explosive/grenade/smokebomb)

/datum/raid_quest/sapper/warhead
	name = "Чемодан без ручки"
	text = "Патруль привёз в колонию боеголовку. Она в оружейном ящике, а рядом люди, которые очень расстроятся. Расстрой их окончательно."
	item = /obj/item/raid_quest/warhead
	container = /obj/structure/raid_container/weapons
	kills = 5
	credits = 400
	reputation = 2
	rewards = list(/obj/item/weapon/gun/launcher/rocket/som, /obj/item/ammo_magazine/rocket/som/heat)

/datum/raid_quest/fixer
	giver = "Сойке"

/datum/raid_quest/fixer/papers
	name = "Бумажный след"
	text = "Колония гнала груз мимо таможни, и кто-то аккуратно вёл записи. Найди папку с накладными, пока её не сожгли. Такие вещи хранят в картотеке."
	item = /obj/item/raid_quest/papers
	container = /obj/structure/raid_container/cabinet
	credits = 100

/datum/raid_quest/fixer/roads
	name = "Чистая дорога"
	text = "Мои люди не могут пройти: на каждом перекрёстке патруль. Расчисти дорогу. Чужие рейдеры тоже считаются, я не привередлива."
	kills = 5
	credits = 150

/datum/raid_quest/fixer/samples
	name = "Холодная цепь"
	text = "В медблоке остались образцы, за которые один человек очень хорошо платит. Ищи среди лекарств и не разбей."
	item = /obj/item/raid_quest/samples
	container = /obj/structure/raid_container/medical
	credits = 150
	rewards = list(/obj/item/reagent_containers/hypospray/autoinjector/combat, /obj/item/reagent_containers/hypospray/autoinjector/combat)

/datum/raid_quest/fixer/voices
	name = "Чужие голоса"
	text = "Связист колонии записал переговоры патруля и спрятал диктофон среди снабжения. Принеси запись. И убавь число тех, кто на ней говорит."
	item = /obj/item/raid_quest/recorder
	container = /obj/structure/raid_container
	kills = 3
	credits = 200

/datum/raid_quest/fixer/captain
	name = "Без головы"
	text = "Теперь я знаю, кто ими командует. Убери капитана патруля. Если его уже кто-то достал, дождись следующего."
	kills = 1
	target = "captain"
	credits = 250

/datum/raid_quest/fixer/prototype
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
	/// Quest line of the player who found it.
	var/datum/raid_progress/progress

/obj/item/raid_quest/Destroy()
	if(progress?.item == src)
		progress.item = null
	progress = null
	return ..()

/obj/item/raid_quest/parcel
	name = "опломбированный пакет"
	desc = "Пломба «Петрела» цела. Нужен Интенданту."
	icon = 'icons/obj/items/storage/briefcase.dmi'
	icon_state = "lockbox"

/obj/item/raid_quest/history
	name = "медицинская карта"
	desc = "Почерк неразборчивый, как и положено. Нужна Доку."
	icon = 'icons/obj/items/paper.dmi'
	icon_state = "clipboard_pen"

/obj/item/raid_quest/vaccine
	name = "кейс с вакциной"
	desc = "Последняя доза. Нужен Доку."
	icon = 'icons/obj/items/storage/briefcase.dmi'
	icon_state = "med_case"

/obj/item/raid_quest/blueprint
	name = "чертёж из мастерской"
	desc = "Самодельный ствол в трёх проекциях. Нужен Гильзе."
	icon = 'icons/obj/items/paper.dmi'
	icon_state = "folder_blue"

/obj/item/raid_quest/orders
	name = "приказ патрулю"
	desc = "Подписано, заверено, засекречено. Нужен Полкану."
	icon = 'icons/obj/items/paper.dmi'
	icon_state = "paper_stamped"

/obj/item/raid_quest/detonator
	name = "коробка детонаторов"
	desc = "Не трясти. Нужна Фитилю."
	icon = 'icons/obj/items/storage/briefcase.dmi'
	icon_state = "inf_box"

/obj/item/raid_quest/warhead
	name = "боеголовка"
	desc = "Тяжёлая и тёплая. Нужна Фитилю."
	icon = 'icons/obj/items/storage/briefcase.dmi'
	icon_state = "magnum_case"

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

/// How far a player got with one trader.
/datum/raid_progress
	/// Id of the trader in GLOB.raid_quests.
	var/trader
	/// Number of finished quests, the next one is the current one.
	var/done = 0
	/// Whether the current quest was accepted.
	var/active = FALSE
	var/kills = 0
	/// Container that hides the quest item during this deployment.
	var/obj/structure/raid_container/site
	var/obj/item/raid_quest/item

/datum/raid_progress/New(trader)
	src.trader = trader

/// The accepted or offered quest, null once all are done.
/datum/raid_progress/proc/current_quest()
	var/list/line = GLOB.raid_quests[trader]
	return done < length(line) ? line[done + 1] : null

/datum/raid_progress/proc/carries_item(mob/living/user)
	return item && (item in user.GetAllContents())

/// Carried items to hand over, no more than needed.
/datum/raid_progress/proc/carried_goods(mob/living/user, datum/game_mode/extraction/raid)
	. = list()
	var/datum/raid_quest/quest = current_quest()
	if(!quest.goods)
		return
	for(var/obj/item/found in user.GetAllContents())
		if(length(.) >= quest.goods_amount)
			break
		if(found.type == quest.goods && raid.salvage[found] && (found.loc == user || found.loc.storage_datum)) //not from inside a device
			. += found

/datum/raid_progress/proc/ready(mob/living/user, datum/game_mode/extraction/raid)
	var/datum/raid_quest/quest = current_quest()
	return quest && active && kills >= quest.kills && (!quest.item || carries_item(user)) && length(carried_goods(user, raid)) >= quest.goods_amount

/datum/extraction_account
	/// Progress with every trader by trader id.
	var/list/quests = list()

/datum/extraction_account/New()
	. = ..()
	for(var/trader in GLOB.raid_quests)
		quests[trader] = new /datum/raid_progress(trader)

/datum/game_mode/extraction/proc/accept_quest(datum/extraction_account/account, trader)
	var/datum/raid_progress/progress = account.quests[trader]
	if(progress.active || !progress.current_quest())
		return FALSE
	progress.active = TRUE
	account.save_account()
	return TRUE

/// Hides the items of all accepted quests in new places, unless the player still carries them.
/datum/game_mode/extraction/proc/hide_quest_items(mob/living/user, datum/extraction_account/account)
	for(var/trader in account.quests)
		var/datum/raid_progress/progress = account.quests[trader]
		var/datum/raid_quest/quest = progress.current_quest()
		if(!progress.active || !quest?.item || progress.carries_item(user))
			continue
		QDEL_NULL(progress.item) //lost on an earlier deployment
		progress.site = quest_container(user.z, quest.container)

/// Random container within reach on this level, of this exact type if there is one.
/datum/game_mode/extraction/proc/quest_container(z, container_type)
	var/list/sites = list()
	var/list/other_sites = list()
	for(var/obj/structure/raid_container/container AS in GLOB.raid_containers)
		if(container.z != z)
			continue
		var/reachable = FALSE
		for(var/direction in GLOB.cardinals)
			var/turf/side = get_step(container, direction)
			if(side && !is_blocked_turf(side))
				reachable = TRUE
				break
		if(!reachable)
			continue
		if(container.type == container_type)
			sites += container
		else
			other_sites += container
	if(!length(sites)) //the map may lack this kind in some rounds
		sites = other_sites
	return length(sites) ? pick(sites) : null

/// Puts quest items into their container once the right player opens it.
/datum/game_mode/extraction/proc/find_quest_items(obj/structure/raid_container/container, datum/extraction_account/account)
	for(var/trader in account.quests)
		var/datum/raid_progress/progress = account.quests[trader]
		if(progress.site != container)
			continue
		progress.site = null
		var/datum/raid_quest/quest = progress.current_quest()
		progress.item = new quest.item(container)
		progress.item.progress = progress
		container.unseen.Insert(1, progress.item)

/datum/game_mode/extraction/proc/count_quest_kill(mob/living/killer, datum/extraction_account/account, kind, weapon)
	for(var/trader in account.quests)
		var/datum/raid_progress/progress = account.quests[trader]
		var/datum/raid_quest/quest = progress.current_quest()
		if(!progress.active || !quest || progress.kills >= quest.kills || !quest.counts(kind, weapon))
			continue
		progress.kills++
		account.save_account()
		to_chat(killer, span_boldnotice("Задание «[quest.name]»: [progress.kills]/[quest.kills]."))

/datum/game_mode/extraction/proc/complete_quest(mob/living/user, datum/extraction_account/account, trader)
	var/datum/raid_progress/progress = account.quests[trader]
	if(!progress.ready(user, src))
		return FALSE
	var/datum/raid_quest/quest = progress.current_quest()
	QDEL_NULL(progress.item)
	for(var/obj/item/found AS in progress.carried_goods(user, src))
		qdel(found)
	progress.site = null
	progress.done++
	progress.active = FALSE
	progress.kills = 0
	account.credits += quest.credits
	account.reputation += quest.reputation
	account.save_account()
	for(var/reward in quest.rewards)
		user.put_in_hands(create_product(reward, get_turf(user)))
	return TRUE

/// Lines of the Status tab about the accepted quests.
/datum/game_mode/extraction/proc/quest_status(mob/living/user, datum/extraction_account/account)
	. = list()
	for(var/trader in account.quests)
		var/datum/raid_progress/progress = account.quests[trader]
		var/datum/raid_quest/quest = progress.current_quest()
		if(!progress.active || !quest)
			continue
		var/list/goals = list()
		if(progress.kills < quest.kills)
			goals += "[quest.kill_goal()] [progress.kills]/[quest.kills]"
		var/goods = length(progress.carried_goods(user, src))
		if(goods < quest.goods_amount)
			goals += "найти в рейде [initial(quest.goods.name)] [goods]/[quest.goods_amount]"
		if(quest.item && !progress.carries_item(user))
			var/turf/site = get_turf(progress.site || progress.item) //the item may be found but left behind
			var/goal = "[initial(quest.item.name)], место узнаете при высадке"
			if(site)
				goal = "[initial(quest.item.name)]: [progress.site ? "[progress.site.name], " : ""][get_area(site)]"
				if(site.z == user.z)
					goal += ", [raid_bearing(user, site)]"
			goals += goal
		. += "Задание «[quest.name]»: [length(goals) ? goals.Join("; ") : "вернитесь к [quest.giver]"]"
