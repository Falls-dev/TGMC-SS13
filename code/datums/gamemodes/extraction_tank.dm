/// Tank boss, only spawned by admins.
ADMIN_VERB(extraction_tank, R_FUN, "Spawn tank boss", "Deploy a hostile Banteng at your current ground location.", ADMIN_CATEGORY_FUN)
	var/datum/game_mode/extraction/raid = SSticker.mode
	var/turf/site = get_turf(user.mob)
	if(!istype(raid) || raid.round_finished || !site || !is_ground_level(site.z))
		to_chat(user, span_warning("Stand on a ground map during Extraction."))
		return
	if(!QDELETED(raid.boss))
		to_chat(user, span_warning("A tank boss is already active."))
		return
	var/list/footprint = RANGE_TURFS(1, site)
	if(length(footprint) != 9)
		return
	for(var/turf/tile AS in footprint)
		if(!istype(tile, /turf/open/floor) || is_blocked_turf(tile) || locate(/mob/living) in tile)
			to_chat(user, span_warning("Choose an empty 3x3 area as a ghost."))
			return
	raid.boss = new(site)
	message_admins("[key_name_admin(user)] deployed an Extraction tank boss at [AREACOORD(site)].")
	log_admin("[key_name(user)] deployed an Extraction tank boss at [AREACOORD(site)].")

/obj/vehicle/sealed/armored/multitile/raid_boss
	name = "Banteng autonomous assault tank"
	desc = "An unmanned patrol tank. Move away when the turret locks onto your position."
	interior = null
	armored_flags = ARMORED_HAS_PRIMARY_WEAPON|ARMORED_HAS_UNDERLAY|ARMORED_HAS_HEADLIGHTS
	light_on = FALSE
	idle_loop = null
	idle_inside_loop = null
	drive_inside_loop = null
	max_integrity = 1000
	soft_armor = list(MELEE = 80, BULLET = 85, LASER = 85, ENERGY = 70, BOMB = 35, BIO = 100, FIRE = 80, ACID = 60)
	var/turf/aim_point
	var/next_shot = 0
	var/list/patrol_route = list()
	var/turf/last_stop

/obj/vehicle/sealed/armored/multitile/raid_boss/Initialize(mapload)
	. = ..()
	var/obj/item/armored_weapon/cannon = new(src)
	cannon.attach(src, TRUE)
	START_PROCESSING(SSprocessing, src)

/obj/vehicle/sealed/armored/multitile/raid_boss/Destroy()
	STOP_PROCESSING(SSprocessing, src)
	return ..()

/obj/vehicle/sealed/armored/multitile/raid_boss/enter_checks(mob/entering_mob, loc_override = FALSE)
	return FALSE

// Autonomous movement bypasses the driver relay that normally starts the engine.
/obj/vehicle/sealed/armored/multitile/raid_boss/after_move(direction)
	. = ..()
	if(!light_on)
		armored_flags |= ARMORED_LIGHTS_ON
		set_light_on(TRUE)
	drive_loop.start()

/obj/vehicle/sealed/armored/multitile/raid_boss/crowbar_act(mob/living/user, obj/item/I)
	balloon_alert(user, "cannon is welded in place")
	return TRUE

/// Search nearby roads for a reachable patrol node. Infantry routes can pass
/// through single doors, so check the three tiles ahead of each simulated step.
/obj/vehicle/sealed/armored/multitile/raid_boss/proc/plan_patrol()
	var/turf/start = get_turf(src)
	var/list/queue = list(start)
	var/list/parents = list()
	parents[start] = start
	var/list/goals = list()
	var/list/fallback = list()
	var/index = 1
	while(index <= length(queue) && index <= 300)
		var/turf/current = queue[index++]
		if(get_dist(start, current) >= 5 && (!last_stop || get_dist(last_stop, current) > 3))
			fallback += current
			if(locate(/obj/effect/ai_node) in current)
				goals += current
		for(var/direction in GLOB.cardinals)
			var/turf/step_tile = get_step(current, direction)
			if(!step_tile || parents[step_tile])
				continue
			var/turf/front = get_step(step_tile, direction)
			if(!front)
				continue
			var/clear = TRUE
			for(var/turf/tile AS in hitbox.get_bump_turfs(front, direction))
				if(!istype(tile, /turf/open/floor) || (get_dist(start, tile) > 1 && is_blocked_turf(tile)))
					clear = FALSE
					break
			if(clear)
				parents[step_tile] = current
				queue += step_tile
	if(!length(goals))
		goals = fallback
	if(!length(goals))
		last_stop = null
		if(length(queue) < 2)
			return
		goals = queue.Copy(2)
	var/turf/goal = pick(goals)
	last_stop = start
	while(goal != start)
		patrol_route += goal
		goal = parents[goal]

/obj/vehicle/sealed/armored/multitile/raid_boss/proc/patrol_step()
	if(!length(patrol_route))
		plan_patrol()
	if(!length(patrol_route))
		return
	var/turf/destination = patrol_route[length(patrol_route)]
	var/old_dir = dir
	vehicle_move(null, get_dir(src, destination))
	if(loc == destination)
		patrol_route.len--
	else if(dir == old_dir) // Turning in place also consumes a movement tick.
		patrol_route.Cut()

/obj/vehicle/sealed/armored/multitile/raid_boss/process()
	. = ..()
	// The armored vehicle process stops the drive loop after movement ceases.
	if(light_on && !drive_loop.timer_id)
		armored_flags &= ~ARMORED_LIGHTS_ON
		set_light_on(FALSE)
	if(!is_ground_level(z) || !istype(SSticker.mode, /datum/game_mode/extraction) || SSticker.mode.round_finished)
		return
	if(aim_point)
		var/turf/muzzle = hitbox.get_projectile_loc(primary_weapon)
		var/atom/movable/projectile/shell = new(muzzle)
		shell.generate_bullet(GLOB.ammo_list[primary_weapon.ammo.default_ammo])
		flick("[primary_weapon.icon_state]_fire", turret_overlay.primary_overlay)
		playsound(muzzle, pick(primary_weapon.fire_sound), GUN_FIRE_SOUND_VOLUME, TRUE, FIREARM_SOUND_RANGE)
		shell.fire_at(aim_point, null, src, get_dist(muzzle, aim_point), shell.projectile_speed, loc_override = muzzle)
		aim_point = null
		next_shot = world.time + 6 SECONDS
		return
	var/mob/living/target
	for(var/mob/living/candidate in view(14, src))
		if(candidate.stat == DEAD || !isturf(candidate.loc))
			continue
		if(!target || get_dist(src, candidate) < get_dist(src, target))
			target = candidate
	if(!target)
		patrol_step()
		return
	patrol_route.Cut()
	var/direction = angle2dir_cardinal(Get_Angle(src, target))
	if(get_dist(src, target) <= 1)
		vehicle_move(null, direction)
		return
	if(world.time >= next_shot)
		turret_overlay.setDir(direction)
		aim_point = get_turf(target)
		playsound(src, 'sound/vehicles/tankswivel.ogg', 80, TRUE)
		to_chat(target, span_userdanger("The Banteng locks onto your position! Move!"))
	else if(get_dist(src, target) > 10 || get_dist(src, target) <= 3)
		vehicle_move(null, direction)
