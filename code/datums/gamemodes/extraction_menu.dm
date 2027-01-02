/// Lobby main menu of every mode, and character selection for Extraction.
GLOBAL_DATUM_INIT(raid_menu, /datum/raid_menu, new)

/datum/raid_menu

/datum/asset/simple/raid_portraits
	assets = list(
		"raid_kestrel.png" = 'icons/UI_Icons/tgui/raid_kestrel.png',
		"raid_jackal.png" = 'icons/UI_Icons/tgui/raid_jackal.png',
		"raid_hangar.png" = 'icons/UI_Icons/tgui/raid_hangar.png',
	)

/mob/new_player
	/// Raider job type picked in the raid menu before the round starts.
	var/raid_job
	/// Whether the raid menu shows character selection. In a running round it is only set after the join queue check.
	var/raid_selecting = FALSE

/datum/raid_menu/proc/is_extraction()
	return GLOB.master_mode == /datum/game_mode/extraction::config_tag

/// Opens the main menu. Does nothing while the skin or the server is loading, initialize_escape_menu() and the ticker open it later.
/mob/new_player/proc/open_raid_menu()
	if(!client?.escape_menu || SSticker.current_state == GAME_STATE_STARTUP)
		return
	INVOKE_ASYNC(GLOB.raid_menu, TYPE_PROC_REF(/datum, ui_interact), src)

/// The browser shared by all screens of the raid that cover the map.
/client/proc/raid_window()
	return tgui_windows["raid_menu"] || new /datum/tgui_window/raid_menu(src, "raid_menu")

/// Browser that covers the map, see "raid_menu" in skin.dmf.
/datum/tgui_window/raid_menu
	is_browser = TRUE

/datum/tgui_window/raid_menu/initialize(strict_mode, assets, inline_html, inline_js, inline_css)
	. = ..()
	is_browser = TRUE //the parent may fail to detect an embedded control

/// Keeps the page loaded between openings, the parent only does it for pooled popups.
/datum/tgui_window/raid_menu/can_be_suspended()
	return !fatally_errored && status == TGUI_WINDOW_READY

/datum/tgui_window/raid_menu/close(can_be_suspended)
	. = ..()
	if(client)
		winset(client, "mapwindow.raid_menu", "is-visible=false")

/datum/raid_menu/ui_assets(mob/user)
	return list(get_asset_datum(/datum/asset/simple/raid_portraits))

/datum/raid_menu/ui_state(mob/user)
	return GLOB.new_player_state

/datum/raid_menu/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		var/client/player = user.client
		if(!player)
			return
		RegisterSignal(player, COMSIG_CLIENT_PREFERENCES_UIACTED, PROC_REF(on_character_edited), override = TRUE)
		ui = new(user, src, "RaidMenu", "Extraction")
		ui.open(player.raid_window())

/// Redraws the character once a burst of preference edits is over.
/datum/raid_menu/proc/on_character_edited(client/source)
	SIGNAL_HANDLER
	addtimer(CALLBACK(src, PROC_REF(refresh_character), source), 1 SECONDS, TIMER_UNIQUE|TIMER_OVERRIDE)

/datum/raid_menu/proc/refresh_character(client/player)
	var/datum/tgui/ui = SStgui.get_open_ui(player?.mob, src)
	ui?.send_full_update()

/datum/raid_menu/ui_static_data(mob/new_player/user)
	var/datum/extraction_account/account = new
	account.load_account("data/extraction/[user.ckey].sav")
	var/datum/job/job
	if(is_extraction())
		job = SSjob.GetJobType(user.raid_job || /datum/job/raider)
	else
		var/job_title = user.get_highest_priority_job()
		job = job_title && SSjob.GetJob(job_title)
	return list(
		"character" = icon2base64(get_flat_human_icon(null, job, user.client?.prefs, showDirs = list(SOUTH))),
		"server" = CONFIG_GET(string/server_name),
		"ground" = SSmapping.ground_map_names(),
		"ship" = SSmapping.configs[SHIP_MAP].map_name,
		"credits" = account.credits,
		"reputation" = account.reputation,
		"stash" = length(account.stash),
	)

/datum/raid_menu/ui_data(mob/new_player/user)
	var/playing = SSticker.current_state == GAME_STATE_PLAYING
	var/extraction = is_extraction()
	var/list/crews = list()
	for(var/job_type in extraction ? list(/datum/job/raider, /datum/job/raider/jackal) : null)
		var/datum/job/job = SSjob.GetJobType(job_type)
		var/list/reasons = list()
		if(playing && !GLOB.enter_allowed)
			reasons += "Вход в рейд закрыт."
		else if(playing && !job.special_check_latejoin(user.client))
			reasons += "В этом раунде вы в другом отряде."
		else if(playing)
			user.IsJobAvailable(job, TRUE, reasons)
		crews += list(list(
			"id" = job.comm_title,
			"assigned" = job.current_positions,
			"selected" = user.raid_job == job_type,
			"reason" = length(reasons) ? reasons[1] : null,
		))
	return list(
		"name" = user.client?.prefs.real_name,
		"mode" = GLOB.master_mode,
		"extraction" = extraction,
		"playing" = playing,
		"can_play" = playing || SSticker.current_state <= GAME_STATE_PREGAME,
		"time" = playing ? (extraction ? SSticker.mode.game_end_countdown() : gameTimestamp("hh:mm", world.time - SSticker.round_start_time)) : SSticker.GetTimeLeft(),
		"ready" = user.ready,
		"ready_count" = length(GLOB.ready_players),
		"online" = length(GLOB.clients),
		"selecting" = extraction && user.raid_selecting,
		"crews" = crews,
	)

/datum/raid_menu/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(. || !isnewplayer(ui.user) || !ui.user.client)
		return
	var/mob/new_player/user = ui.user
	switch(action)
		if("play")
			if(SSticker.current_state <= GAME_STATE_PREGAME)
				if(is_extraction())
					user.raid_selecting = TRUE
				else if(!user.ready)
					user.toggle_ready()
			else
				user.attempt_late_join()
			return TRUE
		if("back")
			user.raid_selecting = FALSE
			return TRUE
		if("character")
			user.client.prefs.ShowChoices(user)
			return TRUE
		if("observe")
			user.try_to_observe()
			return TRUE
		if("manifest")
			user.view_manifest()
			return TRUE
		if("xeno_manifest")
			user.view_xeno_manifest()
			return TRUE
		if("polls")
			user.handle_playeR_POLLSing()
			return TRUE
		if("lore")
			user.view_lore()
			return TRUE
		if("changelog")
			user.client.changes()
			return TRUE
		if("quit")
			winset(user.client, null, "command=.quit")
			return TRUE
		if("unready")
			if(user.ready)
				user.toggle_ready()
			return TRUE
		if("select")
			if(!user.raid_selecting || !is_extraction())
				return
			var/datum/job/job = SSjob.GetJobType(params["crew"] == "Jackal" ? /datum/job/raider/jackal : /datum/job/raider)
			if(SSticker.current_state > GAME_STATE_PREGAME)
				user.attempt_select_job(job)
				return TRUE
			user.raid_job = job.type
			if(!user.ready)
				user.toggle_ready()
			user.cached_highest_job = job.title
			user.raid_selecting = FALSE
			ui.send_full_update()
			return TRUE
