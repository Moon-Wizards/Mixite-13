/datum/wound/pierce/bleed/wound_injury(datum/wound/old_wound = null, attack_direction = null)
	. = ..()
	if(ishuman(victim) && limb)
		var/mob/living/carbon/human/human_victim = victim
		if(human_victim.is_med_rework_bio())
			limb.ensure_med_infection(max(severity * 4, 3), 0.05 + (severity * 0.02))
