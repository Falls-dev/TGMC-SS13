/// Buttons of the admin Debug tab.
ADMIN_VERB(extraction_credits, R_DEBUG, "Give Raid Credits", "Add credits to a player's Extraction account.", ADMIN_CATEGORY_DEBUG)
	raid_reward(user, "credits")

ADMIN_VERB(extraction_reputation, R_DEBUG, "Give Raid Reputation", "Add reputation to a player's Extraction account.", ADMIN_CATEGORY_DEBUG)
	raid_reward(user, "reputation")

ADMIN_VERB(extraction_tower, R_DEBUG, "Start Radio Tower Quest", "Raise the radio tower now and start the final quest.", ADMIN_CATEGORY_DEBUG)
	var/datum/game_mode/extraction/raid = SSticker.mode
	if(!istype(raid) || !SSticker.HasRoundStarted() || raid.round_finished)
		to_chat(user, span_warning("This only works during an Extraction round."))
		return
	if(raid.tower)
		to_chat(user, span_warning("The radio tower is already here."))
		return
	if(!raid.raise_tower())
		to_chat(user, span_warning("There is no room for the tower right now."))
		return
	message_admins("[key_name_admin(user)] started the radio tower quest at [AREACOORD(raid.tower)].")
	log_admin("[key_name(user)] started the radio tower quest at [AREACOORD(raid.tower)].")

/// Asks who gets how much of an account variable, "credits" or "reputation". Sleeps until answered.
/proc/raid_reward(client/user, reward)
	var/datum/game_mode/extraction/raid = SSticker.mode
	if(!istype(raid))
		to_chat(user, span_warning("This only works in the Extraction mode."))
		return
	var/list/keys = list()
	for(var/client/player AS in GLOB.clients)
		keys += player.ckey
	var/key = tgui_input_list(user, "Who gets the [reward]?", "Raid [reward]", keys, user.ckey)
	if(!key)
		return
	var/amount = tgui_input_number(user, "How much [reward] for [key]?", "Raid [reward]", reward == "credits" ? 1500 : 5, 100000)
	if(!amount || SSticker.mode != raid)
		return
	raid.give_reward(key, reward, amount)
	message_admins("[key_name_admin(user)] gave [amount] raid [reward] to [key].")
	log_admin("[key_name(user)] gave [amount] raid [reward] to [key].")

/datum/game_mode/extraction/proc/give_reward(key, reward, amount)
	var/datum/extraction_account/account = get_account(key)
	account.vars[reward] += amount
	account.save_account()
