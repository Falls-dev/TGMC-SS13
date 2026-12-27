#define SAFE_WHEELS 3
#define SAFE_TRIES 8
/// The dial has 100 marks. Wide enough for the rounded hint to always lead to the number.
#define SAFE_TOLERANCE 3

/// Locked container with better loot. The dial is a minigame, the numbers never leave the server.
/obj/structure/raid_container/safe
	name = "сейф"
	desc = "Замок с наборным диском. Щёлкните, чтобы заняться им."
	icon = 'icons/obj/structures/structures.dmi'
	icon_state = "safe"
	icon_searched = "safe-open"
	search_time = 2 SECONDS
	theme = list(/obj/item/weapon/gun/pistol, /obj/item/attachable, /obj/item/clothing/glasses, /obj/item/reagent_containers)
	min_products = 2
	max_products = 3
	min_tier = 2
	salvage_chance = 100
	salvage_type = /obj/item/disk/colony_records
	/// Right number of every wheel.
	var/list/combination
	/// Wheels already in place.
	var/solved = 0
	var/tries_left = SAFE_TRIES
	/// Failed tries on the current wheel and how far the handle gave way, in percent.
	var/list/marks = list()
	COOLDOWN_DECLARE(handle_cooldown)

/obj/structure/raid_container/safe/Initialize(mapload)
	. = ..()
	reset_lock()

/obj/structure/raid_container/safe/proc/reset_lock()
	combination = list()
	for(var/i in 1 to SAFE_WHEELS)
		combination += rand(0, 99)
	solved = 0
	tries_left = SAFE_TRIES
	marks = list()

/obj/structure/raid_container/safe/search(mob/living/carbon/human/user)
	if(searched)
		return ..()
	if(ishuman(user) && istype(SSticker.mode, /datum/game_mode/extraction))
		ui_interact(user)

/obj/structure/raid_container/safe/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "RaidSafe", "Сейф")
		ui.open()

/obj/structure/raid_container/safe/ui_data(mob/user)
	return list(
		"wheels" = SAFE_WHEELS,
		"solved" = solved,
		"tries" = tries_left,
		"marks" = marks,
		"blocked" = tries_left ? 0 : CEILING(COOLDOWN_TIMELEFT(src, handle_cooldown) / 10, 1),
	)

/obj/structure/raid_container/safe/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(. || action != "try")
		return
	return turn_handle(ui.user, params["value"])

/// Tries a number on the current wheel.
/obj/structure/raid_container/safe/proc/turn_handle(mob/living/user, value)
	if(searched || !tries_left || !isnum(value) || !COOLDOWN_FINISHED(src, handle_cooldown))
		return FALSE
	value = clamp(round(value), 0, 99)
	COOLDOWN_START(src, handle_cooldown, 1 SECONDS)
	var/distance = abs(value - combination[solved + 1])
	distance = min(distance, 100 - distance)
	if(distance <= SAFE_TOLERANCE)
		solved++
		marks = list()
		playsound(src, 'sound/machines/lok_lock_off.ogg', 40, TRUE)
		if(solved == SAFE_WHEELS)
			unlock(user)
		return TRUE
	marks += list(list("value" = value, "turn" = round(100 - distance * 2, 10)))
	tries_left--
	if(tries_left)
		playsound(src, 'sound/machines/click.ogg', 25, TRUE)
	else
		COOLDOWN_START(src, handle_cooldown, 30 SECONDS)
		addtimer(CALLBACK(src, PROC_REF(reset_lock)), 30 SECONDS)
		playsound(src, 'sound/effects/alert.ogg', 70, FALSE, 30)
		visible_message(span_danger("Замок заклинило, сейф поднимает тревогу!"))
	return TRUE

/obj/structure/raid_container/safe/proc/unlock(mob/living/user)
	fill(SSticker.mode)
	reset_lock() //for the next loot refresh
	SStgui.close_uis(src)
	search(user)

#undef SAFE_WHEELS
#undef SAFE_TRIES
#undef SAFE_TOLERANCE
