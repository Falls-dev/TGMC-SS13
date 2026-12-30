/// Exercise both directions on the multiz_debug ship's mapped elevator.
/datum/unit_test/elevator_rider
	var/floor_changes = 0
	var/datum/hud/rider_hud
	var/datum/hud/ghost_hud

/datum/unit_test/elevator_rider/Destroy()
	// Plane masters clear fullscreen effects on the rider during teardown.
	QDEL_NULL(rider_hud)
	QDEL_NULL(ghost_hud)
	return ..()

/datum/unit_test/elevator_rider/proc/count_floor_change()
	SIGNAL_HANDLER
	floor_changes++

/datum/unit_test/elevator_rider/Run()
	var/datum/transport_controller/linear/lift
	for(var/datum/transport_controller/linear/candidate AS in SStransport.transports_by_type[TRANSPORT_TYPE_ELEVATOR])
		if(candidate.specific_transport_id == "testvator")
			lift = candidate
			break
	if(!lift)
		return

	var/obj/structure/transport/linear/platform = lift.transport_modules[1]
	var/turf/start = get_turf(platform)
	var/turf/other = get_step_multiz(start, lift.Check_lift_move(UP) ? UP : DOWN)
	TEST_ASSERT_NOTNULL(other, "No adjacent floor for the test elevator")
	var/mob/living/carbon/human/rider = allocate(/mob/living/carbon/human)
	rider.forceMove(start)
	TEST_ASSERT(rider in platform.transport_contents, "Passenger did not board")
	var/obj/item/carried = allocate(/obj/item, rider)
	var/mob/dead/observer/ghost = allocate(/mob/dead/observer)
	ghost.forceMove(start)
	ghost_hud = new(ghost)
	ghost_hud.on_eye_change(null, null, ghost)
	// Bind the HUD to its eye as login would, without requiring a connected client.
	rider_hud = new(rider)
	rider_hud.on_eye_change(null, null, rider)
	RegisterSignal(rider, COMSIG_MOVABLE_Z_CHANGED, PROC_REF(count_floor_change))
	for(var/turf/destination AS in list(other, start))
		floor_changes = 0
		TEST_ASSERT(lift.move_to_zlevel(destination.z), "Elevator failed to move")
		TEST_ASSERT_EQUAL(rider.loc, destination, "Passenger left behind")
		TEST_ASSERT_EQUAL(ghost.loc, destination, "Ghost left behind")
		TEST_ASSERT_EQUAL(ghost_hud.current_plane_offset, GET_TURF_PLANE_OFFSET(destination), "Ghost camera stayed on the previous floor")
		TEST_ASSERT_EQUAL(floor_changes, 1, "Expected one z-change notification per floor")
		TEST_ASSERT_EQUAL(rider_hud.current_plane_offset, GET_TURF_PLANE_OFFSET(destination), "HUD stayed on the previous floor")
		TEST_ASSERT_EQUAL(rider.plane, MUTATE_PLANE(initial(rider.plane), destination), "Passenger rendered on the wrong plane")
		TEST_ASSERT_EQUAL(carried.plane, MUTATE_PLANE(initial(carried.plane), destination), "Carried item rendered on the wrong plane")
