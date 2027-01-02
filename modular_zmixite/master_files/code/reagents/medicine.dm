/datum/reagent/medicine/coagulant/fabricated
	name = "Fabricated Coagulant"

/datum/reagent/medicine/morphine/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(!ishuman(affected_mob))
		return
	var/mob/living/carbon/human/human_mob = affected_mob
	var/datum/component/physiology/physio = human_mob.ensure_med_physiology()
	physio?.adjust_opiate_load(1.6 * seconds_per_tick * metabolization_ratio)

/datum/reagent/medicine/lidocaine/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(!ishuman(affected_mob))
		return
	var/mob/living/carbon/human/human_mob = affected_mob
	var/datum/component/physiology/physio = human_mob.ensure_med_physiology()
	physio?.adjust_opiate_load(1.3 * seconds_per_tick * metabolization_ratio)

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

/datum/reagent/medicine/cryoxadone/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(!ishuman(affected_mob) || affected_mob.bodytemperature >= T0C)
		return
	var/mob/living/carbon/human/human_mob = affected_mob
	if(!human_mob.is_med_rework_bio())
		return
	for(var/obj/item/bodypart/limb as anything in human_mob.bodyparts)
		var/datum/component/med_infection/infection = limb.GetComponent(/datum/component/med_infection)
		if(!infection)
			continue
		infection.adjust_level(-3.5 * seconds_per_tick * metabolization_ratio)
		infection.add_sanitization(3 * seconds_per_tick * metabolization_ratio)

/datum/reagent/medicine/spaceacillin/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(!ishuman(affected_mob))
		return
	var/mob/living/carbon/human/human_mob = affected_mob
	var/datum/component/physiology/physio = human_mob.ensure_med_physiology()
	var/boost = human_mob.IsSleeping() ? 0.6 : 0.35
	physio?.adjust_immunity(boost * seconds_per_tick * metabolization_ratio)
