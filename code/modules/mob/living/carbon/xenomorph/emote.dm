/datum/emote/living/carbon/xenomorph
	mob_type_allowed_typecache = /mob/living/carbon/xenomorph
	mob_type_blacklist_typecache = list(/mob/living/carbon/xenomorph/hellhound)
	var/predalien_sound

/datum/emote/living/carbon/xenomorph/get_sound(mob/living/user)
	. = ..()

	if(ispredalien(user) && predalien_sound)
		. = predalien_sound


/datum/emote/living/carbon/xenomorph/growl
	key = "growl"
	label = "Рычание"
	key_third_person = "growls"
	message = "рычит!"
	emote_type = EMOTE_AUDIBLE
	predalien_sound = 'sound/voice/alien/predalien/growl.ogg'
	sound = 'sound/voice/alien/growl1.ogg'


/datum/emote/living/carbon/xenomorph/growl/one
	key = "growl1"
	label = "Рычание 1"
	sound = 'sound/voice/alien/growl1.ogg'


/datum/emote/living/carbon/xenomorph/growl/two
	key = "growl2"
	label = "Рычание 2"
	sound = 'sound/voice/alien/growl2.ogg'


/datum/emote/living/carbon/xenomorph/growl/three
	key = "growl3"
	label = "Рычание 3"
	sound = 'sound/voice/alien/growl3.ogg'


/datum/emote/living/carbon/xenomorph/hiss
	key = "hiss"
	label = "Шипение"
	key_third_person = "hisses"
	message = "шипит!"
	emote_type = EMOTE_AUDIBLE
	predalien_sound = 'sound/voice/alien/predalien/hiss.ogg'
	sound = 'sound/voice/alien/hiss1.ogg'


/datum/emote/living/carbon/xenomorph/hiss/one
	key = "hiss1"
	label = "Шипение 1"
	sound = 'sound/voice/alien/hiss1.ogg'


/datum/emote/living/carbon/xenomorph/hiss/two
	key = "hiss2"
	label = "Шипение 2"
	sound = 'sound/voice/alien/hiss2.ogg'


/datum/emote/living/carbon/xenomorph/hiss/three
	key = "hiss3"
	label = "Шипение 3"
	sound = 'sound/voice/alien/hiss3.ogg'


/datum/emote/living/carbon/xenomorph/needhelp
	key = "needhelp"
	label = "Зов о помощи"
	key_third_person = "needshelp"
	message = "зовёт на помощь!"
	emote_type = EMOTE_AUDIBLE
	sound = 'sound/voice/alien/help1.ogg'


/datum/emote/living/carbon/xenomorph/needhelp/one
	key = "needhelp1"
	label = "Зов о помощи 1"
	sound = 'sound/voice/alien/help1.ogg'


/datum/emote/living/carbon/xenomorph/needhelp/two
	key = "needhelp2"
	label = "Зов о помощи 2"
	sound = 'sound/voice/alien/help2.ogg'


/datum/emote/living/carbon/xenomorph/roar
	key = "roar"
	label = "Рёв"
	key_third_person = "roars"
	message = "Издаёт рёв!"
	emote_type = EMOTE_AUDIBLE
	predalien_sound = 'sound/voice/alien/predalien/roar.ogg'
	sound = 'sound/voice/alien/roar1.ogg'


/datum/emote/living/carbon/xenomorph/roar/one
	key = "roar1"
	label = "Рёв 1"
	sound = 'sound/voice/alien/roar1.ogg'


/datum/emote/living/carbon/xenomorph/roar/two
	key = "roar2"
	label = "Рёв 2"
	sound = 'sound/voice/alien/roar2.ogg'


/datum/emote/living/carbon/xenomorph/roar/three
	key = "roar3"
	label = "Рёв 3"
	sound = 'sound/voice/alien/roar3.ogg'


/datum/emote/living/carbon/xenomorph/roar/four
	key = "roar4"
	label = "Рёв 4"
	sound = 'sound/voice/alien/roar4.ogg'


/datum/emote/living/carbon/xenomorph/roar/five
	key = "roar5"
	label = "Рёв 5"
	sound = 'sound/voice/alien/roar5.ogg'


/datum/emote/living/carbon/xenomorph/roar/six
	key = "roar6"
	label = "Рёв 6"
	sound = 'sound/voice/alien/roar6.ogg'


/datum/emote/living/carbon/xenomorph/tail
	key = "tail"
	label = "Взмах хвостом"
	key_third_person = "tailsweeps"
	message = "взмахивает хвостом."
	emote_type = EMOTE_AUDIBLE
	sound = 'sound/effects/alien/tail_swipe1.ogg'


/datum/emote/living/carbon/xenomorph/tail/one
	key = "tail1"
	label = "Взмах хвостом 1"
	sound = 'sound/effects/alien/tail_swipe1.ogg'


/datum/emote/living/carbon/xenomorph/tail/two
	key = "tail2"
	label = "Взмах хвостом 2"
	sound = 'sound/effects/alien/tail_swipe2.ogg'


/datum/emote/living/carbon/xenomorph/tail/three
	key = "tail3"
	label = "Взмах хвостом 3"
	sound = 'sound/effects/alien/tail_swipe3.ogg'


/datum/emote/living/carbon/xenomorph/run_emote(mob/user, params, type_override, intentional = FALSE, prefix)
	if(istype(user, /mob/living/carbon/xenomorph/larva))
		playsound(user.loc, SFX_ALIEN_ROAR_LARVA, 15, FALSE, SHORT_SOUND_RANGE)
	else
		return ..()
