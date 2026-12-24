//The Deferson rapid engagement rifle.
/obj/item/weapon/gun/rifle/dragoon
	name = "\improper Deferson Mk1 rapid engagement rifle"
	desc = "A compact semi-automatic rifle built for short engagements and quick repositioning. Its integral magazine feeds from stripper clips and takes proprietary 9.8x22mm cartridges with triangular cases."
	icon = 'icons/obj/items/gun/marksman64.dmi'
	icon_state = "dragoon"
	worn_icon_state = "dragoon"
	worn_worn_icon_state_slots = list(slot_back_str = "garand")
	inhand_x_dimension = 64
	inhand_y_dimension = 32
	worn_icon_list = list(
		slot_l_hand_str = 'icons/mob/inhands/gun/marksman_lefthand_64.dmi',
		slot_r_hand_str = 'icons/mob/inhands/gun/marksman_righthand_64.dmi',
	)
	fire_sound = 'sound/weapons/guns/fire/mp38_1.ogg'
	dry_fire_sound = 'sound/weapons/guns/fire/sniper_empty.ogg'
	unload_sound = 'sound/weapons/guns/interact/c99_unload.ogg'
	reload_sound = 'sound/weapons/guns/interact/ml12_reload.ogg'
	empty_sound = null
	caliber = CALIBER_98x22 //codex
	max_chamber_items = 10 //codex
	default_ammo_type = /datum/ammo/bullet/dragoon
	allowed_ammo_types = list(
		/obj/item/ammo_magazine/rifle/boltclip/dragoon,
		/obj/item/ammo_magazine/rifle/boltclip/dragoon/pox
	)
	attachable_allowed = list(
		/obj/item/attachable/magnetic_harness,
		/obj/item/attachable/suppressor/unremovable/invisible,
		/obj/item/attachable/angledgrip,
		/obj/item/attachable/verticalgrip,
		/obj/item/attachable/motiondetector,
		/obj/item/attachable/scope/mini,
		/obj/item/attachable/flashlight,
		/obj/item/attachable/foldable/bipod
	)
	starting_attachment_types = list(/obj/item/attachable/suppressor/unremovable/invisible)

	gun_features_flags = GUN_WIELDED_FIRING_ONLY|GUN_AMMO_COUNTER|GUN_SMOKE_PARTICLES
	reciever_flags = AMMO_RECIEVER_HANDFULS|AMMO_RECIEVER_MULTICLIP

	gun_firemode_list = list(GUN_FIREMODE_SEMIAUTO)
	attachable_offset = list("muzzle_x" = 32, "muzzle_y" = 17,"rail_x" = 22, "rail_y" = 18, "under_x" = 32, "under_y" = 14, "stock_x" = 20, "stock_y" = 14)
	actions_types = list(/datum/action/item_action/aim_mode)
	aim_fire_delay = 1.25 SECONDS

	burst_amount = 0
	fire_delay = 0.5 SECONDS
	accuracy_mult = 1.15
	accuracy_mult_unwielded = 0.75
	scatter = 0
	scatter_unwielded = 25
	recoil = 0
	recoil_unwielded = 4
	aim_slowdown = 0.60
	movement_acc_penalty_mult = 3

/datum/ammo/bullet/dragoon
	name = "exotic rifle bullet"
	damage_falloff = 0.5
	ammo_behavior_flags = AMMO_BALLISTIC|AMMO_SNIPER
	accurate_range = 20
	shell_speed = 4
	max_range = 30
	handful_amount = 4
	damage = 45
	penetration = 17.5
	sundering = 2
	accurate_range_min = 4

/datum/ammo/bullet/dragoon/flathead
	name = "flathead exotic rifle bullet"
	handful_amount = 4
	damage_type = STAMINA
	damage = 45
	penetration = 15
	sundering = 20

/datum/ammo/bullet/dragoon/pox
	name = "green-tipped exotic rifle bullet"
	damage = 30
	penetration = 10
	sundering = 3

/datum/ammo/bullet/dragoon/pox/on_hit_mob(mob/target_mob, atom/movable/projectile/proj)
	if(iscarbon(target_mob))
		var/mob/living/carbon/carbon_victim = target_mob
		carbon_victim.reagents.add_reagent(/datum/reagent/toxin/poxomelanin, 4, no_overdose = FALSE)
/datum/ammo/energy/plasma_dmr
	name = "ionized plasma bolt"
	icon_state = "overchargedlaser_green"
	hud_state = "electrothermal"
	hud_state_empty = "electrothermal_empty"
	damage = 50
	accurate_range = 11
	max_range = 22
	penetration = 7
	shell_speed = 3.5
	damage_falloff = 2
	ammo_behavior_flags = AMMO_ENERGY|AMMO_INCENDIARY|AMMO_TARGET_TURF
	bullet_color = LIGHT_COLOR_ELECTRIC_GREEN

	///Fire burn time
	var/burn_time = 15
	///Fire damage
	var/burn_damage = 10
	///Fire color
	var/fire_color = "green"

/datum/ammo/energy/plasma_dmr/proc/drop_fire(atom/target, atom/movable/projectile/proj)
	var/turf/target_turf = get_turf(target)
	if(!target_turf)
		return
	var/burn_mod = 1
	if(istype(target_turf, /turf/closed/wall))
		burn_mod = 3
	target_turf.ignite(burn_time, burn_damage * burn_mod, fire_color)

	for(var/mob/living/mob_caught in target_turf)
		if(mob_caught.stat == DEAD || mob_caught == target)
			continue
		mob_caught.adjust_fire_stacks(burn_damage)
		mob_caught.IgniteMob()

/datum/ammo/energy/plasma_dmr/on_hit_turf(turf/target_turf, atom/movable/projectile/proj)
	drop_fire(target_turf, proj)

/datum/ammo/energy/plasma_dmr/on_hit_mob(mob/target_mob, atom/movable/projectile/proj)
	drop_fire(target_mob, proj)

/datum/ammo/energy/plasma_dmr/on_hit_obj(obj/target_obj, atom/movable/projectile/proj)
	drop_fire(target_obj, proj)

/datum/ammo/energy/plasma_dmr/do_at_max_range(turf/target_turf, atom/movable/projectile/proj)
	drop_fire(target_turf, proj)

//PMR-14 Plasma Marksman Rifle
/obj/item/weapon/gun/rifle/plasma_dmr
	name = "\improper PMR-14 plasma marksman rifle"
	desc = "An experimental weapon designed to set the terrain and targets on fire. It hums with power as magnetic fields coil round each other. This is the Designated Marksman Rifle variant of the series with twenty bolts and higher projectile velocity."
	icon = 'icons/obj/items/gun/energy64.dmi'
	icon_state = "lamplighter"
	worn_icon_state = "lamplighter"
	worn_worn_icon_state_slots = list(slot_back_str = "plasmarifle")
	ammo_level_icon = ""
	inhand_x_dimension = 64
	inhand_y_dimension = 32
	worn_icon_list = list(
		slot_l_hand_str = 'icons/mob/inhands/gun/energy_lefthand_64.dmi',
		slot_r_hand_str = 'icons/mob/inhands/gun/energy_righthand_64.dmi',
	)
	gun_firemode_list = list(GUN_FIREMODE_AUTOMATIC)
	caliber = CALIBER_PLASMA
	max_shots = 20
	reload_sound = 'sound/weapons/guns/interact/tp14_reload.ogg'
	fire_sound = 'sound/weapons/guns/fire/laser3.ogg'
	default_ammo_type = /obj/item/ammo_magazine/rifle/plasma_dmr
	allowed_ammo_types = list(/obj/item/ammo_magazine/rifle/plasma_dmr)
	type_of_casings = null
	attachable_offset = list("muzzle_x" = 48, "muzzle_y" = 18,"rail_x" = 25, "rail_y" = 22, "under_x" = 30, "under_y" = 15, "stock_x" = 21, "stock_y" = 17)
	attachable_allowed = list(
		/obj/item/attachable/bayonet/converted,
		/obj/item/attachable/bayonet,
		/obj/item/attachable/bayonetknife/som,
		/obj/item/attachable/reddot,
		/obj/item/attachable/verticalgrip,
		/obj/item/attachable/angledgrip,
		/obj/item/attachable/lasersight,
		/obj/item/attachable/flashlight/under,
		/obj/item/attachable/flashlight,
		/obj/item/attachable/foldable/bipod,
		/obj/item/attachable/gyro,
		/obj/item/attachable/extended_barrel,
		/obj/item/attachable/magnetic_harness,
		/obj/item/attachable/scope,
		/obj/item/attachable/scope/marine,
		/obj/item/attachable/scope/mini/dmr,
		/obj/item/attachable/motiondetector,
		/obj/item/weapon/gun/pistol/plasma_pistol,
		/obj/item/weapon/gun/shotgun/combat/masterkey,
		/obj/item/weapon/gun/flamer/mini_flamer,
		/obj/item/weapon/gun/grenade_launcher/underslung,
		/obj/item/attachable/buildasentry,
		/obj/item/weapon/gun/rifle/pepperball/pepperball_mini,
		/obj/item/weapon/gun/flamer/hydro_cannon,
		/obj/item/attachable/shoulder_mount,
	)

	muzzleflash_iconstate = "muzzle_flash_laser"
	gun_features_flags = GUN_CAN_POINTBLANK|GUN_ENERGY|GUN_AMMO_COUNTER|GUN_IS_ATTACHMENT|GUN_SMOKE_PARTICLES|GUN_SHOWS_LOADED
	reciever_flags = AMMO_RECIEVER_MAGAZINES|AMMO_RECIEVER_AUTO_EJECT|AMMO_RECIEVER_DO_NOT_EJECT_HANDFULS|AMMO_RECIEVER_CYCLE_ONLY_BEFORE_FIRE
	actions_types = list()
	wield_delay = 1.5 SECONDS
	muzzle_flash_color = COLOR_GREEN

	aim_slowdown = 0.5
	fire_delay = 1 SECONDS
	scatter_unwielded = 20
	recoil = 0
	recoil_unwielded = 2

/obj/item/ammo_magazine/rifle/plasma_dmr
	name = "\improper PMR-14 plasma cell"
	desc = "An energy cell for the PMR-14 plasma marksman rifle."
	icon = 'icons/obj/items/ammo/magazine.dmi'
	caliber = CALIBER_PLASMA
	icon_state = "lamplighter"
	max_rounds = 20
	w_class = WEIGHT_CLASS_NORMAL
	default_ammo = /datum/ammo/energy/plasma_dmr
	magazine_flags = NONE
	icon_state_mini = "mag_plasma"
/obj/item/weapon/gun/pistol/xmdivider/ntc
	name = "\improper T105 Unity revolver"
	desc = "A TerraGov revolver reverse-engineered from Intertech's Divider. The T105 trades burst fire for more stopping power per shot and accepts standard .357 and Foxfire rounds."
	icon = 'icons/obj/items/gun/pistol64.dmi'
	icon_state = "t105"
	worn_icon_state = "t105"
	fire_animation = null
	worn_icon_list = list(
		slot_l_hand_str = 'icons/mob/inhands/gun/pistol_lefthand_1.dmi',
		slot_r_hand_str = 'icons/mob/inhands/gun/pistol_righthand_1.dmi',
	)
	caliber = CALIBER_357 //codex
	max_shells = 6
	default_ammo_type = /obj/item/ammo_magazine/pistol/ntunity
	allowed_ammo_types = list(/obj/item/ammo_magazine/pistol/xmdivider, /obj/item/ammo_magazine/pistol/ntunity)
	force = 8
	attachable_allowed = list(
		/obj/item/attachable/bayonet/converted,
		/obj/item/attachable/flashlight,
		/obj/item/attachable/compensator,
		/obj/item/attachable/heavy_barrel,
		/obj/item/attachable/extended_barrel,
		/obj/item/attachable/lasersight,
		/obj/item/attachable/lace,
	)
	attachable_offset = list("muzzle_x" = 32, "muzzle_y" = 20, "rail_x" = 17, "rail_y" = 22, "under_x" = 29, "under_y" = 15, "stock_x" = 10, "stock_y" = 18)
	burst_amount = 1
	//gonna adjust for no burst fire.
	windup_delay = 0.2 SECONDS
	fire_delay = 0.2 SECONDS
	scatter_unwielded = 4
	scatter = 1
	damage_mult = 1.3
	gun_firemode_list = list(GUN_FIREMODE_SEMIAUTO)
	recoil = 1
	recoil_unwielded = 5
	//no red dot, holo sight instead.
	accuracy_mult_unwielded = 0.8
	accuracy_mult = 1
	aim_speed_modifier = 0.50

//XM104 cylinder placed in pistols
/obj/item/ammo_magazine/pistol/ntunity
	name = "\improper T105 Unity Foxfire cylinder (.357)"
	desc = "A T105 Unity cylinder loaded with .357 Foxfire armor-piercing incendiary rounds."
	icon = 'icons/obj/items/ammo/pistol.dmi'
	default_ammo = /datum/ammo/bullet/revolver/heavy/foxfire
	max_rounds = 6
	caliber = CALIBER_357
	icon_state = "t105"
	icon_state_mini = "mag_pistol"
	bonus_overlay = "t105_fox"

/datum/ammo/bullet/revolver/heavy/foxfire
	name = "armor-piercing foxfire heavy revolver bullet"
	handful_amount = 6
	damage = 50
	penetration = 15
	sundering = 5
	ammo_behavior_flags = AMMO_INCENDIARY|AMMO_BALLISTIC

/datum/ammo/bullet/revolver/heavy/foxfire/on_hit_mob(mob/target_mob, atom/movable/projectile/proj)
    if(ishuman(target_mob))
        staggerstun(target_mob, proj, paralyze = 0, stun = 0, stagger = 1 SECONDS, slowdown = 1, knockback = 1)
    else
        staggerstun(target_mob, proj, paralyze = 1 SECONDS, stagger = 1 SECONDS, slowdown = 1, knockback = 1)

// RPO-S, old VSD disposable rocket launcher, thermobaric firing.

/obj/item/weapon/gun/launcher/rocket/oneuse/thermobaric
	name = "\improper RPO-S Disposable Incendiary Rocket Launcher"
	desc = "An old design still in circulation after being produced by the millions back in the day as the relatively simple, inexpensive design allowed it to be issued in mass and thrown around like candy."
	icon = 'icons/obj/items/gun/special64.dmi'
	icon_state = "rpo"
	worn_icon_state = "rpo"
	worn_icon_list = list(
		slot_l_hand_str = 'icons/mob/inhands/gun/special_lefthand_1.dmi',
		slot_r_hand_str = 'icons/mob/inhands/gun/special_righthand_1.dmi',
	)
	caliber = CALIBER_93MM //codex
	default_ammo_type = /obj/item/ammo_magazine/rocket/oneuse/thermobaric
	allowed_ammo_types = list(/obj/item/ammo_magazine/rocket/oneuse/thermobaric)

/obj/item/ammo_magazine/rifle/boltclip/dragoon
	icon = 'icons/obj/items/ammo/magazine.dmi'
	name = "clip of 9.8x22mm rifle rounds"
	desc = "A Disposible Stripper clip filled with exotic rifle bullets."
	icon_state = "clipdragoon"
	default_ammo = /datum/ammo/bullet/dragoon
	caliber = CALIBER_98x22
	max_rounds = 5
	w_class = WEIGHT_CLASS_SMALL
	icon_state_mini = "clips"
	reload_delay = 5
/obj/item/ammo_magazine/rifle/boltclip/dragoon/pox //Poison rounds
	name = "clip of green-tipped 9.8x22mm rifle rounds"
	desc = "A Disposible Stripper clip filled with exotic rifle bullets."
	icon_state = "clipdragoonp"
	default_ammo = /datum/ammo/bullet/dragoon/pox
	caliber = CALIBER_98x22
	max_rounds = 5
	w_class = WEIGHT_CLASS_SMALL
	icon_state_mini = "clips"
	reload_delay = 5
/obj/item/ammo_magazine/rocket/oneuse/thermobaric
	name = "\improper 93mm thermobaric Rocket"
	desc = "A rocket used to reload a one use rocket once returned to an armory."
	caliber = CALIBER_93MM
	icon_state = "rocket"
	w_class = WEIGHT_CLASS_BULKY
	max_rounds = 1
	default_ammo = /datum/ammo/rocket/oneuse/thermobaric
	reload_delay = 30
/datum/ammo/rocket/oneuse/thermobaric // disposable thermobaric
	name = "thermobaric Rocket"
	hud_state = "rpg_thermobaric"
	damage = 15
	accurate_range = 8
	penetration = 15
	sundering = 15
	max_range = 15
/datum/ammo/rocket/oneuse/thermobaric/drop_nade(turf/target_turf, atom/movable/projectile/proj)
	cell_explosion(target_turf, 75, 35)
	flame_radius(2, target_turf)
