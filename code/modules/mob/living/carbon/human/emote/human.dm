/datum/emote/living/carbon/human
	mob_type_allowed_typecache = /mob/living/carbon/human

/datum/emote/living/carbon/human/run_emote(mob/living/carbon/human/user, params, type_override, intentional = FALSE, prefix)
	var/paygrade = user.get_paygrade()
	if(paygrade)
		prefix = "<b>[paygrade]</b> "
	if(key in list("closeeyes", "openeyes", "nap", "sleep", "wake"))
		if(!user.has_eyelids() || user.stat != CONSCIOUS)
			return FALSE
		if(key == "wake" && !user.eye_nap)
			return FALSE
		if(key == "openeyes" && !user.eyes_held_closed)
			return FALSE
	. = ..()
	if(!. || (!intentional && issynth(user)))
		return
	switch(key)
		if("blink")
			user.animate_lids(TRUE, 2)
		if("blinkr", "rapidblink")
			user.animate_lids(TRUE, 1, 8)
		if("glare", "stare")
			user.animate_lids(FALSE, 5 SECONDS)
		if("pain")
			user.animate_lids(TRUE, 1, 4)
		if("sneeze")
			user.animate_lids(TRUE, 5)
		if("snore")
			user.animate_lids(TRUE, 5 SECONDS)
		if("closeeyes")
			user.hold_eyes(FALSE)
		if("sleep", "nap")
			user.hold_eyes(TRUE)
		if("openeyes", "wake")
			user.release_eyes()

/datum/emote/living/carbon/human/blush
	key = "blush"
	key_third_person = "blushes"
	message = "краснеет."

/datum/emote/living/carbon/human/blink
	key = "blink"
	key_third_person = "blinks"
	message = "моргает."

/datum/emote/living/carbon/human/blink_r
	key = "blinkr"
	message = "часто моргает."

/datum/emote/living/carbon/human/bow
	key = "bow"
	key_third_person = "bows"
	message = "кланяется."
	message_param = "кланяется в сторону %t."
	emote_flags = EMOTE_RESTRAINT_CHECK

/datum/emote/living/carbon/human/chuckle
	key = "chuckle"
	key_third_person = "chuckles"
	message = "усмехается."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/cross
	key = "cross"
	key_third_person = "crosses"
	message = "скрещивает руки на груди."
	emote_flags = EMOTE_RESTRAINT_CHECK

/datum/emote/living/carbon/human/clap
	key = "clap"
	key_third_person = "claps"
	message = "claps."
	emote_flags = EMOTE_RESTRAINT_CHECK|EMOTE_VARY|EMOTE_MUZZLE_IGNORE
	emote_type = EMOTE_AUDIBLE
	sound = 'sound/misc/clap.ogg'

/datum/emote/living/carbon/human/collapse
	key = "collapse"
	key_third_person = "collapses"
	message = "collapses!"
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/collapse/run_emote(mob/living/carbon/human/user, params, type_override, intentional = FALSE, prefix)
	. = ..()
	if(!.)
		return
	user.Unconscious(4 SECONDS)

/datum/emote/living/carbon/human/cough
	key = "cough"
	key_third_person = "coughs"
	message = "coughs!"
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/cough/get_sound(mob/living/carbon/human/user)
	if(!user.species)
		return
	if(user.species.coughs[user.gender])
		return user.species.coughs[user.gender]
	if(user.species.coughs[NEUTER])
		return user.species.coughs[NEUTER]

/datum/emote/living/carbon/human/cry
	key = "cry"
	key_third_person = "cries"
	message = "cries."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/drool
	key = "drool"
	key_third_person = "drools"
	message = "пускает слюни."

/datum/emote/living/carbon/human/eyebrow
	key = "eyebrow"
	message = "приподнимает бровь."

/datum/emote/living/carbon/human/faint
	key = "faint"
	key_third_person = "faints"
	message = "faints."

/datum/emote/living/carbon/human/faint/run_emote(mob/living/carbon/human/user, params, type_override, intentional = FALSE, prefix)
	. = ..()
	if(!.)
		return
	user.AdjustSleeping(1 SECONDS)

/datum/emote/living/carbon/human/frown
	key = "frown"
	key_third_person = "frowns"
	message = "хмурится."

/datum/emote/living/carbon/human/gasp
	key = "gasp"
	key_third_person = "gasps"
	message = "gasps!"
	emote_type = EMOTE_AUDIBLE
	stat_allowed = UNCONSCIOUS

/datum/emote/living/carbon/human/gasp/get_sound(mob/living/carbon/human/user)
	if(!user.species)
		return
	if(user.species.gasps[user.gender])
		return user.species.gasps[user.gender]
	if(user.species.gasps[NEUTER])
		return user.species.gasps[NEUTER]

/datum/emote/living/carbon/human/giggle
	key = "giggle"
	key_third_person = "giggles"
	message = "giggles."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/glare
	key = "glare"
	key_third_person = "glares"
	message = "сердито сверкает глазами."
	message_param = "сердито смотрит на %t."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/yawn
	key = "yawn"
	key_third_person = "yawns"
	message = "yawns."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/wave
	key = "wave"
	key_third_person = "waves"
	message = "машет рукой."

/datum/emote/living/carbon/human/twitch
	key = "twitch"
	key_third_person = "twitches"
	message = "вздрагивает."

/datum/emote/living/carbon/human/snore
	key = "snore"
	key_third_person = "snores"
	message = "храпит."
	emote_type = EMOTE_AUDIBLE
	stat_allowed = UNCONSCIOUS

/datum/emote/living/carbon/human/smile
	key = "smile"
	key_third_person = "smiles"
	message = "улыбается."

/datum/emote/living/carbon/human/smug
	key = "smug"
	key_third_person = "smugs"
	message = "самодовольно ухмыляется."

/datum/emote/living/carbon/human/stare
	key = "stare"
	key_third_person = "stares"
	message = "пристально смотрит перед собой."
	message_param = "пристально смотрит на %t."

/datum/emote/living/carbon/human/strech
	key = "stretch"
	key_third_person = "stretches"
	message = "потягивается."

/datum/emote/living/carbon/human/sulk
	key = "sulk"
	key_third_person = "sulks"
	message = "обиженно понуряет голову."

/datum/emote/living/carbon/human/surrender
	key = "surrender"
	key_third_person = "surrenders"
	message = "puts their hands on their head and falls to the ground, they surrender!"
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/surrender/run_emote(mob/user, params, type_override, intentional)
	. = ..()
	if(!.)
		return
	if(!isliving(user))
		return
	var/mob/living/L = user
	L.Paralyze(20 SECONDS)

/datum/emote/living/carbon/human/sneeze
	key = "sneeze"
	key_third_person = "sneezes"
	message = "чихает."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/sniff
	key = "sniff"
	key_third_person = "sniffs"
	message = "шмыгает носом."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/shiver
	key = "shiver"
	key_third_person = "shiver"
	message = "ёжится."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/scowl
	key = "scowl"
	key_third_person = "scowls"
	message = "сердито хмурится."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/sigh
	key = "sigh"
	key_third_person = "sighs"
	message = "sighs."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/sit
	key = "sit"
	key_third_person = "sits"
	message = "садится."

/datum/emote/living/carbon/human/shrug
	key = "shrug"
	key_third_person = "shrugs"
	message = "пожимает плечами."

/datum/emote/living/carbon/human/shakehead
	key = "shakehead"
	key_third_person = "shakeheads"
	message = "качает головой."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/nod
	key = "nod"
	key_third_person = "nods"
	message = "кивает."
	message_param = "кивает в сторону %t."

/datum/emote/living/carbon/human/gag
	key = "gag"
	key_third_person = "gags"
	message = "давится."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/glare
	key = "glare"
	key_third_person = "glares"
	message = "сердито сверкает глазами."
	message_param = "сердито смотрит на %t."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/grin
	key = "grin"
	key_third_person = "grins"
	message = "широко улыбается."

/datum/emote/living/carbon/human/grimace
	key = "grimace"
	key_third_person = "grimaces"
	message = "морщится."

/datum/emote/living/carbon/human/grumble
	key = "grumble"
	key_third_person = "grumbles"
	message = "недовольно ворчит!"
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/kiss
	key = "kiss"
	key_third_person = "kisses"
	message = "посылает воздушный поцелуй."
	message_param = "посылает воздушный поцелуй в сторону %t."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/signal
	key = "signal"
	key_third_person = "signals"
	message_param = "raises %t fingers."
	emote_flags = EMOTE_RESTRAINT_CHECK

/datum/emote/living/carbon/human/signal/select_param(mob/user, params)
	params = text2num(params)
	if(params == 1 || !isnum(params))
		return "raises one finger."
	params = num2text(clamp(params, 2, 10))
	return ..()

/datum/emote/living/carbon/human/mumble
	key = "mumble"
	key_third_person = "mumbles"
	message = "бормочет что-то невнятное."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/moan
	key = "moan"
	key_third_person = "moans"
	message = "moans!"
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/laugh
	key = "laugh"
	key_third_person = "laughs"
	message = "laughs."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/laugh/get_sound(mob/living/carbon/human/user)
	if(!user?.species?.laughs)
		return
	if(user.species.laughs[user.gender])
		return user.species.laughs[user.gender]
	if(user.species.laughs[NEUTER])
		return user.species.laughs[NEUTER]

/datum/emote/living/carbon/human/warcry
	key = "warcry"
	key_third_person = "warcries"
	message = "shouts an inspiring cry!"
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/warcry/get_sound(mob/living/carbon/human/user)
	if(!user.species)
		return
	if(user.species.warcries[user.gender])
		return user.species.warcries[user.gender]
	if(user.species.warcries[NEUTER])
		return user.species.warcries[NEUTER]

/datum/emote/living/carbon/human/warcry/run_emote(mob/user, params, type_override, intentional = FALSE, prefix)
	. = ..()
	if(!.)
		return
	var/image/warcry = image('icons/mob/talk.dmi', user, icon_state = "warcry")
	user.add_emote_overlay(warcry)

/datum/emote/living/carbon/human/snap
	key = "snap"
	key_third_person = "snaps"
	message = "snaps their fingers"
	emote_type = EMOTE_AUDIBLE
	emote_flags = EMOTE_RESTRAINT_CHECK|EMOTE_MUZZLE_IGNORE|EMOTE_ARMS_CHECK
	sound = 'sound/misc/fingersnap.ogg'

/datum/emote/living/carbon/human/hug
	key = "hug"
	key_third_person = "hugs"
	message = "обнимает себя."
	message_param = "обнимает %t."
	emote_flags = EMOTE_RESTRAINT_CHECK
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/look
	key = "look"
	key_third_person = "looks"
	message = "оглядывается."
	message_param = "смотрит на %t."

/datum/emote/living/carbon/human/handshake
	key = "handshake"
	message = "shakes their own hands."
	message_param = "shakes hands with %t."
	emote_flags = EMOTE_RESTRAINT_CHECK
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/salute
	key = "salute"
	key_third_person = "salutes"
	message = "salutes."
	message_param = "salutes to %t."
	emote_flags = EMOTE_RESTRAINT_CHECK
	sound = 'sound/misc/salute.ogg'

/datum/emote/living/carbon/human/golfclap
	key = "golfclap"
	key_third_person = "golfclaps"
	message = "claps, clearly unimpressed."
	emote_flags = EMOTE_RESTRAINT_CHECK
	sound = 'sound/misc/golfclap.ogg'

/datum/emote/living/carbon/human/pout
	key = "pout"
	key_third_person = "pouts"
	message = "надувает губы."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/scream
	key = "scream"
	key_third_person = "screams"
	message = "screams!"
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/scream/get_sound(mob/living/carbon/human/user)
	if(!user.species)
		return
	if(user.species.screams[user.gender])
		return user.species.screams[user.gender]
	if(user.species.screams[NEUTER])
		return user.species.screams[NEUTER]

/datum/emote/living/carbon/human/scream/run_emote(mob/user, params, type_override, intentional = FALSE, prefix)
	. = ..()
	if(!.)
		return
	var/image/scream = image('icons/mob/talk.dmi', user, icon_state = "scream")
	user.add_emote_overlay(scream)

/datum/emote/living/carbon/human/medic
	key = "medic"
	message = "calls for a medic!"
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/medic/get_sound(mob/living/carbon/human/user)
	if(isrobot(user))
		if(user.gender == MALE)
			if(prob(95))
				return 'sound/voice/robotic/male_medic.ogg'
			else
				return 'sound/voice/robotic/male_medic2.ogg'
		else
			return 'sound/voice/robotic/female_medic.ogg'
	if(user.gender == MALE)
		if(prob(95))
			return 'sound/voice/human/male/medic.ogg'
		else if(prob(95))
			return 'sound/voice/human/male/medic2.ogg'
		else
			return 'sound/voice/human/male/medic_bag.ogg'
	else
		return 'sound/voice/human/female/medic.ogg'

/datum/emote/living/carbon/human/medic/run_emote(mob/user, params, type_override, intentional = FALSE, prefix)
	. = ..()
	if(!.)
		return
	var/image/medic = image('icons/mob/talk.dmi', user, icon_state = "medic")
	user.add_emote_overlay(medic)
	SEND_GLOBAL_SIGNAL(COMSIG_GLOB_MOB_CALL_MEDIC, user)

/datum/emote/living/carbon/human/pain
	key = "pain"
	message = "вскрикивает от боли!"
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/pain/get_sound(mob/living/carbon/human/user)
	if(!user.species)
		return
	if(user.species.paincries[user.gender])
		return user.species.paincries[user.gender]
	if(user.species.paincries[NEUTER])
		return user.species.paincries[NEUTER]

/datum/emote/living/carbon/human/pain/run_emote(mob/user, params, type_override, intentional = FALSE, prefix)
	. = ..()
	if(!.)
		return
	var/image/pain = image('icons/mob/talk.dmi', user, icon_state = "pain")
	user.add_emote_overlay(pain)

/datum/emote/living/carbon/human/gored
	key = "gored"
	message = "gags out in pain!"
	emote_type = EMOTE_AUDIBLE
	emote_flags = EMOTE_FORCED_AUDIO

/datum/emote/living/carbon/human/gored/get_sound(mob/living/carbon/human/user)
	if(!user.species)
		return
	if(user.species.goredcries[user.gender])
		return user.species.goredcries[user.gender]
	if(user.species.goredcries[NEUTER])
		return user.species.goredcries[NEUTER]

/datum/emote/living/carbon/human/gored/run_emote(mob/user, params, type_override, intentional = FALSE, prefix)
	. = ..()
	if(!.)
		return
	var/image/pain = image('icons/mob/talk.dmi', user, icon_state = "pain")
	user.add_emote_overlay(pain)

/datum/emote/living/carbon/human/burstscream
	key = "burstscream"
	message = "screams in agony!"
	emote_type = EMOTE_AUDIBLE
	emote_flags = EMOTE_FORCED_AUDIO
	stat_allowed = UNCONSCIOUS

/datum/emote/living/carbon/human/burstscream/get_sound(mob/living/carbon/human/user)
	if(!user.species)
		return
	if(user.species.burstscreams[user.gender])
		return user.species.burstscreams[user.gender]
	if(user.species.burstscreams[NEUTER])
		return user.species.burstscreams[NEUTER]

/datum/emote/living/carbon/human/burstscream/run_emote(mob/user, params, type_override, intentional = FALSE, prefix)
	. = ..()
	if(!.)
		return
	var/image/pain = image('icons/mob/talk.dmi', user, icon_state = "pain")
	user.add_emote_overlay(pain)

/datum/emote/living/carbon/human/sneeze/get_sound(mob/living/user)
	if(isrobot(user))
		return
	if(user.gender == FEMALE)
		return 'sound/misc/human_female_sneeze_1.ogg'
	else
		return 'sound/misc/human_male_sneeze_1.ogg'

/datum/emote/living/carbon/human/sigh/get_sound(mob/living/user)
	if(isrobot(user))
		return
	if(user.gender == FEMALE)
		return 'sound/voice/human/female/sigh_1.ogg'
	else
		return 'sound/voice/human/male/sigh_1.ogg'

/datum/emote/living/carbon/human/giggle/get_sound(mob/living/user)
	if(isrobot(user))
		if(user.gender == FEMALE)
			return 'sound/voice/robotic/female_giggle.ogg'
		else
			return 'sound/voice/robotic/male_giggle.ogg'
	if(user.gender == FEMALE)
		return 'sound/voice/human/female/giggle_1.ogg'
	else
		return 'sound/voice/human/male/giggle_1.ogg'

/datum/emote/living/carbon/human/yawn/get_sound(mob/living/user)
	if(isrobot(user))
		return
	if(user.gender == FEMALE)
		return 'sound/voice/human/female/yawn_1.ogg'
	else
		return 'sound/voice/human/male/yawn_1.ogg'

/datum/emote/living/carbon/human/moan/get_sound(mob/living/user)
	if(isrobot(user))
		return
	if(user.gender == FEMALE)
		return 'sound/voice/human/female/moan_1.ogg'
	else
		return 'sound/voice/human/male/moan_1.ogg'

/datum/emote/living/carbon/human/cry/get_sound(mob/living/user)
	if(isrobot(user))
		return
	if(user.gender == FEMALE)
		return 'sound/voice/human/female/cry_1.ogg'
	else
		return 'sound/voice/human/male/cry_1.ogg'

/datum/emote/living/carbon/human/whistle
	key = "whistle"
	key_third_person = "whistles"
	message = "whistle"
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/whistle/get_sound(mob/living/user)
	if(isrobot(user))
		return
	return 'sound/voice/human/whistle1.ogg'

/datum/emote/living/carbon/human/crack
	key = "crack"
	key_third_person = "cracks"
	message = "cracks their knuckles."
	emote_type = EMOTE_AUDIBLE
	emote_flags = EMOTE_RESTRAINT_CHECK|EMOTE_MUZZLE_IGNORE|EMOTE_ARMS_CHECK
	sound = 'sound/misc/sound_misc_knuckles.ogg'

/datum/emote/living/carbon/human/trick
	key = "trick"
	key_third_person = "tricks"
	emote_flags = EMOTE_ACTIVE_ITEM|EMOTE_RESTRAINT_CHECK

/datum/emote/living/carbon/human/trick/run_emote(mob/user, params, type_override, intentional, prefix)
	. = ..()
	if(!.)
		return
	var/obj/item/I = user.get_active_held_item()
	I.do_trick(usr)

/datum/emote/living/carbon/human/circle
	key = "circle"
	key_third_person = "circles"
	emote_flags = EMOTE_RESTRAINT_CHECK|EMOTE_ARMS_CHECK

/datum/emote/living/carbon/human/circle/run_emote(mob/user, params, type_override, intentional, prefix)
	. = ..()
	var/obj/item/hand_item/circlegame/circle = new(user)
	if(user.put_in_hands(circle))
		to_chat(user, span_notice("You make a circle with your hand."))
	else
		to_chat(user, span_warning("You don't have any free hands to make a circle with."))


/datum/emote/living/carbon/human/rapidblink_eyes
	key = "rapidblink"
	message = "часто моргает."

/datum/emote/living/carbon/human/closeeyes_eyes
	key = "closeeyes"
	message = "закрывает глаза."

/datum/emote/living/carbon/human/openeyes_eyes
	key = "openeyes"
	message = "открывает глаза."

/datum/emote/living/carbon/human/nap_eyes
	key = "nap"
	message = "устраивается поудобнее, чтобы вздремнуть."

/datum/emote/living/carbon/human/sleep_eyes
	key = "sleep"
	message = "засыпает."

/datum/emote/living/carbon/human/wake_eyes
	key = "wake"
	message = "просыпается."
