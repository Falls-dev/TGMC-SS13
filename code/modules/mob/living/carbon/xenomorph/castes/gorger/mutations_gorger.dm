/datum/xeno_mutation/gorger
	category = "Enhancement"
	caste_restrictions = list("gorger")

/datum/xeno_mutation/gorger/narcissism
	name = "Самолюбие"
	desc = "Вы теряете Psychic Link и возможность лечения других с помощью Feast, а Transfusion начинает вытягивать здоровье из других ксеноморфов в вашу пользу. Взамен получаете +3 к урону, повышенную скорость, +250 к максимальному оверхилу и +50% к самохилу от способностей."
	cost = 10
	icon_state = "xenobuff_attack"
	tier = 1
	parent_name = null
	child_name = null
	status_effect_type = STATUS_EFFECT_GORGER_NARCISSISM

/atom/movable/screen/alert/status_effect/gorger/narcissism
	name = "Самолюбие"
	desc = ""
	icon_state = "xenobuff_attack"

/datum/status_effect/gorger/narcissism
	id = "upgrade_gorger_narcissism"
	duration = -1
	status_type = STATUS_EFFECT_UNIQUE
	alert_type = /atom/movable/screen/alert/status_effect/gorger/narcissism
	var/mob/living/carbon/xenomorph/xeno_owner

	var/damage_bonus = 3
	var/overheal_bonus = 250
	var/speed_bonus = -0.15
	var/self_heal_mult = 1.4

/datum/status_effect/gorger/narcissism/on_apply()
	if(!isxeno(owner))
		return FALSE
	xeno_owner = owner

	remove_psychic_link()
	RegisterSignal(xeno_owner, COMSIG_XENOMORPH_ABILITY_ON_UPGRADE, PROC_REF(on_ability_upgrade))

	if(xeno_owner.xeno_caste)
		xeno_owner.xeno_caste.melee_damage += damage_bonus
		xeno_owner.xeno_caste.overheal_max += overheal_bonus

	xeno_owner.add_movespeed_modifier(MOVESPEED_ID_GORGER_NARCISSISM, TRUE, 0, NONE, TRUE, speed_bonus)

	return TRUE

/datum/status_effect/gorger/narcissism/on_remove()
	if(!xeno_owner)
		return ..()

	UnregisterSignal(xeno_owner, COMSIG_XENOMORPH_ABILITY_ON_UPGRADE)

	if(xeno_owner.xeno_caste)
		xeno_owner.xeno_caste.melee_damage -= damage_bonus
		xeno_owner.xeno_caste.overheal_max -= overheal_bonus
		xeno_owner.overheal = min(xeno_owner.overheal, xeno_owner.xeno_caste.overheal_max)

	xeno_owner.remove_movespeed_modifier(MOVESPEED_ID_GORGER_NARCISSISM)

	if(!xeno_owner.actions_by_path[/datum/action/ability/activable/xeno/psychic_link])
		var/datum/action/ability/activable/xeno/psychic_link/link_action = new(xeno_owner)
		link_action.give_action(xeno_owner)

	xeno_owner = null
	return ..()

/datum/status_effect/gorger/narcissism/proc/on_ability_upgrade(datum/source)
	SIGNAL_HANDLER
	remove_psychic_link()
	if(xeno_owner?.xeno_caste)
		xeno_owner.xeno_caste.melee_damage += damage_bonus
		xeno_owner.xeno_caste.overheal_max += overheal_bonus

/datum/status_effect/gorger/narcissism/proc/remove_psychic_link()
	if(!xeno_owner)
		return
	xeno_owner.remove_status_effect(STATUS_EFFECT_XENO_PSYCHIC_LINK)
	var/datum/action/ability/activable/xeno/psychic_link/link_action = xeno_owner.actions_by_path[/datum/action/ability/activable/xeno/psychic_link]
	if(link_action)
		link_action.remove_action(xeno_owner)
		qdel(link_action)
