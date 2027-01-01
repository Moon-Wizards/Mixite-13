/datum/component/edible/CanConsume(mob/living/carbon/eater, mob/living/feeder)
	if(ishuman(eater) && eater == feeder)
		var/obj/item/bodypart/head/head = eater.get_bodypart(BODY_ZONE_HEAD)
		if(istype(head) && HAS_TRAIT(head, TRAIT_QUARRYMED_MISSING_JAW))
			to_chat(eater, span_warning("Your lower jaw is missing, someone else will have to feed you!"))
			eater.balloon_alert(eater, "need help eating!")
			return FALSE
	return ..()
