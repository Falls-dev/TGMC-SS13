/datum/crafting_recipe
	/// in-game display name
	/// Optional, if not set uses result name
	var/name
	/// description displayed in game
	/// Optional, if not set uses result desc
	var/desc
	///type paths of items consumed associated with how many are needed
	var/list/reqs = list()
	///type paths of items explicitly not allowed as an ingredient
	var/list/blacklist = list()
	///type path of item resulting from this craft
	var/result
	/// String defines of items needed but not consumed. Lazy list.
	var/list/tool_behaviors
	/// Type paths of items needed but not consumed. Lazy list.
	var/list/tool_paths
	///time in seconds. Remember to use the SECONDS define!
	var/time = 3 SECONDS
	///type paths of items that will be forceMoved() into the result, or added to the reagents of it
	var/list/parts = list()
	///like tool_behaviors but for reagents
	var/list/chem_catalysts = list()
	///where it shows up in the crafting UI
	var/category
	///Required machines for the craft, set the assigned value of the typepath to CRAFTING_MACHINERY_CONSUME or CRAFTING_MACHINERY_USE. Lazy associative list: type_path key -> flag value.
	var/list/machinery
	///Required structures for the craft, set the assigned value of the typepath to CRAFTING_STRUCTURE_CONSUME or CRAFTING_STRUCTURE_USE. Lazy associative list: type_path key -> flag value.
	var/list/structures
	/// Bitflag of additional placement checks required to place. (STACK_CHECK_CARDINALS|STACK_CHECK_ADJACENT|STACK_CHECK_TRAM_FORBIDDEN|STACK_CHECK_TRAM_EXCLUSIVE)
	var/placement_checks = NONE
	/// Steps needed to achieve the result
	var/list/steps
	/// Whether the result can be crafted with a crafting menu button
	var/non_craftable
	/// Chemical reaction described in the recipe
	var/datum/chemical_reaction/reaction
	/// Resulting amount (for stacks only)
	var/result_amount
	/// Whether we should delete the contents of the crafted storage item (Only works with storage items, used for ammo boxes, donut boxes, internals boxes, etc)
	var/delete_contents = TRUE
	///whether only people with sufficient construction skill can build this.
	var/skill_req = SKILL_CONSTRUCTION_DEFAULT

	///crafting_flags var to hold bool values
	var/crafting_flags = CRAFT_CHECK_DENSITY

/datum/crafting_recipe/New()
	if(!name && result)
		var/atom/atom_result = result
		name = initial(atom_result.name)

	if(!(result in reqs))
		blacklist += result
	if(tool_behaviors)
		tool_behaviors = string_list(tool_behaviors)
	if(tool_paths)
		tool_paths = string_list(tool_paths)

/datum/crafting_recipe/stack/New(obj/item/stack/material, datum/stack_recipe/stack_recipe)
	if(!material || !stack_recipe || !stack_recipe.result_type)
		stack_trace("Invalid stack recipe [stack_recipe]")
		return
	..()

	src.name = stack_recipe.title
	src.time = stack_recipe.time
	src.result = stack_recipe.result_type
	src.result_amount = stack_recipe.res_amount
	src.reqs[material] = stack_recipe.req_amount
	src.category = stack_recipe.category || CAT_MISC
	src.crafting_flags = stack_recipe.crafting_flags
	src.placement_checks = stack_recipe.placement_checks
	src.skill_req = stack_recipe.skill_req

/**
 * Run custom pre-craft checks for this recipe, don't add feedback messages in this because it will spam the client
 *
 * user: The /mob that initiated the crafting
 * collected_requirements: A list of lists of /obj/item instances that satisfy reqs. Top level list is keyed by requirement path.
 */
/datum/crafting_recipe/proc/check_requirements(mob/user, list/collected_requirements)
	return TRUE

/datum/crafting_recipe/proc/on_craft_completion(mob/user, atom/result)
	return

/// Additional UI data to be passed to the crafting UI for this recipe
/datum/crafting_recipe/proc/crafting_ui_data()
	return list()

/datum/crafting_recipe/mosin_obrez
	name = "Cut down a Mosin into an Obrez"
	desc = "Unload an ordinary Mosin and remove its removable attachments before cutting it down with a welder. The factory stock can stay."
	reqs = list(/obj/item/weapon/gun/shotgun/pump/bolt = 1)
	tool_behaviors = list(TOOL_WELDER)
	result = /obj/item/weapon/gun/shotgun/pump/bolt/obrez/crafted
	time = 10 SECONDS
	category = CAT_WEAPON_RANGED

/datum/crafting_recipe/improvised_bow
	reqs = list(/obj/item/stack/sheet/wood = 25, /obj/item/stack/cable_coil = 30)
	result = /obj/item/weapon/gun/bow
	time = 10 SECONDS
	category = CAT_WEAPON_RANGED

/datum/crafting_recipe/wooden_arrows
	name = "Wooden arrows (7)"
	reqs = list(/obj/item/stack/sheet/wood = 10)
	result = /obj/item/arrow/wood
	time = 10 SECONDS
	category = CAT_WEAPON_AMMO
	/// Includes the first arrow produced by the crafting system.
	var/arrow_count = 7

/datum/crafting_recipe/wooden_arrows/on_craft_completion(mob/user, atom/result)
	for(var/i in 1 to arrow_count - 1)
		new result.type(get_turf(result))

/datum/crafting_recipe/wooden_arrows/metal
	name = "Metal arrows (5)"
	reqs = list(/obj/item/stack/sheet/metal = 5)
	tool_behaviors = list(TOOL_WELDER)
	result = /obj/item/arrow/metal
	arrow_count = 5

/datum/crafting_recipe/mosin_obrez/New()
	. = ..()
	for(var/gun_type in subtypesof(/obj/item/weapon/gun/shotgun/pump/bolt))
		if(gun_type != /obj/item/weapon/gun/shotgun/pump/bolt/unscoped)
			blacklist |= gun_type

/datum/crafting_recipe/mosin_obrez/check_requirements(mob/user, list/collected_requirements)
	for(var/obj/item/weapon/gun/shotgun/pump/bolt/rifle in collected_requirements[/obj/item/weapon/gun/shotgun/pump/bolt])
		if(!rifle.can_cut_to_obrez())
			return FALSE
	return TRUE

/datum/crafting_recipe/obrez_mag
	name = "Obrez 15-round magazine (empty)"
	desc = "Rework a magazine with ten metal sheets and a welder. The finished magazine is empty."
	reqs = list(/obj/item/stack/sheet/metal = 10, /obj/item/ammo_magazine = 1)
	tool_behaviors = list(TOOL_WELDER)
	result = /obj/item/ammo_magazine/rifle/obrez_mag
	time = 10 SECONDS
	category = CAT_WEAPON_AMMO

/datum/crafting_recipe/obrez_mag/on_craft_completion(mob/user, atom/result)
	var/obj/item/ammo_magazine/magazine = result
	magazine.current_rounds = 0
	magazine.update_icon()

/datum/crafting_recipe/obrez_mag/buckshot
	name = "Mosin 10-shell buckshot magazine (empty)"
	result = /obj/item/ammo_magazine/rifle/obrez_mag_s

/datum/crafting_recipe/mosin_buckshot_barrel
	name = "Mosin buckshot barrel"
	reqs = list(/obj/item/stack/sheet/metal = 15, /obj/item/mosin_barrel = 1)
	tool_behaviors = list(TOOL_WELDER)
	result = /obj/item/mosin_barrel/buckshot
	time = 10 SECONDS
	category = CAT_WEAPON_RANGED
