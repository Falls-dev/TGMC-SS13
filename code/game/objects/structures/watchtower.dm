// Port of CM-SS13 #7754 by Nivrak, sprites by Thwomper.

// the northern row needs clearance but no girders.
/obj/structure/girder/proc/watchtower_site(mob/living/user)
	if(x + 1 > world.maxx || y + 2 > world.maxy || y <= 1)
		balloon_alert(user, "too close to the map edge")
		return
	var/list/girders = list()
	for(var/turf/open/tile AS in CORNER_BLOCK(src, 2, 3))
		var/area/site = get_area(tile)
		if(site.ceiling != CEILING_NONE)
			to_chat(user, span_warning("All six watchtower tiles must be under open sky. [tile.ceiling_desc()]"))
			return
		if(!isopenturf(tile) || tile.density || !tile.allow_construction)
			to_chat(user, span_warning("You can't build a watchtower on [tile]."))
			return
		var/obj/structure/girder/frame
		if(tile.y < y + 2)
			frame = locate() in tile
			if(!frame || frame.anchored || frame.girder_state != GIRDER_NORMAL)
				to_chat(user, span_warning("Weld the southwest girder of a 2x2 square of loose, undamaged girders."))
				return
			girders += frame
		for(var/atom/movable/obstacle in tile)
			if(obstacle != frame && (obstacle.density || isliving(obstacle)))
				to_chat(user, span_warning("[obstacle] is in the way. Clear the girder square and the two tiles directly north of it."))
				return
	if(length(girders) == 4 && (src in girders))
		return girders

/obj/structure/girder/proc/weld_watchtower(mob/living/user, obj/item/tool/weldingtool/welder)
	if(user.skills.getRating(SKILL_CONSTRUCTION) < SKILL_CONSTRUCTION_ADVANCED)
		balloon_alert(user, "insufficient construction skill")
		return TRUE
	if(!watchtower_site(user))
		return TRUE
	if(!welder.tool_start_check(user, 1) || !welder.use_tool(src, user, 3 SECONDS, 1, 25, user_display = BUSY_ICON_BUILD))
		return TRUE
	var/list/girders = watchtower_site(user)
	if(!girders)
		return TRUE
	new /obj/structure/watchtower(loc)
	QDEL_LIST(girders)
	return TRUE

#define TOWER_FRAME 1
#define TOWER_COLUMNS 2
#define TOWER_WELDED 3
#define TOWER_RAISED 4
#define TOWER_PLATFORM 5
#define TOWER_RAILINGS 6
#define TOWER_SUPPORTS 7
#define TOWER_COMPLETE 8

/obj/structure/watchtower
	name = "watchtower"
	desc = "An elevated lookout with a ladder at the southwest corner."
	icon = 'icons/obj/watchtower.dmi'
	icon_state = "stage1"
	layer = BELOW_OBJ_LAYER
	bound_width = 64
	bound_height = 96
	density = FALSE
	max_integrity = 1000
	resistance_flags = XENO_DAMAGEABLE | PROJECTILE_IMMUNE
	hit_sound = 'sound/effects/metalhit.ogg'
	// welding the columns leaves the same sprite until the frame is raised.
	var/stage = TOWER_FRAME
	var/list/blockers = list()
	var/list/occupants = list()
	var/obj/effect/watchtower_blocker/roof
	var/image/hidden_roof

/obj/structure/watchtower/Initialize(mapload)
	. = ..()
	for(var/turf/tile AS in CORNER_BLOCK(src, 2, 3))
		var/obj/effect/watchtower_blocker/blocker
		if(tile.y == y + 1)
			blocker = new /obj/effect/watchtower_blocker/railing(tile)
			blocker.setDir(tile.x == x ? WEST : EAST)
		else
			blocker = new(tile)
		blockers += blocker
		if(tile == loc)
			roof = blocker
	update_icon()

/obj/structure/watchtower/Destroy()
	for(var/mob/living/occupant AS in occupants.Copy())
		leave(occupant)
	QDEL_LIST(blockers)
	roof = null
	hidden_roof = null
	return ..()

/obj/structure/watchtower/deconstruct(disassembled, mob/living/blame_mob)
	for(var/mob/living/occupant AS in occupants.Copy())
		leave(occupant)
		occupant.ex_act(100, NONE)
	new /obj/structure/girder(loc)
	for(var/direction in list(NORTH, EAST))
		var/obj/structure/girder/debris = new(get_step(loc, direction))
		debris.change_state(GIRDER_BROKEN)
	if(stage >= TOWER_COLUMNS)
		new /obj/item/stack/rods(get_step(loc, NORTHEAST), 20)
	if(stage >= TOWER_PLATFORM)
		new /obj/item/stack/sheet/metal(get_step(loc, NORTHEAST), 10)
	return ..()

/obj/structure/watchtower/update_icon_state()
	. = ..()
	icon_state = "stage[stage >= TOWER_WELDED ? stage - 1 : stage]"
	if(stage == TOWER_COMPLETE && roof && !hidden_roof)
		roof.icon = icon
		roof.icon_state = "roof"
		roof.pixel_y = 51
		roof.layer = ABOVE_MOB_LAYER
		hidden_roof = image(icon, roof, "roof")
		hidden_roof.override = TRUE
		hidden_roof.alpha = 0

/obj/structure/watchtower/update_overlays()
	. = ..()
	if(stage >= TOWER_RAILINGS)
		var/mutable_appearance/rails = mutable_appearance(icon, "railings", ABOVE_MOB_LAYER)
		rails.pixel_y = 25
		. += rails

/obj/structure/watchtower/examine(mob/user)
	. = ..()
	. += "Structural integrity: [round(100 * obj_integrity / max_integrity)]%."
	switch(stage)
		if(TOWER_FRAME)
			. += "Add 60 metal rods to connect the frame."
		if(TOWER_COLUMNS)
			. += "Weld the columns together."
		if(TOWER_WELDED)
			. += "Raise the frame with a wrench."
		if(TOWER_RAISED)
			. += "Use a screwdriver with 50 metal sheets in your other hand to install the platform."
		if(TOWER_PLATFORM)
			. += "Use a crowbar with 25 plasteel sheets in your other hand to install the railings."
		if(TOWER_RAILINGS)
			. += "Use a wrench with 60 metal rods in your other hand to install the roof supports."
		if(TOWER_SUPPORTS)
			. += "Use a welder with 25 plasteel sheets in your other hand to finish the roof."
		if(TOWER_COMPLETE)
			. += "Click the tower with an empty hand from just south of the ladder to climb. Walk east or west on the platform and use the ladder on the west tile to descend."
			. += "Repair with a welder and 5 metal sheets in your other hand."

/obj/structure/watchtower/attackby(obj/item/item, mob/living/user, params)
	if(stage != TOWER_FRAME || !istype(item, /obj/item/stack/rods))
		return ..()
	return build(user, item, /obj/item/stack/rods, 60)

/obj/structure/watchtower/welder_act(mob/living/user, obj/item/tool)
	switch(stage)
		if(TOWER_COLUMNS)
			return build(user, tool)
		if(TOWER_SUPPORTS)
			return build(user, tool, /obj/item/stack/sheet/plasteel, 25)
		if(TOWER_COMPLETE)
			if(obj_integrity >= max_integrity)
				balloon_alert(user, "already fully repaired")
				return TRUE
			return build(user, tool, /obj/item/stack/sheet/metal, 5)
	return ..()

/obj/structure/watchtower/wrench_act(mob/living/user, obj/item/tool)
	if(stage == TOWER_WELDED)
		return build(user, tool)
	if(stage == TOWER_RAILINGS)
		return build(user, tool, /obj/item/stack/rods, 60)
	return ..()

/obj/structure/watchtower/screwdriver_act(mob/living/user, obj/item/tool)
	if(stage == TOWER_RAISED)
		return build(user, tool, /obj/item/stack/sheet/metal, 50)
	return ..()

/obj/structure/watchtower/crowbar_act(mob/living/user, obj/item/tool)
	if(stage == TOWER_PLATFORM)
		return build(user, tool, /obj/item/stack/sheet/plasteel, 25)
	return ..()

/obj/structure/watchtower/proc/build(mob/living/user, obj/item/tool, obj/item/stack/material_type, amount = 0)
	if(user.do_actions)
		return TRUE
	if(user.skills.getRating(SKILL_CONSTRUCTION) < SKILL_CONSTRUCTION_ADVANCED)
		balloon_alert(user, "insufficient construction skill")
		return TRUE
	var/start_stage = stage
	var/obj/item/stack/material
	if(amount)
		material = stage == TOWER_FRAME ? tool : user.get_inactive_held_item()
		if(!istype(material, material_type) || material.amount < amount)
			to_chat(user, span_warning("You need [amount] [initial(material_type.singular_name)]s[stage == TOWER_FRAME ? "" : " in your other hand"]."))
			return TRUE
	if(stage == TOWER_FRAME)
		if(!do_after(user, 4 SECONDS, NONE, src, BUSY_ICON_BUILD))
			return TRUE
	else
		var/fuel = tool.tool_behaviour == TOOL_WELDER ? 1 : 0
		if(!tool.tool_start_check(user, fuel) || !tool.use_tool(src, user, 4 SECONDS, fuel, 25, user_display = BUSY_ICON_BUILD))
			return TRUE
	if(stage != start_stage || (stage == TOWER_COMPLETE && obj_integrity >= max_integrity))
		return TRUE
	if(amount && (QDELETED(material) || (stage != TOWER_FRAME && material != user.get_inactive_held_item()) || !material.use(amount)))
		return TRUE
	if(stage == TOWER_COMPLETE)
		repair_damage(50, user)
		balloon_alert(user, "patched")
		return TRUE
	stage++
	update_icon()
	if(stage == TOWER_WELDED)
		balloon_alert(user, "columns welded, use a wrench")
	if(stage == TOWER_COMPLETE)
		user.record_structures_built()
	return TRUE

/obj/structure/watchtower/attack_hand(mob/living/user)
	if(!ishuman(user) || stage != TOWER_COMPLETE)
		return ..()
	return climb_ladder(user)

/obj/structure/watchtower/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount = xeno_attacker.xeno_caste.melee_damage, damage_type = BRUTE, damage_flag = MELEE, effects = TRUE, armor_penetration = xeno_attacker.xeno_caste.melee_ap, isrightclick = FALSE)
	if(stage == TOWER_COMPLETE && xeno_attacker.a_intent != INTENT_HARM && xeno_attacker.mob_size < MOB_SIZE_BIG)
		return climb_ladder(xeno_attacker)
	return ..()

/obj/structure/watchtower/proc/climb_ladder(mob/living/user)
	var/descending = (user in occupants)
	var/turf/bottom = get_step(loc, SOUTH)
	var/turf/top = get_step(loc, NORTH)
	if(user.loc != (descending ? top : bottom))
		balloon_alert(user, "stand at the ladder")
		return TRUE
	if(user.incapacitated() || user.buckled || user.anchored || user.lying_angle || user.do_actions)
		return TRUE
	if(!do_after(user, 3 SECONDS, NONE, src, BUSY_ICON_BUILD))
		return TRUE
	if(user.buckled || user.anchored || user.loc != (descending ? top : bottom))
		return TRUE
	if(descending)
		if(bottom.density)
			return TRUE
		for(var/obj/obstacle in bottom)
			if(obstacle.density && !(obstacle.atom_flags & ON_BORDER))
				balloon_alert(user, "ladder blocked")
				return TRUE
	else if(length(occupants) >= 2)
		balloon_alert(user, "platform full")
		return TRUE
	var/turf/destination = descending ? bottom : top
	var/mob/living/passenger = user.pulling
	if(isliving(passenger) && !passenger.buckled && !passenger.anchored && passenger.mob_size < MOB_SIZE_BIG && (descending ? (passenger in occupants) : !length(occupants)))
		move_climber(passenger, destination, descending)
	move_climber(user, destination, descending)
	return TRUE

/obj/structure/watchtower/proc/move_climber(mob/living/user, turf/destination, descending)
	user.forceMove(destination)
	if(descending || user.loc != destination)
		return
	occupants += user
	ADD_TRAIT(user, TRAIT_ON_WATCHTOWER, REF(src))
	RegisterSignal(user, COMSIG_MOVABLE_MOVED, PROC_REF(check_location))
	RegisterSignal(user, COMSIG_QDELETING, PROC_REF(leave))
	RegisterSignal(user, COMSIG_MOB_LOGIN, PROC_REF(show_platform))
	RegisterSignal(user, COMSIG_MOB_LOGOUT, PROC_REF(show_roof))
	show_platform(user)

/obj/structure/watchtower/proc/show_platform(mob/living/user)
	SIGNAL_HANDLER
	if(user.client)
		user.client.images |= hidden_roof
		user.client.view_size.apply()

/obj/structure/watchtower/proc/show_roof(mob/living/user)
	SIGNAL_HANDLER
	if(user.client)
		user.client.images -= hidden_roof

/obj/structure/watchtower/proc/check_location(mob/living/user)
	SIGNAL_HANDLER
	if(user.loc != get_step(loc, NORTH) && user.loc != get_step(loc, NORTHEAST))
		leave(user)

/obj/structure/watchtower/proc/leave(mob/living/user)
	SIGNAL_HANDLER
	UnregisterSignal(user, list(COMSIG_MOVABLE_MOVED, COMSIG_QDELETING, COMSIG_MOB_LOGIN, COMSIG_MOB_LOGOUT))
	occupants -= user
	REMOVE_TRAIT(user, TRAIT_ON_WATCHTOWER, REF(src))
	show_roof(user)
	user.client?.view_size.apply()

// solid front and rear rows.
/obj/effect/watchtower_blocker
	name = "watchtower"
	icon = null
	anchored = TRUE
	density = TRUE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	allow_pass_flags = NONE

// only the outside edges of the platform block movement, in both directions.
/obj/effect/watchtower_blocker/railing
	atom_flags = ON_BORDER

/obj/effect/watchtower_blocker/railing/Initialize(mapload)
	. = ..()
	var/static/list/connections = list(COMSIG_ATOM_EXIT = PROC_REF(on_try_exit))
	AddElement(/datum/element/connect_loc, connections)

/obj/structure/watchtower/stage2
	stage = TOWER_COLUMNS
	icon_state = "stage2"

/obj/structure/watchtower/stage3
	stage = TOWER_RAISED
	icon_state = "stage3"

/obj/structure/watchtower/stage4
	stage = TOWER_PLATFORM
	icon_state = "stage4"

/obj/structure/watchtower/stage5
	stage = TOWER_RAILINGS
	icon_state = "stage5"

/obj/structure/watchtower/stage6
	stage = TOWER_SUPPORTS
	icon_state = "stage6"

/obj/structure/watchtower/complete
	stage = TOWER_COMPLETE
	icon_state = "stage7"

#undef TOWER_FRAME
#undef TOWER_COLUMNS
#undef TOWER_WELDED
#undef TOWER_RAISED
#undef TOWER_PLATFORM
#undef TOWER_RAILINGS
#undef TOWER_SUPPORTS
#undef TOWER_COMPLETE
