/obj/item/stack/hesco
	name = "packed HESCO barricades"
	desc = "A bundle of prefabricated HESCO barriers."
	singular_name = "HESCO barricade"
	stack_name = "bundle"
	icon = 'icons/obj/structures/barricades/hesco.dmi'
	icon_state = "sand_wall_pile"
	worn_icon_state = "sandbag_pile"
	worn_icon_list = list(
		slot_l_hand_str = 'icons/mob/inhands/items/stacks_left.dmi',
		slot_r_hand_str = 'icons/mob/inhands/items/stacks_right.dmi',
	)
	color = "#a98c7c"
	w_class = WEIGHT_CLASS_NORMAL
	amount = 3
	max_amount = 3

/obj/item/stack/hesco/attack_self(mob/living/user)
	. = ..()
	var/static/datum/stack_recipe/deploy = new("HESCO barricade", /obj/structure/barricade/hesco, 1, time = 3 SECONDS, crafting_flags = CRAFT_CHECK_DENSITY | CRAFT_CHECK_DIRECTION | CRAFT_ON_SOLID_GROUND)
	create_object(user, deploy, 1)

/obj/structure/barricade/hesco
	name = "HESCO barricade"
	desc = "A sand-filled barrier that provides better protection than a makeshift sandbag wall. It requires specialized equipment to install, but can be patched with filled sandbags."
	icon = 'icons/obj/structures/barricades/hesco.dmi'
	icon_state = "sand_wall"
	barricade_type = "sand_wall"
	color = "#a98c7c"
	layer = OBJ_LAYER
	max_integrity = 500
	soft_armor = list(MELEE = 20, BULLET = 40, LASER = 40, ENERGY = 40, BOMB = 20, BIO = 100, FIRE = 100, ACID = 40)
	coverage = 128
	stack_type = /obj/item/stack/sandbags
	destroyed_stack_amount = 1
	hit_sound = 'sound/weapons/genhit.ogg'
	can_change_dmg_state = FALSE
	can_wire = FALSE

/obj/structure/barricade/hesco/attackby(obj/item/item, mob/user, params)
	if(get_self_acid())
		balloon_alert(user, "It's melting!")
		return TRUE
	if(!istype(item, /obj/item/stack/sandbags))
		return ..()
	if(obj_integrity >= max_integrity)
		balloon_alert(user, "Already repaired")
		return TRUE
	if(LAZYACCESS(user.do_actions, src))
		return TRUE

	var/obj/item/stack/sandbags/bags = item
	balloon_alert_to_viewers("Patching barricade...")
	if(!do_after(user, 2 SECONDS, NONE, src, BUSY_ICON_BUILD) || obj_integrity >= max_integrity)
		return TRUE
	if(get_self_acid())
		balloon_alert(user, "It's melting!")
		return TRUE
	if(!QDELETED(bags) && bags.use(1))
		repair_damage(max_integrity * 0.5, user)
		balloon_alert_to_viewers("Repaired")
	return TRUE

/obj/structure/barricade/hesco/take_damage(damage_amount, damage_type = BRUTE, damage_flag, effects = TRUE, attack_dir, armour_penetration = 0, mob/living/blame_mob)
	if(damage_type == BURN && damage_flag == MELEE)
		damage_amount *= 1.5
	return ..()
