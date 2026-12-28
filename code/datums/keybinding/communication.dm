/datum/keybinding/client/communication
	category = CATEGORY_COMMUNICATION
	var/channel

/datum/keybinding/client/communication/down(client/user)
	. = ..()
	if(.)
		return
	winset(user, null, "command=[user.tgui_say_create_open_command(channel)]")
	return TRUE

/datum/keybinding/client/communication/say
	hotkey_keys = list("T")
	name = SAY_CHANNEL
	channel = SAY_CHANNEL
	full_name = "IC Say"
	keybind_signal = COMSIG_KB_CLIENT_SAY_DOWN

/datum/keybinding/client/communication/radio
	hotkey_keys = list("Y")
	name = RADIO_CHANNEL
	channel = RADIO_CHANNEL
	full_name = "Common Radio (;)"
	keybind_signal = COMSIG_KB_CLIENT_RADIO_DOWN

/datum/keybinding/client/communication/squad_radio
	hotkey_keys = list("Unbound")
	name = SQUAD_RADIO_CHANNEL
	channel = SQUAD_RADIO_CHANNEL
	full_name = "Squad Radio (:h)"
	keybind_signal = COMSIG_KB_CLIENT_SQUAD_RADIO_DOWN

/datum/keybinding/client/communication/radio_requisitions
	hotkey_keys = list("Unbound")
	name = RADIO_CHANNEL_REQUISITIONS
	channel = RADIO_CHANNEL_REQUISITIONS
	full_name = "Requisitions Radio (:u)"
	keybind_signal = COMSIG_KB_CLIENT_RADIO_REQUISITIONS_DOWN

/datum/keybinding/client/communication/radio_engineering
	hotkey_keys = list("Unbound")
	name = RADIO_CHANNEL_ENGINEERING
	channel = RADIO_CHANNEL_ENGINEERING
	full_name = "Engineering Radio (:e)"
	keybind_signal = COMSIG_KB_CLIENT_RADIO_ENGINEERING_DOWN

/datum/keybinding/client/communication/radio_medical
	hotkey_keys = list("Unbound")
	name = RADIO_CHANNEL_MEDICAL
	channel = RADIO_CHANNEL_MEDICAL
	full_name = "Medical Radio (:m)"
	keybind_signal = COMSIG_KB_CLIENT_RADIO_MEDICAL_DOWN

/datum/keybinding/client/communication/radio_command
	hotkey_keys = list("Unbound")
	name = RADIO_CHANNEL_COMMAND
	channel = RADIO_CHANNEL_COMMAND
	full_name = "Command Radio (:v)"
	keybind_signal = COMSIG_KB_CLIENT_RADIO_COMMAND_DOWN

/datum/keybinding/client/communication/radio_cas
	hotkey_keys = list("Unbound")
	name = RADIO_CHANNEL_CAS
	channel = RADIO_CHANNEL_CAS
	full_name = "Fire Support Radio (:s)"
	keybind_signal = COMSIG_KB_CLIENT_RADIO_CAS_DOWN

/datum/keybinding/client/communication/ooc
	hotkey_keys = list("O")
	name = OOC_CHANNEL
	channel = OOC_CHANNEL
	full_name = "Out Of Character Say (OOC)"
	keybind_signal = COMSIG_KB_CLIENT_OOC_DOWN

/datum/keybinding/client/communication/me
	hotkey_keys = list("M")
	name = ME_CHANNEL
	channel = ME_CHANNEL
	full_name = "Custom Emote (/Me)"
	keybind_signal = COMSIG_KB_CLIENT_ME_DOWN

/datum/keybinding/client/communication/xooc
	name = XOOC_CHANNEL
	channel = XOOC_CHANNEL
	full_name = "Xeno OOC(XOOC)"
	keybind_signal = COMSIG_KB_CLIENT_XOOC_DOWN

/datum/keybinding/client/communication/mooc
	name = MOOC_CHANNEL
	channel = MOOC_CHANNEL
	full_name = "Marine OOC(MOOC)"
	keybind_signal = COMSIG_KB_CLIENT_MOOC_DOWN

/datum/keybinding/client/communication/looc
	name = LOOC_CHANNEL
	channel = LOOC_CHANNEL
	full_name = "Local OOC(LOOC)"
	keybind_signal = COMSIG_KB_CLIENT_LOOC_DOWN
