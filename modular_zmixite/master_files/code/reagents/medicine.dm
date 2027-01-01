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

/datum/reagent/medicine/sansufentanyl/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(!ishuman(affected_mob))
		return
	var/mob/living/carbon/human/human_mob = affected_mob
	var/datum/component/physiology/physio = human_mob.ensure_med_physiology()
	physio?.adjust_opiate_load(0.9 * seconds_per_tick * metabolization_ratio)

/datum/reagent/medicine/sansufentanyl_base/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(!ishuman(affected_mob))
		return
	var/mob/living/carbon/human/human_mob = affected_mob
	var/datum/component/physiology/physio = human_mob.ensure_med_physiology()
	physio?.adjust_opiate_load(3.5 * seconds_per_tick * metabolization_ratio)

/datum/reagent/drug/opium/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(!ishuman(affected_mob))
		return
	var/mob/living/carbon/human/human_mob = affected_mob
	var/datum/component/physiology/physio = human_mob.ensure_med_physiology()
	physio?.adjust_opiate_load(1.2 * seconds_per_tick * metabolization_ratio)

/datum/reagent/drug/opium/heroin/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(!ishuman(affected_mob))
		return
	var/mob/living/carbon/human/human_mob = affected_mob
	var/datum/component/physiology/physio = human_mob.ensure_med_physiology()
	physio?.adjust_opiate_load(1.2 * seconds_per_tick * metabolization_ratio)

/datum/reagent/drug/opium/blacktar/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(!ishuman(affected_mob))
		return
	var/mob/living/carbon/human/human_mob = affected_mob
	var/datum/component/physiology/physio = human_mob.ensure_med_physiology()
	physio?.adjust_opiate_load(0.9 * seconds_per_tick * metabolization_ratio)

/datum/reagent/drug/krokodil/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(!ishuman(affected_mob))
		return
	var/mob/living/carbon/human/human_mob = affected_mob
	var/datum/component/physiology/physio = human_mob.ensure_med_physiology()
	physio?.adjust_opiate_load(2.6 * seconds_per_tick * metabolization_ratio)

/datum/reagent/toxin/fentanyl/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(!ishuman(affected_mob))
		return
	var/mob/living/carbon/human/human_mob = affected_mob
	var/datum/component/physiology/physio = human_mob.ensure_med_physiology()
	physio?.adjust_opiate_load(4.5 * seconds_per_tick * metabolization_ratio)

/datum/reagent/medicine/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(!ishuman(affected_mob))
		return
	if(istype(src, /datum/reagent/medicine/c2/multiver) || istype(src, /datum/reagent/medicine/salglu_solution))
		return
	var/mob/living/carbon/human/human_mob = affected_mob
	var/datum/component/physiology/physio = human_mob.ensure_med_physiology()
	if(!physio)
		return
	var/med_count = 0
	for(var/datum/reagent/medicine/med in human_mob.reagents.reagent_list)
		if(!istype(med, /datum/reagent/medicine/c2/multiver) && !istype(med, /datum/reagent/medicine/salglu_solution))
			med_count += 1
	var/dose_gain = 0.12
	if(volume > 10)
		dose_gain += (volume - 10) * 0.04
	if(med_count > 2)
		dose_gain += (med_count - 2) * 0.2
	physio.adjust_gut_sickness(dose_gain * seconds_per_tick * metabolization_ratio)

/datum/reagent/medicine/c2/multiver/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(!ishuman(affected_mob))
		return
	var/mob/living/carbon/human/human_mob = affected_mob
	var/datum/component/physiology/physio = human_mob.ensure_med_physiology()
	physio?.adjust_gut_sickness(-2.5 * seconds_per_tick * metabolization_ratio)

/datum/reagent/medicine/salglu_solution/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(!ishuman(affected_mob))
		return
	var/mob/living/carbon/human/human_mob = affected_mob
	var/datum/component/physiology/physio = human_mob.ensure_med_physiology()
	physio?.adjust_gut_sickness(-1.2 * seconds_per_tick * metabolization_ratio)

/datum/reagent/consumable/milk/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(!ishuman(affected_mob))
		return
	var/mob/living/carbon/human/human_mob = affected_mob
	var/datum/component/physiology/physio = human_mob.ensure_med_physiology()
	physio?.adjust_gut_sickness(-1.0 * seconds_per_tick * metabolization_ratio)
