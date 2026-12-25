/obj/item/tool/tattoo_machine
	name = "tattoo machine"
	desc = "A cheap-handmade tattoo machine, loaded with ink cartridge. Aim at a body part and use the machine to draw on the side facing you."
	icon = 'icons/obj/items/surgery_tools.dmi'
	icon_state = "tattoo_machine"
	w_class = WEIGHT_CLASS_SMALL
	var/datum/limb/limb
	var/facing
	var/start_revision
	// Sprite coordinates and underlying skin colors, in editor order.
	var/list/cells
	var/static/list/default_inks = list("#202020", "#b52d36", "#3259a8", "#248055", "#deb344", "#f2eeee")
	var/list/inks
	var/picked_ink
	var/pick_number

/obj/item/tool/tattoo_machine/attack(mob/living/target, mob/living/user)
	if(!ishuman(target) || !user.is_holding(src) || !user.Adjacent(target))
		return
	var/mob/living/carbon/human/patient = target
	var/datum/limb/selected = CHECK_BITFIELD(user.client?.prefs?.toggles_gameplay, RADIAL_MEDICAL) ? radial_medical(patient, user) : patient.get_limb(user.zone_selected)
	if(QDELETED(selected) || QDELETED(patient) || QDELETED(user) || !user.is_holding(src) || !user.Adjacent(patient))
		return
	if(selected.limb_status & (LIMB_DESTROYED|LIMB_ROBOT))
		to_chat(user, span_warning("There is no skin to tattoo there."))
		return

	SStgui.close_uis(src)
	limb = selected
	facing = closest_cardinal_dir(patient.dir)
	start_revision = limb.tattoo_revision
	cells = list()
	var/icon/body_part = limb.get_icon(patient.species.icobase)
	var/icon/surface = icon(body_part, dir = facing)
	for(var/y in 1 to surface.Height())
		for(var/x in 1 to surface.Width())
			var/color = surface.GetPixel(x, y)
			if(color)
				cells += list(list("x" = x, "y" = y, "color" = color))
	if(!length(cells))
		to_chat(user, span_warning("That limb isn't visible from this side."))
		limb = null
		return
	inks = default_inks.Copy()
	picked_ink = 1
	pick_number = 0
	ui_interact(user)

/obj/item/tool/tattoo_machine/ui_state(mob/user)
	return GLOB.hands_state

/obj/item/tool/tattoo_machine/ui_status(mob/user, datum/ui_state/state)
	if(QDELETED(limb) || QDELETED(limb.owner) || !user.Adjacent(limb.owner) || limb.tattoo_revision != start_revision)
		return UI_CLOSE
	return ..()

/obj/item/tool/tattoo_machine/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui && limb)
		ui = new(user, src, "TattooMachine", name)
		ui.open()

/obj/item/tool/tattoo_machine/ui_static_data(mob/user)
	var/list/design = list()
	var/icon/existing
	if(limb.tattoo)
		existing = icon(limb.tattoo, dir = facing)
	for(var/list/cell as anything in cells)
		var/color = existing?.GetPixel(cell["x"], cell["y"])
		if(color)
			inks |= lowertext(color)
		design += color ? inks.Find(lowertext(color)) : 0
	return list("cells" = cells, "design" = design, "inks" = inks, "pickedInk" = picked_ink, "pickNumber" = pick_number, "label" = "[limb.owner]'s [limb.display_name] ([dir2text(facing)])")

/obj/item/tool/tattoo_machine/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(. || ui_status(ui.user, state) != UI_INTERACTIVE)
		return
	if(action == "pick_color")
		var/new_color = input(ui.user, "Pick an ink color", "Pick color") as null|color
		if(!new_color || QDELETED(ui) || ui.closing || ui_status(ui.user, state) != UI_INTERACTIVE)
			return
		new_color = lowertext(new_color)
		inks |= new_color
		picked_ink = inks.Find(new_color)
		pick_number++
		update_static_data(ui.user, ui)
		return TRUE
	if(action != "apply")
		return
	var/list/design = params["design"]
	if(!islist(design) || length(design) != length(cells))
		return
	var/icon/blank = icon('icons/mob/human.dmi', "", SOUTH)
	var/icon/drawing = icon(blank)
	for(var/i in 1 to length(cells))
		var/ink = design[i]
		if(!isnum(ink) || ink != round(ink) || ink < 0 || ink > length(inks))
			return
		if(ink)
			var/list/cell = cells[i]
			drawing.DrawBox(inks[ink], cell["x"], cell["y"], cell["x"], cell["y"])
	if(!limb.tattoo)
		limb.tattoo = new
		for(var/direction in GLOB.cardinals)
			limb.tattoo.Insert(blank, dir = direction)
	limb.tattoo.Insert(drawing, dir = facing)
	limb.tattoo_revision++
	limb.owner.update_body()
	playsound(limb.owner, 'sound/effects/tattoomachine.ogg', 35, TRUE)
	ui.user.visible_message(span_notice("[ui.user] finishes working on [limb.owner]'s [limb.display_name]."))
	ui.close()
	return TRUE

/obj/item/tool/tattoo_machine/ui_close(mob/user)
	. = ..()
	limb = null
	cells = null
	inks = null
