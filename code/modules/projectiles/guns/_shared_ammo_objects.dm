// Used for objects created by ammo datums that tend to be more general and can be used in multiple ammo datum files.

/////////////////////////////
//          FIRE           //
/////////////////////////////
// Base type , meant to be overridden
/obj/fire
	name = "fire"
	desc = "Ouch!"
	anchored = TRUE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	icon = 'icons/effects/fire.dmi'
	icon_state = "red_2"
	layer = BELOW_OBJ_LAYER
	light_system = STATIC_LIGHT
	light_on = TRUE
	light_range = 3
	light_power = 3
	/// tracks for how many process ticks the fire will exist.Can be reduced by other sources
	var/burn_ticks = 10
	///The color the flames and associated particles appear
	var/flame_color = FLAME_COLOR_RED
	///Exact hex colour of chemical fires (CM burncolor); flame_color then holds the nearest sprite set
	var/flame_hex
	///Tracks how HOT the fire is. This is basically the heat level of the fire and determines the temperature
	var/burn_level = 20
	/// How many burn ticks we lose per process
	var/burn_decay = 1

/obj/fire/Initialize(mapload, new_burn_ticks = burn_ticks, new_burn_level = burn_level, f_color, fire_stacks = 0, fire_damage = 0)
	if(istext(f_color) && f_color[1] == "#")
		light_color = f_color
	switch(f_color) // need to set it before we update_light() in atom/Initialize()
		if(FLAME_COLOR_RED)
			light_color = LIGHT_COLOR_FLAME
		if(FLAME_COLOR_BLUE)
			light_color = LIGHT_COLOR_BLUE_FLAME
		if(FLAME_COLOR_GREEN)
			light_color = LIGHT_COLOR_ELECTRIC_GREEN
		if(FLAME_COLOR_LIME)
			light_color = LIGHT_COLOR_ELECTRIC_GREEN

	. = ..()

	filters += filter(type="drop_shadow", x=0, y=0, size=4, color=light_color)
	animate(filters[length(filters)], size=6, time=rand(4, 8), loop=-1, easing=SINE_EASING)
	animate(size=3, time=rand(4, 8), easing=SINE_EASING)

	START_PROCESSING(SSobj, src)

	var/static/list/connections = list(
		COMSIG_ATOM_ENTERED = PROC_REF(on_cross),
		COMSIG_TURF_JUMP_ENDED_HERE = PROC_REF(on_jump_landing),
	)
	AddElement(/datum/element/connect_loc, connections)
	AddComponent(/datum/component/submerge_modifier, 10)
	set_fire(new_burn_ticks, new_burn_level, f_color, fire_stacks, fire_damage)
	notify_ai_hazard()

/obj/fire/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/fire/update_icon()
	. = ..()
	var/light_intensity = 3
	switch(burn_ticks)
		if(1 to 9)
			light_intensity = 2
		if(10 to 25)
			light_intensity = 4
		if(25 to INFINITY)
			light_intensity = 6
	set_light(light_intensity, light_power, light_color)

/obj/fire/update_icon_state()
	. = ..()
	switch(burn_ticks)
		if(1 to 9)
			icon_state = "[flame_color]_1"
		if(10 to 25)
			icon_state = "[flame_color]_2"
		if(25 to INFINITY)
			icon_state = "[flame_color]_3"

/obj/fire/update_overlays()
	. = ..()
	. += emissive_appearance(icon, icon_state, src)

/obj/fire/process()
	if(!isturf(loc))
		qdel(src)
		return PROCESS_KILL

	burn_ticks -= burn_decay
	if(burn_ticks <= 0)
		qdel(src)
		return PROCESS_KILL

	affect_atom(loc)
	for(var/thing in loc)
		affect_atom(thing)

	update_appearance(UPDATE_ICON)

/obj/fire/effect_smoke(obj/effect/particle_effect/smoke/affecting_smoke)
	if(!CHECK_BITFIELD(affecting_smoke.smoke_traits, SMOKE_EXTINGUISH))
		return
	burn_ticks -= EXTINGUISH_AMOUNT
	if(burn_ticks <= 0)
		playsound(affecting_smoke, 'sound/effects/smoke_extinguish.ogg', 20, FALSE, MEDIUM_SOUND_RANGE)
		qdel(src)
		return
	update_appearance(UPDATE_ICON)

///Nearest of the existing fire sprite sets to a hex colour, chosen by hue
/proc/hex_to_flame_sprite(hex)
	var/list/hsl = rgb2num(hex, COLORSPACE_HSL)
	var/hue = hsl[1]
	if(hsl[2] < 15)
		return "red"
	switch(hue)
		if(70 to 100)
			return "lime"
		if(100 to 170)
			return "green"
		if(170 to 260)
			return "blue"
		if(260 to 290)
			return "violet"
		if(290 to 340)
			return "purple"
	return "red"

///Sets the fire_base object to the correct colour and fire_base values, and applies the initial effects to anything on the turf
/obj/fire/proc/set_fire(new_burn_ticks, new_burn_level, new_flame_color, fire_stacks = 0, fire_damage = 0)
	if(new_burn_ticks <= 0)
		qdel(src)
		return

	if(new_flame_color)
		if(istext(new_flame_color) && new_flame_color[1] == "#")
			flame_hex = new_flame_color
			flame_color = hex_to_flame_sprite(new_flame_color)
			light_color = new_flame_color
		else
			flame_hex = null
			flame_color = new_flame_color
	if(new_burn_ticks)
		burn_ticks = new_burn_ticks
	if(new_burn_level)
		burn_level = new_burn_level
	var/particle_color = flame_hex || flame_color
	if(!GLOB.flamer_particles[particle_color])
		GLOB.flamer_particles[particle_color] = new /particles/flamer_fire(particle_color)

	particles = GLOB.flamer_particles[particle_color]

	update_appearance(UPDATE_ICON)

	if((fire_stacks + fire_damage) <= 0)
		return

	for(var/thing in get_turf(src))
		affect_atom(thing)

///Effects applied to anything that crosses a burning turf
/obj/fire/proc/on_cross(datum/source, atom/movable/crosser, oldloc, oldlocs)
	SIGNAL_HANDLER
	affect_atom(crosser)

///Effects applied to anything that jumps onto the fire
/obj/fire/proc/on_jump_landing(datum/source, mob/living/jumper)
	SIGNAL_HANDLER
	affect_atom(jumper)

///Applies effects to an atom
/obj/fire/proc/affect_atom(atom/affected)
	return

/////////////////////////////
//      FLAMER FIRE        //
/////////////////////////////

/obj/fire/flamer
	icon_state = "red_2"
	burn_ticks = 12

/obj/fire/flamer/affect_atom(atom/affected)
	affected.fire_act(burn_level, flame_color)

/obj/fire/flamer/process()
	. = ..()
	burn_level -= 2
	if(burn_level <= 0)
		qdel(src)
		return PROCESS_KILL

///Reduces duration of fire
/obj/fire/proc/reduce_fire(amount = 1)
	if(amount <= 0)
		return
	burn_ticks -= amount
	if(burn_ticks > 0)
		update_appearance(UPDATE_ICON)
	else
		qdel(src)
