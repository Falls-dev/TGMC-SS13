/datum/xeno_mutation/dragun
	name = null
	category = "Enhancement"
	cost = 15
	caste_restrictions = list("dragun")
	icon_state = "xenobuff_generic"

/datum/xeno_mutation/dragun/is_available(mob/living/carbon/xenomorph/xeno)
	if(!..())
		return FALSE
	// Do not replace actions while their throws, callbacks or channels are active.
	var/mob/living/carbon/xenomorph/dragun/dragun = xeno
	return !dragun.throwing && !(dragun.xeno_flags & XENO_LEAPING) && !dragun.biting && !length(dragun.do_actions)

/datum/xeno_mutation/dragun/blade
	name = "Assault Blade"
	desc = "Штурмовой клинок заменяет таран двойным Slash, но ослабляет зарядку винтовки."
	buff_desc = "Slash: КД 10 с, опрокидывание только вторым ударом. Нет тарана; предел зарядки -1."
	conflicting_base_names = list("Predatory Maw")
	status_effect_type = /datum/status_effect/xeno_enhancement/dragun/blade

/datum/xeno_mutation/dragun/live
	name = "Living Magazine"
	desc = "Живой магазин создаёт самонаводящиеся Live вместо костяных боеприпасов."
	buff_desc = "Create Live и Aim. Нельзя создавать и заряжать болты или дробь; загруженный болт теряется."
	status_effect_type = /datum/status_effect/xeno_enhancement/dragun/live

/datum/xeno_mutation/dragun/maw
	name = "Predatory Maw"
	desc = "Хищная пасть заменяет таран прыжком с укусом за счёт облегчённой брони."
	buff_desc = "Bite вместо тарана; -10 брони от пуль и ближнего боя."
	conflicting_base_names = list("Assault Blade")
	status_effect_type = /datum/status_effect/xeno_enhancement/dragun/maw

/datum/xeno_mutation/dragun/regeneration
	name = "Bone Regeneration"
	desc = "Костная регенерация позволяет перерабатывать пять костей в лечение."
	buff_desc = "Heal bone: до 225 HP, подготовка 3 с без движения; -50 максимального HP."
	status_effect_type = /datum/status_effect/xeno_enhancement/dragun/regeneration

/datum/status_effect/xeno_enhancement/dragun
	var/list/granted_types = list()
	var/list/replaced_types = list()
	var/list/granted_actions = list()
	var/list/replaced_actions = list()

/datum/status_effect/xeno_enhancement/dragun/apply_enhancement()
	if(!istype(xenomorph_owner, /mob/living/carbon/xenomorph/dragun))
		return FALSE
	for(var/action_type in replaced_types)
		var/datum/action/action = xenomorph_owner.actions_by_path[action_type]
		if(action)
			action.remove_action(xenomorph_owner)
			replaced_actions += action
	for(var/action_type in granted_types)
		var/datum/action/action = new action_type
		action.give_action(xenomorph_owner)
		granted_actions += action
	return TRUE

/datum/status_effect/xeno_enhancement/dragun/remove_enhancement()
	for(var/datum/action/action AS in granted_actions)
		qdel(action)
	granted_actions.Cut()
	for(var/datum/action/action AS in replaced_actions)
		if(QDELETED(xenomorph_owner))
			qdel(action)
		else
			action.give_action(xenomorph_owner)
	replaced_actions.Cut()

/datum/status_effect/xeno_enhancement/dragun/blade
	id = "dragun_assault_blade"
	granted_types = list(/datum/action/ability/activable/xeno/dragun_slash)
	replaced_types = list(/datum/action/ability/activable/xeno/dragun_taran)

/datum/status_effect/xeno_enhancement/dragun/blade/apply_enhancement()
	if(!..())
		return FALSE
	var/mob/living/carbon/xenomorph/dragun/dragun = xenomorph_owner
	dragun.charge_limit_penalty++
	dragun.refresh_charge_limit()
	return TRUE

/datum/status_effect/xeno_enhancement/dragun/blade/remove_enhancement()
	var/mob/living/carbon/xenomorph/dragun/dragun = xenomorph_owner
	dragun.charge_limit_penalty--
	dragun.refresh_charge_limit()
	return ..()

/datum/status_effect/xeno_enhancement/dragun/maw
	id = "dragun_predatory_maw"
	granted_types = list(/datum/action/ability/activable/xeno/dragun_bite)
	replaced_types = list(/datum/action/ability/activable/xeno/dragun_taran)

/datum/status_effect/xeno_enhancement/dragun/maw/apply_enhancement()
	if(!..())
		return FALSE
	xenomorph_owner.soft_armor = xenomorph_owner.soft_armor.modifyRating(melee = -10, bullet = -10)
	return TRUE

/datum/status_effect/xeno_enhancement/dragun/maw/remove_enhancement()
	xenomorph_owner.soft_armor = xenomorph_owner.soft_armor.modifyRating(melee = 10, bullet = 10)
	return ..()

/datum/status_effect/xeno_enhancement/dragun/live
	id = "dragun_living_magazine"
	granted_types = list(/datum/action/ability/xeno_action/dragun_create_live, /datum/action/ability/xeno_action/dragun_aim)
	replaced_types = list(/datum/action/ability/xeno_action/dragun_create_bolt, /datum/action/ability/xeno_action/dragun_create_bolt/shrapnel, /datum/action/ability/xeno_action/dragun_load_bone)

/datum/status_effect/xeno_enhancement/dragun/live/apply_enhancement()
	if(!..())
		return FALSE
	var/mob/living/carbon/xenomorph/dragun/dragun = xenomorph_owner
	dragun.live_magazine = TRUE
	var/obj/item/weapon/gun/dragun/rifle = dragun.hand_dragun
	if(rifle)
		rifle.bolt_loaded = FALSE
		rifle.bone_shrapnel_loaded = FALSE
		rifle.bolt_charge = 0
		QDEL_NULL(rifle.in_chamber)
	return TRUE

/datum/status_effect/xeno_enhancement/dragun/live/remove_enhancement()
	var/mob/living/carbon/xenomorph/dragun/dragun = xenomorph_owner
	dragun.live_magazine = FALSE
	if(dragun.hand_dragun)
		dragun.hand_dragun.live_rounds = 0
		dragun.hand_dragun.live_mode = FALSE
		QDEL_NULL(dragun.hand_dragun.in_chamber)
	return ..()

/datum/status_effect/xeno_enhancement/dragun/regeneration
	id = "dragun_bone_regeneration"
	granted_types = list(/datum/action/ability/xeno_action/dragun_heal_bone)

/datum/status_effect/xeno_enhancement/dragun/regeneration/apply_enhancement()
	if(!..())
		return FALSE
	var/mob/living/carbon/xenomorph/dragun/dragun = xenomorph_owner
	dragun.bone_health_penalty += 50
	dragun.maxHealth -= 50
	dragun.update_health()
	return TRUE

/datum/status_effect/xeno_enhancement/dragun/regeneration/remove_enhancement()
	var/mob/living/carbon/xenomorph/dragun/dragun = xenomorph_owner
	dragun.bone_health_penalty -= 50
	dragun.maxHealth += 50
	dragun.update_health()
	return ..()
