//Chemical properties that drive chemical explosions and fires.
//Ported from CM-SS13 code/modules/reagents/chemistry_properties (chem_property.dm, prop_positive.dm fire/explosive, prop_neutral.dm viscous).
//Only the properties that influence handle_volatiles() are ported here; medical/toxin properties are not.
//Reagents list them as `properties = list(PROPERTY_X = level)`, as in CM.

/datum/chem_property
	var/name
	var/datum/reagent/holder
	/// used to calculate potency
	var/level = 1

/datum/chem_property/Destroy()
	holder = null
	return ..()

/// Resets the reagent vars this property touches
/datum/chem_property/proc/reset_reagent()
	return

/// Changes the reagent vars, run once for every property when the reagent is created
/datum/chem_property/proc/update_reagent()
	return

/// Late update the reagent the property is in. "late" means the reagent is already ready.
/datum/chem_property/proc/post_update_reagent()
	return

/datum/chem_property/fire
	var/intensitymod_per_level = 0
	var/radiusmod_per_level = 0
	var/durationmod_per_level = 0

	var/intensity_per_level = 0
	var/range_per_level = 0
	var/duration_per_level = 0

/datum/chem_property/fire/reset_reagent()
	holder.chemfiresupp = initial(holder.chemfiresupp)
	holder.radiusmod = initial(holder.radiusmod)
	holder.durationmod = initial(holder.durationmod)
	holder.intensitymod = initial(holder.intensitymod)

	holder.rangefire = initial(holder.rangefire)
	holder.durationfire = initial(holder.durationfire)
	holder.intensityfire = initial(holder.intensityfire)
	return ..()

/datum/chem_property/fire/update_reagent()
	holder.chemfiresupp = TRUE

	holder.radiusmod += radiusmod_per_level * level
	holder.durationmod += durationmod_per_level * level
	holder.intensitymod += intensitymod_per_level * level

	holder.rangefire += range_per_level * level
	holder.durationfire += duration_per_level * level
	holder.intensityfire += intensity_per_level * level
	return ..()

/datum/chem_property/fire/post_update_reagent()
	holder.rangefire = max(holder.rangefire, 1)
	holder.durationfire = max(holder.durationfire, 1)
	holder.intensityfire = max(holder.intensityfire, 1)
	return ..()

/datum/chem_property/fire/fueling
	name = PROPERTY_FUELING
	intensity_per_level = -3
	duration_per_level = 7

	intensitymod_per_level = -0.1
	durationmod_per_level = 0.2
	radiusmod_per_level = 0.01

/datum/chem_property/fire/oxidizing
	name = PROPERTY_OXIDIZING
	intensity_per_level = 7
	duration_per_level = -4

	intensitymod_per_level = 0.2
	durationmod_per_level = -0.1
	radiusmod_per_level = -0.01

/datum/chem_property/fire/flowing
	name = PROPERTY_FLOWING
	range_per_level = 2

	intensitymod_per_level = -0.05
	radiusmod_per_level = 0.05
	durationmod_per_level = -0.05

/datum/chem_property/viscous
	name = PROPERTY_VISCOUS

/datum/chem_property/viscous/reset_reagent()
	holder.chemfiresupp = initial(holder.chemfiresupp)
	holder.radiusmod = initial(holder.radiusmod)
	return ..()

/datum/chem_property/viscous/update_reagent()
	holder.chemfiresupp = TRUE
	holder.radiusmod -= 0.025 * level
	return ..()

/datum/chem_property/explosive
	name = PROPERTY_EXPLOSIVE

/datum/chem_property/explosive/reset_reagent()
	holder.explosive = initial(holder.explosive)
	holder.power = initial(holder.power)
	holder.falloff_modifier = initial(holder.falloff_modifier)
	return ..()

/datum/chem_property/explosive/update_reagent()
	holder.explosive = TRUE
	holder.power += level
	holder.falloff_modifier += -3 / max(level, 1)
	return ..()

/datum/reagent
	/// property name = level, turned into datums when the reagent is created
	var/list/properties
	/// For chemical fire from flamethrowers
	var/intensityfire = 0
	var/durationfire = 0
	/// Set to -1 for an infinite range
	var/rangefire = 0
	var/list/datum/chem_property/property_datums

/datum/reagent/proc/apply_ordnance_properties()
	if(!length(properties))
		return
	var/static/list/property_types
	if(!property_types)
		property_types = list()
		for(var/property_path in subtypesof(/datum/chem_property))
			var/datum/chem_property/sample = new property_path
			if(sample.name)
				property_types[sample.name] = property_path
			qdel(sample)
	property_datums = list()
	for(var/property_name in properties)
		var/property_path = property_types[property_name]
		if(!property_path)
			continue
		var/datum/chem_property/new_property = new property_path
		new_property.holder = src
		new_property.level = properties[property_name]
		property_datums += new_property
	for(var/datum/chem_property/property as anything in property_datums)
		property.update_reagent()
	for(var/datum/chem_property/property as anything in property_datums)
		property.post_update_reagent()
