//The code execution of the emote datum is located at code/datums/emotes.dm
/mob/proc/emote(act, m_type, message, intentional = FALSE)
	act = lowertext(act)
	var/param = message
	var/custom_param = findtext(act, " ")
	if(custom_param)
		param = copytext(act, custom_param + length(act[custom_param]))
		act = copytext(act, 1, custom_param)

	var/datum/emote/E
	E = E.emote_list[act]
	if(!E)
		to_chat(src, span_notice("Эмоция «*[act]» недоступна. Введите *help, чтобы увидеть список эмоций."))
		return
	if(!E.check_cooldown(src, intentional))
		to_chat(src, span_notice("Вы только что использовали эмоцию. Попробуйте чуть позже."))
		return
	E.run_emote(src, param, m_type, intentional)


/datum/emote/help
	key = "help"
	label = "Список эмоций"


/datum/emote/help/run_emote(mob/user, params)
	var/list/entries = list()
	for(var/command in emote_list)
		var/datum/emote/entry = emote_list[command]
		// The registry also contains third-person aliases for the same emote.
		if(!command || command != entry.key)
			continue
		if(entry.can_run_emote(user, status_check = FALSE, intentional = FALSE))
			entries += "[entry.label || entry.key] (*[entry.key])"

	to_chat(user, "<b>Доступные эмоции</b><br>Введите в чат команду со звёздочкой, например *help.<br>[jointext(sortList(entries), ", ")]")


/datum/emote/custom
	key = "me"
	label = "Своя эмоция"
	key_third_person = "custom"
	message = null
	emote_flags = NO_KEYBIND //This shouldn't have a keybind


/datum/emote/custom/run_emote(mob/user, params, type_override, intentional = FALSE, prefix)
	message = params
	return ..()


/datum/emote/spin
	key = "spin"
	label = "Крутиться"
	key_third_person = "spins"
	emote_flags = EMOTE_RESTRAINT_CHECK
	mob_type_allowed_typecache = list(/mob/living, /mob/dead/observer)
	mob_type_ignore_stat_typecache = list(/mob/dead/observer)


/datum/emote/spin/run_emote(mob/user)
	. = ..()
	if(!.)
		return

	user.spin(20, 1)
