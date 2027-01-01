/datum/emote/living/carbon/robot // isn't actually robot only
	mob_type_allowed_typecache = list(/mob/living/carbon/human/species/robot, /mob/living/carbon/human/species/synthetic)

/datum/emote/living/carbon/robot/dwoop
	key = "dwoop"
	label = "Радостный писк"
	key_third_person = "dwoops"
	message = "радостно пищит!"
	emote_type = EMOTE_AUDIBLE
	sound = 'sound/voice/robotic/dwoop.ogg'

/datum/emote/living/carbon/robot/yes
	key = "yes"
	label = "Подтверждение"
	message = "издаёт утвердительный сигнал."
	emote_type = EMOTE_AUDIBLE
	sound = 'sound/voice/robotic/synth_yes.ogg'

/datum/emote/living/carbon/robot/no
	key = "no"
	label = "Отказ"
	message = "издаёт отрицательный сигнал."
	emote_type = EMOTE_AUDIBLE
	sound = 'sound/voice/robotic/synth_no.ogg'

/datum/emote/living/carbon/robot/buzz
	key = "buzz"
	label = "Жужжание"
	key_third_person = "buzzes"
	message = "жужжит."
	message_param = "жужжит в сторону %t."
	emote_type = EMOTE_AUDIBLE
	sound = 'sound/machines/buzz-sigh.ogg'

/datum/emote/living/carbon/robot/buzz2
	key = "buzz2"
	label = "Двойное жужжание"
	message = "дважды жужжит."
	message_param = "дважды жужжит в сторону %t."
	emote_type = EMOTE_AUDIBLE
	sound = 'sound/machines/buzz-two.ogg'

/datum/emote/living/carbon/robot/beep
	key = "beep"
	label = "Резкий писк"
	message = "резко пищит."
	message_param = "резко пищит в сторону %t."
	emote_type = EMOTE_AUDIBLE
	sound = 'sound/machines/twobeep.ogg'

/datum/emote/living/carbon/robot/chime
	key = "chime"
	label = "Перезвон"
	key_third_person = "chimes"
	message = "издаёт мелодичный звон."
	emote_type = EMOTE_AUDIBLE
	sound = 'sound/machines/chime.ogg'

/datum/emote/living/carbon/robot/honk
	key = "honk"
	label = "Гудок"
	key_third_person = "honks"
	message = "гудит."
	emote_type = EMOTE_AUDIBLE
	sound = 'sound/items/bikehorn.ogg'

/datum/emote/living/carbon/robot/ping
	key = "ping"
	label = "Звонкий сигнал"
	key_third_person = "pings"
	message = "издаёт звонкий сигнал."
	emote_type = EMOTE_AUDIBLE
	sound = 'sound/machines/ping.ogg'

/datum/emote/living/carbon/robot/sad
	key = "sad"
	label = "Грустный тромбон"
	message = "проигрывает грустную мелодию на тромбоне…"
	emote_type = EMOTE_AUDIBLE
	sound = 'sound/misc/sadtrombone.ogg'

/datum/emote/living/carbon/robot/warn
	key = "warn"
	label = "Сигнал тревоги"
	key_third_person = "warns"
	message = "включает сирену!"
	emote_type = EMOTE_AUDIBLE
	sound = 'sound/machines/warning-buzzer.ogg'

/datum/emote/living/carbon/robot/laughtrack
	key = "laughtrack"
	label = "Закадровый смех"
	message = "воспроизводит закадровый смех."
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/carbon/robot/laughtrack/get_sound(mob/living/user)
	return pick('sound/voice/robotic/sitcomLaugh1.ogg', 'sound/voice/robotic/sitcomLaugh2.ogg')

/datum/emote/living/carbon/robot/sneeze/get_sound(mob/living/user)
	return
