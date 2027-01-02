#define HUG_RANGE 2
#define HUGGER_POUNCE_RANGE 6
#define HUGGER_POUNCE_PARALYZE_DURATION 1 SECONDS
#define HUGGER_POUNCE_STANDBY_DURATION 1 SECONDS
#define HUGGER_POUNCE_WINDUP_DURATION 1 SECONDS
#define HUGGER_POUNCE_SPEED 2
#define HUGGER_POUNCE_SHIELD_STUN_DURATION 6 SECONDS

// ***************************************
// *********** Hug
// ***************************************

/datum/action/ability/activable/xeno/pounce_hugger
	target_flags = ABILITY_MULTIZ_AIM
	name = "Pounce"
	desc = "Leap at a target on your floor or through an opening below. Close hits attach; longer leaps knock the target down."
	action_icon_state = "pounce"
	action_icon = 'icons/Xeno/actions/runner.dmi'
	ability_cost = 25
	cooldown_duration = 5 SECONDS
	keybinding_signals = list(
		KEYBINDING_NORMAL = COMSING_XENOABILITY_HUGGER_POUNCE,
	)
	use_state_flags = ABILITY_USE_BUCKLED
	///Where do we start the leap from
	var/turf/start_turf
	/// Restore the hugger's normal mob passthrough after impact.
	var/restore_pass_mob = FALSE

// TODO: merge this ability into runner pounce (can't do it right now - the runner's pounce has too many unnecessary sounds/messages)
/datum/action/ability/activable/xeno/pounce_hugger/proc/pounce_complete()
	SIGNAL_HANDLER
	xeno_owner.xeno_flags &= ~XENO_LEAPING
	if(restore_pass_mob)
		xeno_owner.pass_flags |= PASS_MOB
		restore_pass_mob = FALSE
	xeno_owner.icon_state = "[xeno_owner.xeno_caste.caste_name] Walking"
	xeno_owner.set_throwing(FALSE)
	UnregisterSignal(owner, list(COMSIG_XENO_OBJ_THROW_HIT, COMSIG_MOVABLE_POST_THROW, COMSIG_XENOMORPH_LEAP_BUMP))

/datum/action/ability/activable/xeno/pounce_hugger/proc/obj_hit(datum/source, obj/target, speed)
	SIGNAL_HANDLER
	target.hitby(owner, speed)
	pounce_complete()

/datum/action/ability/activable/xeno/pounce_hugger/proc/mob_hit(datum/source, mob/living/living_target)
	SIGNAL_HANDLER
	. = TRUE
	if(living_target.stat || isxeno(living_target))
		return

	xeno_owner.visible_message(span_danger("[xeno_owner] leaps on [living_target]!"), span_xenodanger("We leap on [living_target]!"), null, 5)
	playsound(xeno_owner.loc, 'sound/voice/alien/larva/roar3.ogg', 25, TRUE) //TODO: I NEED ACTUAL HUGGERS SOUND DAMMED

	if(ishuman(living_target) && (angle2dir(Get_Angle(xeno_owner.throw_source, living_target)) in reverse_nearby_direction(living_target.dir)))
		var/mob/living/carbon/human/human_target = living_target
		if(!human_target.check_shields(COMBAT_TOUCH_ATTACK, 30, MELEE))
			xeno_owner.Paralyze(HUGGER_POUNCE_SHIELD_STUN_DURATION)
			xeno_owner.set_throwing(FALSE) //Reset throwing manually.
			playsound(xeno_owner, 'sound/machines/bonk.ogg', 50, FALSE)
			return

	xeno_owner.forceMove(get_turf(living_target))
	if(ishuman(living_target))
		var/mob/living/carbon/human/human_target = living_target
		// Measure the horizontal leap even when the victim is downstairs.
		if(max(abs(start_turf.x - human_target.x), abs(start_turf.y - human_target.y)) <= HUG_RANGE)
			var/mob/living/carbon/xenomorph/facehugger/facehugger_owner = xeno_owner
			facehugger_owner.try_attach(human_target)
		else
			human_target.Paralyze(HUGGER_POUNCE_PARALYZE_DURATION)
			xeno_owner.Immobilize(HUGGER_POUNCE_STANDBY_DURATION)

	pounce_complete()

/datum/action/ability/activable/xeno/pounce_hugger/can_use_ability(atom/target, silent = FALSE, override_flags)
	. = ..()
	if(!.)
		return FALSE

	if(!target || (!isturf(target) && target.layer >= FLY_LAYER))
		return FALSE
	var/turf/destination = get_turf(resolve_open_aim(target, get_turf(owner)))
	return destination && (destination.z == owner.z || open_descent_target(owner, destination))

/datum/action/ability/activable/xeno/pounce_hugger/use_ability(atom/target)
	if(owner.buckled)
		owner.buckled.unbuckle_mob(owner)
	if(!do_after(xeno_owner, HUGGER_POUNCE_WINDUP_DURATION, IGNORE_HELD_ITEM, xeno_owner, BUSY_ICON_DANGER, extra_checks = CALLBACK(src, PROC_REF(can_use_ability), target, FALSE, ABILITY_USE_BUSY)))
		return fail_activate()

	// Recheck the opening after wind-up, before spending plasma or cooldown.
	var/turf/destination = get_turf(resolve_open_aim(target, get_turf(owner)))
	if(!destination || (destination.z != owner.z && !open_descent_target(owner, destination)))
		return fail_activate()

	xeno_owner.icon_state = "[xeno_owner.xeno_caste.caste_name] Thrown"

	xeno_owner.visible_message(span_xenowarning("\The [xeno_owner] leaps at [target]!"), \
	span_xenowarning("We leap at [target]!"))

	RegisterSignal(xeno_owner, COMSIG_XENO_OBJ_THROW_HIT, PROC_REF(obj_hit))
	RegisterSignal(xeno_owner, COMSIG_XENOMORPH_LEAP_BUMP, PROC_REF(mob_hit))
	RegisterSignal(xeno_owner, COMSIG_MOVABLE_POST_THROW, PROC_REF(pounce_complete))

	succeed_activate()
	add_cooldown()
	xeno_owner.xeno_flags |= XENO_LEAPING // this is needed for throwing code
	restore_pass_mob = xeno_owner.pass_flags & PASS_MOB
	xeno_owner.pass_flags &= ~PASS_MOB

	start_turf = get_turf(xeno_owner)
	if(ishuman(target) && get_turf(target) == start_turf)
		mob_hit(xeno_owner, target)
		if(xeno_owner.xeno_flags & XENO_LEAPING)
			pounce_complete()
		return TRUE
	xeno_owner.throw_at(destination.z == start_turf.z ? target : destination, HUGGER_POUNCE_RANGE, HUGGER_POUNCE_SPEED, xeno_owner)
	return TRUE

/datum/action/ability/activable/xeno/pounce_hugger/ai_should_start_consider()
	return TRUE

/datum/action/ability/activable/xeno/pounce_hugger/ai_should_use(atom/target)
	if(!ishuman(target))
		return FALSE
	if(target.z > xeno_owner.z || !multiz_ability_sight(get_turf(xeno_owner), get_turf(target), HUG_RANGE))
		return FALSE
	if(!can_use_action(override_flags = ABILITY_IGNORE_SELECTED_ABILITY))
		return FALSE
	if(target.get_xeno_hivenumber() == xeno_owner.get_xeno_hivenumber())
		return FALSE
	action_activate()
	LAZYINCREMENT(xeno_owner.do_actions, target)
	addtimer(CALLBACK(src, PROC_REF(decrease_do_action), target), HUGGER_POUNCE_WINDUP_DURATION)
	return TRUE

///Decrease the do_actions of the owner
/datum/action/ability/activable/xeno/pounce_hugger/proc/decrease_do_action(atom/target)
	LAZYDECREMENT(xeno_owner.do_actions, target)

#undef HUG_RANGE
#undef HUGGER_POUNCE_RANGE
#undef HUGGER_POUNCE_PARALYZE_DURATION
#undef HUGGER_POUNCE_STANDBY_DURATION
#undef HUGGER_POUNCE_WINDUP_DURATION
