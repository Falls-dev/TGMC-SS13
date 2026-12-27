/// Squads: raiders of one crew who deploy together and see each other's health.
#define RAID_SQUAD_SIZE 3
#define RAID_INVITE_TIME (30 SECONDS)

/datum/game_mode/extraction
	var/list/squads = list()

/datum/extraction_account
	var/datum/raid_squad/squad
	/// When this player can be invited again, so that nobody is flooded with windows.
	var/next_invite = 0

/datum/raid_squad
	var/datum/game_mode/extraction/raid
	/// Names by ckey, the leader comes first.
	var/list/members = list()
	/// Weakrefs of the last bodies by ckey.
	var/list/bodies = list()
	/// Keys of members ready to deploy.
	var/list/ready = list()

/datum/raid_squad/New(datum/game_mode/extraction/raid)
	src.raid = raid
	raid.squads += src

/datum/raid_squad/proc/announce(text)
	for(var/key in members)
		to_chat(GLOB.directory[key], span_boldnotice(text))

/datum/raid_squad/proc/add(mob/living/carbon/human/raider)
	if(length(members) >= RAID_SQUAD_SIZE || raid.get_account(raider.ckey).squad)
		return FALSE
	members[raider.ckey] = raider.real_name
	bodies[raider.ckey] = WEAKREF(raider)
	raid.get_account(raider.ckey).squad = src
	redraw()
	return TRUE

/// Takes a member out. A squad of one is no squad.
/datum/raid_squad/proc/remove(key)
	announce("[members[key]] выходит из отряда.")
	if(key == members[1])
		ready.Cut() //the next leader may have picked another location
	var/mob/living/carbon/human/raider = body(key)
	members -= key
	bodies -= key
	ready -= key
	raid.get_account(key).squad = null
	raider?.hud_used?.show_raid_squad(null)
	if(length(members) == 1)
		remove(members[1])
	if(!length(members))
		raid.squads -= src
	redraw()

/// The body a member plays, or left when the connection was lost. Null once they are a ghost or in the lobby.
/datum/raid_squad/proc/body(key)
	var/client/player = GLOB.directory[key]
	var/mob/living/carbon/human/raider = player?.mob
	if(ishuman(raider))
		bodies[key] = WEAKREF(raider)
		members[key] = raider.real_name
		return raider
	if(player)
		return
	var/datum/weakref/last = bodies[key]
	return last?.resolve()

/// Health of a member in percent.
/datum/raid_squad/proc/health(key)
	var/mob/living/carbon/human/raider = body(key)
	if(!raider || raider.stat == DEAD)
		return 0
	return clamp(CEILING(raider.health / raider.maxHealth * 100, 1), 1, 100)

/datum/raid_squad/proc/status(key)
	var/mob/living/carbon/human/raider = body(key)
	if(!raider || raider.stat == DEAD)
		return "погиб"
	if(!GLOB.directory[key])
		return "не в сети"
	if(!is_mainship_level(raider.z))
		return "в рейде"
	return (key in ready) ? "готов" : "на корабле"

/datum/raid_squad/proc/redraw()
	for(var/key in members)
		var/mob/living/carbon/human/raider = body(key)
		raider?.hud_used?.show_raid_squad(src)

/datum/raid_squad/proc/toggle_ready(key)
	if(key in ready)
		ready -= key
		announce("[members[key]] ещё не готов к высадке.")
		return
	ready += key
	announce("[members[key]] готов к высадке.")
	try_deploy()

/// Deploys everyone aboard once all of them are ready. Nobody waits for the dead, the disconnected and those already in the raid.
/datum/raid_squad/proc/try_deploy()
	var/list/team = list()
	for(var/key in members)
		if(!(status(key) in list("готов", "на корабле")))
			ready -= key
			continue
		var/mob/living/carbon/human/raider = body(key)
		if(!(key in ready) || raider.incapacitated() || raider.buckled || !isturf(raider.loc))
			return
		team += raider
	if(!length(team))
		return
	ready.Cut()
	raid.deploy(team[1], team)

/// Whether user, alone or as a squad leader, can take guest in.
/datum/game_mode/extraction/proc/can_invite(mob/living/carbon/human/user, mob/living/carbon/human/guest)
	if(round_finished || !ishuman(user) || !ishuman(guest) || user == guest || !user.ckey || !guest.client || !istype(guest.job, /datum/job/raider))
		return FALSE
	if(user.faction != guest.faction || guest.stat == DEAD || !is_mainship_level(guest.z) || get_account(guest.ckey).squad)
		return FALSE
	var/datum/raid_squad/squad = get_account(user.ckey).squad
	return !squad || (squad.members[1] == user.ckey && length(squad.members) < RAID_SQUAD_SIZE)

/// Asks a crewmate to join. Sleeps until they answer.
/datum/game_mode/extraction/proc/invite(mob/living/carbon/human/user, mob/living/carbon/human/guest)
	if(!can_invite(user, guest))
		return
	var/datum/extraction_account/guest_account = get_account(guest.ckey)
	if(guest_account.next_invite > world.time)
		return
	guest_account.next_invite = world.time + RAID_INVITE_TIME
	to_chat(user, span_notice("Вы зовёте в отряд: [guest.real_name]."))
	if(tgui_alert(guest, "[user.real_name] зовёт вас в отряд. Высаживаться будете вместе.", "Отряд", list("Вступить", "Отказаться"), RAID_INVITE_TIME) != "Вступить")
		to_chat(user, span_warning("[guest.real_name] не вступает в отряд."))
		return
	if(!can_invite(user, guest)) //a lot may change before the answer
		to_chat(guest, span_warning("Приглашение больше не действует."))
		return
	form_squad(user, guest)

/datum/game_mode/extraction/proc/form_squad(mob/living/carbon/human/user, mob/living/carbon/human/guest)
	var/datum/raid_squad/squad = get_account(user.ckey).squad
	if(!squad)
		squad = new(src)
		squad.add(user)
	if(squad.add(guest))
		squad.announce("[guest.real_name] вступает в отряд.")

/datum/game_mode/extraction/proc/squad_data(mob/living/carbon/human/user)
	var/datum/raid_squad/squad = get_account(user.ckey).squad
	var/list/members = list()
	for(var/key in squad?.members)
		members += list(list("name" = squad.members[key], "status" = squad.status(key), "leader" = key == squad.members[1]))
	var/list/guests = list()
	for(var/client/player AS in GLOB.clients)
		if(can_invite(user, player.mob))
			guests += list(list("name" = player.mob.real_name, "ref" = REF(player.mob), "asked" = get_account(player.ckey).next_invite > world.time))
	return list("members" = members, "guests" = guests, "ready" = !!(user.ckey in squad?.ready), "size" = RAID_SQUAD_SIZE)

/datum/hud
	/// Health bars of the squad, only made in Extraction.
	var/list/raid_squad = list()

/datum/hud/proc/show_raid_squad(datum/raid_squad/squad)
	for(var/i in 1 to length(raid_squad))
		var/atom/movable/screen/raid_squad/row = raid_squad[i]
		row.show_member(squad, i <= length(squad?.members) ? squad.members[i] : null)

/atom/movable/screen/raid_squad
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	maptext_width = 160
	maptext_y = 7
	/// What is drawn now, saves redrawing the same.
	var/shown

/atom/movable/screen/raid_squad/proc/bar(width, height, color, layer, offset = 0)
	var/mutable_appearance/look = mutable_appearance('icons/effects/alphacolors.dmi', "white", layer)
	look.color = color
	look.transform = matrix(width / 32, 0, width / 2 - 16 + offset, 0, height / 32, height / 2 - 16 + offset)
	return look

/atom/movable/screen/raid_squad/proc/show_member(datum/raid_squad/squad, key)
	var/health = key && squad.health(key)
	var/status = key && squad.status(key)
	var/text = ""
	if(key)
		text = copytext_char(squad.members[key], 1, 19)
		if(status in list("погиб", "не в сети"))
			text += " ([status])"
	var/look = "[text] [health]"
	if(shown == look)
		return
	shown = look
	cut_overlays()
	maptext = text && MAPTEXT(text)
	if(!key)
		return
	add_overlay(bar(82, 7, "#0d0f0d", FLOAT_LAYER - 1))
	if(health)
		add_overlay(bar(80 * health / 100, 5, gradient(0, "#c8321e", 0.5, "#d9b23a", 1, "#9fb58a", health / 100), FLOAT_LAYER, 1))

#undef RAID_SQUAD_SIZE
#undef RAID_INVITE_TIME
