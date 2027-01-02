/*
	MouseDrop:

	Called on the atom you're dragging.  In a lot of circumstances we want to use the
	recieving object instead, so that's the default action.  This allows you to drag
	almost anything into a trash can.
*/
/atom/MouseDrop(atom/over, src_location, over_location, src_control, over_control, params)
	if(!usr || !over || QDELETED(src))
		return
	if(SEND_SIGNAL(src, COMSIG_MOUSEDROP_ONTO, over, usr) & COMPONENT_NO_MOUSEDROP)
		return
	if(!Adjacent(usr) || !over.Adjacent(usr))
		return // should stop you from dragging through windows

	over.MouseDrop_T(src,usr)
	return TRUE


// recieve a mousedrop
/atom/proc/MouseDrop_T(atom/dropping, mob/user)
	SHOULD_CALL_PARENT(TRUE)
	if(dropping.atom_flags & NOINTERACT)
		return TRUE //Already handled
	SEND_SIGNAL(src, COMSIG_MOUSEDROPPED_ONTO, dropping, user)

/atom/movable/MouseDrop_T(atom/dropping, mob/user)
	. = ..()
	if(.)
		return
	if(buckle_flags & CAN_BUCKLE && isliving(user) && !(user.status_flags & INCORPOREAL) && mouse_buckle_handling(dropping, user) == TRUE)
		return TRUE

/// An empty part of the composite map can report no atom or a rendering
/// proxy. Recover the actual air tile before gun and spit signals run.
/mob/proc/open_space_mouse_target(atom/object, control, params)
	if(control != "mapwindow.map" || (object && !istype(object, /atom/movable/render_plane_relay) && !istype(object, /atom/movable/screen/plane_master) && !istype(object, /obj/effect/abstract/z_holder)))
		return object
	var/list/modifiers = params2list(params)
	var/turf/eye = get_turf(client?.eye || src)
	var/turf/clicked = params2turf(modifiers["screen-loc"], eye, client)
	if(isopenspaceturf(clicked))
		return clicked
	return object

/client/MouseDown(atom/object, turf/location, control, params)
	if(!control || !mob)
		return
	object = mob.open_space_mouse_target(object, control, params)
	if(QDELETED(object)) //Yep, you can click on qdeleted things before they have time to nullspace. Fun.
		return
	if(SEND_SIGNAL(mob, COMSIG_MOB_MOUSEDOWN, object, location, control, params) & COMSIG_MOB_CLICK_CANCELED)
		return
	SEND_SIGNAL(src, COMSIG_CLIENT_MOUSEDOWN, object, location, control, params)
	if(mouse_down_icon)
		mouse_pointer_icon = mouse_down_icon


/client/MouseUp(atom/object, turf/location, control, params)
	if(!control)
		return
	if(SEND_SIGNAL(mob, COMSIG_MOB_MOUSEUP, object, location, control, params) & COMSIG_MOB_CLICK_CANCELED)
		return
	if(SEND_SIGNAL(src, COMSIG_CLIENT_MOUSEUP, object, location, control, params) & COMPONENT_CLIENT_MOUSEUP_INTERCEPT)
		click_intercepted = world.time
	if(mouse_up_icon)
		mouse_pointer_icon = mouse_up_icon


/client/MouseDrag(atom/src_object, atom/over_object, turf/src_location, turf/over_location, src_control, over_control, params) //The order seems to be wrong in the reference.
	if(over_control != "mapwindow.map") //You can drag the mouse to the stat panel, in which case this variable will be "statwindow.stat"
		return
	over_object = mob?.open_space_mouse_target(over_object, over_control, params)
	var/list/L = params2list(params)
	if(L["middle"])
		if(src_object && src_location != over_location)
			middragtime = world.time
			middragatom = src_object
		else
			middragtime = 0
			middragatom = null
	if(SEND_SIGNAL(mob, COMSIG_MOB_MOUSEDRAG, src_object, over_object, src_location, over_location, src_control, over_control, params) & COMSIG_MOB_CLICK_CANCELED)
		return
	SEND_SIGNAL(src, COMSIG_CLIENT_MOUSEDRAG, src_object, over_object, src_location, over_location, src_control, over_control, params)

/client/MouseDrop(src_object, over_object, src_location, over_location, src_control, over_control, params)
	if(prefs.toggles_gameplay & TOGGLE_CLICKDRAG)
		usr.ClickOn(over_object, over_location, params)
		return
	if(src_object == over_object)
		usr.ClickOn(over_object, over_location, params)
		return
	if(middragatom == src_object)
		middragtime = 0
		middragatom = null
	return ..()
