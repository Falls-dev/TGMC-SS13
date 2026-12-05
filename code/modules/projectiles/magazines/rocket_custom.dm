//Custom 84mm rocket, ported from CM-SS13 (magazines/specialist.dm /obj/item/ammo_magazine/rocket/custom + datums/ammo/rocket.dm /datum/ammo/rocket/custom).
//Adaptations to the TGMC rocket launcher:
//- the launcher ejects the tube right after the shot, so the rocket is remembered on the projectile (custom_rocket) when it is fired, CM reads it from the launcher instead
//- the hit angle is turned into the nearest direction for the shrapnel cone
//- CM skill TRAINED -> TGMC SKILL_ENGINEER_PLASTEEL (same level 2)
//Not ported: do_smoke (the smoke trail of the rocket) and the accuracy tier of the ammo (the base rocket accuracy stays).

/atom/movable/projectile
	/// The custom rocket tube this projectile was fired from (its warhead goes off on impact)
	var/obj/item/ammo_magazine/rocket/custom/custom_rocket

/obj/item/ammo_magazine/rocket/custom
	name = "\improper 84mm custom rocket"
	desc = "A rocket tube loaded with a custom warhead."
	icon = 'icons/obj/items/ot_rocket.dmi'
	icon_state = "custom_rocket"
	default_ammo = /datum/ammo/rocket/custom
	var/obj/item/explosive/warhead/rocket/warhead
	var/obj/item/reagent_containers/glass/fuel
	var/fuel_requirement = 60
	var/fuel_type = /datum/reagent/methane
	var/locked = FALSE

/obj/item/ammo_magazine/rocket/custom/Destroy()
	QDEL_NULL(warhead)
	QDEL_NULL(fuel)
	return ..()

/obj/item/ammo_magazine/rocket/custom/update_icon_state()
	. = ..()
	if(current_rounds <= 0)
		icon_state = "custom_rocket_e"
		return
	if(!warhead)
		icon_state = "custom_rocket"
		return
	if(!locked)
		icon_state = "custom_rocket_unlocked"
		return
	if(fuel && fuel.reagents.get_reagent_amount(fuel_type) >= fuel_requirement)
		icon_state = "custom_rocket_locked"
	else
		icon_state = "custom_rocket_no_fuel"

/obj/item/ammo_magazine/rocket/custom/attack_self(mob/user)
	if(!locked && current_rounds)
		if(warhead)
			user.put_in_hands(warhead)
			warhead = null
		else if(fuel)
			user.put_in_hands(fuel)
			fuel = null
		update_icon()
		return
	return ..()

/obj/item/ammo_magazine/rocket/custom/examine(mob/user)
	. = ..()
	if(fuel)
		. += span_notice("Contains fuel.")
	if(warhead)
		. += span_notice("Contains a warhead.")

/obj/item/ammo_magazine/rocket/custom/attackby(obj/item/W, mob/user, params)
	if(user.skills.getRating(SKILL_ENGINEER) < SKILL_ENGINEER_PLASTEEL)
		to_chat(user, span_warning("You do not know how to tinker with [name]."))
		return
	if(current_rounds <= 0)
		to_chat(user, span_warning("The rocket tube has been used already."))
		return
	if(W.tool_behaviour == TOOL_SCREWDRIVER)
		if(!warhead)
			to_chat(user, span_notice("[name] must contain a warhead to do that!"))
			return
		if(locked)
			to_chat(user, span_notice("You unlock [name]."))
		else
			to_chat(user, span_notice("You lock [name]."))
		locked = !locked
		playsound(loc, 'sound/items/screwdriver.ogg', 25, FALSE, 6)
	else if(istype(W, /obj/item/reagent_containers/glass) && !locked)
		if(fuel)
			to_chat(user, span_danger("The [name] already has a fuel container!"))
			return
		if(!user.transferItemToLoc(W, src))
			return
		fuel = W
		to_chat(user, span_danger("You add [W] to [name]."))
		playsound(loc, 'sound/items/screwdriver2.ogg', 25, FALSE, 6)
	else if(istype(W, /obj/item/explosive/warhead/rocket) && !locked)
		if(warhead)
			to_chat(user, span_danger("The [name] already has a warhead!"))
			return
		var/obj/item/explosive/warhead/rocket/det = W
		if(det.assembly_stage < ASSEMBLY_LOCKED)
			to_chat(user, span_danger("The [W] is not secured!"))
			return
		if(!user.transferItemToLoc(W, src))
			return
		warhead = W
		to_chat(user, span_danger("You add [W] to [name]."))
		playsound(loc, 'sound/items/screwdriver2.ogg', 25, FALSE, 6)
	else
		return ..()
	update_icon()

/datum/ammo/rocket/custom
	name = "custom rocket"
	accurate_range = 7
	max_range = 7

/datum/ammo/rocket/custom/proc/prime(atom/target, atom/movable/projectile/proj)
	var/obj/item/ammo_magazine/rocket/custom/rocket = proj.custom_rocket
	if(!rocket || QDELETED(rocket))
		return
	if(rocket.locked && rocket.warhead && rocket.warhead.detonator)
		if(rocket.fuel && rocket.fuel.reagents.get_reagent_amount(rocket.fuel_type) >= rocket.fuel_requirement)
			rocket.forceMove(get_turf(proj))
		rocket.warhead.creator = rocket.warhead.creator || proj.firer
		rocket.warhead.hit_angle = proj.shot_from ? Get_Angle(proj.shot_from, target || get_turf(proj)) : null
		rocket.warhead.prime()
		qdel(rocket)
	proj.custom_rocket = null

/datum/ammo/rocket/custom/on_hit_mob(mob/target_mob, atom/movable/projectile/proj)
	prime(target_mob, proj)

/datum/ammo/rocket/custom/on_hit_obj(obj/target_object, atom/movable/projectile/proj)
	prime(target_object, proj)

/datum/ammo/rocket/custom/on_hit_turf(turf/target_turf, atom/movable/projectile/proj)
	prime(target_turf, proj)

/datum/ammo/rocket/custom/do_at_max_range(turf/target_turf, atom/movable/projectile/proj)
	prime(null, proj)
