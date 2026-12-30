/mob/living/carbon/human
	var/icon/pupil_icon
	var/lids_closed = FALSE
	var/eyes_held_closed = FALSE
	var/eye_nap = FALSE
	var/rested_for_nap = FALSE
	var/lid_timer
	var/eye_event_at
	var/eyes_closed_at

/// У синтов нет моргания, но они могут юзать эмоуты и т.д
/mob/living/carbon/human/proc/has_eyelids()
	return issynth(src) || can_auto_blink()

/mob/living/carbon/human/proc/can_auto_blink()
	return istype(species, /datum/species/human) && has_eyes()

/mob/living/carbon/human/proc/set_lids(closed)
	if(stat == DEAD && !closed)
		return
	if(lids_closed == closed)
		return
	lids_closed = closed
	update_pupils()

/mob/living/carbon/human/proc/cancel_blink()
	if(lid_timer)
		deltimer(lid_timer)
		lid_timer = null

/mob/living/carbon/human/proc/animate_lids(closed, delay, steps = 1)
	if(stat != CONSCIOUS || eyes_held_closed || !has_eyelids())
		return
	cancel_blink()
	set_lids(closed)
	lid_timer = addtimer(CALLBACK(src, PROC_REF(advance_lids), delay, steps - 1), delay, TIMER_STOPPABLE)

/mob/living/carbon/human/proc/advance_lids(delay, remaining)
	lid_timer = null
	if(stat != CONSCIOUS || eyes_held_closed || !has_eyelids())
		return
	if(remaining)
		animate_lids(!lids_closed, delay, remaining)
		return
	set_lids(FALSE)
	if(!can_auto_blink())
		return
	var/interval
	if(eye_blind)
		interval = EYELID_BLINK_BLIND
	else if(eye_blurry)
		interval = EYELID_BLINK_BLURRY
	else
		interval = EYELID_BLINK_OPEN_BASE + rand(-EYELID_BLINK_VARIATION, EYELID_BLINK_VARIATION)
	lid_timer = addtimer(CALLBACK(src, PROC_REF(auto_blink)), interval, TIMER_STOPPABLE)

/mob/living/carbon/human/proc/auto_blink()
	lid_timer = null
	if(can_auto_blink() && !HAS_TRAIT(src, TRAIT_STASIS))
		animate_lids(TRUE, EYELID_BLINK_CLOSED_TIME)

/mob/living/carbon/human/proc/sync_eyelids()
	cancel_blink()
	if(stat == DEAD)
		release_eyes()
		return
	if(has_eyelids())
		set_lids(eyes_held_closed || stat == UNCONSCIOUS)

/mob/living/carbon/human/proc/hold_eyes(nap)
	cancel_blink()
	if(eye_nap && !nap)
		release_eyes()
	eyes_held_closed = TRUE
	eye_nap = nap
	if(nap && !resting)
		rested_for_nap = TRUE
		set_resting(TRUE)
	set_lids(TRUE)
	overlay_fullscreen("closed_eyes", /atom/movable/screen/fullscreen/blind)
	eyes_closed_at = world.time
	eye_event_at = world.time + (nap ? rand(80, 150) : 30 SECONDS)

/mob/living/carbon/human/proc/release_eyes()
	cancel_blink()
	if(eyes_held_closed)
		eyes_held_closed = FALSE
		eye_nap = FALSE
		clear_fullscreen("closed_eyes")
		if(rested_for_nap)
			rested_for_nap = FALSE
			set_resting(FALSE)
	if(stat != DEAD)
		set_lids(stat == UNCONSCIOUS && has_eyelids())

/mob/living/carbon/human/proc/process_eyelids()
	if(stat == DEAD)
		return
	if(!has_eyelids())
		if(eyes_held_closed || lid_timer || lids_closed)
			release_eyes()
		return
	if(stat != CONSCIOUS)
		set_lids(TRUE)
		return
	if(eyes_held_closed)
		if(world.time < eye_event_at)
			return
		if(eye_nap)
			emote("snore", intentional = FALSE)
			eye_event_at = world.time + rand(20, 50) SECONDS
		else
			to_chat(src, span_notice("У вас закрыты глаза. Чтобы открыть их, введите *openeyes."))
			var/elapsed = world.time - eyes_closed_at
			eye_event_at = world.time + (elapsed < 600 ? 300 : (elapsed < 3000 ? 600 : 1200))
		return
	if(!lid_timer && can_auto_blink())
		set_lids(FALSE)
		lid_timer = addtimer(CALLBACK(src, PROC_REF(auto_blink)), rand(1, EYELID_BLINK_OPEN_BASE), TIMER_STOPPABLE)
