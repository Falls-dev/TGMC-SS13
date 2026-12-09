/// Test that `TGUI_CREATE_MESSAGE` is correctly implemented
/datum/unit_test/tgui_create_message

/datum/unit_test/tgui_create_message/Run()
	var/type = "something/here"
	var/list/payload = list(
		"name" = "Terry McTider",
		"heads_caved" = 100,
		"accomplishments" = list(
			"nothing",
			"literally nothing",
			list(
				"something" = "just kidding",
			),
		),
	)

	var/message = TGUI_CREATE_MESSAGE(type, payload)

	// Ensure consistent output to compare by performing a round-trip.
	var/output = json_encode(json_decode(url_decode(message)))

	var/expected = json_encode(list(
		"type" = type,
		"payload" = payload,
	))

	TEST_ASSERT_EQUAL(expected, output, "TGUI_CREATE_MESSAGE didn't round trip properly")

/datum/unit_test/tgui_incoming_message/Run()
	var/list/decoded = tgui_decode_payload({"{"count":3}"}, 32, TRUE)
	TEST_ASSERT_EQUAL(decoded?["count"], 3, "An object action payload should decode")
	TEST_ASSERT(islist(tgui_decode_payload(@"[1,2]", 32)), "Chat resend can still send an array")
	TEST_ASSERT_NULL(tgui_decode_payload(@"[1,2]", 32, TRUE), "Action payloads must be objects")
	TEST_ASSERT_NULL(tgui_decode_payload("{", 32, TRUE), "Malformed JSON should be rejected")
	TEST_ASSERT_NULL(tgui_decode_payload("{}", 1, TRUE), "Payloads above the byte limit should be rejected")
