/obj/item/tattoo_machine
	name = "tattoo machine"
	desc = "Aim at a body part and use the machine to draw on the side facing you."
	icon = 'icons/obj/items/surgery_tools.dmi'
	icon_state = "cautery"
	w_class = WEIGHT_CLASS_SMALL
	var/datum/limb/limb
	var/facing
	var/start_revision
	/// Sprite coordinates and underlying skin colors, in editor order.
	var/list/cells
	var/static/list/inks = list("#202020", "#b52d36", "#3259a8", "#248055", "#deb344", "#f2eeee")

/obj/item/tattoo_machine/attack(mob/living/target, mob/living/user)
	if(!ishuman(target) || !user.is_holding(src) || !user.Adjacent(target))
		return
	var/mob/living/carbon/human/patient = target
	var/datum/limb/selected = patient.get_limb(user.zone_selected)
	if(!selected || (selected.limb_status & (LIMB_DESTROYED|LIMB_ROBOT)))
		to_chat(user, span_warning("There is no skin to tattoo there."))
		return

	SStgui.close_uis(src)
	limb = selected
	facing = patient.dir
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
	ui_interact(user)

/obj/item/tattoo_machine/ui_state(mob/user)
	return GLOB.hands_state

/obj/item/tattoo_machine/ui_status(mob/user, datum/ui_state/state)
	if(QDELETED(limb) || QDELETED(limb.owner) || !user.Adjacent(limb.owner) || limb.tattoo_revision != start_revision)
		return UI_CLOSE
	return ..()

/obj/item/tattoo_machine/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui && limb)
		ui = new(user, src, "TattooMachine", name)
		ui.open()

/obj/item/tattoo_machine/ui_static_data(mob/user)
	var/list/design = list()
	var/icon/existing
	if(limb.tattoo)
		existing = icon(limb.tattoo, dir = facing)
	for(var/list/cell as anything in cells)
		var/color = existing?.GetPixel(cell["x"], cell["y"])
		design += color ? inks.Find(lowertext(color)) : 0
	return list("cells" = cells, "design" = design, "inks" = inks, "label" = "[limb.owner]'s [limb.display_name] ([dir2text(facing)])")

/obj/item/tattoo_machine/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(. || action != "apply" || ui_status(ui.user, state) != UI_INTERACTIVE)
		return
	var/list/design = params["design"]
	if(!islist(design) || length(design) != length(cells))
		return
	var/icon/blank = icon('icons/mob/human.dmi', "blank", SOUTH)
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
	ui.user.visible_message(span_notice("[ui.user] finishes working on [limb.owner]'s [limb.display_name]."))
	ui.close()
	return TRUE

/obj/item/tattoo_machine/ui_close(mob/user)
	. = ..()
	limb = null
	cells = null
