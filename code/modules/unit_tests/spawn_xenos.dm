/datum/unit_test/spawn_xenos/Run()
	var/list/mob/living/carbon/xenomorph/xenos = list()
	GLOB.xeno_stat_multiplicator_buff = 1
	for(var/castetype in GLOB.xeno_caste_datums)
		var/xeno_type = GLOB.xeno_caste_datums[castetype][XENO_UPGRADE_BASETYPE].caste_type_path
		xenos += allocate(xeno_type)

	sleep(1 SECONDS)

	for(var/mob/living/carbon/xenomorph/X AS in xenos)
		X.upgrade_xeno(X.upgrade_next())

	sleep(1 SECONDS)

/datum/unit_test/dragun_rifle/Run()
	var/mob/living/carbon/xenomorph/dragun/dragun = allocate(/mob/living/carbon/xenomorph/dragun)
	var/obj/item/weapon/gun/dragun/rifle = dragun.hand_dragun
	TEST_ASSERT(rifle && dragun.get_active_held_item() == rifle, "Dragun must spawn holding its integrated rifle.")
	TEST_ASSERT(!dragun.dropItemToGround(rifle), "The integrated rifle must not be droppable.")
	TEST_ASSERT(!rifle.able_to_fire(dragun), "The rifle must not fire one-handed.")
	TEST_ASSERT_NULL(rifle.make_worn_icon(), "The lowered rifle must not overlay the body.")
	TEST_ASSERT_NULL(rifle.make_worn_icon(inhands = TRUE, slot_name = slot_l_hand_str), "The rifle must not create an in-hand body overlay.")
	dragun.update_inv_l_hand()
	dragun.update_inv_r_hand()
	TEST_ASSERT_NULL(dragun.overlays_standing[L_HAND_LAYER], "The lowered rifle must not add a left-hand overlay.")
	TEST_ASSERT_NULL(dragun.overlays_standing[R_HAND_LAYER], "The lowered rifle must not add a right-hand overlay.")
	TEST_ASSERT_EQUAL(rifle.icon, 'icons/Xeno/dragun_item.dmi', "The HUD must use the canonical item sprites.")
	TEST_ASSERT_EQUAL(rifle.ammo_datum_type, /datum/ammo/xeno/acid, "The rifle must fire acid.")
	TEST_ASSERT_EQUAL(rifle.force, 75, "The integrated rifle blade must deal 75 melee damage.")
	TEST_ASSERT_NULL(rifle.muzzle_flash, "The integrated rifle must not create a muzzle flash.")
	rifle.wield_delay = 0
	rifle.wield_penalty = 0
	rifle.wield(dragun)
	TEST_ASSERT(istype(dragun.get_inactive_held_item(), /obj/item/weapon/twohanded/offhand), "Wielding must occupy the other hand.")
	TEST_ASSERT_EQUAL(dragun.icon_state, "Dragun Up Gun", "Wielding must raise the body sprite.")
	TEST_ASSERT_NULL(rifle.make_worn_icon(), "The raised rifle must not overlay the body.")
	TEST_ASSERT_NULL(rifle.make_worn_icon(inhands = TRUE, slot_name = slot_r_hand_str), "The raised rifle must not create an in-hand body overlay.")
	dragun.update_inv_l_hand()
	dragun.update_inv_r_hand()
	TEST_ASSERT_NULL(dragun.overlays_standing[dragun.l_hand == rifle ? L_HAND_LAYER : R_HAND_LAYER], "The raised rifle must not add a body overlay in its hand.")
	TEST_ASSERT_EQUAL(rifle.icon_state, "hand_dragun", "Wielding must retain the HUD icon.")
	dragun.set_plasma(0)
	TEST_ASSERT(!rifle.able_to_fire(dragun), "The rifle must not fire without plasma.")
	dragun.set_plasma(100)
	TEST_ASSERT(rifle.able_to_fire(dragun), "A wielded rifle with plasma must be able to fire.")
	rifle.last_fired = world.time - rifle.fire_delay
	TEST_ASSERT(!rifle.gun_on_cooldown(dragun), "The rifle cooldown must expire for a xeno without human signals.")
	var/turf/target = get_step(dragun, EAST)
	rifle.start_fire(dragun, target, target, null, null, TRUE)
	TEST_ASSERT_EQUAL(dragun.plasma_stored, 100 - rifle.plasma_cost, "One shot must spend exactly one plasma charge.")
	TEST_ASSERT(rifle.gun_on_cooldown(dragun), "A shot must start the rifle cooldown.")
	rifle.start_fire(dragun, target, target, null, null, TRUE)
	TEST_ASSERT_EQUAL(dragun.plasma_stored, 100 - rifle.plasma_cost, "A click during cooldown must not fire again.")
	rifle.last_fired = world.time - rifle.fire_delay
	TEST_ASSERT(!rifle.gun_on_cooldown(dragun), "The cooldown must expire after firing too.")
	rifle.unwield(dragun)
	TEST_ASSERT(!dragun.get_inactive_held_item(), "Unwielding must release the second hand.")
	TEST_ASSERT(dragun.icon_state != "Dragun Up Gun", "Unwielding must restore the normal body sprite.")
	var/normal_entries = 0
	var/primordial_entries = 0
	for(var/xeno_type in GLOB.all_xeno_types)
		if(xeno_type == /mob/living/carbon/xenomorph/dragun)
			normal_entries++
		if(xeno_type == /mob/living/carbon/xenomorph/dragun/primordial)
			primordial_entries++
	TEST_ASSERT_EQUAL(normal_entries, 1, "The selection list must contain normal Dragun exactly once.")
	TEST_ASSERT_EQUAL(primordial_entries, 1, "The selection list must contain Primordial Dragun exactly once.")
	var/datum/tgui_list_input/selection = new(dragun, "Choose a xenomorph", "Join Valhalla", GLOB.all_xeno_types, null, 0, GLOB.always_state)
	TEST_ASSERT_EQUAL(selection.items_map["/mob/living/carbon/xenomorph/dragun"], /mob/living/carbon/xenomorph/dragun, "Valhalla's actual input menu must expose a selectable Dragun entry.")
	TEST_ASSERT_EQUAL(selection.items_map["/mob/living/carbon/xenomorph/dragun/primordial"], /mob/living/carbon/xenomorph/dragun/primordial, "Valhalla's actual input menu must expose a selectable Primordial Dragun entry.")
	qdel(selection)

/datum/unit_test/dragun_rifle_melee/Run()
	var/mob/living/carbon/xenomorph/dragun/dragun = allocate(/mob/living/carbon/xenomorph/dragun)
	var/mob/living/carbon/xenomorph/runner/ally = allocate(/mob/living/carbon/xenomorph/runner)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human)
	var/obj/item/weapon/gun/dragun/rifle = dragun.hand_dragun
	dragun.a_intent = INTENT_HARM
	var/ally_health = ally.health
	rifle.melee_attack_chain(dragun, ally, null, FALSE)
	TEST_ASSERT_EQUAL(ally.health, ally_health, "The integrated blade must not damage a same-hive xeno on harm intent.")
	TEST_ASSERT(ally.issamexenohive(rifle), "Projectiles fired from the integrated rifle must retain the owner's hive protection.")
	dragun.a_intent = INTENT_HELP
	var/victim_health = victim.health
	rifle.melee_attack_chain(dragun, victim, null, FALSE)
	TEST_ASSERT_EQUAL(victim.health, victim_health, "The integrated blade must respect help intent.")
	dragun.a_intent = INTENT_HARM
	ADD_TRAIT(dragun, TRAIT_HANDS_BLOCKED, TRAIT_GENERIC)
	rifle.melee_attack_chain(dragun, victim, null, FALSE)
	TEST_ASSERT_EQUAL(victim.health, victim_health, "Blocked hands must prevent integrated blade attacks.")
	REMOVE_TRAIT(dragun, TRAIT_HANDS_BLOCKED, TRAIT_GENERIC)
	rifle.melee_attack_chain(dragun, victim, null, FALSE)
	TEST_ASSERT(victim.health < victim_health, "The integrated blade must still damage an unprotected enemy on harm intent.")

/datum/unit_test/dragun_bite/Run()
	var/mob/living/carbon/xenomorph/dragun/dragun = allocate(/mob/living/carbon/xenomorph/dragun)
	dragun.apply_status_effect(/datum/status_effect/xeno_enhancement/dragun/maw)
	var/datum/action/ability/activable/xeno/dragun_bite/bite = dragun.actions_by_path[/datum/action/ability/activable/xeno/dragun_bite]
	TEST_ASSERT(bite, "Predatory Maw must grant Bite.")
	TEST_ASSERT("Dragun bite" in icon_states(dragun.icon), "The bite animation must exist.")
	bite.select()
	var/turf/destination = get_step(dragun, EAST)
	dragun.set_plasma(249)
	TEST_ASSERT(!bite.can_use_ability(destination, TRUE), "Bite must require 250 plasma.")
	dragun.set_plasma(300)
	bite.charging = TRUE
	bite.bite_destination = destination
	var/generation = bite.charge_generation
	bite.release_charge()
	TEST_ASSERT(!bite.charge_valid(generation), "Mouse release must invalidate preparation.")
	TEST_ASSERT_EQUAL(dragun.plasma_stored, 300, "Cancelled preparation must not spend plasma.")
	TEST_ASSERT(bite.action_COOLDOWN_FINISHED(), "Cancelled preparation must not start cooldown.")
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human)
	victim.status_flags |= GODMODE
	TEST_ASSERT(!bite.apply_bite(victim), "Bite must not harm protected targets.")
	var/datum/limb/chest = victim.get_limb(BODY_ZONE_CHEST)
	TEST_ASSERT_EQUAL(length(chest.wounds), 0, "Rejected bites must not add bleeding.")
	victim.status_flags &= ~GODMODE
	var/health_before = victim.health
	TEST_ASSERT(bite.apply_bite(victim), "Bite must hit an unprotected human.")
	TEST_ASSERT(victim.health < health_before, "Bite must deal damage through the alien attack path.")
	var/found_bleeding = FALSE
	for(var/datum/wound/internal_bleeding/wound in chest.wounds)
		if(wound.damage == 3)
			found_bleeding = TRUE
	TEST_ASSERT(found_bleeding, "A successful bite must add strength-3 internal bleeding.")
	bite.clean_bite()
	TEST_ASSERT(!dragun.biting && !bite.bite_victim && !bite.leaping, "Bite cleanup must release its state.")

/datum/unit_test/dragun_rifle_charge/Run()
	var/mob/living/carbon/xenomorph/dragun/dragun = allocate(/mob/living/carbon/xenomorph/dragun)
	var/obj/item/weapon/gun/dragun/rifle = dragun.hand_dragun
	var/datum/action/ability/xeno_action/dragun_charge/charge = dragun.actions_by_path[/datum/action/ability/xeno_action/dragun_charge]
	TEST_ASSERT_EQUAL(charge.max_charge(), 3, "Normal Dragun must have three charge levels.")
	for(var/level in 0 to 5)
		rifle.charge_level = level
		TEST_ASSERT_EQUAL(rifle.get_shot_cost(), 25, "Shot cost must stay at base cost after paying for charge levels.")
	rifle.reset_charge()
	dragun.set_plasma(300)
	charge.action_activate()
	TEST_ASSERT_EQUAL(rifle.charge_level, 1, "One click must add exactly one level.")
	TEST_ASSERT_EQUAL(dragun.plasma_stored, 275, "First charge must cost 25 plasma immediately.")
	charge.action_activate()
	TEST_ASSERT_EQUAL(dragun.plasma_stored, 225, "Second charge must cost 50 plasma.")
	dragun.set_plasma(99)
	charge.action_activate()
	TEST_ASSERT_EQUAL(rifle.charge_level, 2, "Insufficient plasma must preserve the charge level.")
	TEST_ASSERT_EQUAL(dragun.plasma_stored, 99, "Rejected charging must not spend plasma.")
	dragun.set_plasma(100)
	charge.action_activate()
	TEST_ASSERT_EQUAL(rifle.charge_level, 3, "Third charge must be reachable with 100 plasma.")
	TEST_ASSERT_EQUAL(dragun.plasma_stored, 0, "Third charge must cost 100 plasma.")
	charge.action_activate()
	TEST_ASSERT_EQUAL(rifle.charge_level, 3, "Charging must not exceed the caste cap.")
	rifle.reset_charge()
	TEST_ASSERT_EQUAL(charge.action_icon_state, "0_3", "Reset must restore the normal uncharged icon.")
	var/mob/living/carbon/xenomorph/dragun/primordial/primo = allocate(/mob/living/carbon/xenomorph/dragun/primordial)
	var/datum/action/ability/xeno_action/dragun_charge/primo_charge = primo.actions_by_path[/datum/action/ability/xeno_action/dragun_charge]
	TEST_ASSERT_EQUAL(primo_charge.max_charge(), 5, "Primordial Dragun must have five charge levels.")
	TEST_ASSERT_EQUAL(primo.xeno_caste.plasma_max, 400, "Primordial Dragun must have 400 maximum plasma.")
	primo.hand_dragun.reset_charge()
	TEST_ASSERT_EQUAL(primo_charge.action_icon_state, "0_5", "Primordial reset must use the five-level icon.")

/datum/unit_test/dragun_live_ammunition/Run()
	var/mob/living/carbon/xenomorph/dragun/dragun = allocate(/mob/living/carbon/xenomorph/dragun)
	dragun.apply_status_effect(/datum/status_effect/xeno_enhancement/dragun/live)
	var/obj/item/weapon/gun/dragun/rifle = dragun.hand_dragun
	var/datum/action/ability/xeno_action/dragun_create_live/create = dragun.actions_by_path[/datum/action/ability/xeno_action/dragun_create_live]
	var/datum/action/ability/xeno_action/dragun_aim/aim = dragun.actions_by_path[/datum/action/ability/xeno_action/dragun_aim]
	var/datum/action/ability/xeno_action/dragun_charge/charge = dragun.actions_by_path[/datum/action/ability/xeno_action/dragun_charge]
	create.action_activate()
	TEST_ASSERT_EQUAL(rifle.live_rounds, 0, "Crafting without a held bone must fail.")
	var/obj/item/stack/dragun_bone/bones = allocate(/obj/item/stack/dragun_bone, get_turf(dragun), 2)
	dragun.put_in_hands(bones)
	rifle.charge_level = 1
	create.action_activate()
	TEST_ASSERT_EQUAL(bones.amount, 2, "Crafting must not consume bones while acid is charged.")
	rifle.reset_charge()
	create.action_activate()
	TEST_ASSERT_EQUAL(rifle.live_rounds, 3, "One bone must produce three Live rounds.")
	TEST_ASSERT_EQUAL(bones.amount, 1, "Crafting must consume exactly one bone.")
	TEST_ASSERT_EQUAL(rifle.get_shot_cost(), 0, "Live mode must cost no plasma.")
	create.action_activate()
	TEST_ASSERT_EQUAL(bones.amount, 1, "A loaded magazine must reject more bones.")
	aim.action_activate()
	TEST_ASSERT_EQUAL(rifle.get_shot_cost(), 25, "Acid mode must retain its plasma cost.")
	TEST_ASSERT_EQUAL(rifle.live_rounds, 3, "Switching modes must preserve ammunition.")
	dragun.set_plasma(300)
	charge.action_activate()
	TEST_ASSERT_EQUAL(rifle.charge_level, 0, "Loaded Live must block charging even in acid mode.")
	TEST_ASSERT_EQUAL(dragun.plasma_stored, 300, "Rejected charging must not spend plasma.")
	var/datum/ammo/live = GLOB.ammo_list[/datum/ammo/xeno/acid/heavy/passthrough/dragun_live]
	TEST_ASSERT_EQUAL(live.damage, 27, "Live must deal 27 base damage.")
	TEST_ASSERT(live.ammo_behavior_flags & AMMO_SPECIAL_PROCESS, "Live must process guidance during flight.")

/datum/unit_test/dragun_bone_storage/Run()
	var/mob/living/carbon/xenomorph/dragun/dragun = allocate(/mob/living/carbon/xenomorph/dragun)
	var/datum/action/ability/xeno_action/dragun_hide_bone/hide = dragun.actions_by_path[/datum/action/ability/xeno_action/dragun_hide_bone]
	var/obj/item/stack/dragun_bone/bones = allocate(/obj/item/stack/dragun_bone, get_turf(dragun), 7)
	dragun.put_in_hands(bones)
	hide.action_activate()
	TEST_ASSERT_EQUAL(dragun.stored_bones, 5, "Internal storage must accept five bones.")
	TEST_ASSERT_EQUAL(bones.amount, 2, "Storing bones must preserve the excess in hand.")
	hide.action_activate()
	TEST_ASSERT_EQUAL(bones.amount, 2, "Full storage must not consume more bones.")
	dragun.dropItemToGround(bones)
	hide.action_activate()
	TEST_ASSERT_EQUAL(dragun.stored_bones, 0, "Retrieving bones must empty internal storage.")
	var/obj/item/stack/dragun_bone/retrieved = dragun.get_inactive_held_item()
	if(!istype(retrieved))
		retrieved = dragun.get_active_held_item()
	TEST_ASSERT(istype(retrieved), "Retrieved bones must be placed in a hand.")
	TEST_ASSERT_EQUAL(retrieved.amount, 5, "Retrieving must preserve the stored amount.")
	hide.action_activate()
	dragun.death()
	TEST_ASSERT_EQUAL(dragun.stored_bones, 0, "Death must clear the internal bone reserve.")
	var/total_bones = 0
	for(var/obj/item/stack/dragun_bone/dropped in get_turf(dragun))
		total_bones += dropped.amount
	TEST_ASSERT_EQUAL(total_bones, 7, "Death must drop stored bones without losing or duplicating the original seven bones.")

/datum/unit_test/dragun_healing_balance/Run()
	var/mob/living/carbon/xenomorph/dragun/dragun = allocate(/mob/living/carbon/xenomorph/dragun)
	dragun.apply_status_effect(/datum/status_effect/xeno_enhancement/dragun/regeneration)
	dragun.adjust_brute_loss(200)
	dragun.adjust_fire_loss(100)
	TEST_ASSERT_EQUAL(dragun.get_brute_loss(), 200, "The healing penalty must not reduce incoming damage.")
	dragun.adjust_brute_loss(-40)
	dragun.adjust_fire_loss(-40)
	TEST_ASSERT_EQUAL(dragun.get_brute_loss(), 180, "Direct brute healing must be halved.")
	TEST_ASSERT_EQUAL(dragun.get_fire_loss(), 80, "Direct burn healing must be halved.")
	dragun.heal_xeno_damage(200, TRUE)
	TEST_ASSERT_EQUAL(dragun.get_fire_loss(), 0, "Passive healing must clear burns within its halved budget.")
	TEST_ASSERT_EQUAL(dragun.get_brute_loss(), 160, "Unused passive healing must carry over to brute without a second penalty.")
	dragun.adjust_fire_loss(100)
	var/obj/item/stack/dragun_bone/bones = allocate(/obj/item/stack/dragun_bone, get_turf(dragun), 6)
	dragun.put_in_hands(bones)
	var/datum/action/ability/xeno_action/dragun_heal_bone/heal = dragun.actions_by_path[/datum/action/ability/xeno_action/dragun_heal_bone]
	var/damage_before_channel = dragun.get_brute_loss() + dragun.get_fire_loss()
	addtimer(CALLBACK(dragun, TYPE_PROC_REF(/atom/movable, forceMove), get_step(dragun, EAST)), 1 SECONDS)
	heal.action_activate()
	TEST_ASSERT_EQUAL(bones.amount, 6, "Moving during bone healing must preserve the bones.")
	TEST_ASSERT_EQUAL(dragun.get_brute_loss() + dragun.get_fire_loss(), damage_before_channel, "Interrupted bone healing must not restore health.")
	heal.action_activate()
	TEST_ASSERT_EQUAL(bones.amount, 1, "Bone healing must consume five bones.")
	TEST_ASSERT_EQUAL(dragun.get_brute_loss() + dragun.get_fire_loss(), 35, "Bone healing must restore exactly 225 HP, not full health or 112.5 HP.")
	dragun.adjust_brute_loss(-20)
	TEST_ASSERT_EQUAL(dragun.get_brute_loss(), 25, "The normal healing penalty must resume after bone healing.")
	dragun.heal_from_bones()
	TEST_ASSERT_EQUAL(dragun.health, dragun.maxHealth, "Bone healing must stop at maximum health.")

/datum/unit_test/dragun_bite_landing/Run()
	var/mob/living/carbon/xenomorph/dragun/dragun = allocate(/mob/living/carbon/xenomorph/dragun)
	dragun.apply_status_effect(/datum/status_effect/xeno_enhancement/dragun/maw)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human)
	var/datum/action/ability/activable/xeno/dragun_bite/bite = dragun.actions_by_path[/datum/action/ability/activable/xeno/dragun_bite]
	victim.forceMove(get_turf(dragun))
	bite.bite_destination = get_turf(victim)
	bite.leaping = TRUE
	dragun.xeno_flags |= XENO_LEAPING
	var/health_before = victim.health
	bite.bite_landed()
	TEST_ASSERT(victim.health < health_before, "Landing on the victim's tile must immediately bite without grabbing.")
	TEST_ASSERT(!dragun.pulling, "Bite must not start pulling its victim.")
	TEST_ASSERT(dragun.biting, "A successful impact must play the bite animation.")
	TEST_ASSERT(!(dragun.xeno_flags & XENO_LEAPING), "Landing must clear the leap flag.")
	var/health_after = victim.health
	bite.bite_landed()
	TEST_ASSERT_EQUAL(victim.health, health_after, "A repeated landing signal must not bite twice.")
	bite.clean_bite()

/datum/unit_test/dragun_mutations/Run()
	var/mob/living/carbon/xenomorph/dragun/dragun = allocate(/mob/living/carbon/xenomorph/dragun)
	var/mob/living/carbon/xenomorph/dragun/other = allocate(/mob/living/carbon/xenomorph/dragun)
	var/datum/action/ability/xeno_action/dragun_charge/charge = dragun.actions_by_path[/datum/action/ability/xeno_action/dragun_charge]
	TEST_ASSERT(!dragun.actions_by_path[/datum/action/ability/activable/xeno/dragun_slash], "Base Dragun must not have Slash.")
	TEST_ASSERT(!dragun.actions_by_path[/datum/action/ability/activable/xeno/dragun_bite], "Base Dragun must not have Bite.")
	TEST_ASSERT(!dragun.actions_by_path[/datum/action/ability/xeno_action/dragun_create_live], "Base Dragun must not have Live.")
	TEST_ASSERT(!dragun.actions_by_path[/datum/action/ability/xeno_action/dragun_heal_bone], "Base Dragun must not have bone healing.")
	var/datum/action/ability/activable/xeno/dragun_taran/taran = dragun.actions_by_path[/datum/action/ability/activable/xeno/dragun_taran]
	TEST_ASSERT(taran, "Base Dragun must retain Taran.")
	dragun.hand_dragun.charge_level = 3
	dragun.hand_dragun.bolt_charge = 3
	dragun.apply_status_effect(/datum/status_effect/xeno_enhancement/dragun/blade)
	TEST_ASSERT_EQUAL(charge.max_charge(), 2, "Assault Blade must reduce the normal cap to two.")
	TEST_ASSERT_EQUAL(dragun.hand_dragun.charge_level, 2, "Buying Blade must clamp existing acid charge.")
	TEST_ASSERT_EQUAL(dragun.hand_dragun.bolt_charge, 2, "Buying Blade must clamp existing bone charge.")
	TEST_ASSERT_EQUAL(charge.action_icon_state, "2_2", "Charged Blade must use the reduced-cap artwork.")
	dragun.hand_dragun.reset_charge()
	TEST_ASSERT_EQUAL(charge.action_icon_state, "0_2", "Empty Blade must use the new two-level artwork.")
	TEST_ASSERT(charge.action_icon_state in icon_states(charge.action_icon), "Reduced charge artwork must exist.")
	TEST_ASSERT(!dragun.actions_by_path[taran.type], "Blade must replace Taran.")
	var/datum/action/ability/activable/xeno/dragun_slash/slash = dragun.actions_by_path[/datum/action/ability/activable/xeno/dragun_slash]
	TEST_ASSERT_EQUAL(slash.cooldown_duration, 10 SECONDS, "Slash must have a ten-second cooldown.")
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human)
	slash.apply_slash_hit(victim, 75)
	TEST_ASSERT(!victim.IsKnockdown(), "The first Slash must not knock down its victim.")
	slash.apply_slash_hit(victim, 45)
	TEST_ASSERT(victim.IsKnockdown(), "The second Slash must knock down its victim.")
	dragun.upgrade = XENO_UPGRADE_PRIMO
	dragun.set_datum(FALSE)
	TEST_ASSERT_EQUAL(charge.max_charge(), 4, "Primordial Blade must have four charge levels.")
	TEST_ASSERT_EQUAL(charge.action_icon_state, "0_4", "Upgrading must refresh the reduced Primordial artwork.")
	TEST_ASSERT(charge.action_icon_state in icon_states(charge.action_icon), "Reduced Primordial artwork must exist.")
	dragun.remove_status_effect(/datum/status_effect/xeno_enhancement/dragun/blade)
	TEST_ASSERT_EQUAL(charge.max_charge(), 5, "Removing Blade must restore the charge cap.")
	TEST_ASSERT(dragun.actions_by_path[taran.type] == taran, "Removing Blade must restore the original Taran and its cooldown state.")
	TEST_ASSERT(!dragun.actions_by_path[/datum/action/ability/activable/xeno/dragun_slash], "Removing Blade must remove Slash.")
	var/datum/xeno_mutation/blade_mutation = get_xeno_mutation_by_name("Assault Blade")
	var/datum/xeno_mutation/maw_mutation = get_xeno_mutation_by_name("Predatory Maw")
	TEST_ASSERT(blade_mutation && maw_mutation, "Both mutually exclusive mutations must be registered.")
	dragun.purchased_mutations += blade_mutation.name
	TEST_ASSERT(blade_mutation.name in maw_mutation.get_conflicting_purchases(dragun), "Maw must replace a purchased Blade.")
	dragun.purchased_mutations.Cut()
	var/bullet_armor = dragun.get_soft_armor(BULLET)
	var/melee_armor = dragun.get_soft_armor(MELEE)
	dragun.apply_status_effect(/datum/status_effect/xeno_enhancement/dragun/maw)
	TEST_ASSERT_EQUAL(dragun.get_soft_armor(BULLET), bullet_armor - 10, "Maw must reduce bullet armor.")
	TEST_ASSERT_EQUAL(dragun.get_soft_armor(MELEE), melee_armor - 10, "Maw must reduce melee armor.")
	TEST_ASSERT(!dragun.actions_by_path[taran.type], "Maw must replace Taran.")
	dragun.remove_status_effect(/datum/status_effect/xeno_enhancement/dragun/maw)
	TEST_ASSERT_EQUAL(dragun.get_soft_armor(BULLET), bullet_armor, "Removing Maw must restore armor.")
	var/normal_health = dragun.maxHealth
	dragun.apply_status_effect(/datum/status_effect/xeno_enhancement/dragun/regeneration)
	TEST_ASSERT_EQUAL(dragun.maxHealth, normal_health - 50, "Regeneration must cost 50 maximum HP.")
	dragun.set_datum(FALSE)
	TEST_ASSERT_EQUAL(dragun.maxHealth, normal_health - 50, "Refreshing the caste must preserve the health penalty.")
	dragun.remove_status_effect(/datum/status_effect/xeno_enhancement/dragun/regeneration)
	TEST_ASSERT_EQUAL(dragun.maxHealth, normal_health, "Removing Regeneration must restore maximum HP.")
	TEST_ASSERT_EQUAL(other.maxHealth, normal_health, "Mutations must not modify another Dragun's caste stats.")
	dragun.hand_dragun.bolt_loaded = TRUE
	dragun.hand_dragun.bolt_charge = 3
	dragun.apply_status_effect(/datum/status_effect/xeno_enhancement/dragun/live)
	TEST_ASSERT(!dragun.hand_dragun.bolt_loaded && !dragun.hand_dragun.bolt_charge, "Live must discard a previously loaded bone round.")
	TEST_ASSERT(!dragun.actions_by_path[/datum/action/ability/xeno_action/dragun_load_bone], "Live must remove bone loading.")
	TEST_ASSERT(!dragun.actions_by_path[/datum/action/ability/xeno_action/dragun_create_bolt/shrapnel], "Live must remove shrapnel crafting.")
	dragun.hand_dragun.live_rounds = 3
	dragun.hand_dragun.live_mode = TRUE
	dragun.remove_status_effect(/datum/status_effect/xeno_enhancement/dragun/live)
	TEST_ASSERT(!dragun.hand_dragun.live_rounds && !dragun.hand_dragun.live_mode, "Removing Live must clear its ammunition and firing mode.")
	TEST_ASSERT(dragun.actions_by_path[/datum/action/ability/xeno_action/dragun_load_bone], "Removing Live must restore bone loading.")

/datum/unit_test/dragun_bone_crafting/Run()
	var/mob/living/carbon/xenomorph/dragun/dragun = allocate(/mob/living/carbon/xenomorph/dragun)
	var/obj/item/stack/dragun_bone/bones = allocate(/obj/item/stack/dragun_bone, get_turf(dragun), 20)
	dragun.put_in_hands(bones)
	var/datum/action/ability/xeno_action/dragun_create_bolt/solid = dragun.actions_by_path[/datum/action/ability/xeno_action/dragun_create_bolt]
	var/datum/action/ability/xeno_action/dragun_create_bolt/shrapnel = dragun.actions_by_path[/datum/action/ability/xeno_action/dragun_create_bolt/shrapnel]
	for(var/i in 1 to 10)
		solid.action_activate()
		shrapnel.action_activate()
	var/solid_count = 0
	var/shrapnel_count = 0
	for(var/obj/item/stack/dragun_bone_bolt/round in get_turf(dragun))
		if(istype(round, /obj/item/stack/dragun_bone_bolt/shrapnel))
			shrapnel_count += round.amount
		else
			solid_count += round.amount
		qdel(round)
	// The last crafted item may occupy the hand freed by consuming the last bone.
	for(var/obj/item/stack/dragun_bone_bolt/round in dragun)
		if(istype(round, /obj/item/stack/dragun_bone_bolt/shrapnel))
			shrapnel_count += round.amount
		else
			solid_count += round.amount
		qdel(round)
	TEST_ASSERT_EQUAL(solid_count, 10, "Solid crafting must always produce solid bolts.")
	TEST_ASSERT_EQUAL(shrapnel_count, 10, "Shrapnel crafting must always produce shrapnel rounds.")

/obj/item/weapon/gun/dragun/test_rifle
	var/last_ammo_type
	var/last_base_damage

/obj/item/weapon/gun/dragun/test_rifle/apply_gun_modifiers(atom/movable/projectile/projectile_to_fire, atom/target, firer)
	last_ammo_type = projectile_to_fire.ammo.type
	last_base_damage = projectile_to_fire.damage
	return ..()

/datum/unit_test/dragun_bone_projectiles/Run()
	var/mob/living/carbon/xenomorph/dragun/dragun = allocate(/mob/living/carbon/xenomorph/dragun)
	qdel(dragun.hand_dragun)
	var/obj/item/weapon/gun/dragun/test_rifle/rifle = allocate(/obj/item/weapon/gun/dragun/test_rifle)
	dragun.hand_dragun = rifle
	dragun.put_in_active_hand(rifle)
	rifle.wield_delay = 0
	rifle.wield_penalty = 0
	rifle.wield(dragun)
	for(var/i in 1 to 12)
		dragun.set_plasma(300)
		rifle.bolt_loaded = TRUE
		rifle.bone_shrapnel_loaded = FALSE
		rifle.bolt_charge = 3
		rifle.last_fired = world.time - rifle.fire_delay
		rifle.set_target(get_step(dragun, EAST))
		rifle.Fire()
		TEST_ASSERT(!rifle.bolt_loaded, "A successful shot must consume the loaded bolt.")
		TEST_ASSERT_EQUAL(rifle.last_ammo_type, /datum/ammo/bullet/dragun_bone_bolt, "A solid bolt must never randomly shatter when fired.")
		TEST_ASSERT_EQUAL(rifle.last_base_damage, 450, "The agreed changes must preserve charged solid-bolt damage.")
	rifle.bolt_loaded = TRUE
	rifle.bone_shrapnel_loaded = TRUE
	rifle.bolt_charge = 3
	rifle.last_fired = world.time - rifle.fire_delay
	rifle.Fire()
	TEST_ASSERT_EQUAL(rifle.last_ammo_type, /datum/ammo/bullet/dragun_bone_shrapnel, "An explicitly loaded shrapnel round must fire as shrapnel.")
	TEST_ASSERT_EQUAL(rifle.last_base_damage, 35, "Shrapnel must retain its per-projectile damage.")
