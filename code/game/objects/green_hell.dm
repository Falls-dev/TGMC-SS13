// Mapping types used by Green Hell, adapted from tgstation/TerraGov-Marine-Corps #18968.

/obj/effect/decal/cleanable/dirt/grime2
	icon_state = "grime2"

/obj/effect/decal/cleanable/dirt/grime3
	icon_state = "grime3"

/obj/effect/forcefield/allow_bullet_travel
	resistance_flags = RESIST_ALL | PROJECTILE_IMMUNE

/obj/effect/mapping_helpers/weld_vents
	name = "vents welded helper"
	icon_state = "airlock_welded_helper"
	///probability we weld the vent
	var/weld_chance = 100

/obj/effect/mapping_helpers/weld_vents/Initialize(mapload)
	. = ..()
	for(var/obj/machinery/atmospherics/components/unary/vent in loc)
		if((istype(vent, /obj/machinery/atmospherics/components/unary/vent_pump) || istype(vent, /obj/machinery/atmospherics/components/unary/vent_scrubber)) && prob(weld_chance))
			vent.welded = TRUE

/obj/effect/mapping_helpers/weld_vents/fiftyfifty
	weld_chance = 50

/obj/effect/spawner/random/misc/structure/table_or_rack/rackweighted
	loot = list(
		/obj/structure/rack = 25,
		/obj/effect/spawner/random/misc/structure/table = 1,
	)

/obj/effect/turf_decal/tape
	name = "tape"
	desc = "It's some tape cordoning off an area"
	icon = 'icons/obj/policetape.dmi'
	icon_state = "police_h"

/obj/effect/urban
	icon = 'icons/effects/64x64hybrisa_decals.dmi'
	icon_state = "weylandyutanilogo1"
	layer = TURF_DECAL_LAYER
	plane = FLOOR_PLANE

/obj/effect/urban/decal/checkpoint_decal
	icon = 'icons/effects/64x64hybrisa_decals.dmi'
	icon_state = "checkpoint_decal"

/obj/effect/urban/decal/dirt_2
	icon = 'icons/turf/desertdam_map.dmi'
	icon_state = "dirt_2"

/obj/effect/urban/decal/trash
	name = "garbage"
	desc = "Some trash plastered to the ground."
	icon = 'icons/turf/desertdam_map.dmi'
	icon_state = "trash_1"
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/obj/effect/urban/decal/trash/eight
	icon_state = "trash_8"

/obj/effect/urban/decal/trash/eleven
	icon_state = "trash_11"

/obj/effect/urban/decal/trash/fifteen
	icon_state = "trash_15"

/obj/effect/urban/decal/trash/five
	icon_state = "trash_5"

/obj/effect/urban/decal/trash/nine
	icon_state = "trash_9"

/obj/effect/urban/decal/trash/six
	icon_state = "trash_6"

/obj/effect/urban/decal/trash/sixteen
	icon_state = "trash_16"

/obj/effect/urban/decal/trash/ten
	icon_state = "trash_10"

/obj/effect/urban/decal/trash/thirteen
	icon_state = "trash_13"

/obj/effect/urban/decal/trash/twelve
	icon_state = "trash_12"

/obj/effect/urban/decal/trash/two
	icon_state = "trash_2"

/obj/item/trash/trashbag
	name = "trash bag"
	desc = "It's the heavy-duty black polymer kind. Time to take out the trash!"
	icon_state = "ztrashbag"
	w_class = WEIGHT_CLASS_TINY
	throwforce = 1

/obj/item/weapon/classic_baton/black
	desc = "A wooden truncheon for beating criminal scum. Comes in a shiny black finish for easier cleaning."
	icon_state = "baton_black"
	worn_icon_state = "baton_black"
	icon = 'icons/obj/items/weapons/batons.dmi'

/obj/item/weapon/gun/shotgun/pump/t35/beginner/flechette
	default_ammo_type = /datum/ammo/bullet/shotgun/flechette

/obj/machinery/door/airlock/multi_tile/mainship/engineering/free_access
	req_access = null

/obj/machinery/door/poddoor/shutters/urban
	icon = 'icons/obj/structures/prop/urban/urbanshutters.dmi'
	icon_state = "almayer_pdoor"
	base_icon_state = "almayer_pdoor"
	desc = "It's a shutter. You can <B>open</b> it with a <B>crowbar</b>, or with <B>claws</b>"
	openspeed = 4
	///how long it takes xenos to open a shutter by hand
	var/lift_time = 10 SECONDS
	soft_armor = list(MELEE = 50, BULLET = 50, LASER = 50, ENERGY = 50, BOMB = 15, BIO = 50, FIRE = 50, ACID = 50)

/obj/machinery/door/poddoor/shutters/urban/update_icon_state()
	if(!operating)
		icon_state = "[base_icon_state][density]"

/obj/machinery/door/poddoor/shutters/urban/do_animate(animation)
	flick("[base_icon_state]c[animation == "opening" ? 0 : 1]", src)

/obj/machinery/door/poddoor/shutters/urban/open()
	. = ..()
	if(.)
		icon_state = "[base_icon_state]0"

/obj/machinery/door/poddoor/shutters/urban/close()
	. = ..()
	if(.)
		icon_state = "[base_icon_state]1"

/obj/machinery/door/poddoor/shutters/urban/attackby(obj/item/attacking_item, mob/user, params)
	if(!iscrowbar(attacking_item) || !density || operating)
		return ..()
	user.balloon_alert(user, "lifting [src]...")
	if(do_after(user, 15 SECONDS, NONE, src, BUSY_ICON_FRIENDLY) && density)
		open()
	return TRUE

/obj/machinery/door/poddoor/shutters/urban/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount, damage_type, damage_flag, effects, armor_penetration, isrightclick)
	if(xeno_attacker.a_intent == INTENT_HELP || !density || operating)
		return
	xeno_attacker.balloon_alert(xeno_attacker, "lifting [src]...")
	var/delay = xeno_attacker.mob_size == MOB_SIZE_BIG ? 5 SECONDS : lift_time
	if(do_after(xeno_attacker, delay, NONE, src, BUSY_ICON_HOSTILE) && density)
		open()

/obj/machinery/door/poddoor/shutters/urban/secure_red_door
	desc = "That looks like it doesn't open easily."
	icon_state = "pdoor"
	base_icon_state = "pdoor"

/obj/machinery/hydroponics
	name = "hydroponics tray"
	icon = 'icons/obj/machines/hydroponics.dmi'
	icon_state = "hydrotray3"
	density = TRUE
	anchored = TRUE
	coverage = 40
	layer = BELOW_OBJ_LAYER
	resistance_flags = XENO_DAMAGEABLE
	allow_pass_flags = PASS_LOW_STRUCTURE|PASSABLE|PASS_WALKOVER
	max_integrity = 40
	soft_armor = list(MELEE = 0, BULLET = 80, LASER = 80, ENERGY = 80, BOMB = 0, BIO = 0, FIRE = 0, ACID = 0)

/obj/machinery/light/blue
	icon_state = "tube_empty"
	light_color = LIGHT_COLOR_BLUE_FLAME
	desc = "A lighting fixture that is fitted with a bright blue fluorescent light tube. Looking at it for too long makes your eyes go watery."

/obj/machinery/light/bluegreen
	light_color = LIGHT_COLOR_BLUEGREEN

/obj/machinery/light/spot/blue
	name = "spotlight"
	light_color = LIGHT_COLOR_BLUE_FLAME
	desc = "A wide light fixture fitted with a large, blue, very bright fluorescent light tube. You want to sneeze just looking at it."
	fitting = "large tube"
	brightness = 12

/obj/machinery/streetlight/engineer_circular
	name = "circular light"
	icon_state = "engineerlight_off"
	desc = "A huge circular light"
	icon = 'icons/obj/structures/prop/urban/urbanrandomprops.dmi'
	density = FALSE
	resistance_flags = RESIST_ALL
	wrenchable = FALSE
	layer = HIGH_TURF_LAYER
	light_color =  "#00ffa0"
	light_power = 6
	power_channel = LIGHT

/obj/machinery/streetlight/engineer_circular/Initialize(mapload)
	. = ..()
	update_icon_state()

/obj/machinery/streetlight/engineer_circular/power_change()
	. = ..()
	update_icon_state()

/obj/machinery/streetlight/engineer_circular/update_icon_state()
	var/area/room = get_area(src)
	if(obj_integrity == max_integrity && room?.power_light)
		icon_state = "engineerlight_on"
		set_light(7, 5, COLOR_WHITE)
	else
		icon_state = "engineerlight_off"
		set_light(0)

/obj/structure/barricade/handrail/urban
	icon_state = "plasticroadbarrierred"
	stack_amount = 0 //we do not want it to drop any stuff when destroyed
	destroyed_stack_amount = 0
	base_icon_state = "plasticroadbarrierred"
	soft_armor = list(MELEE = 0, BULLET = 50, LASER = 50, ENERGY = 50, BOMB = 15, BIO = 100, FIRE = 100, ACID = 10)

/obj/structure/barricade/handrail/urban/handrail
	name = "handrail"
	icon_state = "handrail_hybrisa"
	base_icon_state = "handrail_hybrisa"

/obj/structure/barricade/railing
	name = "railing"
	desc = "Basic railing meant to protect idiots like you from falling."
	icon = 'icons/obj/structures/prop/mainship.dmi'
	icon_state = "railing"
	base_icon_state = "railing"
	stack_type = null
	stack_amount = 0
	destroyed_stack_amount = 0
	resistance_flags = RESIST_ALL

/obj/structure/bed/urban
	icon = 'icons/obj/structures/prop/urban/urbanrandomprops.dmi'
	icon_state = "hybrisa"

/obj/structure/bed/urban/bunkbed1
	name = "bunk bed"
	desc = "A comfy looking bunk-bed."
	icon_state = "zbunkbed"

/obj/structure/bed/urban/bunkbed2
	name = "bunk bed"
	desc = "A comfy looking bunk-bed."
	icon_state = "zbunkbed2"

/obj/structure/bed/urban/chairs
	name = "expensive chair"
	desc = "An expensive looking chair"
	resistance_flags = XENO_DAMAGEABLE
	icon = 'icons/obj/structures/prop/urban/urbanrandomprops.dmi'

/obj/structure/bed/urban/chairs/black
	icon_state = "comfychair_zenithblack"

/obj/structure/bed/urban/prisonbed
	name = "bunk bed"
	desc = "A sorry looking bunk-bed."
	icon_state = "prisonbed"

/obj/structure/cargo_container/nt
	icon_state = "NT"

/obj/structure/fence/dark
	icon = 'icons/obj/smooth_objects/dark_fence.dmi'
	destroyed_icon = 'icons/obj/smooth_objects/brokenfence_dark.dmi'

/obj/structure/fence/dark/quality
	chance_to_break = 15

/obj/structure/largecrate/random/barrel/brown
	name = "black brown"
	desc = "A black storage barrel"
	icon_state = "barrel_brown"

/obj/structure/largecrate/random/mini
	name = "small crate"
	desc = "The large supply crate's cousin, 1st removed."
	icon_state = "mini_crate"
	density = FALSE

/obj/structure/largecrate/random/mini/chest
	desc = "A small plastic crate wrapped with securing elastic straps."
	icon_state = "mini_chest"
	name = "small chest"

/obj/structure/largecrate/random/mini/chest/b
	icon_state = "mini_chest_b"
	name = "small chest"

/obj/structure/largecrate/random/mini/chest/c
	icon_state = "mini_chest_c"
	name = "small chest"

/obj/structure/platform/urban
	max_integrity = 120

/obj/structure/platform/urban/engineer
	icon_state = "engineer_platform"
	name = "raised metal edge"
	desc =  "A raised level of metal, often used to elevate areas above others, or construct bridges. You could probably climb it."

/obj/structure/prop/casammo
	name = "30mm ammo crate"
	desc = "A crate full of 30mm bullets, standard issue for Terragov fighters. Unfortunately, it is welded to the floor and it doesn't look like you can move it."
	icon = 'icons/obj/structures/prop/mainship.dmi'
	icon_state = "30mm_crate"
	density = TRUE
	anchored = TRUE
	allow_pass_flags = PASS_LOW_STRUCTURE|PASSABLE|PASS_WALKOVER
	coverage = 30
	max_integrity = 150

/obj/structure/prop/casammo/incendiary_minirocket
	name = "incendiary mini rocket stack"
	desc = "A pack of laser guided incendiary mini rockets. Unfortunately, it's reaaaaaally heavy, so you can't lift it with a powerloader."
	icon_state = "minirocket_inc"

/obj/structure/prop/mainship/mapping_computer/white
	icon_state = "mapping_comp_w"
	icon = 'icons/obj/structures/prop/mainship.dmi'

/obj/structure/prop/mainship/sensor_computer1/black
	icon_state = "blacksensor_comp_b1"
	icon = 'icons/obj/structures/prop/mainship.dmi'

/obj/structure/prop/mainship/sensor_computer1/white
	icon_state = "sensor_comp_w"
	icon = 'icons/obj/structures/prop/mainship.dmi'

/obj/structure/prop/mainship/sensor_computer2/black
	icon_state = "blacksensor_comp_b2"
	icon = 'icons/obj/structures/prop/mainship.dmi'

/obj/structure/prop/mainship/sensor_computer3/black
	icon_state = "blacksensor_comp_b3"
	icon = 'icons/obj/structures/prop/mainship.dmi'

/obj/structure/prop/mainship/vat
	name = "Stasis Vat"
	desc = "A large vat used to store humans."
	icon = 'icons/obj/machines/cryogenics2.dmi'
	icon_state = "cell_off"
	hit_sound = 'sound/effects/Glasshit.ogg'
	max_integrity = 120
	resistance_flags = XENO_DAMAGEABLE
	layer = ABOVE_MOB_LAYER

/obj/structure/prop/mainship/vat/broken
	desc = "A large vat used to store humans. This one doesnt seem functional..."
	icon_state = "cell_broken"

/obj/structure/prop/mainship/vat/broken/bloody
	icon_state = "cell_bloody"

/obj/structure/prop/urban
	name = "GENERIC URBAN PROP NAME"

/obj/structure/prop/urban/containersextended
	name = "cargo container"
	desc = "a cargo container."
	icon = 'icons/obj/structures/prop/urban/containersextended.dmi'
	icon_state = "blackwyleft"
	bound_width = 32
	bound_height = 32
	density = TRUE
	max_integrity = 200
	opacity = TRUE
	anchored = TRUE
	layer = 5

/obj/structure/prop/urban/containersextended/blackwyleft
	name = "\improper Nanotrasen cargo container"
	icon_state = "blackwyleft"

/obj/structure/prop/urban/containersextended/blackwyright
	name = "\improper Nanotrasen cargo container"
	icon_state = "blackwyright"

/obj/structure/prop/urban/containersextended/blueleft
	name = "cargo container"
	icon_state = "blueleft"

/obj/structure/prop/urban/containersextended/blueright
	name = "cargo container"
	icon_state = "blueright"

/obj/structure/prop/urban/containersextended/bluewywingsleft
	name = "cargo container"
	icon_state = "bluewywingsleft"

/obj/structure/prop/urban/containersextended/bluewywingsright
	name = "cargo container"
	icon_state = "bluewywingsright"

/obj/structure/prop/urban/containersextended/greenwywingsleft
	name = "cargo container"
	icon_state = "greenwywingsleft"

/obj/structure/prop/urban/containersextended/greenwywingsright
	name = "cargo container"
	icon_state = "greenwywingsright"

/obj/structure/prop/urban/containersextended/whitewyleft
	name = "\improper Nanotrasen cargo container"
	icon_state = "whitewyleft"

/obj/structure/prop/urban/containersextended/whitewyright
	name = "\improper Nanotrasen cargo container"
	icon_state = "whitewyright"

/obj/structure/prop/urban/engineer
	icon = 'icons/obj/structures/prop/urban/engineerjockey.dmi'

/obj/structure/prop/urban/engineer/engineerpillar
	icon = 'icons/obj/structures/prop/urban/urbanengineerpillarangled.dmi'
	icon_state = "engineerpillar_SW1fade"
	bound_height = 64
	bound_width = 128
	layer = ABOVE_MOB_LAYER

/obj/structure/prop/urban/engineer/engineerpillar/northwestbottom
	name = "strange pillar"
	icon_state = "engineerpillar_NW2"

/obj/structure/prop/urban/engineer/engineerpillar/northwesttop
	name = "strange pillar"
	icon_state = "engineerpillar_NW1"

/obj/structure/prop/urban/engineer/engineerpillar/southwestbottom
	name = "strange pillar"
	icon_state = "engineerpillar_SW2"

/obj/structure/prop/urban/engineer/engineerpillar/southwesttop
	name = "strange pillar"
	icon_state = "engineerpillar_SW1"

/obj/structure/prop/urban/engineer/giantconsole
	name = "Giant Alien Console"
	desc = "A Giant Alien console of some kind, unlike anything you've ever seen before. Who knows the purpose of this strange technology..."
	icon = 'icons/obj/structures/prop/urban/64x64_urbanrandomprops.dmi'
	icon_state = "engineerconsole"
	bound_height = 32
	bound_width = 32
	density = TRUE

/obj/structure/prop/urban/misc
	icon = 'icons/obj/structures/prop/urban/urbanrandomprops.dmi'
	icon_state = "roadbarrier"

/obj/structure/prop/urban/misc/buildinggreeblies
	name = "machinery"
	desc = "A strange piece of machinery attached to a wall..."
	icon = 'icons/obj/structures/prop/urban/64x64_urbanrandomprops.dmi'
	icon_state = "buildingventbig1"
	bound_width = 64 //todo: some of these are visually way off, leading to weird boundaries for dense versions
	bound_height = 32
	density = FALSE
	max_integrity = 200
	anchored = TRUE
	layer = HIGH_OBJ_LAYER
	coverage = 50

/obj/structure/prop/urban/misc/buildinggreeblies/dense
	density = TRUE

/obj/structure/prop/urban/misc/buildinggreeblies/greeble1
	icon_state = "buildingventbig2"

/obj/structure/prop/urban/misc/buildinggreeblies/greeble1/dense
	density = TRUE

/obj/structure/prop/urban/misc/buildinggreeblies/greeble10
	icon_state = "buildingventbig11"
	bound_width = 32
	bound_height = 64

/obj/structure/prop/urban/misc/buildinggreeblies/greeble10/dense
	density = TRUE

/obj/structure/prop/urban/misc/buildinggreeblies/greeble2
	icon_state = "buildingventbig3"

/obj/structure/prop/urban/misc/buildinggreeblies/greeble2/dense
	density = TRUE

/obj/structure/prop/urban/misc/buildinggreeblies/greeble3
	icon_state = "buildingventbig4"

/obj/structure/prop/urban/misc/coffeestuff/coffeemachine1
	name = "coffee machine"
	desc = "A coffee machine."
	icon_state = "coffee"

/obj/structure/prop/urban/misc/commandosuitemptyprop
	name = "\improper Nanotrasen 'Ape-Suit' Showcase"
	desc = "A display model of the Nanotrasen 'Apesuit', shame it's only a model..."
	icon_state = "dogcatchersuitempty1"

/obj/structure/prop/urban/misc/machinery/screens
	name = "monitor"
	desc = "A screen, useful for broadcasting events. It looks like it's seen better days."
	resistance_flags = XENO_DAMAGEABLE
	max_integrity = 50

/obj/structure/prop/urban/misc/machinery/screens/redalert
	icon_state = "redalert"

/obj/structure/prop/urban/misc/road
	name = "road barrier"
	desc = "A plastic barrier for blocking entry."

/obj/structure/prop/urban/misc/road/roadbarrierbluelong
	icon_state = "roadbarrier5"

/obj/structure/prop/urban/misc/trash/blue
	name = "trash bin"
	desc = "A Nanotrasen trash bin used for disposing your unwanted items, or you can just throw your shit on the ground like every other asshole."
	icon_state = "trashblue"

/obj/structure/prop/urban/supermart
	name = "long rack"
	icon_state = "longrack1"
	desc = "A long shelf filled with various foodstuffs"
	icon = 'icons/obj/structures/prop/urban/supermart.dmi'
	density = TRUE

/obj/structure/prop/urban/supermart/rack/longrack2
	name = "shelf"
	desc = "A long shelf filled with various foodstuffs"
	icon_state = "longrack2"

/obj/structure/prop/urban/supermart/rack/longrack3
	name = "shelf"
	desc = "A long shelf filled with various foodstuffs"
	icon_state = "longrack3"

/obj/structure/prop/urban/supermart/rack/longrack4
	name = "shelf"
	desc = "A long shelf filled with various foodstuffs"
	icon_state = "longrack4"

/obj/structure/prop/urban/supermart/rack/longrack5
	name = "shelf"
	desc = "A long shelf filled with various foodstuffs"
	icon_state = "longrack5"

/obj/structure/prop/urban/supermart/rack/longrack6
	name = "shelf"
	desc = "A long shelf filled with various foodstuffs"
	icon_state = "longrack6"

/obj/structure/prop/urban/supermart/rack/longrack7
	name = "shelf"
	desc = "A long shelf filled with various foodstuffs"
	icon_state = "longrack7"

/obj/structure/prop/urban/supermart/rack/longrackempty
	name = "shelf"
	desc = "A long empty shelf."
	icon_state = "longrackempty"

/obj/structure/prop/urban/vehicles
	icon = 'icons/obj/structures/prop/urban/vehiclesexpanded.dmi'
	icon_state = "SUV"
	max_integrity = 100
	resistance_flags = XENO_DAMAGEABLE
	density = TRUE
	///used to determine the probability that a car will detonate upon being destroyed
	var/explosion_probability = 1

/obj/structure/prop/urban/vehicles/large
	icon = 'icons/obj/structures/prop/urban/128x32_vehiclesexpanded.dmi'
	layer = ABOVE_MOB_LAYER

/obj/structure/prop/urban/vehicles/large/truck
	name = "truck"
	icon_state = "zentruck1"
	desc = "Seems to be broken down."
	icon = 'icons/obj/structures/prop/urban/vehiclesexpanded.dmi'
	bound_height = 32
	bound_width = 64
	max_integrity = 120

/obj/structure/prop/urban/xenobiology
	icon = 'icons/obj/structures/prop/urban/urbanxenocryogenics.dmi'
	icon_state = "xenocellemptyon"
	layer = ABOVE_MOB_LAYER

/obj/structure/prop/urban/xenobiology/small/cracked2
	name = "specimen containment cell"
	desc = "Looks like something broke it...from the inside."
	icon_state = "xenocellcrackedempty2"
	density = TRUE

/obj/structure/prop/urban/xenobiology/small/offempty
	name = "specimen containment cell"
	desc = "It's turned off and empty."
	icon_state = "xenocellemptyoff"
	density = TRUE

/obj/structure/reagent_dispensers/fueltank/spacefuel
	name = "spacecraft fuel-mix tank"
	desc = "A fuel tank mix with fuel designed for various spacecraft, very combustible.";
	icon = 'icons/obj/structures/prop/urban/urbanrandomprops.dmi';

/obj/structure/sign/double/barsign
	icon = 'icons/obj/structures/barsigns.dmi'
	icon_state = "off"

/obj/structure/sign/double/barsign/carp
	name = "The Drunk Carp"
	desc = "The Drunk Carp, Bar and Grill"
	icon_state = "thedrunkcarp"

/obj/structure/table/urban/shiny_black
	name = "shiny black metal table"
	desc = "A shiny black metallic surface resting on four legs, looks like it belongs in a boardroom. Useful to put stuff on. Can be flipped in emergencies to act as cover."
	icon = 'icons/obj/smooth_objects/urban_table_black.dmi'
	icon_state = "urban_table_black-0"
	base_icon_state = "urban_table_black"
	parts = /obj/item/frame/table

/obj/structure/table/urban/shiny_brown
	name = "shiny brown metal table"
	desc = "A shiny brown metallic surface resting on four legs, looks like it belongs in a boardroom. Useful to put stuff on. Can be flipped in emergencies to act as cover."
	icon = 'icons/obj/smooth_objects/urban_table_brown.dmi'
	icon_state = "urban_table_brown-0"
	base_icon_state = "urban_table_brown"
	parts = /obj/item/frame/table

/turf/closed/mineral/smooth/black_stone
	icon = 'icons/turf/walls/black_stone_walls.dmi'
	icon_state = "black_stone_walls-0"
	walltype = "lava_wall"
	base_icon_state = "black_stone_walls"

/turf/closed/mineral/smooth/engineerwall
	name = "strange metal wall"
	desc = "Nigh indestructible walls that make up the hull of an unknown ancient ship."
	icon = 'icons/turf/walls/engineer_walls_turf.dmi'
	icon_state = "engineer_walls_turf-255"
	walltype = "wall"
	base_icon_state = "engineer_walls_turf"

/turf/closed/shuttle/dropship4
	name = "\improper Normandy"
	icon = 'icons/turf/dropship4.dmi'
	icon_state = "1"

/turf/closed/shuttle/dropship4/damagedconsoleone
	icon_state = "damaged_console1"

/turf/closed/shuttle/dropship4/damagedconsolethree
	icon_state = "damaged_console3"

/turf/closed/shuttle/dropship4/damagedconsoletwo
	icon_state = "damaged_console2"

/turf/closed/wall/r_wall/engineership
	name = "strange metal wall"
	desc = "Nigh indestructible walls that make up the hull of an unknown ancient ship."
	icon = 'icons/turf/walls/engineer_walls.dmi'
	icon_state = "engineer_walls-0"
	walltype = "wall"
	base_icon_state = "engineer_walls"

/turf/open/engineership
	name = "floor"
	desc = "A strange metal floor, unlike any metal you've seen before."
	icon = 'icons/turf/engineership.dmi'
	icon_state = "hybrisa"
	baseturfs = /turf/open/urban/street/asphalt

/turf/open/engineership/engineer_floor1
	icon_state = "engineer_metalfloor_3"

/turf/open/engineership/engineer_floor10
	icon_state = "engineer_floor_corner1"

/turf/open/engineership/engineer_floor11
	icon_state = "engineer_floor_corner2"

/turf/open/engineership/engineer_floor12
	icon_state = "engineerwallfloor1"

/turf/open/engineership/engineer_floor2
	icon_state = "engineer_floor_4"

/turf/open/engineership/engineer_floor3
	icon_state = "engineer_metalfloor_2"

/turf/open/engineership/engineer_floor4
	icon_state = "engineer_metalfloor_1"

/turf/open/engineership/engineer_floor5
	icon_state = "engineerlight"

/turf/open/engineership/engineer_floor7
	icon_state = "engineer_floor_1"

/turf/open/engineership/engineer_floor8
	icon_state = "engineer_floor_5"

/turf/open/engineership/engineer_floor9
	icon_state = "engineer_metalfloor_4"

/turf/open/engineership/pillars
	name = "strange metal pillar"
	desc = "A strange metal pillar, unlike any metal you've seen before."
	icon_state = "eng_pillar1"

/turf/open/engineership/ship_hull
	name = "strange metal wall"
	desc = "Nigh indestructible walls that make up the hull of an unknown ancient ship."
	icon = 'icons/turf/engineership.dmi'
	icon_state = "engineerwallfloor1"
	baseturfs = /turf/open/urban/street/asphalt

/turf/open/floor/floorthree
	icon_state = "floor3"

/turf/open/floor/mainship/hexagon
	icon_state = "hexagon"

/turf/open/floor/mainship/ntlogo
	icon_state = "nt1"

/turf/open/floor/mainship/ntlogo/nt2
	icon_state = "nt2"

/turf/open/floor/mainship/ntlogo/nt3
	icon_state = "nt3"

/turf/open/floor/marked
	icon_state = "marked"

/turf/open/floor/multi_tiles
	icon_state = "multi_tiles"

/turf/open/floor/redtwo
	icon_state = "red2"

/turf/open/floor/spiralplate
	icon_state = "spiralplate"

/turf/open/floor/spiralwoodalt
	icon_state = "spiralwoodalt"

/turf/open/floor/tcomms
	icon_state = "tcomms"

/turf/open/floor/urban/tile
	name = "floor"
	icon = 'icons/turf/floors.dmi'
	icon_state = "supermartfloor1"

/turf/open/floor/urban/tile/tilebeige
	icon_state = "tilebeige"

/turf/open/floor/urban/tile/tileblack
	icon_state = "tileblack2"

/turf/open/urban/street
	name = "floor"
	icon = 'icons/turf/floors.dmi'
	icon_state = "cement1"
	baseturfs = /turf/open/urban/street/asphalt

/turf/open/urban/street/asphalt
	icon_state = "asphalt_old"
	minimap_color = MINIMAP_DIRT

MAPPING_DIRECTIONAL_HELPERS(/obj/structure/stairs/multiz/seamless, 0)
