/// Body silhouette with the state of every part, replaces the health icon in Extraction.
/atom/movable/screen/healths/raid
	name = "здоровье"
	icon = 'icons/mob/screen/raid_health.dmi'
	icon_state = "" //also used instead of the "health7" set on death
	screen_loc = ui_raid_health
	mouse_over_pointer = MOUSE_HAND_POINTER
	maptext_width = 44
	maptext_y = -14
	/// What is drawn now, saves redrawing the same.
	var/shown

/atom/movable/screen/healths/raid/Click()
	var/mob/living/carbon/human/user = usr
	if(ishuman(user) && user.stat == CONSCIOUS)
		user.check_self_for_injuries()

/// How whole every drawn part is, from 0 to 1. Lost parts are -1. Hands and feet belong to their arm or leg.
/atom/movable/screen/healths/raid/proc/part_states(mob/living/carbon/human/user)
	var/static/list/whole = list("l_hand" = "l_arm", "r_hand" = "r_arm", "l_foot" = "l_leg", "r_foot" = "r_leg")
	. = list("chest" = 1, "groin" = 1, "head" = 1, "l_arm" = 1, "r_arm" = 1, "l_leg" = 1, "r_leg" = 1)
	if(user.stat == DEAD)
		for(var/part in .)
			.[part] = -1
		return
	if(HAS_TRAIT(user, TRAIT_PAIN_IMMUNE)) //they cannot tell how hurt they are
		return
	for(var/datum/limb/limb AS in user.limbs)
		var/part = whole[limb.name] || limb.name
		if(limb.limb_status & LIMB_DESTROYED)
			.[part] = -1
		else if(.[part] >= 0)
			.[part] = max(0, .[part] - (limb.brute_dam + limb.burn_dam) / limb.min_broken_damage)

/// Icon states of the ailments next to the body.
/atom/movable/screen/healths/raid/proc/ailments(mob/living/carbon/human/user)
	. = list()
	if(user.stat == DEAD || HAS_TRAIT(user, TRAIT_PAIN_IMMUNE))
		return
	for(var/datum/limb/limb AS in user.limbs)
		if(limb.limb_status & LIMB_DESTROYED)
			continue
		if(limb.limb_status & LIMB_BLEEDING)
			. |= "bleed"
		if(locate(/datum/wound/internal_bleeding) in limb.wounds)
			. |= "internal"
		if(limb.is_broken())
			. |= "fracture"
	if(user.painloss >= 20)
		. += "pain"
	if(user.get_tox_loss() >= 5)
		. += "poison"

/atom/movable/screen/healths/raid/proc/show_body(mob/living/carbon/human/user)
	var/list/parts = part_states(user)
	var/list/icons = ailments(user)
	var/percent = 100
	if(user.stat == DEAD)
		percent = 0
	else if(!HAS_TRAIT(user, TRAIT_PAIN_IMMUNE))
		percent = clamp(CEILING(user.health / user.maxHealth * 100, 1), 0, 100)
	var/key = "[percent] [list2params(parts)] [icons.Join()]"
	if(shown == key)
		return
	shown = key
	var/datum/game_mode/extraction/raid = SSticker.mode
	if(istype(raid))
		var/datum/extraction_account/account = raid.accounts[user.ckey]
		account?.squad?.redraw()
	cut_overlays()
	for(var/part in parts)
		var/mutable_appearance/look = mutable_appearance(icon, part)
		look.color = parts[part] < 0 ? "#1c1c1c" : gradient(0, "#c8321e", 0.5, "#d9b23a", 1, "#9fb58a", parts[part])
		add_overlay(look)
	for(var/i in 1 to length(icons))
		var/mutable_appearance/badge = mutable_appearance(icon, icons[i])
		badge.pixel_y = -17 * (i - 1)
		add_overlay(badge)
	maptext = MAPTEXT("<center>[percent]%</center>")
