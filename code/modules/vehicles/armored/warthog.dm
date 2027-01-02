///Open-topped 2x2 car. The crew is buckled on the vehicle's turf instead of being moved inside of it, so they can be seen and shot
/obj/vehicle/sealed/armored/multitile/warthog
	name = "\improper M12 LRV 'Warthog'"
	desc = "A lightly armored all terrain reconnaissance vehicle with a machine gun in the back. The crew sits in the open, so keep your head down."
	icon = 'icons/obj/armored/2x2/warthog.dmi'
	icon_state = "warthog"
	turret_icon = 'icons/obj/armored/2x2/warthog.dmi'
	turret_icon_state = "vulcan_mount"
	turret_overlay = /atom/movable/vis_obj/turret_overlay/offset/warthog
	damage_icon_path = 'icons/obj/armored/2x2/warthog.dmi'
	interior = null
	hitbox = /obj/hitbox/medium
	armored_flags = ARMORED_HAS_PRIMARY_WEAPON|ARMORED_HAS_HEADLIGHTS|ARMORED_SELF_WALL_DAMAGE
	permitted_weapons = list(/obj/item/armored_weapon/vulcan)
	permitted_mods = list()
	easy_load_list = list()
	minimap_icon_state = "apc"
	anchored = TRUE //otherwise the crew turns the whole car when they face something
	max_buckled_mobs = 3
	max_occupants = 3
	max_integrity = 450
	soft_armor = list(MELEE = 30, BULLET = 50, LASER = 50, ENERGY = 40, BOMB = 30, BIO = 60, FIRE = 40, ACID = 30)
	hard_armor = list(MELEE = 0, BULLET = 5, LASER = 5, ENERGY = 5, BOMB = 0, BIO = 20, FIRE = 0, ACID = 0)
	crushes_weeds = FALSE
	pixel_w = -32
	pixel_z = -64
	enter_delay = 0.5 SECONDS
	ram_damage = 25
	move_delay = 0.2 SECONDS
	glide_size = 7
	idle_loop = /datum/looping_sound/warthog_idle
	drive_loop = /datum/looping_sound/warthog_drive
	idle_inside_loop = null
	drive_inside_loop = null
	horn_sound = 'sound/vehicles/warthog/hog_horn.ogg'
	light_mask_type = /atom/movable/lighting_mask/conical/headlights
	///Origin of the headlights by vehicle dir: list(light_pixel_x, light_pixel_y). Light masks swap and invert these depending on dir
	var/static/list/headlight_offsets = list(
		TEXT_NORTH = list(-16, -12),
		TEXT_SOUTH = list(16, -44),
		TEXT_EAST = list(21, -44),
		TEXT_WEST = list(-21, -12),
	)
	///Seat positions by vehicle dir: list(pixel_w, pixel_z, layer above the vehicle)
	var/static/list/driver_seat = list(
		TEXT_NORTH = list(6, -18, 0.1),
		TEXT_SOUTH = list(27, -18, 0.3),
		TEXT_EAST = list(18, -10, 0.1),
		TEXT_WEST = list(14, -22, 0.3),
	)
	var/static/list/passenger_seat = list(
		TEXT_NORTH = list(27, -18, 0.1),
		TEXT_SOUTH = list(5, -18, 0.3),
		TEXT_EAST = list(18, -22, 0.3),
		TEXT_WEST = list(14, -10, 0.1),
	)
	var/static/list/gunner_seat = list(
		TEXT_NORTH = list(16, -24, 0.3),
		TEXT_SOUTH = list(16, 23, 0.1),
		TEXT_EAST = list(-8, 1, 0.1),
		TEXT_WEST = list(40, 1, 0.1),
	)

/obj/vehicle/sealed/armored/multitile/warthog/Initialize(mapload)
	. = ..()
	damage_overlay.layer = layer + 0.42
	var/obj/item/armored_weapon/vulcan/gun = new(src)
	gun.attach(src, TRUE)
	update_appearance(UPDATE_OVERLAYS)
	update_headlights()

/obj/vehicle/sealed/armored/multitile/warthog/update_overlays()
	. = ..()
	. += mutable_appearance(icon, "warthog_low", layer + 0.2)
	. += mutable_appearance(icon, "warthog_high", layer + 0.4)

/obj/vehicle/sealed/armored/multitile/warthog/examine(mob/user)
	. = ..()
	. += "The machine gun can only be fired with a free active hand. Right click the vehicle with an empty hand to pull somebody out."

/obj/vehicle/sealed/armored/multitile/warthog/setDir(newdir)
	. = ..()
	update_crew()
	update_headlights()

/obj/vehicle/sealed/armored/multitile/warthog/proc/update_headlights()
	var/list/offsets = headlight_offsets["[dir]"]
	light_pixel_x = offsets[1]
	light_pixel_y = offsets[2]
	light?.our_mask?.rotate_mask_on_holder_turn(dir)

/obj/vehicle/sealed/armored/multitile/warthog/Moved(atom/old_loc, movement_dir, forced, list/old_locs)
	. = ..()
	for(var/mob/living/crew AS in occupants)
		crew.forceMove(loc) //does not unbuckle them because we don't have CAN_BUCKLE

///Puts everyone in their seat
/obj/vehicle/sealed/armored/multitile/warthog/proc/update_crew()
	for(var/mob/living/crew AS in occupants)
		var/crew_dir = dir
		var/list/seat = passenger_seat
		if(is_driver(crew))
			seat = driver_seat
		else if(is_equipment_controller(crew))
			seat = gunner_seat
			crew_dir = turret_overlay?.dir || dir
		seat = seat["[dir]"]
		crew.pixel_w = seat[1]
		crew.pixel_z = seat[2]
		crew.layer = layer + seat[3]
		crew.setDir(crew_dir)

/obj/vehicle/sealed/armored/multitile/warthog/add_control_flags(mob/controller, flags)
	. = ..()
	update_crew()

/obj/vehicle/sealed/armored/multitile/warthog/remove_control_flags(mob/controller, flags)
	. = ..()
	update_crew()

/obj/vehicle/sealed/armored/multitile/warthog/after_add_occupant(mob/M)
	. = ..()
	REMOVE_TRAIT(M, TRAIT_HANDS_BLOCKED, VEHICLE_TRAIT)
	update_crew()

/obj/vehicle/sealed/armored/multitile/warthog/mob_enter(mob/living/M, silent = FALSE)
	if(!buckle_mob(M, TRUE, FALSE))
		return FALSE
	if(!silent)
		M.visible_message(span_notice("[M] climbs into \the [src]!"))
	add_occupant(M)
	add_desant(M)
	M.add_nosubmerge_trait(VEHICLE_TRAIT)
	M.client?.view_size.add(3)
	RegisterSignal(M, COMSIG_MOVABLE_MOVED, PROC_REF(on_crew_moved))
	return TRUE

/obj/vehicle/sealed/armored/multitile/warthog/remove_occupant(mob/living/M)
	if(!is_occupant(M))
		return FALSE
	. = ..()
	UnregisterSignal(M, COMSIG_MOVABLE_MOVED)
	remove_desant(M)
	REMOVE_TRAIT(M, TRAIT_NOSUBMERGE, VEHICLE_TRAIT)
	M.client?.view_size.reset_to_default()
	M.pixel_w = initial(M.pixel_w)
	M.pixel_z = initial(M.pixel_z)
	M.layer = M.lying_angle ? LYING_MOB_LAYER : initial(M.layer)
	unbuckle_mob(M, TRUE)

/obj/vehicle/sealed/armored/multitile/warthog/post_unbuckle_mob(mob/living/buckled_mob)
	remove_occupant(buckled_mob)

///Somebody was teleported or thrown out of the seat
/obj/vehicle/sealed/armored/multitile/warthog/proc/on_crew_moved(mob/living/source)
	SIGNAL_HANDLER
	if(source.loc != loc)
		remove_occupant(source)

///Any tile next to our sides
/obj/vehicle/sealed/armored/multitile/warthog/enter_locations(atom/movable/entering_thing)
	. = list()
	var/list/hull = block(get_turf(src), get_step(src, SOUTHEAST))
	for(var/turf/hull_turf AS in hull)
		for(var/direction in GLOB.cardinals)
			var/turf/side = get_step(hull_turf, direction)
			if(side && !(side in hull))
				. |= side

/obj/vehicle/sealed/armored/multitile/warthog/exit_location(atom/movable/M)
	var/list/free_turfs = list()
	for(var/turf/side AS in enter_locations(M))
		if(!is_blocked_turf(side))
			free_turfs += side
	return length(free_turfs) ? pick(free_turfs) : get_turf(src)

/obj/vehicle/sealed/armored/multitile/warthog/attack_hand_alternate(mob/living/user)
	if(!LAZYLEN(buckled_mobs))
		return ..()
	var/mob/living/target = buckled_mobs[1]
	if(length(buckled_mobs) > 1)
		target = tgui_input_list(user, "Who do you wish to pull out?", name, sortNames(buckled_mobs))
	if(!target)
		return
	user.visible_message(span_warning("[user] starts pulling [target] out of \the [src]!"))
	if(!do_after(user, 2 SECONDS, NONE, src) || !is_occupant(target))
		return
	mob_exit(target)

/obj/vehicle/sealed/armored/multitile/warthog/relaymove(mob/living/user, direction)
	if(user.incapacitated())
		return FALSE
	return ..()

/obj/vehicle/sealed/armored/multitile/warthog/projectile_hit(atom/movable/projectile/proj, cardinal_move, uncrossing)
	if(is_occupant(proj.firer) || is_occupant(proj.original_target)) //shots aimed at the crew go over the hull
		return FALSE
	return ..()

/obj/vehicle/sealed/armored/multitile/warthog/on_mouseclick(mob/living/user, atom/target, turf/location, control, list/modifiers)
	if(user.get_active_held_item())
		return
	if(target != src && (isturf(target) || isturf(target.loc)))
		swivel_turret(target)
	return ..()

///The gun is turned by hand, so unlike a tank turret it is instant
/obj/vehicle/sealed/armored/multitile/warthog/swivel_turret(atom/A, new_weapon_dir)
	if(!new_weapon_dir)
		new_weapon_dir = get_cardinal_dir(src, A)
	if(turret_overlay.dir == new_weapon_dir || !(new_weapon_dir in GLOB.cardinals))
		return FALSE
	turret_overlay.setDir(new_weapon_dir)
	update_crew()
	return TRUE

/atom/movable/vis_obj/turret_overlay/offset/warthog/Initialize(mapload, obj/vehicle/sealed/armored/parent)
	. = ..()
	turret_offsets = list(TEXT_NORTH = list(0, -19), TEXT_SOUTH = list(0, 28), TEXT_EAST = list(-24, 6), TEXT_WEST = list(24, 6))

/atom/movable/vis_obj/turret_overlay/offset/warthog/update_offsets(obj/vehicle/sealed/armored/source, old_dir, new_dir)
	. = ..()
	layer = source.layer + (new_dir == NORTH ? 0.29 : 0.09) //right behind the gunner

/atom/movable/vis_obj/turret_overlay/offset/warthog/update_gun_overlay(gun_icon_state)
	. = ..()
	icon_state = "[gun_icon_state || "no"]_mount"
	if(!primary_overlay)
		return
	primary_overlay.pixel_x = 0
	primary_overlay.pixel_y = 0
	primary_overlay.vis_flags &= ~VIS_INHERIT_LAYER //the barrel is above the gunner, the mount is below
	primary_overlay.layer = ABOVE_MOB_LAYER + 0.45

/obj/item/armored_weapon/vulcan
	name = "\improper M41 'Vulcan' LAAG"
	desc = "A triple-barrelled rotary machine gun for the back of a 'Warthog'. Fed with HSG-102 cupola magazines."
	icon = 'icons/obj/armored/2x2/warthog_weapon.dmi'
	icon_state = "vulcan"
	fire_sound = list('sound/vehicles/warthog/warthog_fire_1.ogg', 'sound/vehicles/warthog/warthog_fire_2.ogg')
	interior_fire_sound = null
	windup_delay = 0
	armored_weapon_flags = MODULE_PRIMARY
	ammo = /obj/item/ammo_magazine/tank/secondary_cupola
	accepted_ammo = list(/obj/item/ammo_magazine/tank/secondary_cupola)
	maximum_magazines = 2
	fire_mode = GUN_FIREMODE_AUTOMATIC
	projectile_delay = 0.15 SECONDS
	variance = 5
	rearm_time = 3 SECONDS
	hud_state_empty = "rifle_empty"

/obj/item/armored_weapon/vulcan/fire()
	if(!chassis?.is_equipment_controller(current_firer) || current_firer.incapacitated())
		return
	if(current_target)
		chassis.swivel_turret(current_target)
	return ..()

/obj/item/armored_weapon/vulcan/reload()
	if(!chassis) //taken off while the gunner was reloading
		return
	return ..()

/obj/item/armored_weapon/vulcan/detach(atom/moveto)
	if(current_firer)
		SEND_SIGNAL(src, COMSIG_ARMORED_STOP_FIRE)
		UnregisterSignal(current_firer, list(COMSIG_MOB_MOUSEDRAG, COMSIG_MOB_MOUSEUP))
		reset_fire()
	return ..()
