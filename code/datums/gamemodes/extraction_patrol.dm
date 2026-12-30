/// SOM patrols and the AI shared by every guard of a raid.
/datum/job/som/ert/recruit
	title = "SOM Patrol Recruit"
	paygrade = "SOM_E3"
	outfit = /datum/outfit/job/raid_recruit

/datum/outfit/job/raid_recruit
	name = "Patrol recruit"
	jobtype = /datum/job/som/ert/recruit
	id = /obj/item/card/id/dogtag/som
	w_uniform = /obj/item/clothing/under/som/webbing
	shoes = /obj/item/clothing/shoes/marine/som
	r_hand = /obj/item/weapon/gun/pistol/m1911
	back = /obj/item/storage/backpack/satchel
	backpack_contents = list(/obj/item/ammo_magazine/pistol/m1911 = 3)

/// Whether a living player is this close to center.
/proc/raider_within(atom/center, distance)
	for(var/mob/living/raider in GLOB.player_list)
		var/turf/site = get_turf(raider)
		if(raider.stat != DEAD && site?.z == center.z && get_dist(site, center) <= distance)
			return TRUE
	return FALSE

/datum/ai_behavior/human/raid_patrol
	base_action = MOVING_TO_NODE
	/// Frozen in place to save server time, as no raider is around to notice.
	var/asleep = FALSE

/// At night guards only notice what is close or lit, so a flashlight gives raiders away.
/datum/ai_behavior/human/raid_patrol/proc/can_spot(atom/target)
	var/datum/game_mode/extraction/raid = SSticker.mode
	if(!istype(raid) || raid.night_z != mob_parent.z || get_dist(mob_parent, target) <= 5)
		return TRUE
	var/turf/site = get_turf(target)
	return site.get_lumcount() + site.dynamic_lumcount > 0.2

/datum/ai_behavior/human/raid_patrol/process()
	//those sent somewhere sleep only once they are there. 30 tiles are well beyond any scope, so guards are up before they are seen
	if(!combat_target && (!goal_node || get_dist(mob_parent, goal_node) <= 8) && !should_hold() && !raider_within(mob_parent, 30))
		if(!asleep)
			asleep = TRUE
			deltimer(anti_stuck_timer)
			SSadvanced_pathfinding.tile_pathfinding_to_do -= src
		return
	if(asleep)
		asleep = FALSE
		change_action(current_action) //restarts the anti-stuck timer
		if(!registered_for_move)
			scheduled_move()
	return ..()

/datum/ai_behavior/human/raid_patrol/scheduled_move()
	if(asleep)
		registered_for_move = FALSE
		return
	return ..()

/datum/ai_behavior/human/raid_patrol/set_escort()
	return FALSE

/datum/ai_behavior/human/raid_patrol/look_for_new_state(atom/next_target)
	if(next_target && !can_spot(next_target)) //shortcut: only checks the nearest enemy, look at them all if lit raiders behind a hidden one matter
		next_target = null
	. = ..(next_target)
	if(current_action == ESCORTING_ATOM && !escorted_atom && !combat_target && !interact_target && !should_hold())
		look_for_next_node()

/datum/ai_behavior/human/raid_patrol/finished_node_move()
	if(goal_node || !length(current_node?.adjacent_nodes))
		return ..()
	set_current_node(current_node.get_best_adj_node())
	change_action(MOVING_TO_NODE, current_node)
	return COMSIG_MAINTAIN_POSITION
