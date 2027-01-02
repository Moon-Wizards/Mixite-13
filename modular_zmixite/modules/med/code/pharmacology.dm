/// Raises vascular tone and blood pressure to counter hypotension.
/datum/reagent/medicine/vasopressin
	name = "Vasopressin"
	description = "A vasoconstrictor hormone used to raise blood pressure in patients suffering severe hypotension."
	color = "#d64545"
	taste_description = "bitter chalk"
	ph = 7.4
	metabolization_rate = 0.35 * REAGENTS_METABOLISM
	overdose_threshold = 20

/datum/reagent/medicine/vasopressin/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(!ishuman(affected_mob))
		return
	var/mob/living/carbon/human/human_mob = affected_mob
	var/datum/component/physiology/physio = human_mob.ensure_med_physiology()
	physio?.adjust_vascular_tone(0.08 * seconds_per_tick * metabolization_ratio)

/datum/reagent/medicine/vasopressin/overdose_process(mob/living/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(!ishuman(affected_mob))
		return
	var/mob/living/carbon/human/human_mob = affected_mob
	var/datum/component/physiology/physio = human_mob.ensure_med_physiology()
	physio?.adjust_vascular_tone(0.1 * seconds_per_tick * metabolization_ratio)
	human_mob.adjust_oxy_loss(0.4 * seconds_per_tick * metabolization_ratio)

/// Lowers vascular tone and blood pressure to counter hypertension.
/datum/reagent/medicine/sodium_nitroprusside
	name = "Sodium Nitroprusside"
	description = "A potent vasodilator used to rapidly lower dangerously elevated blood pressure."
	color = "#4a90d9"
	taste_description = "metallic salt"
	ph = 7.0
	metabolization_rate = 0.35 * REAGENTS_METABOLISM
	overdose_threshold = 15
	inverse_chem = /datum/reagent/toxin/cyanide
	inverse_chem_val = 0.25

/datum/reagent/medicine/sodium_nitroprusside/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(!ishuman(affected_mob))
		return
	var/mob/living/carbon/human/human_mob = affected_mob
	var/datum/component/physiology/physio = human_mob.ensure_med_physiology()
	physio?.adjust_vascular_tone(-0.08 * seconds_per_tick * metabolization_ratio)

/datum/reagent/medicine/sodium_nitroprusside/overdose_process(mob/living/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(!ishuman(affected_mob))
		return
	var/mob/living/carbon/human/human_mob = affected_mob
	var/datum/component/physiology/physio = human_mob.ensure_med_physiology()
	physio?.adjust_vascular_tone(-0.12 * seconds_per_tick * metabolization_ratio)
	human_mob.adjust_tox_loss(0.5 * seconds_per_tick * metabolization_ratio)

/// Thins blood viscosity and dissolves pulmonary embolisms at the cost of slower clotting.
/datum/reagent/medicine/streptokinase
	name = "Streptokinase"
	description = "An anticoagulant enzyme that reduces blood viscosity and breaks down pulmonary embolisms."
	color = "#f2c14e"
	taste_description = "sour syrup"
	ph = 7.0
	metabolization_rate = 0.3 * REAGENTS_METABOLISM
	overdose_threshold = 20
	inverse_chem = /datum/reagent/toxin
	inverse_chem_val = 0.2

/datum/reagent/medicine/streptokinase/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(!ishuman(affected_mob))
		return
	var/mob/living/carbon/human/human_mob = affected_mob
	var/datum/component/physiology/physio = human_mob.ensure_med_physiology()
	if(!physio)
		return
	physio.adjust_viscosity(-0.09 * seconds_per_tick * metabolization_ratio)
	if(physio.pulmonary_embolism && physio.blood_viscosity <= MED_VISCOSITY_NORMAL + 0.25)
		physio.pulmonary_embolism = FALSE
		to_chat(affected_mob, span_green("The crushing pressure in your chest finally begins to ease."))

/datum/reagent/medicine/streptokinase/overdose_process(mob/living/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(!ishuman(affected_mob))
		return
	var/mob/living/carbon/human/human_mob = affected_mob
	var/datum/component/physiology/physio = human_mob.ensure_med_physiology()
	physio?.adjust_viscosity(-0.1 * seconds_per_tick * metabolization_ratio)
	human_mob.adjust_tox_loss(0.35 * seconds_per_tick * metabolization_ratio)

/// Rapidly clots bleeding wounds while raising blood viscosity.
/datum/reagent/medicine/procoagulant
	name = "Procoagulant Concentrate"
	description = "A high-strength clotting agent that seals active bleeds rapidly but thickens the blood."
	color = "#8b1e3f"
	taste_description = "iron and starch"
	ph = 6.8
	metabolization_rate = 0.4 * REAGENTS_METABOLISM
	overdose_threshold = 15

/datum/reagent/medicine/procoagulant/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(!ishuman(affected_mob))
		return
	var/mob/living/carbon/human/human_mob = affected_mob
	var/datum/component/physiology/physio = human_mob.ensure_med_physiology()
	physio?.adjust_viscosity(0.06 * seconds_per_tick * metabolization_ratio)
	for(var/datum/wound/wound as anything in human_mob.all_wounds)
		if(wound.blood_flow > 0)
			wound.adjust_blood_flow(-0.4 * seconds_per_tick * metabolization_ratio)

/datum/reagent/medicine/procoagulant/overdose_process(mob/living/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(!ishuman(affected_mob))
		return
	var/mob/living/carbon/human/human_mob = affected_mob
	var/datum/component/physiology/physio = human_mob.ensure_med_physiology()
	physio?.adjust_viscosity(0.1 * seconds_per_tick * metabolization_ratio)

/datum/chemical_reaction/medicine/vasopressin
	results = list(/datum/reagent/medicine/vasopressin = 3)
	required_reagents = list(
		/datum/reagent/medicine/epinephrine = 1,
		/datum/reagent/water/salt = 1,
		/datum/reagent/oxygen = 1,
	)
	reaction_tags = REACTION_TAG_EASY | REACTION_TAG_HEALING

/datum/chemical_reaction/medicine/procoagulant
	results = list(/datum/reagent/medicine/procoagulant = 3)
	required_reagents = list(
		/datum/reagent/iron = 1,
		/datum/reagent/consumable/sugar = 1,
		/datum/reagent/water/salt = 1,
	)
	reaction_tags = REACTION_TAG_EASY | REACTION_TAG_HEALING

/// Heated pH-sensitive reaction producing sodium nitroprusside.
/datum/chemical_reaction/medicine/sodium_nitroprusside
	results = list(/datum/reagent/medicine/sodium_nitroprusside = 3)
	required_reagents = list(
		/datum/reagent/sodium = 1,
		/datum/reagent/iron = 1,
		/datum/reagent/nitrogen = 1,
		/datum/reagent/oxygen = 1,
	)
	required_temp = 375
	optimal_temp = 410
	overheat_temp = 480
	optimal_ph_min = 5.5
	optimal_ph_max = 8.5
	reaction_tags = REACTION_TAG_MODERATE | REACTION_TAG_HEALING

/datum/chemical_reaction/medicine/streptokinase
	results = list(/datum/reagent/medicine/streptokinase = 3)
	required_reagents = list(
		/datum/reagent/water = 1,
		/datum/reagent/phenol = 1,
		/datum/reagent/nitrogen = 1,
	)
	required_temp = 380
	optimal_temp = 420
	overheat_temp = 490
	optimal_ph_min = 6.0
	optimal_ph_max = 8.0
	reaction_tags = REACTION_TAG_MODERATE | REACTION_TAG_HEALING
