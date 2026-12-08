/mob/new_player/Login()
	if(GLOB.motd)
		to_chat(src, "<div class='motd'>[GLOB.motd]</div>")

	var/datum/getrev/revdata = GLOB.revdata
	var/tm_info = revdata.GetTestMergeInfo()
	if(tm_info)
		to_chat(src, tm_info)

	if(CONFIG_GET(flag/use_exp_tracking))
		client?.set_exp_from_db()

	if(!mind)
		mind = new /datum/mind(key)
		mind.active = TRUE
		mind.current = src

	. = ..()

	sight |= SEE_TURFS

	client?.play_title_music()
	initialize_lobby_screen()


/mob/new_player/var/datum/tgui_window/lobby_window

/mob/new_player/proc/initialize_lobby_screen()
	if(!client)
		return

	winset(client, "lobby_browser", "is-disabled=false;is-visible=true")
	winset(client, "mapwindow.status_bar", "is-visible=false")

	if(lobby_window && lobby_window.status != TGUI_WINDOW_CLOSED)
		var/datum/tgui/current_ui = SStgui.get_open_ui(src, src)
		if(current_ui)
			current_ui.send_full_update(force = TRUE)
			return
		ui_interact(src)
		return

	QDEL_NULL(lobby_window)
	lobby_window = new(client, "lobby_browser")
	lobby_window.initialize(
		assets = list(
			get_asset_datum(/datum/asset/simple/tgui),
		)
	)

	ui_interact(src)

/mob/new_player/proc/close_lobby_screen()
	var/client/closing_client = client
	if(closing_client)
		var/datum/tgui/current_ui = SStgui.get_open_ui(src, src)
		if(current_ui)
			current_ui.close(can_be_suspended = FALSE)

	QDEL_NULL(lobby_window)

	if(closing_client)
		winset(closing_client, "lobby_browser", "is-disabled=true;is-visible=false")
		if(closing_client.prefs && !closing_client.prefs.hide_statusbar)
			winset(closing_client, "mapwindow.status_bar", "is-visible=true")

/mob/new_player/ui_interact(mob/user, datum/tgui/ui)
	if(!user || !user.client)
		return

	if(!lobby_window || lobby_window.status == TGUI_WINDOW_CLOSED)
		QDEL_NULL(lobby_window)
		winset(user.client, "lobby_browser", "is-disabled=false;is-visible=true")
		winset(user.client, "mapwindow.status_bar", "is-visible=false")
		lobby_window = new(user.client, "lobby_browser")
		lobby_window.initialize(
			assets = list(
				get_asset_datum(/datum/asset/simple/tgui),
			)
		)

	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "LobbyMenu", "TGMC Lobby", null, null, lobby_window)
		ui.closeable = FALSE
		ui.open(preinitialized = TRUE)

/mob/new_player/ui_state(mob/user)
	return GLOB.new_player_state

/mob/new_player/ui_data(mob/user)
	var/client/current_client = user.client
	var/list/data = list()

	if(current_client && current_client.prefs)
		data["character_name"] = current_client.prefs.real_name
	else
		data["character_name"] = current_client ? current_client.key : user.key

	data["round_start"] = !SSticker || !SSticker.mode || SSticker.current_state <= GAME_STATE_PREGAME
	data["readied"] = ready
	data["tutorials_ready"] = SSticker?.current_state == GAME_STATE_PLAYING
	data["late_join_enabled"] = SSticker && SSticker.mode && SSticker.current_state == GAME_STATE_PLAYING && !(SSticker.mode.round_type_flags & MODE_NO_LATEJOIN)
	return data

/mob/new_player/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return

	switch(action)
		if("tutorial")
			tutorial_menu()
			return TRUE

		if("preferences")
			if(!SSticker || SSticker.current_state < GAME_STATE_PREGAME)
				to_chat(src, span_warning("Game is still starting up, please wait."))
				return FALSE
			if(!SSentity_manager.ready)
				to_chat(src, span_warning("Database is still starting up, please wait."))
				return FALSE
			if(!client || !client.prefs)
				return FALSE
			client.prefs.ShowChoices(src)
			return TRUE

		if("late_join")
			if(!SSticker || !SSticker.mode || SSticker.current_state != GAME_STATE_PLAYING)
				to_chat(src, span_warning("The round is either not ready, or has already finished."))
				return FALSE
			attempt_late_join()
			return TRUE

		if("observe")
			try_to_observe()
			return TRUE

		if("ready")
			if(!ready && SSticker?.current_state <= GAME_STATE_PREGAME)
				toggle_ready()
			return TRUE

		if("unready")
			if(ready && SSticker?.current_state <= GAME_STATE_PREGAME)
				toggle_ready()
			return TRUE

		if("manifest")
			view_manifest()
			return TRUE

		if("hiveleaders")
			view_xeno_manifest()
			return TRUE

	return FALSE
