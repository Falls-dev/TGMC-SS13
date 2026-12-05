//Recipes of the explosive chemistry, ported from CM-SS13 code/modules/reagents/chemistry_reactions/other.dm (same ratios and result amounts).

/// Like the CM explosive reactions: creating more than sensitivity_threshold units sets the holder off
/datum/chemical_reaction/ordnance_explosive
	var/sensitivity_threshold = 0

/datum/chemical_reaction/ordnance_explosive/on_reaction(datum/reagents/holder, created_volume)
	. = ..()
	if(created_volume > sensitivity_threshold)
		holder.trigger_volatiles = TRUE
		addtimer(CALLBACK(holder, TYPE_PROC_REF(/datum/reagents, handle_volatiles)), 0.1 SECONDS)

/datum/chemical_reaction/ammonium_nitrate
	name = "Ammonium Nitrate"
	required_reagents = list(/datum/reagent/ammonia = 1, /datum/reagent/toxin/acid/polyacid = 1)
	results = list(/datum/reagent/ammonium_nitrate = 2)

/datum/chemical_reaction/ordnance_explosive/anfo
	name = "ANFO"
	required_reagents = list(/datum/reagent/ammonium_nitrate = 2, /datum/reagent/fuel = 1)
	results = list(/datum/reagent/anfo = 2)
	sensitivity_threshold = 60.001

/datum/chemical_reaction/ordnance_explosive/nitroglycerin
	name = "Nitroglycerin"
	required_reagents = list(/datum/reagent/glycerol = 1, /datum/reagent/toxin/acid/polyacid = 1, /datum/reagent/toxin/acid = 1)
	results = list(/datum/reagent/nitroglycerin = 2)
	sensitivity_threshold = 5.001

/datum/chemical_reaction/methane
	name = "Methane"
	required_reagents = list(/datum/reagent/hydrogen = 4, /datum/reagent/carbon = 1)
	results = list(/datum/reagent/methane = 1)

/datum/chemical_reaction/formaldehyde
	name = "Formaldehyde"
	required_reagents = list(/datum/reagent/methane = 1, /datum/reagent/oxygen = 1, /datum/reagent/toxin/phoron = 1)
	required_catalysts = list(/datum/reagent/silver = 5)
	smoking = TRUE
	results = list(/datum/reagent/formaldehyde = 3)

/datum/chemical_reaction/paraformaldehyde
	name = "Paraformaldehyde"
	required_reagents = list(/datum/reagent/formaldehyde = 1, /datum/reagent/consumable/frostoil = 1)
	results = list(/datum/reagent/paraformaldehyde = 1)

/datum/chemical_reaction/hexamine
	name = "Hexamine"
	required_reagents = list(/datum/reagent/ammonia = 2, /datum/reagent/formaldehyde = 3)
	results = list(/datum/reagent/hexamine = 3)

/datum/chemical_reaction/cyclonite
	name = "Cyclonite"
	required_reagents = list(/datum/reagent/hexamine = 1, /datum/reagent/toxin/acid/polyacid = 1)
	results = list(/datum/reagent/cyclonite = 1)

/datum/chemical_reaction/octogen
	name = "Octogen"
	required_reagents = list(/datum/reagent/hexamine = 1, /datum/reagent/toxin/acid/polyacid = 1, /datum/reagent/paraformaldehyde = 1, /datum/reagent/ammonium_nitrate = 1)
	results = list(/datum/reagent/octogen = 2)

/datum/chemical_reaction/thermite
	name = "Thermite"
	required_reagents = list(/datum/reagent/aluminum = 1, /datum/reagent/iron = 1, /datum/reagent/oxygen = 1)
	results = list(/datum/reagent/thermite = 3)

/// CM chemfire: napalm is a real reagent now and the new mixture burns when triggered; replaces the old instant TGMC napalm reaction
/datum/chemical_reaction/ordnance_explosive/napalm
	name = "Napalm"
	required_reagents = list(/datum/reagent/aluminum = 1, /datum/reagent/toxin/phoron = 1, /datum/reagent/toxin/acid = 1)
	results = list(/datum/reagent/napalm = 1)

/datum/chemical_reaction/ordnance_explosive/chlorinetrifluoride
	name = "Chlorine Trifluoride"
	required_reagents = list(/datum/reagent/fluorine = 3, /datum/reagent/chlorine = 1)
	results = list(/datum/reagent/chlorinetrifluoride = 3)
