/datum/weather/snow_storm
	name = "snow storm"
	desc = "Harsh snowstorms roam the topside of this arctic planet, burying any area unfortunate enough to be in its path."
	probability = 90

	telegraph_message = span_warning("Drifting particles of snow begin to dust the surrounding area..")
	telegraph_duration = 300
	telegraph_overlay = "light_snow"

	weather_message = span_warning("<i>Harsh winds pick up as dense snow begins to fall from the sky!</i>")
	weather_overlay = "snow_storm"
	weather_duration_lower = 600
	weather_duration_upper = 1500

	end_duration = 100
	end_message = span_danger("The snowfall begins to slow.")

	area_type = /area
	protected_areas = list(/area/space)
	protect_indoors = TRUE
	target_trait = ZTRAIT_SNOWSTORM
	aesthetic = TRUE

	barometer_predictable = TRUE

/datum/weather/snow_storm/can_affect_area(area/target_area)
	return ..() && (target_area.ceiling == CEILING_NONE || target_area.ceiling == CEILING_OBSTRUCTED)

/datum/weather/snow_storm/arena
	name = "arena snowfall"
	area_type = /area/deathmatch/outdoors
	probability = 0
	barometer_predictable = FALSE
	telegraph_message = null
	weather_message = null
	end_message = null
