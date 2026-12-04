/obj/item/weapon/twohanded/spear/japan_mine
	name = "Japanese anti-tank pole mine"
	desc = "An explosive charge on a pole. Use it in hand to wield it; right click it in hand to remove the safety pin. Once armed, striking a target detonates it."
	icon = 'icons/obj/items/mosin_prikol/weapons.dmi'
	icon_state = "japan_mine"
	worn_icon_state = "japan_mine"
	worn_icon_list = list(slot_l_hand_str = 'icons/obj/items/mosin_prikol/rifle_lefthand_1.dmi', slot_r_hand_str = 'icons/obj/items/mosin_prikol/rifle_righthand_1.dmi', slot_back_str = 'icons/obj/items/mosin_prikol/back.dmi')
	throw_range = 1
	throwforce = 0
	var/armed = FALSE
	var/spent = FALSE

/obj/item/weapon/twohanded/spear/japan_mine/attack_self_alternate(mob/user)
	. = ..()
	if(user.get_active_held_item() == src && !user.incapacitated())
		arm(user)

/obj/item/weapon/twohanded/spear/japan_mine/proc/arm(mob/user)
	if(armed || spent)
		return FALSE
	armed = TRUE
	update_icon()
	to_chat(user, span_warning("You remove the safety pin from [src]!"))
	return TRUE

/obj/item/weapon/twohanded/spear/japan_mine/update_icon_state()
	icon_state = spent ? "japan_mine_dead" : armed ? "japan_mine_f" : "japan_mine"

/obj/item/weapon/twohanded/spear/japan_mine/get_worn_icon_state(slot_name, inhands)
	return inhands && (item_flags & WIELDED) ? "japan_mine_w" : "japan_mine"

/obj/item/weapon/twohanded/spear/japan_mine/throw_at(atom/target, range, speed, thrower, spin, flying = FALSE, targetted_throw = TRUE)
	return ..(target, 1, speed, thrower, FALSE, flying, targetted_throw)

/obj/item/weapon/twohanded/spear/japan_mine/preattack(atom/target, mob/living/user, params)
	if(!armed || spent || target == user || target == src || user.incapacitated() || user.lying_angle || user.get_active_held_item() != src || get_dist(user, target) > reach)
		return ..()
	user.do_attack_animation(target, used_item = src)
	detonate(target, user)
	return TRUE

/obj/item/weapon/twohanded/spear/japan_mine/proc/detonate(atom/target, mob/living/user)
	if(!armed || spent)
		return FALSE
	var/turf/epicenter = get_turf(target)
	if(!epicenter)
		return FALSE
	spent = TRUE
	armed = FALSE
	update_icon()
	log_combat(user, target, "detonated a pole mine against")
	var/backwards = get_dir(epicenter, user)
	if(!backwards)
		backwards = REVERSE_DIR(user.dir)
	user.Stun(2 SECONDS)
	cell_explosion(epicenter, 275, 65)
	// Let the cellular blast reach the holder before applying the additional recoil.
	addtimer(CALLBACK(src, PROC_REF(recoil), WEAKREF(user), backwards), 1 SECONDS)
	return TRUE

/obj/item/weapon/twohanded/spear/japan_mine/proc/recoil(datum/weakref/user_ref, backwards)
	var/mob/living/user = user_ref.resolve()
	if(user && isturf(user.loc))
		user.Knockdown(2 SECONDS)
		user.throw_at(get_ranged_target_turf(user, backwards, 2), 2, 1)
	qdel(src)

// The spent pole must survive its own blast until the recoil callback finishes.
/obj/item/weapon/twohanded/spear/japan_mine/ex_act(severity)
	if(!spent)
		return ..()
