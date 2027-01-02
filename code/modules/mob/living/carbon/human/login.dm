/mob/living/carbon/human/Login()
	. = ..()
	med_hud_set_status() //clears the SSD icon set before the key arrived, godmode mobs never refresh it themselves

	if(HAS_TRAIT(src, TRAIT_IS_RESURRECTING))
		to_chat(src, span_notice("You are resurrecting, hold still..."))

	if(SStts.tts_enabled && !voice)
		voice = random_tts_voice()
