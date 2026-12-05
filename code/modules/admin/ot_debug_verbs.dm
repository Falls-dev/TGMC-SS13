//TEMPORARY DEBUG: spawns a pile of ready-made M15 custom grenades with varied chemistry for testing the OT port. Remove when done.
/proc/ot_debug_grenade(turf/where, label, list/containers_data, timer = 5)
	var/obj/item/explosive/grenade/custom/large/grenade = new(where)
	grenade.name = "DEBUG M15: [label]"
	grenade.assembly_stage = ASSEMBLY_LOCKED
	grenade.has_blast_wave_dampener = FALSE
	for(var/list/reagent_amounts in containers_data)
		var/obj/item/reagent_containers/glass/beaker/beaker = new(grenade)
		beaker.reagents.maximum_volume = max(beaker.reagents.maximum_volume, 120)
		grenade.add_container(beaker, reagent_amounts)
	grenade.make_detonator(timer)
	grenade.update_icon()
	return grenade

ADMIN_VERB(spawn_ot_debug_grenades, R_DEBUG, "OT Debug Grenades", "TEMPORARY: spawns many M15 custom grenades with different chemistry under you.", ADMIN_CATEGORY_DEBUG)
	var/mob/M = user.mob
	if(!M)
		return
	var/turf/T = get_turf(M)
	if(!T)
		return

	var/list/recipes = list(
		"cyclonite+iron" = list(list(/datum/reagent/cyclonite = 60, /datum/reagent/iron = 30)),
		"octogen+iron" = list(list(/datum/reagent/octogen = 60, /datum/reagent/iron = 30)),
		"ANFO" = list(list(/datum/reagent/anfo = 80)),
		"nitroglycerin" = list(list(/datum/reagent/nitroglycerin = 60)),
		"cyclonite+ANFO mix" = list(list(/datum/reagent/cyclonite = 40, /datum/reagent/iron = 20), list(/datum/reagent/anfo = 40)),
		"MAXCAP cyclonite 60 + ANFO 120" = list(list(/datum/reagent/cyclonite = 60), list(/datum/reagent/anfo = 120)),
		"hexamine+fuel" = list(list(/datum/reagent/hexamine = 40, /datum/reagent/fuel = 40)),
		"paraformaldehyde" = list(list(/datum/reagent/paraformaldehyde = 60)),
		"formaldehyde+fuel" = list(list(/datum/reagent/formaldehyde = 40, /datum/reagent/fuel = 40)),
		"ammonium nitrate+fuel" = list(list(/datum/reagent/ammonium_nitrate = 60, /datum/reagent/fuel = 40)),
		"fuel (incendiary)" = list(list(/datum/reagent/fuel = 80)),
		"ethanol (flame colour)" = list(list(/datum/reagent/consumable/ethanol = 80)),
		"copper+fuel (green)" = list(list(/datum/reagent/copper = 30, /datum/reagent/fuel = 50)),
		"lithium+fuel (red)" = list(list(/datum/reagent/lithium = 30, /datum/reagent/fuel = 50)),
		"phosphorus+fuel" = list(list(/datum/reagent/phosphorus = 30, /datum/reagent/fuel = 50)),
		"sodium chloride+fuel" = list(list(/datum/reagent/consumable/sodiumchloride = 30, /datum/reagent/fuel = 50)),
		"oxidizing agent+fuel" = list(list(/datum/reagent/oxidizing_agent = 40, /datum/reagent/fuel = 40)),
		"methane / oxygen (separate)" = list(list(/datum/reagent/methane = 60), list(/datum/reagent/oxygen = 60)),
		"hydrogen / oxygen (separate)" = list(list(/datum/reagent/hydrogen = 60), list(/datum/reagent/oxygen = 30)),
		"thermite (alu+iron+oxygen)" = list(list(/datum/reagent/aluminum = 30, /datum/reagent/iron = 30), list(/datum/reagent/oxygen = 30)),
		"napalm (alu / phoron+acid)" = list(list(/datum/reagent/aluminum = 30), list(/datum/reagent/toxin/phoron = 30, /datum/reagent/toxin/acid = 30)),
		"ClF3 (fluorine / chlorine)" = list(list(/datum/reagent/fluorine = 60), list(/datum/reagent/chlorine = 20)),
		"napalm + oxidizer" = list(list(/datum/reagent/napalm = 60, /datum/reagent/oxidizing_agent = 30)),
		"cyclonite+fuel (blast+fire)" = list(list(/datum/reagent/cyclonite = 50, /datum/reagent/iron = 20), list(/datum/reagent/fuel = 50)),
	)
	var/count = 0
	for(var/label in recipes)
		ot_debug_grenade(T, label, recipes[label])
		count++

	//bucket as a container: M15 accepts any glass container
	var/obj/item/explosive/grenade/custom/large/bucket_grenade = new(T)
	bucket_grenade.name = "DEBUG M15: bucket of fuel"
	bucket_grenade.assembly_stage = ASSEMBLY_LOCKED
	var/obj/item/reagent_containers/glass/bucket/bucket = new(bucket_grenade)
	bucket_grenade.add_container(bucket, list(/datum/reagent/fuel = 120))
	bucket_grenade.make_detonator(5)
	bucket_grenade.update_icon()
	count++

	log_admin("[key_name(user)] spawned [count] OT debug grenades.")
	message_admins("[ADMIN_TPMONTY(M)] spawned [count] OT debug grenades.")
