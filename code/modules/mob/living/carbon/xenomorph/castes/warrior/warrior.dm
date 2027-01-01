/mob/living/carbon/xenomorph/warrior
	caste_base_type = /datum/xeno_caste/warrior
	name = "Warrior"
	desc = "A beefy, alien with an armored carapace."
	icon = 'icons/Xeno/castes/warrior/basic.dmi'
	icon_state = "Warrior Walking"
	effects_icon = 'icons/Xeno/castes/warrior/effects.dmi'
	bubble_icon = "alienroyal"
	health = 200
	maxHealth = 200
	plasma_stored = 50
	pixel_x = -16
	tier = XENO_TIER_TWO
	upgrade = XENO_UPGRADE_NORMAL
	bubble_icon = "alienroyal"

	skins = list(
		/datum/xenomorph_skin/warrior,
		/datum/xenomorph_skin/warrior/rouny,
	)

/mob/living/carbon/xenomorph/warrior/handle_special_state()
	var/datum/action/ability/xeno_action/toggle_agility/agility_action = actions_by_path[/datum/action/ability/xeno_action/toggle_agility]
	if(agility_action?.toggled)
		icon_state = "[xeno_caste.caste_name] Agility"
		return TRUE
	return FALSE

/mob/living/carbon/xenomorph/warrior/handle_special_wound_states(severity)
	. = ..()
	var/datum/action/ability/xeno_action/toggle_agility/agility_action = actions_by_path[/datum/action/ability/xeno_action/toggle_agility]
	if(agility_action?.toggled)
		return "wounded_agility_[severity]"

/mob/living/carbon/xenomorph/warrior/primordial
	upgrade = XENO_UPGRADE_PRIMO

/mob/living/carbon/xenomorph/warrior/Corrupted
	hivenumber = XENO_HIVE_CORRUPTED

/mob/living/carbon/xenomorph/warrior/Alpha
	hivenumber = XENO_HIVE_ALPHA

/mob/living/carbon/xenomorph/warrior/Beta
	hivenumber = XENO_HIVE_BETA

/mob/living/carbon/xenomorph/warrior/Zeta
	hivenumber = XENO_HIVE_ZETA

/mob/living/carbon/xenomorph/warrior/admeme
	hivenumber = XENO_HIVE_ADMEME

/mob/living/carbon/xenomorph/warrior/Corrupted/fallen
	hivenumber = XENO_HIVE_FALLEN
// ***************************************
// *********** Bulwark
// ***************************************

/mob/living/carbon/xenomorph/warrior/bulwark
	caste_base_type = /datum/xeno_caste/warrior/bulwark
	name = "Bulwark Warrior"
	icon = 'icons/Xeno/castes/warrior/bulwark.dmi'
	skins = null
	var/plates_active = FALSE
	var/reflective_active = FALSE
	var/front_armor_bonus = 10
	var/side_armor_bonus = 10

/mob/living/carbon/xenomorph/warrior/bulwark/primordial
	upgrade = XENO_UPGRADE_PRIMO

/mob/living/carbon/xenomorph/warrior/bulwark/Corrupted
	hivenumber = XENO_HIVE_CORRUPTED

/mob/living/carbon/xenomorph/warrior/bulwark/Alpha
	hivenumber = XENO_HIVE_ALPHA

/mob/living/carbon/xenomorph/warrior/bulwark/Beta
	hivenumber = XENO_HIVE_BETA

/mob/living/carbon/xenomorph/warrior/bulwark/Zeta
	hivenumber = XENO_HIVE_ZETA

/mob/living/carbon/xenomorph/warrior/bulwark/admeme
	hivenumber = XENO_HIVE_ADMEME

/mob/living/carbon/xenomorph/warrior/bulwark/Corrupted/fallen
	hivenumber = XENO_HIVE_FALLEN

/mob/living/carbon/xenomorph/warrior/bulwark/handle_special_state()
	if(reflective_active)
		icon_state = "[xeno_caste.caste_name] Shield Reflective"
		return TRUE
	if(plates_active)
		icon_state = "[xeno_caste.caste_name] Shield"
		return TRUE
	return FALSE

// *********** DIRLOCK ***********
// Ported from CM-SS13 set_face_dir(): Alt+direction locks our facing, the same one again unlocks it,
// turning some other way (Ctrl+direction, clicking elsewhere) drops the lock.

/mob/living/carbon/xenomorph/warrior/bulwark
	///TRUE while our facing is locked
	var/face_locked = FALSE
	///Movement keys seen on the previous keyLoop(), to catch fresh presses
	var/last_pressed_dirs = NONE
	///TRUE while we are preparing to turn in the reflective stance
	var/shield_turning = FALSE
	///How long turning takes in the reflective stance
	var/shield_turn_delay = 0.3 SECONDS
	///Lets force_facing() through our own facing lock
	var/forcing_facing = FALSE

/mob/living/carbon/xenomorph/warrior/bulwark/keyLoop(client/user)
	if(user)
		var/pressed_dirs = user.intended_direction | user.next_move_dir_add
		var/new_dirs = pressed_dirs & ~last_pressed_dirs
		last_pressed_dirs = user.intended_direction
		if(new_dirs && user.keys_held["Alt"])
			// Diagonal input resolves to north/south
			if(new_dirs & NORTH)
				set_face_lock(NORTH)
			else if(new_dirs & SOUTH)
				set_face_lock(SOUTH)
			else if(new_dirs & EAST)
				set_face_lock(EAST)
			else if(new_dirs & WEST)
				set_face_lock(WEST)
		else if(new_dirs && user.movement_locked)
			face_locked = FALSE
	return ..()

/mob/living/carbon/xenomorph/warrior/bulwark/proc/set_face_lock(new_facing)
	// Alt can't turn the reflective stance, only Ctrl can
	if(stat != CONSCIOUS || reflective_active)
		return
	if(face_locked && new_facing == dir)
		face_locked = FALSE
		return
	face_locked = TRUE
	force_facing(new_facing)

// Ported from BandaMarines keybind_face_direction(): Ctrl+direction turns the reflective stance after a short preparation
/mob/living/carbon/xenomorph/warrior/bulwark/keybind_face_direction(direction)
	if(!reflective_active)
		return ..()
	if(shield_turning || stat != CONSCIOUS)
		return
	if(ISDIAGONALDIR(direction))
		direction &= (NORTH|SOUTH)
	if(!direction || direction == dir)
		return
	shield_turning = TRUE
	INVOKE_ASYNC(src, PROC_REF(turn_shield), direction)

/mob/living/carbon/xenomorph/warrior/bulwark/proc/turn_shield(new_facing)
	if(do_after(src, shield_turn_delay, IGNORE_LOC_CHANGE|IGNORE_HELD_ITEM) && stat == CONSCIOUS)
		force_facing(new_facing)
	shield_turning = FALSE

///Turns us even though our facing is locked
/mob/living/carbon/xenomorph/warrior/bulwark/proc/force_facing(new_facing)
	forcing_facing = TRUE
	setDir(new_facing)
	forcing_facing = FALSE

/mob/living/carbon/xenomorph/warrior/bulwark/facedir(ndir)
	if(face_locked && !reflective_active && ndir != dir && canface())
		face_locked = FALSE
	return ..()

/mob/living/carbon/xenomorph/warrior/bulwark/setDir(new_dir)
	if((face_locked || reflective_active) && !forcing_facing && stat == CONSCIOUS && new_dir != dir)
		return
	return ..()

/mob/living/carbon/xenomorph/warrior/bulwark/modify_by_armor(damage_amount, armor_type, penetration, def_zone, attack_dir)
	. = ..()
	if(armor_type == MELEE)
		. *= 1.5

/mob/living/carbon/xenomorph/warrior/bulwark/UnarmedAttack(atom/A, mods)
	if(reflective_active)
		to_chat(src, span_xenowarning("We cannot attack while our reflective shield is raised!"))
		return
	return ..()

// *********** Reflection ***********

/atom/movable/projectile
	///Set on shots thrown back by a bulwark, so they can't be reflected a second time
	var/bulwark_reflected = FALSE

// Hit checks (IFF, accuracy and so on) are left to the parent projectile_hit(), everything below only runs on a confirmed hit
/mob/living/carbon/xenomorph/warrior/bulwark/do_projectile_hit(atom/movable/projectile/proj)
	if(isnull(proj.dir_angle))
		return ..()

	// Flight direction comes from the angle, so point blank shots work too
	var/travel_dir = angle2dir(proj.dir_angle)
	var/frontal = travel_dir & REVERSE_DIR(dir)

	// A reflected shot never gets through our plates, so their reduction must not weaken what we throw back
	if(frontal && can_reflect(proj))
		reflect_shot(proj)
		return

	if(frontal)
		proj.damage = max(proj.damage - front_armor_bonus, 0)
	else if(!(travel_dir & dir))
		proj.damage = max(proj.damage - side_armor_bonus, 0)

	return ..()

/mob/living/carbon/xenomorph/warrior/bulwark/proc/can_reflect(atom/movable/projectile/proj)
	if(!reflective_active || stat != CONSCIOUS)
		return FALSE
	if(proj.bulwark_reflected || QDELETED(proj.firer) || proj.firer == src)
		return FALSE
	if(proj.ammo.ammo_behavior_flags & (AMMO_XENO|AMMO_SNIPER))
		return FALSE
	if(istype(proj.ammo, /datum/ammo/rocket))
		return FALSE
	return TRUE

/mob/living/carbon/xenomorph/warrior/bulwark/proc/reflect_shot(atom/movable/projectile/P)
	var/atom/shooter = P.firer
	var/turf/our_turf = get_turf(src)
	var/atom/movable/projectile/N
	if(istype(P, /atom/movable/projectile/hitscan))
		var/atom/movable/projectile/hitscan/HP = P
		N = new /atom/movable/projectile/hitscan(our_turf, HP.effect_icon)
	else
		N = new /atom/movable/projectile(our_turf)

	N.generate_bullet(P.ammo)
	// generate_bullet() resets everything to ammo defaults, so carry over what the original shot actually had
	// Half damage and half falloff: half of what the original shot would do over the distance flown back
	N.damage = P.damage * 0.5
	N.damage_falloff = P.damage_falloff * 0.5
	N.penetration = P.penetration
	N.additional_xeno_penetration = P.additional_xeno_penetration
	N.armor_type = P.armor_type
	N.sundering = 0
	N.def_zone = P.def_zone
	N.bulwark_reflected = TRUE

	// The original shot is spent. Zeroed in case its ammo passes through mobs
	var/max_range = P.proj_max_range
	P.damage = 0
	P.sundering = 0

	N.fire_at(shooter, src, src, max_range, recursivity = TRUE)
