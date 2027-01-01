/datum/reagent/medicine/coagulant/fabricated
	name = "Fabricated Coagulant"

/datum/reagent/medicine/morphine/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(!ishuman(affected_mob))
		return
	var/mob/living/carbon/human/human_mob = affected_mob
	var/datum/component/physiology/physio = human_mob.ensure_med_physiology()
	physio?.adjust_opiate_load(1.6 * seconds_per_tick * metabolization_ratio)

/datum/reagent/medicine/coagulant/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(!ishuman(affected_mob))
		return
	var/mob/living/carbon/human/human_mob = affected_mob
	var/datum/component/physiology/physio = human_mob.ensure_med_physiology()
	physio?.adjust_viscosity(0.03 * seconds_per_tick * metabolization_ratio)

/datum/reagent/medicine/epinephrine/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(!ishuman(affected_mob))
		return
	var/mob/living/carbon/human/human_mob = affected_mob
	var/datum/component/physiology/physio = human_mob.ensure_med_physiology()
	physio?.adjust_vascular_tone(0.04 * seconds_per_tick * metabolization_ratio)

/datum/reagent/medicine/atropine/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(!ishuman(affected_mob))
		return
	var/mob/living/carbon/human/human_mob = affected_mob
	var/datum/component/physiology/physio = human_mob.ensure_med_physiology()
	physio?.adjust_vascular_tone(0.03 * seconds_per_tick * metabolization_ratio)
