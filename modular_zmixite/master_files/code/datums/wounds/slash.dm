/datum/wound/slash/flesh/wound_injury(datum/wound/slash/flesh/old_wound = null, attack_direction = null)
	. = ..()
	if(ishuman(victim) && limb)
		var/mob/living/carbon/human/human_victim = victim
		if(human_victim.is_med_rework_bio())
			limb.ensure_med_infection(max(severity * 3, 2), 0.04 + (severity * 0.02))
