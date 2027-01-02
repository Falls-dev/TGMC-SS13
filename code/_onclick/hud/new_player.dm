/datum/hud/new_player/New(mob/owner)
	. = ..()

	if(!owner?.client)
		return

	static_inventory += new /atom/movable/screen/text/lobby_loading(null, src)

//Players can join before atoms are initialized.
INITIALIZE_IMMEDIATE(/atom/movable/screen/text/lobby_loading)

///Black screen shown until the raid menu covers the map, a click opens the menu again if it was closed.
/atom/movable/screen/text/lobby_loading
	icon = 'icons/mob/screen/full/misc.dmi'
	icon_state = "black"
	plane = SPLASHSCREEN_PLANE
	layer = LOBBY_MENU_LAYER
	mouse_opacity = MOUSE_OPACITY_OPAQUE
	maptext_height = 64
	maptext_y = 208
	maptext = "<center>" + span_lobbytext("ЗАГРУЗКА...<br>Если меню не открылось, нажмите сюда") + "</center>"

/atom/movable/screen/text/lobby_loading/Initialize(mapload, datum/hud/hud_owner)
	. = ..()
	var/mutable_appearance/backdrop = mutable_appearance(icon, icon_state)
	backdrop.transform = matrix() * 2 //covers widescreen views
	underlays += backdrop

/atom/movable/screen/text/lobby_loading/Click()
	var/mob/new_player/player = usr
	if(istype(player))
		player.open_raid_menu()
