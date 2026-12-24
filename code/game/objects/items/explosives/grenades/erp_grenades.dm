/obj/structure/closet/secure_closet/xeno_cage
	name = "TerraGov specialised containment cage"
	desc = "A secure container designed to contain dangerous lifeforms such as xenomorphs. It will heal whatever comes in it out of critical but does not stasis."
	icon_state = "xeno_cage_locked"
	icon_closed = "xeno_cage"
	icon_locked = "xeno_cage_locked"
	icon_broken = "xeno_cage_damage"
	icon_off = "xeno_cage"
	icon_opened = "xeno_cage_open"
	max_integrity = 500
	icon = 'icons/obj/structures/xeno_cage.dmi'
	max_mob_size = MOB_SIZE_BIG
	drag_delay = 0 //wheels yay
	anchored = FALSE

/obj/structure/closet/secure_closet/xeno_cage/attack_generic(mob/user, damage_amount, damage_type, armor_type, effects, armor_penetration)
	if(user.loc == src)
		visible_message("[user] bangs uselessly on the inside of [src]!")
		return 0
	. = ..()

/obj/structure/closet/secure_closet/xeno_cage/attackby(obj/item/I, mob/user, params)
	if(user.loc == src)
		visible_message("[user] bangs uselessly on the inside of [src] with [I]!")
		return TRUE
	. = ..()

/obj/structure/closet/secure_closet/xeno_cage/close()
	. = ..()
	for(var/mob/living/carbon/livingthing in contents)
		if(livingthing.InCritical())
			if(!isxeno(livingthing))
				if(!(livingthing.species.species_flags & NO_CHEM_METABOLIZATION))
					livingthing.reagents.add_reagent(/datum/reagent/medicine/inaprovaline, 5)
				else if(livingthing.species.species_flags & NO_CHEM_METABOLIZATION)
					livingthing.heal_overall_damage(livingthing.get_crit_threshold()+5, livingthing.get_crit_threshold()+5, TRUE, TRUE)
			else
				livingthing.heal_overall_damage(livingthing.get_crit_threshold()+5, livingthing.get_crit_threshold()+5, FALSE, TRUE)
		livingthing.AdjustParalyzed(5 SECONDS)

/obj/structure/closet/secure_closet/xeno_cage/open()
	for(var/mob/living/carbon/livingthing in contents)
		livingthing.AdjustParalyzed(5 SECONDS)
	. = ..()

/obj/item/explosive/grenade/cagenade
	name = "CG1 widerange species capture grenade"
	icon = 'icons/obj/items/grenade.dmi'
	icon_state = "grenade_sticky_pmc"
	worn_icon_state = "grenade_sticky_pmc"
	desc = "Unfolds into a xeno containment device when thrown, Gotta catch em all. Use on a stunned target, it does not stick and only catch things it's right on top of after the timer is up."
	hitsound = null

/obj/item/explosive/grenade/cagenade/throw_impact(atom/hit_atom, speed, bounce)
	. = ..()
	if(!QDELETED(src) && isliving(hit_atom))
		var/mob/living/captured_mob = hit_atom
		Move(captured_mob.loc) //go beneath people

/obj/item/explosive/grenade/cagenade/prime()
	var/turf/target = get_turf(src)
	if(!target)
		qdel(src)
		return
	cell_explosion(target, 30, 30)
	var/obj/structure/closet/secure_closet/xeno_cage/cage = new(target)
	cage.locked = FALSE
	cage.opened = TRUE
	cage.density = FALSE
	qdel(src)
	if(!cage.close())
		return
	cage.locked = TRUE
	cage.update_icon()
	if(length(cage.contents))
		playsound(target, 'sound/machines/ping.ogg', 25, TRUE)
	else
		playsound(target, 'sound/machines/buzz-two.ogg', 25, TRUE)

/obj/structure/closet/secure_closet/xeno_cage/MouseDrop(atom/over, src_location, over_location, src_control, over_control, params)
	. = ..()
	if(!Adjacent(usr))
		return
	if(!ishuman(usr))
		return
	if(length(contents))
		return FALSE
	if(ishuman(usr))
		if(!opened)
			to_chat(usr, span_warning("You must open [src] before packing it up"))
			return
		visible_message("[usr] begins to pack [src] up!")
		if(do_after(usr, 2 SECONDS, TRUE, src, BUSY_ICON_FRIENDLY))
			if(!opened)
				to_chat(usr, span_warning("You must open [src] before packing it up"))
				return
			var/mob/living/carbon/human/huser = usr
			var/grenade = new /obj/item/explosive/grenade/cagenade(loc)
			huser.put_in_any_hand_if_possible(grenade)
			qdel(src)
