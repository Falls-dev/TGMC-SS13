/// Cars: bought from the quartermaster, one purchase is good for one landing.
#define RAID_CAR_PRICE 1500
#define RAID_CAR_AMMO_PRICE 60
/// Cars of one crew on the ground at the same time.
#define RAID_CAR_LIMIT 2

/datum/extraction_account
	/// Whether a paid car waits for the next landing.
	var/car = FALSE

/obj/vehicle/sealed/armored/multitile/warthog
	/// Faction of the raiders who brought it.
	var/raid_crew

/datum/game_mode/extraction/proc/buy_car(datum/extraction_account/account)
	if(account.car || account.credits < RAID_CAR_PRICE || account.reputation < tier_rep[3])
		return FALSE
	account.credits -= RAID_CAR_PRICE
	account.car = TRUE
	account.save_account()
	return TRUE

/datum/game_mode/extraction/proc/buy_car_ammo(mob/living/user, datum/extraction_account/account)
	if(user.get_active_held_item() || account.credits < RAID_CAR_AMMO_PRICE || account.reputation < tier_rep[3])
		return FALSE
	account.credits -= RAID_CAR_AMMO_PRICE
	account.save_account()
	user.put_in_hands(new /obj/item/ammo_magazine/tank/secondary_cupola(get_turf(user)))
	return TRUE

/datum/game_mode/extraction/proc/car_data(datum/extraction_account/account)
	return list("owned" = account.car, "price" = RAID_CAR_PRICE, "ammo" = RAID_CAR_AMMO_PRICE, "rep" = tier_rep[3], "limit" = RAID_CAR_LIMIT)

/// Account of the first teammate with a paid car.
/datum/game_mode/extraction/proc/car_owner(list/team)
	for(var/mob/raider AS in team)
		var/datum/extraction_account/account = get_account(raider.ckey)
		if(account.car)
			return account

/// Whether a crew may bring one more car. Removes a deserted one to make room.
/datum/game_mode/extraction/proc/car_allowed(faction)
	var/list/cars = list()
	for(var/obj/vehicle/sealed/armored/multitile/warthog/car in GLOB.tank_list)
		if(car.raid_crew == faction)
			cars += car
	if(length(cars) < RAID_CAR_LIMIT)
		return TRUE
	for(var/obj/vehicle/sealed/armored/multitile/warthog/car AS in cars)
		if(!car.occupant_amount() && is_quiet(car, 12))
			qdel(car)
			return TRUE
	return FALSE

/// Whether a car with its top left corner on this turf has room.
/datum/game_mode/extraction/proc/car_fits(turf/site)
	var/turf/corner = site && get_step(site, SOUTHEAST)
	if(!corner)
		return FALSE
	for(var/turf/spot AS in block(site, corner))
		if(!istype(spot, /turf/open/floor) || is_blocked_turf(spot))
			return FALSE
	return TRUE

/// Direction in which a car can drive off from this turf, null if there is no room for it.
/datum/game_mode/extraction/proc/car_direction(turf/site)
	if(!car_fits(site))
		return
	for(var/direction in shuffle(GLOB.cardinals))
		if(car_fits(get_step(site, direction)))
			return direction

/datum/game_mode/extraction/proc/spawn_car(turf/site, direction, faction)
	var/obj/vehicle/sealed/armored/multitile/warthog/car = new(site)
	car.raid_crew = faction
	car.setDir(direction)
	car.swivel_turret(null, direction)
	var/obj/item/armored_weapon/gun = car.primary_weapon
	for(var/i in 1 to gun.maximum_magazines)
		gun.ammo_magazine += new gun.ammo.type(gun)
	return car

#undef RAID_CAR_PRICE
#undef RAID_CAR_AMMO_PRICE
#undef RAID_CAR_LIMIT
