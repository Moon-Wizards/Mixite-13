/datum/wound/burn/flesh/handle_process(seconds_per_tick)
	if(ishuman(victim) && !HAS_TRAIT(victim, TRAIT_STASIS))
		var/mob/living/carbon/human/human_victim = victim
		if(human_victim.is_med_rework_bio() && limb && (infection > 0 || sanitization > 0 || infection_rate > 0))
			limb.ensure_med_infection(max(infection, 2), max(infection_rate, 0.08), sanitization)
			infection = 0
			sanitization = 0
	return ..()
