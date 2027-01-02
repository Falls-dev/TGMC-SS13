/datum/unit_test/warthog/Run()
	var/turf/start = locate(run_loc_floor_bottom_left.x + 1, run_loc_floor_bottom_left.y + 2, run_loc_floor_bottom_left.z)
	var/obj/vehicle/sealed/armored/multitile/warthog/hog = allocate(/obj/vehicle/sealed/armored/multitile/warthog, start)
	var/mob/living/carbon/human/driver = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/gunner = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/passenger = allocate(/mob/living/carbon/human)
	for(var/mob/crew in list(driver, gunner, passenger))
		TEST_ASSERT(hog.mob_enter(crew, TRUE), "[crew] could not enter.")
	TEST_ASSERT(hog.is_driver(driver) && hog.is_equipment_controller(gunner), "Seats were not assigned in order.")
	TEST_ASSERT(!HAS_TRAIT(passenger, TRAIT_HANDS_BLOCKED), "The passenger must be able to use weapons.")

	hog.setDir(NORTH)
	hog.vehicle_move(driver, NORTH)
	TEST_ASSERT_EQUAL(hog.loc, get_step(start, NORTH), "The vehicle did not drive.")
	for(var/mob/crew in list(driver, gunner, passenger))
		TEST_ASSERT(crew.loc == hog.loc && crew.buckled == hog, "The crew was left behind.")

	var/obj/item/armored_weapon/gun = hog.primary_weapon
	var/rounds = gun.ammo.current_rounds
	gun.current_firer = gunner
	gun.set_target(get_step(get_step(hog, WEST), WEST) || get_step(hog, WEST))
	gun.fire()
	TEST_ASSERT_EQUAL(gun.ammo.current_rounds, rounds - 1, "The gun did not fire.")
	TEST_ASSERT(hog.turret_overlay.dir == WEST && gunner.dir == WEST, "The gun did not turn to the target.")
	gun.reset_fire()

	gun.current_firer = gunner
	gun.detach(hog.loc)
	TEST_ASSERT(!gun.current_firer && !hog.primary_weapon, "The gun was not taken off cleanly.")
	gun.attach(hog, TRUE)
	TEST_ASSERT_EQUAL(hog.primary_weapon, gun, "The gun was not put back.")

	hog.mob_exit(passenger, TRUE)
	TEST_ASSERT(!passenger.buckled && !passenger.pixel_z && passenger.loc != hog.loc, "The passenger did not leave.")
	gunner.forceMove(run_loc_floor_top_right)
	TEST_ASSERT(!gunner.buckled && !hog.is_occupant(gunner), "A teleported gunner must leave the seat.")
	driver.death()
	TEST_ASSERT(!driver.buckled && !hog.occupant_amount(), "The dead must fall out.")
