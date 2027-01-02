/datum/emote/living/carbon/human
	mob_type_allowed_typecache = /mob/living/carbon/human

/datum/emote/living/carbon/human/run_emote(mob/living/carbon/human/user, params, type_override, intentional = FALSE, prefix)
	var/paygrade = user.get_paygrade()
	if(paygrade)
		prefix = "<b>[paygrade]</b> "
	if(key == "closeeyes" || key == "openeyes")
		if(!user.has_eyelids() || user.stat != CONSCIOUS)
			return FALSE
		if(key == "openeyes" && !user.eyes_held_closed)
			return FALSE
	. = ..()
	if(!. || (!intentional && issynth(user)))
		return
	switch(key)
		if("shiver")
			user.animate_shiver(1, 0.1 SECONDS, 5)
		if("tremble")
			user.animate_shiver(2, 0.2 SECONDS, 11)
		if("twitch")
			animate(user, pixel_w = 1, time = 0.1 SECONDS, flags = ANIMATION_RELATIVE|ANIMATION_PARALLEL)
			animate(pixel_w = -2, time = 0.1 SECONDS, flags = ANIMATION_RELATIVE)
			animate(time = 0.1 SECONDS)
			animate(pixel_w = 2, time = 0.1 SECONDS, flags = ANIMATION_RELATIVE)
			animate(pixel_w = -1, time = 0.1 SECONDS, flags = ANIMATION_RELATIVE)
		if("twitch_s")
			animate(user, pixel_w = -1, time = 0.1 SECONDS, flags = ANIMATION_RELATIVE|ANIMATION_PARALLEL)
			animate(pixel_w = 1, time = 0.1 SECONDS, flags = ANIMATION_RELATIVE)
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
		if("openeyes")
			user.release_eyes()

/mob/living/carbon/human/proc/animate_shiver(amplitude, step_time, cycles)
	animate(src, pixel_w = amplitude, time = step_time, flags = ANIMATION_RELATIVE|ANIMATION_PARALLEL)
	for(var/i in 1 to cycles)
		animate(pixel_w = -2 * amplitude, time = step_time, flags = ANIMATION_RELATIVE|ANIMATION_CONTINUE)
		animate(pixel_w = 2 * amplitude, time = step_time, flags = ANIMATION_RELATIVE|ANIMATION_CONTINUE)
	animate(pixel_w = -amplitude, time = step_time, flags = ANIMATION_RELATIVE)

/datum/emote/living/carbon/human/blush
	key = "blush"
	label = "Покраснеть"
	key_third_person = "blushes"
	message = "краснеет."

/datum/emote/living/carbon/human/blink
	key = "blink"
	label = "Моргнуть"
	key_third_person = "blinks"
	message = "моргает."

/datum/emote/living/carbon/human/blink_r
	key = "blinkr"
	label = "Часто моргать"
	message = "часто моргает."

/datum/emote/living/carbon/human/bow
	key = "bow"
	label = "Поклониться"
	key_third_person = "bows"
	message = "кланяется."
	message_param = "кланяется в сторону %t."
	emote_flags = EMOTE_RESTRAINT_CHECK

/datum/emote/living/carbon/human/chuckle
	key = "chuckle"
	label = "Усмехнуться"
	key_third_person = "chuckles"
	message = "усмехается."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/cross
	key = "cross"
	label = "Скрестить руки"
	key_third_person = "crosses"
	message = "скрещивает руки на груди."
	emote_flags = EMOTE_RESTRAINT_CHECK

/datum/emote/living/carbon/human/clap
	key = "clap"
	label = "Аплодировать"
	key_third_person = "claps"
	message = "хлопает в ладоши."
	emote_flags = EMOTE_RESTRAINT_CHECK|EMOTE_VARY|EMOTE_MUZZLE_IGNORE
	emote_type = EMOTE_AUDIBLE
	sound = 'sound/misc/clap.ogg'

/datum/emote/living/carbon/human/collapse
	key = "collapse"
	label = "Рухнуть на пол"
	key_third_person = "collapses"
	message = "падает на пол!"
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/collapse/run_emote(mob/living/carbon/human/user, params, type_override, intentional = FALSE, prefix)
	. = ..()
	if(!.)
		return
	user.Unconscious(4 SECONDS)

/datum/emote/living/carbon/human/cough
	key = "cough"
	label = "Кашлянуть"
	key_third_person = "coughs"
	message = "кашляет!"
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
	label = "Заплакать"
	key_third_person = "cries"
	message = "плачет."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/drool
	key = "drool"
	label = "Пустить слюни"
	key_third_person = "drools"
	message = "пускает слюни."

/datum/emote/living/carbon/human/eyebrow
	key = "eyebrow"
	label = "Поднять бровь"
	message = "приподнимает бровь."

/datum/emote/living/carbon/human/faint
	key = "faint"
	label = "Упасть в обморок"
	key_third_person = "faints"
	message = "падает в обморок."

/datum/emote/living/carbon/human/faint/run_emote(mob/living/carbon/human/user, params, type_override, intentional = FALSE, prefix)
	. = ..()
	if(!.)
		return
	user.AdjustSleeping(1 SECONDS)

/datum/emote/living/carbon/human/frown
	key = "frown"
	label = "Нахмуриться"
	key_third_person = "frowns"
	message = "хмурится."

/datum/emote/living/carbon/human/gasp
	key = "gasp"
	label = "Судорожно вздохнуть"
	key_third_person = "gasps"
	message = "Судорожно вздыхает!"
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
	label = "Хихикнуть"
	key_third_person = "giggles"
	message = "хихикает."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/glare
	key = "glare"
	label = "Сверкнуть глазами"
	key_third_person = "glares"
	message = "сердито сверкает глазами."
	message_param = "сердито смотрит на %t."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/yawn
	key = "yawn"
	label = "Зевнуть"
	key_third_person = "yawns"
	message = "зевает."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/stop
	key = "stop"
	label = "Показать «Стоп»"
	message = "выставляет ладонь вперёд, призывая остановиться."

/datum/emote/living/carbon/human/thumbsup
	key = "thumbsup"
	label = "Палец вверх"
	message = "показывает большой палец вверх."

/datum/emote/living/carbon/human/thumbsdown
	key = "thumbsdown"
	label = "Палец вниз"
	message = "показывает большой палец вниз."

/datum/emote/living/carbon/human/wave
	key = "wave"
	label = "Помахать"
	key_third_person = "waves"
	message = "машет рукой."

/datum/emote/living/carbon/human/tremble
	key = "tremble"
	key_third_person = "trembles"
	label = "Задрожать"
	message = "дрожит всем телом!"
	cooldown = 4.8 SECONDS

/datum/emote/living/carbon/human/twitch_s
	key = "twitch_s"
	label = "Слегка вздрогнуть"
	message = "слегка вздрагивает."

/datum/emote/living/carbon/human/twitch
	key = "twitch"
	label = "Дёрнуться"
	key_third_person = "twitches"
	message = "вздрагивает."

/datum/emote/living/carbon/human/snore
	key = "snore"
	label = "Храпеть"
	key_third_person = "snores"
	message = "храпит."
	emote_type = EMOTE_AUDIBLE
	stat_allowed = UNCONSCIOUS

/datum/emote/living/carbon/human/smile
	key = "smile"
	label = "Улыбнуться"
	key_third_person = "smiles"
	message = "улыбается."

/datum/emote/living/carbon/human/smug
	key = "smug"
	label = "Ухмыльнуться"
	key_third_person = "smugs"
	message = "самодовольно ухмыляется."

/datum/emote/living/carbon/human/stare
	key = "stare"
	label = "Пристально смотреть"
	key_third_person = "stares"
	message = "пристально смотрит перед собой."
	message_param = "пристально смотрит на %t."

/datum/emote/living/carbon/human/strech
	key = "stretch"
	label = "Потянуться"
	key_third_person = "stretches"
	message = "потягивается."

/datum/emote/living/carbon/human/sulk
	key = "sulk"
	label = "Надуться"
	key_third_person = "sulks"
	message = "обиженно понуряет голову."

/datum/emote/living/carbon/human/surrender
	key = "surrender"
	label = "Сдаться"
	key_third_person = "surrenders"
	message = "кладёт руки на голову и падает на землю, сдаваясь!"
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
	label = "Чихнуть"
	key_third_person = "sneezes"
	message = "чихает."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/sniff
	key = "sniff"
	label = "Шмыгнуть носом"
	key_third_person = "sniffs"
	message = "шмыгает носом."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/shiver
	key = "shiver"
	label = "Поёжиться"
	key_third_person = "shiver"
	message = "ёжится."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/scowl
	key = "scowl"
	label = "Насупиться"
	key_third_person = "scowls"
	message = "сердито хмурится."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/sigh
	key = "sigh"
	label = "Вздохнуть"
	key_third_person = "sighs"
	message = "вздыхает."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/sit
	key = "sit"
	label = "Сесть"
	key_third_person = "sits"
	message = "садится."

/datum/emote/living/carbon/human/shrug
	key = "shrug"
	label = "Пожать плечами"
	key_third_person = "shrugs"
	message = "пожимает плечами."

/datum/emote/living/carbon/human/shakehead
	key = "shakehead"
	label = "Покачать головой"
	key_third_person = "shakeheads"
	message = "качает головой."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/nod
	key = "nod"
	label = "Кивнуть"
	key_third_person = "nods"
	message = "кивает."
	message_param = "кивает в сторону %t."

/datum/emote/living/carbon/human/gag
	key = "gag"
	label = "Подавиться"
	key_third_person = "gags"
	message = "давится."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/glare
	key = "glare"
	label = "Сверкнуть глазами"
	key_third_person = "glares"
	message = "сердито сверкает глазами."
	message_param = "сердито смотрит на %t."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/grin
	key = "grin"
	label = "Широко улыбнуться"
	key_third_person = "grins"
	message = "широко улыбается."

/datum/emote/living/carbon/human/grimace
	key = "grimace"
	label = "Поморщиться"
	key_third_person = "grimaces"
	message = "морщится."

/datum/emote/living/carbon/human/grumble
	key = "grumble"
	label = "Ворчать"
	key_third_person = "grumbles"
	message = "недовольно ворчит!"
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/kiss
	key = "kiss"
	label = "Воздушный поцелуй"
	key_third_person = "kisses"
	message = "посылает воздушный поцелуй."
	message_param = "посылает воздушный поцелуй в сторону %t."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/signal
	key = "signal"
	label = "Показать число"
	key_third_person = "signals"
	message_param = "показывает число %t на пальцах."
	emote_flags = EMOTE_RESTRAINT_CHECK

/datum/emote/living/carbon/human/signal/select_param(mob/user, params)
	params = text2num(params)
	if(params == 1 || !isnum(params))
		return "поднимает один палец."
	params = num2text(clamp(params, 2, 10))
	return ..()

/datum/emote/living/carbon/human/mumble
	key = "mumble"
	label = "Бормотать"
	key_third_person = "mumbles"
	message = "бормочет что-то невнятное."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/moan
	key = "moan"
	label = "Застонать"
	key_third_person = "moans"
	message = "стонет!"
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/laugh
	key = "laugh"
	label = "Рассмеяться"
	key_third_person = "laughs"
	message = "смеётся."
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
	bubble_state = "warcry"
	label = "Боевой клич"
	key_third_person = "warcries"
	message = "издаёт воодушевляющий боевой клич!"
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/warcry/get_sound(mob/living/carbon/human/user)
	if(!user.species)
		return
	if(user.species.warcries[user.gender])
		return user.species.warcries[user.gender]
	if(user.species.warcries[NEUTER])
		return user.species.warcries[NEUTER]

/datum/emote/living/carbon/human/snap
	key = "snap"
	label = "Щёлкнуть пальцами"
	key_third_person = "snaps"
	message = "щёлкает пальцами."
	emote_type = EMOTE_AUDIBLE
	emote_flags = EMOTE_RESTRAINT_CHECK|EMOTE_MUZZLE_IGNORE|EMOTE_ARMS_CHECK
	sound = 'sound/misc/fingersnap.ogg'

/datum/emote/living/carbon/human/hug
	key = "hug"
	label = "Обнять"
	key_third_person = "hugs"
	message = "обнимает себя."
	message_param = "обнимает %t."
	emote_flags = EMOTE_RESTRAINT_CHECK
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/look
	key = "look"
	label = "Взглянуть"
	key_third_person = "looks"
	message = "оглядывается."
	message_param = "смотрит на %t."

/datum/emote/living/carbon/human/handshake
	key = "handshake"
	label = "Пожать руку"
	message = "пожимает собственную руку."
	message_param = "обменивается рукопожатием с %t."
	emote_flags = EMOTE_RESTRAINT_CHECK
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/salute
	key = "salute"
	label = "Отдать честь"
	key_third_person = "salutes"
	message = "отдаёт честь."
	message_param = "отдаёт честь в сторону %t."
	emote_flags = EMOTE_RESTRAINT_CHECK
	sound = 'sound/misc/salute.ogg'

/datum/emote/living/carbon/human/golfclap
	key = "golfclap"
	label = "Вяло похлопать"
	key_third_person = "golfclaps"
	message = "вяло хлопает в ладоши, явно без восторга."
	emote_flags = EMOTE_RESTRAINT_CHECK
	sound = 'sound/misc/golfclap.ogg'

/datum/emote/living/carbon/human/pout
	key = "pout"
	label = "Надуть губы"
	key_third_person = "pouts"
	message = "надувает губы."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/scream
	key = "scream"
	bubble_state = "scream"
	label = "Закричать"
	key_third_person = "screams"
	message = "кричит!"
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/scream/get_sound(mob/living/carbon/human/user)
	if(!user.species)
		return
	if(user.species.screams[user.gender])
		return user.species.screams[user.gender]
	if(user.species.screams[NEUTER])
		return user.species.screams[NEUTER]

/datum/emote/living/carbon/human/whimper
	key = "whimper"
	label = "Захныкать"
	message = "тихо хнычет."
	key_third_person = "whimpers"
	bubble_state = "scream"

/datum/emote/living/carbon/human/medic
	key = "medic"
	bubble_state = "medic"
	label = "Позвать медика"
	message = "зовёт медика!"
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
	SEND_GLOBAL_SIGNAL(COMSIG_GLOB_MOB_CALL_MEDIC, user)

/datum/emote/living/carbon/human/pain
	key = "pain"
	bubble_state = "pain"
	label = "Вскрикнуть от боли"
	message = "вскрикивает от боли!"
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/pain/get_sound(mob/living/carbon/human/user)
	if(!user.species)
		return
	if(user.species.paincries[user.gender])
		return user.species.paincries[user.gender]
	if(user.species.paincries[NEUTER])
		return user.species.paincries[NEUTER]

/datum/emote/living/carbon/human/gored
	key = "gored"
	bubble_state = "pain"
	label = "Захлебнуться от боли"
	message = "захлёбывается от боли!"
	emote_type = EMOTE_AUDIBLE
	emote_flags = EMOTE_FORCED_AUDIO

/datum/emote/living/carbon/human/gored/get_sound(mob/living/carbon/human/user)
	if(!user.species)
		return
	if(user.species.goredcries[user.gender])
		return user.species.goredcries[user.gender]
	if(user.species.goredcries[NEUTER])
		return user.species.goredcries[NEUTER]

/datum/emote/living/carbon/human/burstscream
	key = "burstscream"
	bubble_state = "pain"
	label = "Крик агонии"
	message = "кричит в агонии!"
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
	label = "Свистнуть"
	key_third_person = "whistles"
	message = "свистит."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/human/whistle/get_sound(mob/living/user)
	if(isrobot(user))
		return
	return 'sound/voice/human/whistle1.ogg'

/datum/emote/living/carbon/human/crack
	key = "crack"
	label = "Хрустнуть пальцами"
	key_third_person = "cracks"
	message = "хрустит костяшками пальцев."
	emote_type = EMOTE_AUDIBLE
	emote_flags = EMOTE_RESTRAINT_CHECK|EMOTE_MUZZLE_IGNORE|EMOTE_ARMS_CHECK
	sound = 'sound/misc/sound_misc_knuckles.ogg'

/datum/emote/living/carbon/human/trick
	key = "trick"
	label = "Показать трюк"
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
	label = "Кольцо пальцами"
	key_third_person = "circles"
	emote_flags = EMOTE_RESTRAINT_CHECK|EMOTE_ARMS_CHECK

/datum/emote/living/carbon/human/circle/run_emote(mob/user, params, type_override, intentional, prefix)
	. = ..()
	var/obj/item/hand_item/circlegame/circle = new(user)
	if(user.put_in_hands(circle))
		to_chat(user, span_notice("Вы складываете пальцы в кольцо."))
	else
		to_chat(user, span_warning("Нужна свободная рука, чтобы сложить пальцы в кольцо."))


/datum/emote/living/carbon/human/rapidblink_eyes
	key = "rapidblink"
	label = "Часто моргать"
	message = "часто моргает."

/datum/emote/living/carbon/human/closeeyes_eyes
	key = "closeeyes"
	label = "Закрыть глаза"
	message = "закрывает глаза."

/datum/emote/living/carbon/human/openeyes_eyes
	key = "openeyes"
	label = "Открыть глаза"
	message = "открывает глаза."
