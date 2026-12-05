// Ordnance Technician equipment ported from CM-SS13: reagent tanks, methane reagent, OT uniform.
// Sprites are extracted from CM-SS13 (icons/obj/structures/ot_tanks.dmi and the two ot_uniform.dmi files).


/// Overlays of the OT tanks, same as the CM-SS13 tank update_icon:
/// green fill meter on the left (t_20..t_100), dispensing/filling marker, and on the empty reagent tank a window tinted with the mixed reagent colour
/proc/ot_tank_overlays(obj/structure/reagent_dispensers/tank, dispensing, is_custom)
	var/list/result = list()
	if(tank.reagents?.total_volume)
		var/percent = FLOOR(tank.reagents.total_volume / tank.reagents.maximum_volume * 100, 1)
		var/meter_state
		switch(percent)
			if(1 to 20)
				meter_state = "t_20"
			if(21 to 40)
				meter_state = "t_40"
			if(41 to 60)
				meter_state = "t_60"
			if(61 to 80)
				meter_state = "t_80"
			if(81 to INFINITY)
				meter_state = "t_100"
		if(meter_state)
			result += mutable_appearance('icons/obj/structures/ot_tanks.dmi', meter_state)
	result += mutable_appearance('icons/obj/structures/ot_tanks.dmi', dispensing ? "dispensing" : "filling")
	if(is_custom)
		var/mutable_appearance/window = mutable_appearance('icons/obj/structures/ot_tanks.dmi', "tn_color")
		if(tank.reagents)
			window.color = mix_color_from_reagents(tank.reagents.reagent_list)
		result += window
	return result

//Non-flammable bulk tanks
/obj/structure/reagent_dispensers/ot_tank
	icon = 'icons/obj/structures/ot_tanks.dmi'
	icon_state = "tank_normal"
	amount_per_transfer_from_this = 10
	possible_transfer_amounts = list(1, 5, 10, 25, 50, 100, 200)
	/// TRUE = the tank pours its contents out, FALSE = it accepts reagents (alt-click to switch)
	var/dispensing = TRUE
	/// Empty reagent tank: window is tinted with the reagent colour
	var/is_custom = FALSE

/obj/structure/reagent_dispensers/ot_tank/Initialize(mapload)
	. = ..()
	set_transfer_mode()

/obj/structure/reagent_dispensers/ot_tank/proc/set_transfer_mode()
	if(reagents)
		reagents.reagent_flags = AMOUNT_VISIBLE|(dispensing ? DRAINABLE : REFILLABLE)
	update_icon()

/obj/structure/reagent_dispensers/ot_tank/on_reagent_change(changetype)
	. = ..()
	update_icon()

/obj/structure/reagent_dispensers/ot_tank/update_overlays()
	. = ..()
	. += ot_tank_overlays(src, dispensing, is_custom)

/obj/structure/reagent_dispensers/ot_tank/examine(mob/user)
	. = ..()
	. += span_notice("Transfer mode: [dispensing ? "Dispensing" : "Filling"]. Alt-click to switch.")

/obj/structure/reagent_dispensers/ot_tank/AltClick(mob/user)
	if(!ishuman(user) || !Adjacent(user) || !reagents)
		return ..()
	dispensing = !dispensing
	to_chat(user, span_notice("[src] is now [dispensing ? "dispensing" : "filling"]."))
	set_transfer_mode()
	return TRUE

/obj/structure/reagent_dispensers/ot_tank/ammonia
	name = "ammonia tank"
	desc = "A tank filled with ammonia gas."
	icon_state = "ammoniatank"
	list_reagents = list(/datum/reagent/ammonia = 1000)

/obj/structure/reagent_dispensers/ot_tank/sacid
	name = "sulphuric acid tank"
	desc = "A tank filled with sulphuric acid."
	icon_state = "sacidtank"
	list_reagents = list(/datum/reagent/toxin/acid = 1000)

/obj/structure/reagent_dispensers/ot_tank/pacid
	name = "polytrinic acid tank"
	desc = "A tank filled with polytrinic acid."
	icon_state = "pacidtank"
	list_reagents = list(/datum/reagent/toxin/acid/polyacid = 1000)

/// Empty tank for storing whatever chemicals are poured into it. Starts in filling mode.
/obj/structure/reagent_dispensers/ot_tank/custom
	name = "reagent tank"
	desc = "A reagent tank, typically used to store large quantities of chemicals."
	icon_state = "tank_normal"
	list_reagents = null
	dispensing = FALSE
	is_custom = TRUE

//Flammable tanks: subtypes of the fuel tank so they explode like one
/obj/structure/reagent_dispensers/fueltank/ot_flammable
	possible_transfer_amounts = list(1, 5, 10, 25, 50, 100, 200)
	/// TRUE = the tank pours its contents out, FALSE = it accepts reagents (alt-click to switch)
	var/dispensing = TRUE

/obj/structure/reagent_dispensers/fueltank/ot_flammable/Initialize(mapload)
	. = ..()
	set_transfer_mode()

/obj/structure/reagent_dispensers/fueltank/ot_flammable/proc/set_transfer_mode()
	if(reagents)
		reagents.reagent_flags = AMOUNT_VISIBLE|(dispensing ? DRAINABLE : REFILLABLE)
	update_icon()

/obj/structure/reagent_dispensers/fueltank/ot_flammable/on_reagent_change(changetype)
	. = ..()
	update_icon()

/obj/structure/reagent_dispensers/fueltank/ot_flammable/update_overlays()
	. = ..()
	. += ot_tank_overlays(src, dispensing, FALSE)

/obj/structure/reagent_dispensers/fueltank/ot_flammable/examine(mob/user)
	. = ..()
	. += span_notice("Transfer mode: [dispensing ? "Dispensing" : "Filling"]. Alt-click to switch.")

/obj/structure/reagent_dispensers/fueltank/ot_flammable/AltClick(mob/user)
	if(!ishuman(user) || !Adjacent(user) || !reagents)
		return ..()
	dispensing = !dispensing
	to_chat(user, span_notice("[src] is now [dispensing ? "dispensing" : "filling"]."))
	set_transfer_mode()
	return TRUE

/obj/structure/reagent_dispensers/fueltank/ot_flammable/ethanol
	name = "ethanol tank"
	desc = "A tank filled with ethanol. Command hopes you do not drink it all."
	icon = 'icons/obj/structures/ot_tanks.dmi'
	icon_state = "ethanoltank"
	list_reagents = list(/datum/reagent/consumable/ethanol = 1000)

/obj/structure/reagent_dispensers/fueltank/ot_flammable/methane
	name = "methane tank"
	desc = "A tank filled with methane gas. Does not smell like farts."
	icon = 'icons/obj/structures/ot_tanks.dmi'
	icon_state = "methanetank"
	list_reagents = list(/datum/reagent/methane = 1000)

/obj/structure/reagent_dispensers/fueltank/ot_flammable/hydrogen
	name = "hydrogen tank"
	desc = "A tank filled with hydrogen gas."
	icon = 'icons/obj/structures/ot_tanks.dmi'
	icon_state = "hydrogentank"
	list_reagents = list(/datum/reagent/hydrogen = 1000)

/obj/structure/reagent_dispensers/fueltank/ot_flammable/oxygen
	name = "oxygen tank"
	desc = "A tank filled with sweet, sweet oxygen."
	icon = 'icons/obj/structures/ot_tanks.dmi'
	icon_state = "oxygentank"
	list_reagents = list(/datum/reagent/oxygen = 1000)

//Methane did not exist as a reagent in this build
/datum/reagent/methane
	burncolor = "#00a5ff"
	burncolormod = 1.5
	chemfiresupp = TRUE
	explosive = TRUE
	power = 0.15
	properties = list(PROPERTY_FLOWING = 3, PROPERTY_VISCOUS = 3, PROPERTY_FUELING = 2)
	name = "Methane"
	description = "A colorless, odorless, highly flammable gas."
	reagent_state = GAS
	color = "#808080"
	custom_metabolism = REAGENTS_METABOLISM * 0.05
	taste_multi = 0

//OT uniform
/obj/item/clothing/under/marine/officer/engi/ot
	name = "ordnance engineer uniform"
	desc = "A uniform for a professional bomb maker. It has shards of light Kevlar to help protect against stabbing weapons, bullets, and shrapnel from explosions. Padded with extra plates to take the brunt force of an explosion."
	icon = 'icons/obj/clothing/uniforms/ot_uniform.dmi'
	icon_state = "ot_jumpsuit"
	worn_icon_state = "ot_jumpsuit"
	worn_icon_list = list(
		slot_w_uniform_str = 'icons/mob/clothing/uniforms/ot_uniform.dmi',
		slot_l_hand_str = 'icons/mob/inhands/items_lefthand_1.dmi',
		slot_r_hand_str = 'icons/mob/inhands/items_righthand_1.dmi',
	)
	adjustment_variants = list()

//Debug/test room vendor: no power, no access check
/obj/machinery/vending/ordnance_workshop/debug
	use_power = NO_POWER_USE
	req_access = null

//Assemblies that come ready to attach. Stock assemblies spawn "secured", and two secured devices refuse to join.
/obj/item/assembly/igniter/unsecured
	secured = FALSE

/obj/item/assembly/timer/unsecured
	secured = FALSE

/obj/item/assembly/prox_sensor/unsecured
	secured = FALSE

/obj/item/assembly/signaler/unsecured
	secured = FALSE

//Ordnance Lathe: OT fabricator for casings, containers and triggers (port of the CM-SS13 Armylathe, simplified)
//Ordnance lathe, adapted from the CM-SS13 autolathe/armylathe (queue, categories, multipliers, search, material bars)
#define OT_LATHE_FAILED 0
#define OT_LATHE_START_PRINTING 1
#define OT_LATHE_QUEUED 2
#define OT_LATHE_MAX_QUEUE 8

/datum/autolathe/recipe
	var/name = "object"
	var/path
	/// material = amount
	var/list/resources
	var/category
	var/is_stack = FALSE

//Costs are the CM item matter (4250 / 7000 metal) scaled to our 100 units per sheet (CM sheet = 3750)
/datum/autolathe/recipe/ot_casing
	name = "M40 Grenade Casing"
	path = /obj/item/explosive/grenade/custom
	resources = list("metal" = 113)
	category = "Explosives"

/datum/autolathe/recipe/ot_casing_large
	name = "M15 Grenade Casing"
	path = /obj/item/explosive/grenade/custom/large
	resources = list("metal" = 187)
	category = "Explosives"

//CM item matter 3750 metal = 100 units here
/datum/autolathe/recipe/ot_mine
	name = "M20 Mine Casing"
	path = /obj/item/explosive/mine/custom
	resources = list("metal" = 100)
	category = "Explosives"

//CM item matter 7500 metal (tube) and 11250 metal (warhead)
/datum/autolathe/recipe/ot_rocket_tube
	name = "84mm Rocket Tube"
	path = /obj/item/ammo_magazine/rocket/custom
	resources = list("metal" = 200)
	category = "Explosives"

/datum/autolathe/recipe/ot_rocket_warhead
	name = "84mm Rocket Warhead"
	path = /obj/item/explosive/warhead/rocket
	resources = list("metal" = 300)
	category = "Explosives"

//CM item matter 18750 metal (shell) and 11250 metal (warhead)
/datum/autolathe/recipe/ot_mortar_shell
	name = "80mm Custom Mortar Shell"
	path = /obj/item/mortal_shell/custom
	resources = list("metal" = 500)
	category = "Explosives"

/datum/autolathe/recipe/ot_mortar_warhead
	name = "80mm Mortar Warhead"
	path = /obj/item/explosive/warhead/mortar
	resources = list("metal" = 300)
	category = "Explosives"

//CM item matter is 7500 metal + 2000 plastic; this lathe has no plastic yet, so only the metal part (2 sheets) is charged
/datum/autolathe/recipe/ot_c4
	name = "C4 Plastic Casing"
	path = /obj/item/explosive/plastique/custom
	resources = list("metal" = 200)
	category = "Explosives"

/datum/autolathe/recipe/ot_beaker
	name = "Glass beaker"
	path = /obj/item/reagent_containers/glass/beaker
	resources = list("glass" = 100)
	category = "Glassware"

/datum/autolathe/recipe/ot_beaker_large
	name = "Large glass beaker"
	path = /obj/item/reagent_containers/glass/beaker/large
	resources = list("glass" = 200)
	category = "Glassware"

/datum/autolathe/recipe/ot_bucket
	name = "Bucket"
	path = /obj/item/reagent_containers/glass/bucket
	resources = list("metal" = 53) //CM: matter metal 2000 of 3750 per sheet
	category = "Glassware"

/datum/autolathe/recipe/ot_hand_labeler
	name = "Hand labeler"
	path = /obj/item/tool/hand_labeler
	resources = list("metal" = 3) //CM: matter metal 125 of 3750 per sheet
	category = "Tools"

/datum/autolathe/recipe/ot_igniter
	name = "Igniter"
	path = /obj/item/assembly/igniter/unsecured
	resources = list("metal" = 50)
	category = "Devices and Components"

/datum/autolathe/recipe/ot_signaler
	name = "Signaller"
	path = /obj/item/assembly/signaler/unsecured
	resources = list("metal" = 50)
	category = "Devices and Components"

/datum/autolathe/recipe/ot_timer
	name = "Timer"
	path = /obj/item/assembly/timer/unsecured
	resources = list("metal" = 50)
	category = "Devices and Components"

/datum/autolathe/recipe/ot_prox
	name = "Proximity sensor"
	path = /obj/item/assembly/prox_sensor/unsecured
	resources = list("metal" = 50, "glass" = 25)
	category = "Devices and Components"

/datum/autolathe/recipe/ot_cable
	name = "Cable coil"
	path = /obj/item/stack/cable_coil
	resources = list("metal" = 25)
	category = "Tools"
	is_stack = TRUE

/datum/autolathe/recipe/ot_screwdriver
	name = "Screwdriver"
	path = /obj/item/tool/screwdriver
	resources = list("metal" = 50)
	category = "Tools"

/obj/machinery/ordnance_lathe
	name = "\improper Ordnance Lathe"
	desc = "A specialized autolathe made for printing grenade casings, chemistry glassware and triggers."
	icon = 'icons/obj/machines/ot_lathe.dmi'
	icon_state = "armylathe"
	density = TRUE
	anchored = TRUE
	use_power = NO_POWER_USE
	resistance_flags = XENO_DAMAGEABLE
	var/list/stored_material = list("metal" = 0, "glass" = 0)
	/// stored_material minus what is already reserved by the queue
	var/list/projected_stored_material
	var/list/storage_capacity = list("metal" = 30000, "glass" = 30000)
	/// units of material per inserted sheet
	var/static/material_per_sheet = 100
	var/static/list/recipes
	var/static/list/categories
	/// data list of each printable item (for tgui)
	var/list/printables = list()
	var/restrict_to_ot = TRUE
	var/busy = FALSE
	/// queue of list(recipe, multiplier) printed after the current one
	var/list/queue = list()
	var/list/currently_making_data = list()

/obj/machinery/ordnance_lathe/Initialize(mapload)
	. = ..()
	if(isnull(recipes))
		recipes = list()
		categories = list()
		for(var/R in subtypesof(/datum/autolathe/recipe))
			var/datum/autolathe/recipe/recipe = new R
			recipes += recipe
			categories |= recipe.category
	projected_stored_material = stored_material.Copy()
	update_printables()

/obj/machinery/ordnance_lathe/examine(mob/user)
	. = ..()
	. += span_notice("It holds [stored_material["metal"]] units of metal and [stored_material["glass"]] units of glass. One sheet is [material_per_sheet] units.")

/obj/machinery/ordnance_lathe/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/stack/sheet/metal))
		return load_sheets(I, user, "metal")
	if(istype(I, /obj/item/stack/sheet/glass))
		return load_sheets(I, user, "glass")
	return ..()

/obj/machinery/ordnance_lathe/proc/load_sheets(obj/item/stack/sheet/S, mob/user, material)
	var/take = min(S.amount, round((storage_capacity[material] - stored_material[material]) / material_per_sheet))
	if(take <= 0)
		to_chat(user, span_warning("[src] is full. Please remove material from [src] in order to insert more."))
		return TRUE
	if(!S.use(take))
		return TRUE
	stored_material[material] += take * material_per_sheet
	projected_stored_material[material] += take * material_per_sheet
	to_chat(user, span_notice("You fill [src] with [take] sheet\s."))
	update_printables()
	SStgui.update_uis(src)
	return TRUE

/obj/machinery/ordnance_lathe/proc/can_operate(mob/user)
	if(!restrict_to_ot)
		return TRUE
	var/mob/living/living_user = user
	var/datum/job/user_job = istype(living_user) ? living_user.job : null
	return user_job?.title == ORDNANCE_TECH

/obj/machinery/ordnance_lathe/interact(mob/user)
	. = ..()
	if(.)
		return
	if(!can_operate(user))
		to_chat(user, span_warning("You have no idea how to operate the [name]."))
		return TRUE
	ui_interact(user)
	return TRUE

/obj/machinery/ordnance_lathe/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "OrdnanceLathe", "[capitalize(name)] control panel")
		ui.open()

/obj/machinery/ordnance_lathe/ui_data(mob/user)
	var/list/data = list()
	if(length(queue))
		var/list/queue_list = list()
		var/i = 0
		for(var/list/params in queue)
			i++
			var/datum/autolathe/recipe/making = params[1]
			queue_list += list(list("name" = making.name, "multiplier" = params[2], "index" = i))
		data["queued"] = queue_list
	else
		data["queued"] = null
	data["currently_making"] = length(currently_making_data) ? currently_making_data : null
	data["materials"] = stored_material
	data["printables"] = printables
	return data

/obj/machinery/ordnance_lathe/ui_static_data(mob/user)
	var/list/data = list()
	var/list/catslist = list("All")
	catslist.Add(categories)
	data["selectable_categories"] = catslist
	data["capacity"] = storage_capacity
	data["queuemax"] = OT_LATHE_MAX_QUEUE
	return data

/obj/machinery/ordnance_lathe/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	var/mob/user = ui.user
	if(!can_operate(user))
		return TRUE
	switch(action)
		if("cancel")
			var/index = text2num(params["index"])
			if(index < 1 || index > length(queue))
				return
			var/list/to_del = queue[index]
			var/datum/autolathe/recipe/making = to_del[1]
			var/multiplier = to_del[2]
			if(making.name != params["name"] || multiplier != text2num(params["multiplier"]))
				return
			for(var/material in making.resources)
				projected_stored_material[material] = min(projected_stored_material[material] + (making.resources[material] * multiplier), storage_capacity[material])
			to_chat(user, span_notice("Removed the item \"[making.name]\" from the queue."))
			queue -= list(to_del)
			update_printables()
			return TRUE
		if("make")
			var/index = text2num(params["index"])
			var/multiplier = text2num(params["multiplier"])
			if(!ishuman(user))
				return
			var/datum/autolathe/recipe/making
			if(index > 0 && index <= length(recipes))
				making = recipes[index]
			if(!making || multiplier < 1 || multiplier > 100)
				return
			if(making.is_stack)
				if(try_queue(user, making, multiplier) == OT_LATHE_START_PRINTING)
					start_printing()
				return TRUE
			for(var/i in 1 to multiplier)
				var/result = try_queue(user, making)
				switch(result)
					if(OT_LATHE_FAILED)
						return
					if(OT_LATHE_START_PRINTING)
						start_printing()
			return TRUE

/obj/machinery/ordnance_lathe/proc/try_queue(mob/living/carbon/human/user, datum/autolathe/recipe/making, multiplier = 1)
	if(length(queue) >= OT_LATHE_MAX_QUEUE)
		to_chat(user, span_danger("The [name] has queued the maximum number of operations. Please wait for completion of current operation."))
		return OT_LATHE_FAILED
	for(var/material in making.resources)
		if(projected_stored_material[material] && projected_stored_material[material] >= (making.resources[material] * multiplier))
			continue
		to_chat(user, span_danger("The [name] does not have the materials to create \the [making.name]."))
		return OT_LATHE_FAILED
	for(var/material in making.resources)
		projected_stored_material[material] = max(0, projected_stored_material[material] - (making.resources[material] * multiplier))
	queue += list(list(making, multiplier, get_step(loc, get_dir(src, user))))
	if(busy)
		to_chat(user, span_notice("Added the item \"[making.name]\" to the queue."))
		update_printables()
		return OT_LATHE_QUEUED
	return OT_LATHE_START_PRINTING

/obj/machinery/ordnance_lathe/proc/start_printing()
	set waitfor = FALSE
	busy = TRUE
	while(length(queue))
		var/list/print_params = queue[1]
		queue -= list(print_params)
		print_item(arglist(print_params))
	busy = FALSE

/obj/machinery/ordnance_lathe/proc/print_item(datum/autolathe/recipe/making, multiplier, turf/make_loc)
	for(var/material in making.resources)
		if(isnull(stored_material[material]) || stored_material[material] < (making.resources[material] * multiplier))
			visible_message("The [name] beeps rapidly, unable to print the current item \"[making.name]\".")
			return
	for(var/material in making.resources)
		stored_material[material] = max(0, stored_material[material] - (making.resources[material] * multiplier))
	update_printables()
	currently_making_data = list("name" = making.name, "multiplier" = multiplier)
	SStgui.update_uis(src)
	//Print speed based on w_class
	var/obj/item/item = making.path
	var/print_speed = clamp(initial(item.w_class), 2, 5) SECONDS
	icon_state = "armylathe_n"
	playsound(src, 'sound/machines/print.ogg', 25)
	sleep(print_speed)
	playsound(src, 'sound/machines/print_off.ogg', 25)
	icon_state = "armylathe"
	currently_making_data = list()
	SStgui.update_uis(src)
	if(QDELETED(src))
		return
	var/obj/item/I = new making.path(make_loc || get_turf(src))
	if(multiplier > 1 && istype(I, /obj/item/stack))
		var/obj/item/stack/S = I
		S.amount = multiplier

/obj/machinery/ordnance_lathe/proc/update_printables()
	var/index = 0
	var/max_print_amt
	var/print_amt
	printables = list()
	for(var/datum/autolathe/recipe/R in recipes)
		index++
		var/list/print_data = list()
		print_data["name"] = R.name
		print_data["index"] = index
		print_data["can_make"] = TRUE
		print_data["materials"] = list()
		print_data["multipliers"] = null
		print_data["has_multipliers"] = FALSE
		print_data["hidden"] = FALSE
		print_data["recipe_category"] = R.category
		max_print_amt = -1
		if(!LAZYLEN(R.resources))
			print_data["materials"] = "No resources required"
		else
			for(var/material in R.resources)
				if(isnull(projected_stored_material[material]) || projected_stored_material[material] < R.resources[material])
					print_data["can_make"] = FALSE
					max_print_amt = 0
				else
					print_amt = FLOOR(projected_stored_material[material] / R.resources[material], 1)
				if(print_data["can_make"] && max_print_amt < 0 || max_print_amt > print_amt)
					max_print_amt = print_amt
				print_data["materials"][material] = "[R.resources[material]] [material]"
			if(print_data["can_make"] && max_print_amt > 1)
				print_data["has_multipliers"] = TRUE
				print_data["multipliers"] = list()
				var/max = max_print_amt
				if(R.is_stack)
					for(var/i = 5; i < max_print_amt; i += i) //5,10,20,40...
						print_data["multipliers"]["[i]"] = i
				else
					max = min(max_print_amt, OT_LATHE_MAX_QUEUE)
					for(var/i in 2 to (max - 1))
						print_data["multipliers"]["[i]"] = i
				print_data["multipliers"]["[max]"] = max
		printables += list(print_data)
	SStgui.update_uis(src)

/// Test version: no job lock and some material loaded
/obj/machinery/ordnance_lathe/debug
	restrict_to_ot = FALSE
	stored_material = list("metal" = 10000, "glass" = 10000)


//Reagent canisters for refilling the storage tanks, ported from CM-SS13 (glass.dm /canister). Sprites from CM tank.dmi.
/obj/item/reagent_containers/glass/canister
	name = "Hydrogen canister"
	desc = "A canister containing pressurized hydrogen. Can be used to refill storage tanks."
	icon = 'icons/obj/items/ot_canister.dmi'
	icon_state = "canister_hydrogen"
	worn_icon_state = "canister_hydrogen"
	amount_per_transfer_from_this = 100
	possible_transfer_amounts = list(50, 100, 200, 300, 400)
	volume = 400
	list_reagents = list(/datum/reagent/hydrogen = 400)

/// CM: canisters only work on dispensers/tanks, and "you can't spill a canister"
/obj/item/reagent_containers/glass/canister/afterattack(obj/target, mob/user, proximity)
	if(!istype(target, /obj/structure/reagent_dispensers))
		return
	return ..()

/obj/item/reagent_containers/glass/canister/try_splash(mob/user, atom/target)
	return

/obj/item/reagent_containers/glass/canister/ammonia
	name = "Ammonia canister"
	desc = "A canister containing pressurized ammonia. Can be used to refill storage tanks."
	icon_state = "canister_ammonia"
	worn_icon_state = "canister_ammonia"
	list_reagents = list(/datum/reagent/ammonia = 400)

/obj/item/reagent_containers/glass/canister/methane
	name = "Methane canister"
	desc = "A canister containing pressurized methane. Can be used to refill storage tanks."
	icon_state = "canister_methane"
	worn_icon_state = "canister_methane"
	list_reagents = list(/datum/reagent/methane = 400)

/obj/item/reagent_containers/glass/canister/pacid
	name = "Polytrinic acid canister"
	desc = "A canister containing pressurized polytrinic acid. Can be used to refill storage tanks."
	icon_state = "canister_pacid"
	worn_icon_state = "canister_pacid"
	list_reagents = list(/datum/reagent/toxin/acid/polyacid = 400)

/obj/item/reagent_containers/glass/canister/oxygen
	name = "Oxygen canister"
	desc = "A canister containing pressurized oxygen. Can be used to refill storage tanks."
	icon_state = "canister_oxygen"
	worn_icon_state = "canister_oxygen"
	list_reagents = list(/datum/reagent/oxygen = 400)


//Demolitions scanner, ported from CM-SS13 (scanners.dm /demo_scanner). Flamer tank, rocket and mortar branches are not ported: those items do not exist here yet.
/obj/item/demolitions_scanner
	name = "demolitions scanner"
	desc = "A hand-held specially designed reagent scanner meant for analyzing bombs. It can report explosive and fire hazards from chemical containers and explosive casings, including explosive and fire intensity. However, it can not predict effects such as shrapnel or burn duration nor predict hazards caused from immediate chemical reactions."
	icon = 'icons/obj/items/ot_scanner.dmi'
	icon_state = "demolitions_scanner"
	w_class = WEIGHT_CLASS_SMALL
	atom_flags = CONDUCT
	equip_slot_flags = ITEM_SLOT_BELT
	throwforce = 5
	throw_speed = 5
	throw_range = 20
	var/scan_name = ""
	var/dat = ""
	var/ex_potential = 0
	var/int_potential = 0
	var/rad_potential = 0
	var/datum/reagents/holder

/obj/item/demolitions_scanner/afterattack(atom/target, mob/user, proximity)
	if(!proximity || user.stat || !isobj(target))
		return
	if(user.skills.getRating(SKILL_ENGINEER) < SKILL_ENGINEER_METAL)
		to_chat(user, span_warning("You do not know how to use the [name]."))
		return
	var/obj/O = target
	scan_name = O.name
	dat = ""
	ex_potential = 0
	int_potential = 0
	rad_potential = 0
	holder = null

	if(istype(O, /obj/item/explosive/grenade/custom))
		var/obj/item/explosive/grenade/custom/E = O
		holder = E.reagents
		for(var/obj/container in E.containers)
			scan(container)
	else if(istype(O, /obj/item/explosive))
		to_chat(user, span_notice("ERROR: This brand of explosive is under data protection. Scan has been cancelled."))
		return
	else
		scan(O)
		if(O.reagents)
			holder = O.reagents
	if(dat && holder)
		if(ex_potential)
			dat += span_warning("<br>EXPLOSIVE HAZARD: ignition will create explosive detonation.<br>Potential detonation power: [min(ex_potential, holder.max_ex_power)]")
		if(int_potential)
			dat += span_danger("<br>FIRE HAZARD: ignition will create chemical fire.<br>Expected fire intensity rating of [min(max(int_potential, holder.min_fire_int), holder.max_fire_int)] in a [min(max(rad_potential, holder.min_fire_rad), holder.max_fire_rad)] meter radius.")
		to_chat(user, span_notice("Chemicals found: [dat]"))
	else
		to_chat(user, span_notice("No active chemical agents found in [O]."))

/obj/item/demolitions_scanner/proc/scan(obj/O)
	if(QDELETED(O.reagents))
		return
	for(var/datum/reagent/R in O.reagents.reagent_list)
		dat += span_notice("<br>[R.name]: [R.volume]u")
		if(R.explosive)
			ex_potential += R.volume * R.power
		if(R.chemfiresupp)
			int_potential += R.intensitymod * R.volume
			rad_potential += R.radiusmod * R.volume

/obj/item/demolitions_scanner/attack_self(mob/user)
	. = ..()
	if(.)
		return
	if(!dat)
		to_chat(user, span_notice("No scan data available."))
		return
	if(tgui_alert(user, "Print latest scan?", scan_name, list("Yes", "No")) != "Yes")
		return
	var/obj/item/paper/printing = new
	printing.name = scan_name
	printing.info = "Chemicals found: [dat]"
	user.put_in_hands(printing)


//Ready-filled beakers and the materials closet, ported from CM-SS13 (glass.dm / closets/secure/engineering.dm "workshop materials").
/obj/item/reagent_containers/glass/beaker/ethanol
	name = "ethanol beaker"
	list_reagents = list(/datum/reagent/consumable/ethanol = 60)

/obj/item/reagent_containers/glass/beaker/large/phosphorus
	name = "phosphorus beaker"
	list_reagents = list(/datum/reagent/phosphorus = 120)

/obj/item/reagent_containers/glass/beaker/large/lithium
	name = "lithium beaker"
	list_reagents = list(/datum/reagent/lithium = 120)

/obj/item/reagent_containers/glass/beaker/large/sodiumchloride
	name = "sodium chloride beaker"
	list_reagents = list(/datum/reagent/consumable/sodiumchloride = 120)

/obj/item/reagent_containers/glass/beaker/large/potassiumchloride
	name = "potassium chloride beaker"
	list_reagents = list(/datum/reagent/toxin/potassium_chloride = 120)

//Uses the welding locker sprites: the CM "secureenggen" ones do not exist in this build
/obj/structure/closet/secure_closet/engineering_welding/ot_materials
	name = "workshop materials"

/obj/structure/closet/secure_closet/engineering_welding/ot_materials/PopulateContents()
	new /obj/item/reagent_containers/glass/canister/pacid(src)
	new /obj/item/reagent_containers/glass/canister/methane(src)
	new /obj/item/reagent_containers/glass/canister/ammonia(src)
	new /obj/item/reagent_containers/glass/canister/oxygen(src)
	for(var/i in 1 to 4)
		new /obj/item/reagent_containers/glass/beaker/large/phosphorus(src)
	new /obj/item/reagent_containers/glass/beaker/ethanol(src)
	new /obj/item/reagent_containers/glass/beaker/large/lithium(src)
	new /obj/item/reagent_containers/glass/beaker/large/sodiumchloride(src)
	new /obj/item/reagent_containers/glass/beaker/large/potassiumchloride(src)


//Industry freezer, ported from CM-SS13 (closets/secure/freezer.dm). Formaldehyde and water in containers left inside slowly become paraformaldehyde while the door stays closed.
//Adaptation: CM spawns a hidden /obj/structure/machinery/paraform_cooler just to get processing; here the freezer processes itself. CM's ACCESS_MARINE_OT does not exist, the chemistry access is used like in the OT vendor.
/obj/structure/closet/secure_closet/freezer/industry
	name = "Industry Freezer"
	desc = "A powerful fine-tuned freezer used to polymerize chemicals in the cold. This one is set to the perfect temperature for paraformaldehyde polymerization. The freezer must be kept closed for polymerization."
	req_access = list(ACCESS_MARINE_CHEMISTRY)
	var/cooldown = 5
	var/list/polymerization_recipe = list(/datum/reagent/formaldehyde = 3, /datum/reagent/water = 3)

/obj/structure/closet/secure_closet/freezer/industry/Initialize(mapload)
	. = ..()
	START_PROCESSING(SSobj, src)

/obj/structure/closet/secure_closet/freezer/industry/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/structure/closet/secure_closet/freezer/industry/process()
	if(opened)
		return
	if(cooldown)
		cooldown--
		return
	cooldown = 5
	var/containers = 0
	var/containers_ready = FALSE
	for(var/obj/item/reagent_containers/glass/container in contents)
		if(container.reagents.replace_with(polymerization_recipe, /datum/reagent/paraformaldehyde, 3))
			containers++
			if(!container.reagents.has_reagent(/datum/reagent/formaldehyde, 3) || !container.reagents.has_reagent(/datum/reagent/water, 3))
				containers_ready = TRUE
		if(containers > 3)
			break
	if(containers_ready) //at least 1 container has finished, ring the bell
		playsound(loc, 'sound/machines/ding.ogg', 150)


//Industrial chemical mixer and grinder, ported from CM-SS13 (chem_master.dm industry_mixer, reagent_grinder.dm industrial).
//Sprites from CM (science_machines.dmi / kitchen.dmi), copied into ot_mixer.dmi / ot_grinder.dmi.
/obj/machinery/chem_master/industry_mixer
	name = "Industrial Chemical Mixer"
	icon = 'icons/obj/machines/ot_mixer.dmi'
	icon_state = "industry_mixer0"
	base_state = "industry_mixer"
	industrial = TRUE
	max_pill_count = 0

/// CM: job_check = OT and engineer skill. Same rule as the ordnance lathe, with the PLASTEEL level standing in for CM "trained"
/obj/machinery/chem_master/industry_mixer/can_operate(mob/living/user)
	var/datum/job/user_job = istype(user) ? user.job : null
	if(user_job?.title != ORDNANCE_TECH)
		balloon_alert(user, "Only an Ordnance Technician can use this")
		return FALSE
	if(user.skills.getRating(SKILL_ENGINEER) < SKILL_ENGINEER_PLASTEEL)
		balloon_alert(user, "Not trained enough")
		return FALSE
	return TRUE

/obj/machinery/reagentgrinder/industrial
	name = "Industrial Grinder"
	desc = "A heavy-duty variant of the all-in-one grinder meant for grinding large amounts of industrial material. Not food safe."
	icon = 'icons/obj/machines/ot_grinder.dmi'
	icon_state = "industry1"
	limit = 30
	//CM list; there are no aluminum / copper sheets in TGMC so those two entries are left out
	blend_items = list(
		/obj/item/stack/sheet/mineral/phoron = list(/datum/reagent/toxin/phoron = 20),
		/obj/item/stack/sheet/mineral/uranium = list(/datum/reagent/uranium = 20),
		/obj/item/stack/sheet/mineral/iron = list(/datum/reagent/iron = 60),
		/obj/item/stack/sheet/mineral/silver = list(/datum/reagent/silver = 60),
		/obj/item/stack/sheet/mineral/gold = list(/datum/reagent/gold = 60),
		/obj/item/stack/sheet/metal = list(/datum/reagent/iron = 60),
		/obj/item/reagent_containers/food/snacks/grown/corn = list(/datum/reagent/consumable/cornoil = 0),
	)
	juice_items = list()

/obj/machinery/reagentgrinder/industrial/Initialize(mapload)
	. = ..()
	//CM: comes with a bucket instead of the large beaker
	QDEL_NULL(beaker)
	beaker = new /obj/item/reagent_containers/glass/bucket(src)
	update_icon()

/obj/machinery/reagentgrinder/industrial/update_icon_state()
	. = ..()
	icon_state = "industry"+num2text(!isnull(beaker))
