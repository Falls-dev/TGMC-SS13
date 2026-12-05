//Explosive reagents ported from CM-SS13 (chemistry_reagents/other.dm); values are the CM ones.

/datum/reagent/anfo
	name = "Ammonium nitrate fuel oil"
	description = "Ammonium nitrate fuel oil (ANFO) is a low cost bulk explosive commonly used for mining and construction operations."
	color = "#E0E0E0"
	explosive = TRUE
	power = 1
	falloff_modifier = -0.6

/datum/reagent/cyclonite
	name = "Cyclonite"
	description = "Cyclonite is a low sensitivity highly explosive compound, commonly known as RDX. It is considered as one of the most energetic military high explosives. It is also sometimes used as a rat poison by civilians."
	reagent_state = SOLID
	color = "#E3E0BA"
	explosive = TRUE
	power = 1.5
	falloff_modifier = -0.4

/datum/reagent/cyclonite/on_mob_life(mob/living/L, metabolism)
	L.adjust_tox_loss(1)
	return ..()

/datum/reagent/octogen
	name = "Octogen"
	description = "Octogen, also known as HMX or Her Majesty's Explosive, is a powerful and relatively insensitive explosive. It is one of the most potent chemical explosives available, exceeding that of cyclonite (RDX)."
	reagent_state = SOLID
	color = "#F5F5F5"
	explosive = TRUE
	power = 2
	falloff_modifier = -0.2
	chemfiresupp = TRUE
	properties = list(PROPERTY_OXIDIZING = 2)

/datum/reagent/ammonium_nitrate
	burncolor = "#ff9900"
	name = "Ammonium Nitrate"
	description = "A white crystalline compound that is used in agriculture as a high-nitrogen fertilizer. On its own, ammonium nitrate is not explosive, but rapidly becomes so when mixed with fuel oil."
	reagent_state = SOLID
	color = "#E5E5E5"
	explosive = TRUE
	power = 0.4
	falloff_modifier = 1.5
	chemfiresupp = TRUE
	durationmod = -0.2
	intensitymod = 0.5

/datum/reagent/hexamine
	burncolor = "#ff9900"
	name = "Hexamine"
	description = "A crystalline compound that sees many uses varying from food additives, making plastics, treating urinary tract infections, as a smokeless heating element in military rations and as an ingredient in explosives."
	reagent_state = SOLID
	color = "#F0F0F0"
	chemfiresupp = TRUE
	durationmod = 0.5

/datum/reagent/formaldehyde
	name = "Formaldehyde"
	description = "Formaldehyde is a toxic organic gas that is mostly used in making resins, polymers and explosives. It is known to be a natural carcinogen."
	color = COLOR_GRAY
	reagent_state = GAS

/datum/reagent/paraformaldehyde
	name = "Paraformaldehyde"
	description = "A polymerized form of formaldehyde, that is slowly formed in a cold aqueous solution."
	color = "#E0E0E0"
	reagent_state = SOLID

//Reagents CM has for fires and thermite, written for this build from the CM definitions (the CM-only properties toxic/corrosive/igniting do not exist here)
/datum/reagent/thermite
	name = "Thermite"
	description = "Thermite is a pyrotechnic composition of powdered iron oxides that is an extremely volatile explosive. It is used in hand grenades, incendiary bombs, for welding and ore processing."
	reagent_state = SOLID
	color = "#673910"
	chemfiresupp = TRUE
	burncolor = "#ffb300"
	explosive = TRUE
	power = 0.5
	falloff_modifier = 1
	properties = list(PROPERTY_FUELING = 7, PROPERTY_OXIDIZING = 5, PROPERTY_VISCOUS = 4)

/datum/reagent/napalm
	name = "Napalm"
	description = "This will probably ignite before you get to read this."
	reagent_state = LIQUID
	color = "#ffb300"
	chemfiresupp = TRUE
	burncolor = "#D05006"
	properties = list(PROPERTY_OXIDIZING = 6, PROPERTY_FUELING = 7, PROPERTY_FLOWING = 1)

/datum/reagent/oxidizing_agent
	name = "Oxidizing Agent"
	description = "A synthesized, highly-refined oxidizing agent that is most likely extremely unhealthy for human consumption."
	reagent_state = GAS
	color = "#c4c4c4"
	chemfiresupp = TRUE
	properties = list(PROPERTY_OXIDIZING = 6)
	intensitymod = 1
	radiusmod = -0.12
	burncolor = "#a9ecff"
	burncolormod = 2

/datum/reagent/chlorinetrifluoride
	name = "Chlorine Trifluoride"
	description = "A highly reactive interhalogen compound capable of self ignition. A very strong oxidizer and is extremely reactive with most organic and inorganic materials."
	reagent_state = LIQUID
	color = COLOR_CYAN
	chemfiresupp = TRUE
	burncolor = "#ff9300"
	properties = list(PROPERTY_OXIDIZING = 9)
