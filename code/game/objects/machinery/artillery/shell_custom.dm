//Custom 80mm mortar shell, ported from CM-SS13 (mortar_shells.dm /obj/item/mortar_shell/custom).
//Adaptations to the TGMC mortar:
//- the mortar deletes the shell as soon as it is loaded and fires later, so the warhead is handed to the projectile when it is fired (custom_shell.load_projectile)
//  and the shell keeps its warhead out of the deletion (Destroy moves it to nullspace instead of deleting it)
//- CM skill TRAINED -> TGMC SKILL_ENGINEER_PLASTEEL (same level 2)
//Not ported: the camera warhead, the fuel only decides in CM whether the shell survives and deploys a camera, here the fuel slot and the sprites are kept without an effect,
//the burning shell cook-off (can_explode / handle_fire).

/atom/movable/projectile
	/// Warhead of a custom mortar shell, goes off where the shell lands
	var/obj/item/explosive/warhead/mortar/mortar_warhead

/obj/item/mortal_shell/custom
	name = "\improper 80mm custom mortar shell"
	desc = "An 80mm mortar shell."
	icon = 'icons/obj/items/ot_mortar_shell.dmi'
	icon_state = "mortar_ammo_custom"
	ammo_type = /datum/ammo/mortar/custom
	var/obj/item/explosive/warhead/mortar/warhead
	var/obj/item/reagent_containers/glass/fuel
	var/fuel_requirement = 60
	var/fuel_type = /datum/reagent/hydrogen
	var/locked = FALSE

/obj/item/mortal_shell/custom/Destroy()
	//the mortar deletes the shell right after loading, the warhead and fuel must outlive it
	warhead?.moveToNullspace()
	fuel?.moveToNullspace()
	return ..()

/obj/item/mortal_shell/custom/examine(mob/user)
	. = ..()
	if(fuel)
		. += span_notice("Contains fuel.")
	if(warhead)
		. += span_notice("Contains a warhead.")

/obj/item/mortal_shell/custom/attack_self(mob/user)
	if(locked)
		return
	if(warhead)
		user.put_in_hands(warhead)
		warhead = null
	else if(fuel)
		user.put_in_hands(fuel)
		fuel = null
	icon_state = initial(icon_state)

/obj/item/mortal_shell/custom/attackby(obj/item/W, mob/user, params)
	if(user.skills.getRating(SKILL_ENGINEER) < SKILL_ENGINEER_PLASTEEL)
		to_chat(user, span_warning("You do not know how to tinker with [name]."))
		return
	if(W.tool_behaviour == TOOL_SCREWDRIVER)
		if(!warhead)
			to_chat(user, span_notice("[name] must contain a warhead to do that!"))
			return
		if(locked)
			to_chat(user, span_notice("You unlock [name]."))
			icon_state = initial(icon_state) + "_unlocked"
		else
			to_chat(user, span_notice("You lock [name]."))
			if(fuel && fuel.reagents.get_reagent_amount(fuel_type) >= fuel_requirement)
				icon_state = initial(icon_state) + "_locked"
			else
				icon_state = initial(icon_state) + "_no_fuel"
		locked = !locked
		playsound(loc, 'sound/items/screwdriver.ogg', 25, FALSE, 6)
		return
	else if(istype(W, /obj/item/reagent_containers/glass) && !locked)
		if(fuel)
			to_chat(user, span_danger("The [name] already has a fuel container!"))
			return
		if(!user.transferItemToLoc(W, src))
			return
		fuel = W
		to_chat(user, span_danger("You add [W] to [name]."))
		playsound(loc, 'sound/items/screwdriver2.ogg', 25, FALSE, 6)
	else if(istype(W, /obj/item/explosive/warhead/mortar) && !locked)
		if(warhead)
			to_chat(user, span_danger("The [name] already has a warhead!"))
			return
		var/obj/item/explosive/warhead/mortar/det = W
		if(det.assembly_stage < ASSEMBLY_LOCKED)
			to_chat(user, span_danger("The [W] is not secured!"))
			return
		if(!user.transferItemToLoc(W, src))
			return
		warhead = W
		to_chat(user, span_danger("You add [W] to [name]."))
		icon_state = initial(icon_state) + "_unlocked"
		playsound(loc, 'sound/items/screwdriver2.ogg', 25, FALSE, 6)
	else
		return ..()

/// Called by the mortar when the shell is fired: the projectile carries the warhead
/obj/item/mortal_shell/custom/proc/load_projectile(atom/movable/projectile/proj)
	if(locked && warhead?.detonator)
		proj.mortar_warhead = warhead

/datum/ammo/mortar/custom
	name = "custom 80mm shell"

/datum/ammo/mortar/custom/do_at_max_range(turf/target_turf, atom/movable/projectile/proj)
	var/obj/item/explosive/warhead/mortar/warhead = proj.mortar_warhead
	proj.mortar_warhead = null
	if(!warhead || QDELETED(warhead) || !target_turf)
		return
	warhead.forceMove(target_turf)
	warhead.hit_angle = null
	warhead.prime()
