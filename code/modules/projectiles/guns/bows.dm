/datum/ammo/arrow
	name = "arrow"
	icon = 'icons/obj/items/improvised_bows/arrows.dmi'
	icon_state = "arrow_modern"
	damage = 40
	damage_falloff = 0
	shell_speed = 2

/datum/ammo/arrow/on_hit_mob(mob/target_mob, atom/movable/projectile/proj)
	. = ..()
	if(!isliving(target_mob))
		return
	var/mob/living/target = target_mob
	if(target.stat == DEAD || target.status_flags & GODMODE)
		return
	target.Stun(0.5 SECONDS)
	target.apply_status_effect(STATUS_EFFECT_SHATTER, 3 SECONDS)

/datum/ammo/arrow/wood
	icon_state = "arrow_wood"
	damage = 25

/datum/ammo/arrow/metal
	icon_state = "arrow_metal"
	damage = 35

/obj/item/arrow
	name = "modern arrow"
	desc = "An arrow for a bow."
	icon = 'icons/obj/items/improvised_bows/arrows.dmi'
	icon_state = "arrow_modern"
	w_class = WEIGHT_CLASS_SMALL
	var/ammo_type = /datum/ammo/arrow

/obj/item/arrow/wood
	name = "improvised wooden arrow"
	icon_state = "arrow_wood"
	ammo_type = /datum/ammo/arrow/wood

/obj/item/arrow/metal
	name = "improvised metal arrow"
	icon_state = "arrow_metal"
	ammo_type = /datum/ammo/arrow/metal

/obj/item/weapon/gun/bow
	name = "improvised bow"
	desc = "A wooden bow with a cable string. Wield it, hold the left mouse button to draw, and release to shoot. Right click cancels. Holding the draw too long spoils your aim."
	icon = 'icons/obj/items/improvised_bows/bows.dmi'
	icon_state = "improvised_empty"
	worn_icon_state = "improvised_empty"
	worn_icon_list = list(slot_l_hand_str = 'icons/obj/items/improvised_bows/bows_left.dmi', slot_r_hand_str = 'icons/obj/items/improvised_bows/bows_right.dmi', slot_back_str = 'icons/obj/items/improvised_bows/bows_back.dmi')
	equip_slot_flags = ITEM_SLOT_BACK
	gun_features_flags = GUN_WIELDED_FIRING_ONLY|GUN_ALLOW_SYNTHETIC
	reciever_flags = NONE
	max_chamber_items = 0
	default_ammo_type = null
	allowed_ammo_types = list()
	attachable_allowed = list()
	starting_attachment_types = list()
	fire_sound = 'sound/effects/throwing/throw.ogg'
	muzzleflash_iconstate = null
	fire_delay = 0.5 SECONDS
	wield_delay = 0
	wield_penalty = 0
	var/bow_style = "improvised"
	var/string_color = "#516745"
	var/drawing = FALSE
	var/draw_started = 0
	var/full_draw_time = 1 SECONDS
	var/overdraw_time = 5 SECONDS
	var/releasing = FALSE
	var/released_charge = 0
	var/obj/item/arrow/nocked_arrow

/obj/item/weapon/gun/bow/Initialize(mapload, spawn_empty)
	. = ..()
	QDEL_NULL(muzzle_flash)

/obj/item/weapon/gun/bow/compound
	name = "compound bow"
	desc = "A black military compound bow. Wield it, hold the left mouse button to draw, and release to shoot. Right click cancels the draw."
	bow_style = "compound"
	string_color = null
	icon_state = "compound_empty"
	worn_icon_state = "compound_empty"

/obj/item/weapon/gun/bow/Destroy()
	QDEL_NULL(nocked_arrow)
	return ..()

/obj/item/weapon/gun/bow/set_gun_user(mob/user)
	if(user == gun_user)
		return
	stop_fire()
	if(gun_user)
		UnregisterSignal(gun_user, list(SIGNAL_ADDTRAIT(TRAIT_INCAPACITATED), SIGNAL_ADDTRAIT(TRAIT_FLOORED)))
	. = ..()
	if(gun_user)
		UnregisterSignal(gun_user, COMSIG_MOB_MOUSEUP)
		RegisterSignal(gun_user, COMSIG_MOB_MOUSEUP, PROC_REF(release_string))
		RegisterSignals(gun_user, list(SIGNAL_ADDTRAIT(TRAIT_INCAPACITATED), SIGNAL_ADDTRAIT(TRAIT_FLOORED)), PROC_REF(stop_fire))

/obj/item/weapon/gun/bow/start_fire(datum/source, atom/object, turf/location, control, params, bypass_checks = FALSE)
	var/list/modifiers = params2list(params)
	if(modifiers["right"])
		stop_fire()
		return
	if(modifiers["shift"] || modifiers["middle"] || modifiers["ctrl"] || drawing || releasing)
		return
	if(!gun_user || gun_user.get_active_held_item() != src || gun_user.in_throw_mode || !able_to_fire(gun_user) || gun_on_cooldown(gun_user) || QDELETED(object))
		return
	var/atom/aim_target = get_turf_on_clickcatcher(object, gun_user, params)
	if(!aim_target || aim_target == gun_user || aim_target == src)
		return
	set_target(aim_target)
	drawing = TRUE
	draw_started = world.time
	update_icon()

/obj/item/weapon/gun/bow/proc/release_string(datum/source, atom/object, turf/location, control, params)
	SIGNAL_HANDLER
	var/list/modifiers = params2list(params)
	if(modifiers["right"] || modifiers["middle"])
		return
	if(!drawing)
		return
	var/held_time = world.time - draw_started
	drawing = FALSE
	if(gun_user && gun_user.get_active_held_item() == src && able_to_fire(gun_user) && nocked_arrow)
		released_charge = clamp(held_time / full_draw_time, 0, 1)
		var/old_scatter = gun_scatter
		if(held_time > overdraw_time)
			gun_scatter += 20
		releasing = TRUE
		// Keep shot state and cleanup together if the firing pipeline sleeps.
		ASYNC
			Fire()
			releasing = FALSE
			gun_scatter = old_scatter
			stop_fire()
		return
	stop_fire()

/obj/item/weapon/gun/bow/stop_fire()
	drawing = FALSE
	draw_started = 0
	. = ..()
	update_icon()

/obj/item/weapon/gun/bow/unwield(mob/user)
	stop_fire()
	return ..()

/obj/item/weapon/gun/bow/Fire()
	if(!releasing || !nocked_arrow)
		return NONE
	. = ..()
	if(!in_chamber)
		QDEL_NULL(nocked_arrow)
		update_ammo_count()
		update_icon()

/obj/item/weapon/gun/bow/apply_gun_modifiers(atom/movable/projectile/projectile_to_fire, atom/target, firer)
	. = ..()
	projectile_to_fire.damage *= 0.5 + released_charge
	projectile_to_fire.projectile_speed *= 1 + released_charge

/obj/item/weapon/gun/bow/reload(obj/item/arrow/arrow, mob/user, bypass_checks = FALSE)
	if(!istype(arrow) || drawing || nocked_arrow || !user || loc != user || arrow.loc != user)
		return FALSE
	if(!user.transferItemToLoc(arrow, src))
		return FALSE
	nocked_arrow = arrow
	var/atom/movable/projectile/projectile = new(src)
	projectile.generate_bullet(GLOB.ammo_list[arrow.ammo_type])
	in_chamber = projectile
	update_ammo_count()
	update_icon()
	return TRUE

/obj/item/weapon/gun/bow/unload(mob/living/user, drop = TRUE, after_fire = FALSE)
	stop_fire()
	if(!nocked_arrow)
		return FALSE
	nocked_arrow.forceMove(get_turf(src))
	user?.put_in_hands(nocked_arrow)
	nocked_arrow = null
	QDEL_NULL(in_chamber)
	update_ammo_count()
	update_icon()
	return TRUE

/obj/item/weapon/gun/bow/update_ammo_count()
	rounds = nocked_arrow ? 1 : 0
	max_rounds = 1
	ammo_datum_type = nocked_arrow ? nocked_arrow.ammo_type : /datum/ammo/arrow
	gun_user?.hud_used?.update_ammo_hud(src, get_ammo_list(), get_display_ammo_count())

/obj/item/weapon/gun/bow/get_ammo()
	return nocked_arrow ? nocked_arrow.ammo_type : /datum/ammo/arrow

/obj/item/weapon/gun/bow/update_icon_state()
	icon_state = "[bow_style]_[nocked_arrow ? "loaded" : "empty"]"

/obj/item/weapon/gun/bow/update_worn_icon_state()
	worn_icon_state = "[bow_style]_[nocked_arrow ? "loaded" : "empty"][drawing ? "_w" : ""]"
	if(ishuman(gun_user))
		var/mob/living/carbon/human/user = gun_user
		user.update_inv_l_hand()
		user.update_inv_r_hand()

/obj/item/weapon/gun/bow/get_worn_icon_state(slot_name, inhands)
	return inhands ? worn_icon_state : bow_style

/obj/item/weapon/gun/bow/update_overlays()
	. = ..()
	if(string_color)
		var/mutable_appearance/cable = mutable_appearance(icon, "[icon_state]_cable")
		cable.color = string_color
		. += cable

/obj/item/weapon/gun/bow/apply_custom(mutable_appearance/standing, inhands, icon_used, state_used)
	. = ..()
	if(string_color)
		var/mutable_appearance/cable = mutable_appearance(icon_used, "[state_used]_cable")
		cable.color = string_color
		standing.overlays += cable

// No point-blank/suicide shortcut may bypass drawing and releasing the string.
/obj/item/weapon/gun/bow/attack(mob/living/target, mob/living/user, def_zone)
	return

/obj/item/weapon/gun/bow/attack_alternate(mob/living/target, mob/living/user)
	stop_fire()

/obj/item/weapon/gun/bow/attack_self_alternate(mob/user)
	. = ..()
	stop_fire()

/obj/item/weapon/gun/bow/attack_hand_alternate(mob/user)
	stop_fire()
