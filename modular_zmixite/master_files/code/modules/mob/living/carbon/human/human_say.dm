/mob/living/carbon/human/say(
	message,
	bubble_type,
	list/spans = list(),
	sanitize = TRUE,
	datum/language/language,
	ignore_spam = FALSE,
	forced,
	filterproof = FALSE,
	message_range = 7,
	datum/saymode/saymode,
	list/message_mods = list(),
)
	var/datum/quirk/item_quirk/asthma/asthma = get_quirk(/datum/quirk/item_quirk/asthma)
	if(asthma?.current_attack && message && message[1] != "*")
		message_range = min(message_range, WHISPER_RANGE)
		message_mods[WHISPER_MODE] = MODE_WHISPER
		message_mods[SAY_MOD_VERB] = "wheezes"

	var/obj/item/bodypart/head/head = get_bodypart(BODY_ZONE_HEAD)
	if(istype(head) && HAS_TRAIT(head, TRAIT_QUARRYMED_MISSING_JAW) && message && message[1] != "*")
		var/static/regex/jawless_lower = new("\[bpmfvtdnlrsz]+", "g")
		var/static/regex/jawless_upper = new("\[BPMFVTDNLRSZ]+", "g")
		message = jawless_lower.Replace(message, "uh")
		message = jawless_upper.Replace(message, "UH")
		message_mods[SAY_MOD_VERB] = "slurs"

	return ..()
