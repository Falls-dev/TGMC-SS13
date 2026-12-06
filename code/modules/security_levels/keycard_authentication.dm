/// Waiting for confirmation
#define KEYCARD_AUTH_ACTIVE (1<<0)
/// Has this event been authorized by a silicon. Most of the time, this means the AI.
#define KEYCARD_AUTH_AI_ACTIVATION (1<<1)

// Swipe timer
#define KEYCARD_AUTH_SWIPE_TIME 2 SECONDS

#define KEYCARD_AUTH_SELECTION "keycard_auth_selection"
#define KEYCARD_AUTH_SWIPE_NEEDED "keycard_auth_swipe_needed"
#define KEYCARD_AUTH_AI_OVERRIDE "keycard_auth_ai_override"

/// Grant maint access event
#define KEYCARD_AUTH_GRANT_MAINT_ACCESS "Grant Emergency Maintenance Access"
/// Revoke maint access event
#define KEYCARD_AUTH_REVOKE_MAINT_ACCESS "Revoke Emergency Maintenance Access"

GLOBAL_VAR_INIT(maint_all_access, FALSE)

/obj/machinery/keycard_auth
	name = "Keycard Authentication Device"
	desc = "This device is used to trigger station functions, which require more than one ID card to authenticate."
	icon = 'icons/obj/monitors.dmi'
	icon_state = "auth_off"
	anchored = TRUE
	use_power = IDLE_POWER_USE
	idle_power_usage = 2
	active_power_usage = 6
	power_channel = ENVIRON
	interaction_flags = INTERACT_MACHINE_TGUI

	light_power = 0.5
	light_range = 0.7
	light_color = LIGHT_COLOR_BLUE

	/// The event we are intending to trigger
	var/event = null
	/// Current state/screen we're on
	var/screen = KEYCARD_AUTH_SELECTION
	/// Basically used to distinguish the 2nd swipe from the first. Stinky.
	var/obj/machinery/keycard_auth/event_source
	/// Mob who triggered an event
	var/mob/event_triggered_by
	/// Behavior flags
	var/keycard_flags
	/// Reset timer for swiping
	var/reset_timer
	/// Busy when waiting for authentication or an event request has been sent from this device
	var/busy = FALSE

/obj/machinery/keycard_auth/attackby(obj/item/I, mob/user, params)
	. = ..()
	if(.)
		return
	if(machine_stat & (NOPOWER|BROKEN))
		to_chat(user, "This device is not powered.")
		return
	if(!istype(I, /obj/item/card/id))
		return
	var/obj/item/card/id/ID = I
	if(!(ACCESS_MARINE_BRIDGE in ID.access))
		return

	if((keycard_flags & KEYCARD_AUTH_ACTIVE) && event_source)
		event_source.finish_confirm(user)
		reset()

	else if(screen == KEYCARD_AUTH_SWIPE_NEEDED)
		event_triggered_by = user
		broadcast_request() // This is the device making the initial event request. It needs to broadcast to other devices

/obj/machinery/keycard_auth/update_icon()
	. = ..()
	if(!(keycard_flags & KEYCARD_AUTH_ACTIVE) || (machine_stat & (BROKEN|DISABLED|NOPOWER)))
		set_light(0)
		return
	else
		set_light(initial(light_range))

/obj/machinery/keycard_auth/update_icon_state()
	. = ..()
	if((keycard_flags & KEYCARD_AUTH_ACTIVE) && !(machine_stat & (BROKEN|DISABLED|NOPOWER)))
		icon_state = "auth_on"
	else
		icon_state = "auth_off"

/obj/machinery/keycard_auth/update_overlays()
	. = ..()
	if(!(keycard_flags & KEYCARD_AUTH_ACTIVE) || (machine_stat & (BROKEN|DISABLED|NOPOWER)))
		return
	. += emissive_appearance(icon, "[icon_state]_emissive", src, alpha = src.alpha)

/obj/machinery/keycard_auth/can_interact(mob/user)
	. = ..()
	if(!.)
		return FALSE
	if(busy)
		return FALSE
	return TRUE

/obj/machinery/keycard_auth/ui_interact(mob/user, datum/tgui/ui)
	if(issilicon(user))
		keycard_flags |= KEYCARD_AUTH_AI_ACTIVATION

	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "KeycardAuth", name)
		ui.open()

/obj/machinery/keycard_auth/ui_data(mob/user)
	. = list()
	.["waiting"] = busy || (screen == KEYCARD_AUTH_SWIPE_NEEDED && !(keycard_flags & KEYCARD_AUTH_ACTIVE))
	.["auth_required"] = !!(keycard_flags & KEYCARD_AUTH_ACTIVE) && !!event_source
	.["ai_override"] = (screen == KEYCARD_AUTH_AI_OVERRIDE)
	.["event"] = ((keycard_flags & KEYCARD_AUTH_ACTIVE) && event_source) ? event_source.event : event
	.["is_silicon"] = issilicon(user)
	.["maint_access"] = GLOB.maint_all_access

	var/list/available_events = list()
	for(var/iter_level_text AS in SSsecurity_level.available_levels)
		var/datum/security_level/iter_level_datum = SSsecurity_level.available_levels[iter_level_text]
		if(!(iter_level_datum.sec_level_flags & SEC_LEVEL_FLAG_CAN_SWITCH_WITH_AUTH))
			continue
		available_events += list(list(
			"name" = iter_level_datum.name,
			"ref" = iter_level_datum.name,
		))
	.["available_events"] = available_events

/obj/machinery/keycard_auth/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	if(busy)
		return FALSE

	var/mob/user = ui.user

	switch(action)
		if("trigger_event")
			event = params["event"]
			if(!event)
				return FALSE
			event_triggered_by = user
			if(keycard_flags & KEYCARD_AUTH_AI_ACTIVATION)
				screen = KEYCARD_AUTH_AI_OVERRIDE
			else
				screen = KEYCARD_AUTH_SWIPE_NEEDED
				broadcast_request()
			. = TRUE

		if("silicon_activate_event")
			if(!(keycard_flags & KEYCARD_AUTH_AI_ACTIVATION) || !event)
				return FALSE
			event_triggered_by = user
			trigger_event()
			log_game("[key_name(event_triggered_by)] triggered event [event].")
			message_admins("[ADMIN_TPMONTY(event_triggered_by)] triggered event [event].")
			reset()
			. = TRUE

		if("auth_swipe")
			if(!((keycard_flags & KEYCARD_AUTH_ACTIVE) && event_source))
				return FALSE
			var/obj/item/card/id/id_card = user.get_active_held_item()
			if(!istype(id_card))
				id_card = user.get_idcard()
			if(!istype(id_card) || !(ACCESS_MARINE_BRIDGE in id_card.access))
				to_chat(user, span_warning("You need a bridge-level ID to authorize this."))
				return FALSE
			event_source.finish_confirm(user)
			reset()
			. = TRUE

		if("reset")
			reset()
			. = TRUE

/// Resets us entirely
/obj/machinery/keycard_auth/proc/reset()
	keycard_flags &= ~(KEYCARD_AUTH_ACTIVE|KEYCARD_AUTH_AI_ACTIVATION)
	busy = FALSE
	event = null
	screen = KEYCARD_AUTH_SELECTION
	event_source = null
	event_triggered_by = null
	deltimer(reset_timer)
	reset_timer = null
	update_appearance()
	SStgui.update_uis(src)

/// Primes other keycard auths for ID swipe
/obj/machinery/keycard_auth/proc/broadcast_request()
	keycard_flags |= KEYCARD_AUTH_ACTIVE
	busy = TRUE
	update_appearance()
	reset_timer = addtimer(CALLBACK(src, PROC_REF(reset)), KEYCARD_AUTH_SWIPE_TIME, TIMER_STOPPABLE)
	for(var/obj/machinery/keycard_auth/auth_machine in GLOB.machines)
		if(auth_machine == src)
			continue
		auth_machine.reset()
		auth_machine.receive_request(src)
	SStgui.update_uis(src)

/// Has been notified by another machine for ID swipe
/obj/machinery/keycard_auth/proc/receive_request(obj/machinery/keycard_auth/source)
	if(machine_stat & (BROKEN|NOPOWER))
		return
	event_source = source
	busy = FALSE
	keycard_flags |= KEYCARD_AUTH_ACTIVE
	update_appearance()
	addtimer(CALLBACK(src, PROC_REF(reset)), KEYCARD_AUTH_SWIPE_TIME, TIMER_STOPPABLE)
	SStgui.update_uis(src)

/// Cleans up after the timer (and turns on if we swiped)
/obj/machinery/keycard_auth/proc/finish_confirm(mob/event_confirmed_by)
	trigger_event()
	log_game("[key_name(event_triggered_by)] triggered and [key_name(event_confirmed_by)] confirmed keycard auth event [event].")
	message_admins("[ADMIN_TPMONTY(event_triggered_by)] triggered and [ADMIN_TPMONTY(event_confirmed_by)] confirmed keycard auth event [event].")
	reset()

/// Triggers an event
/obj/machinery/keycard_auth/proc/trigger_event()
	if(event == KEYCARD_AUTH_GRANT_MAINT_ACCESS)
		if(GLOB.maint_all_access == TRUE)
			return
		make_maint_all_access()
		return

	if(event == KEYCARD_AUTH_REVOKE_MAINT_ACCESS)
		if(GLOB.maint_all_access == FALSE)
			return
		revoke_maint_all_access()
		return

	var/potential_alert_level = SSsecurity_level.text_level_to_number(event)
	if(!potential_alert_level)
		return
	SSsecurity_level.set_level(potential_alert_level) // level switching already checks if we're at the same level

/// Enables all access for maintenance airlocks
/obj/machinery/keycard_auth/proc/make_maint_all_access()
	GLOB.maint_all_access = TRUE
	priority_announce(
		title = "Внимание!",
		subtitle = "На корабле объявлена чрезвычайная ситуация.",
		message = "Требование служебного доступа для входа в технические тоннели было аннулировано.",
		sound = 'sound/misc/notice1.ogg',
		color_override = "grey"
	)
	SSblackbox.record_feedback(FEEDBACK_NESTED_TALLY, "keycard_auth_events", 1, list("emergency maintenance access", "enabled"))

/// Disables all access for maintenance airlocks
/obj/machinery/keycard_auth/proc/revoke_maint_all_access()
	GLOB.maint_all_access = FALSE
	priority_announce(
		title = "Внимание!",
		subtitle = "Чрезвычайная ситуация на корабле отменена.",
		message = "Требование служебного доступа для входа в технические тоннели было восстановлено.",
		sound = 'sound/misc/notice2.ogg',
		color_override = "grey"
	)
	SSblackbox.record_feedback(FEEDBACK_NESTED_TALLY, "keycard_auth_events", 1, list("emergency maintenance access", "disabled"))

/obj/machinery/door/airlock/allowed(mob/M)
	if(is_mainship_level(z) && GLOB.maint_all_access && (ACCESS_MARINE_ENGINEERING in (req_access+req_one_access)))
		return TRUE
	return ..(M)
