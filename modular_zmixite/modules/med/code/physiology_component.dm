/// Opt-in physiological simulation component for biological humanoids.
/datum/component/physiology
	dupe_mode = COMPONENT_DUPE_UNIQUE

	/// Systolic blood pressure estimate in mmHg.
	var/blood_pressure = MED_BP_NORMAL
	/// Heart rate in beats per minute.
	var/heart_rate = MED_HR_NORMAL
	/// Blood oxygen saturation (0-100%).
	var/spo2 = MED_SPO2_NORMAL
	/// Relative blood viscosity multiplier (1.0 is normal).
	var/blood_viscosity = MED_VISCOSITY_NORMAL
	/// Vascular tone modifier adjusted by blood pressure reagents.
	var/vascular_tone = MED_VASCULAR_TONE_NORMAL
	/// Dynamic immunity stat (0-200%).
	var/immunity = MED_IMMUNITY_NORMAL
	/// Gut sickness level (0-100%).
	var/gut_sickness = MED_GUT_SICKNESS_MIN
	/// Opiate receptor load in `op`.
	var/opiate_load = MED_OPIATE_MIN
	/// Current respiratory rate in breaths per minute.
	var/respiration_rate = 16
	/// Accumulated seconds since the last slow physiological update.
	var/slow_tick_accumulator = 0
	/// Remaining cooldown seconds before another warning message is sent.
	var/warning_cooldown = 0
	/// Whether the mob is currently suffering a pulmonary embolism.
	var/pulmonary_embolism = FALSE

/datum/component/physiology/Initialize()
	if(!ishuman(parent))
		return COMPONENT_INCOMPATIBLE

	var/mob/living/carbon/human/human_parent = parent
	if(!human_parent.is_med_rework_bio())
		return COMPONENT_INCOMPATIBLE

	RegisterSignal(parent, COMSIG_LIVING_LIFE, PROC_REF(on_life))
	RegisterSignal(parent, COMSIG_LIVING_DEATH, PROC_REF(on_death))
	RegisterSignal(parent, COMSIG_LIVING_REVIVE, PROC_REF(on_revive))
	RegisterSignal(parent, COMSIG_CARBON_LIMB_DAMAGED, PROC_REF(on_limb_damaged))

/datum/component/physiology/Destroy(force)
	UnregisterSignal(parent, list(COMSIG_LIVING_LIFE, COMSIG_LIVING_DEATH, COMSIG_LIVING_REVIVE, COMSIG_CARBON_LIMB_DAMAGED))
	return ..()

/// Returns if this human mob is eligible for biological physiology.
/mob/living/carbon/human/proc/is_med_rework_bio()
	if(isnull(dna?.species))
		return FALSE
	if(mob_biotypes & MOB_ROBOTIC)
		return FALSE
	if(dna.species.inherent_biotypes & MOB_ROBOTIC)
		return FALSE
	if(HAS_TRAIT(src, TRAIT_SYNTHETIC) || HAS_TRAIT(src, TRAIT_HOLOSYNTH))
		return FALSE
	if(HAS_TRAIT(src, TRAIT_NOBLOOD) || HAS_TRAIT(src, TRAIT_NOHUNGER))
		return FALSE
	if(HAS_TRAIT(src, TRAIT_GODMODE))
		return FALSE
	return TRUE

/// Ensures this human mob has a physiology component if eligible and returns it.
/mob/living/carbon/human/proc/ensure_med_physiology()
	if(!is_med_rework_bio())
		return null
	var/datum/component/physiology/existing = GetComponent(/datum/component/physiology)
	if(existing)
		return existing
	return AddComponent(/datum/component/physiology)

/datum/component/physiology/proc/on_death(mob/living/living_parent, gibbed)
	SIGNAL_HANDLER
	heart_rate = 0
	blood_pressure = 0
	respiration_rate = 0
	spo2 = 0

/// Triggers a missing lower jaw wound on severe single-hit head brute trauma.
/datum/component/physiology/proc/on_limb_damaged(mob/living/carbon/victim, obj/item/bodypart/limb, brute, burn)
	SIGNAL_HANDLER
	if(limb.body_zone != BODY_ZONE_HEAD || brute < 25)
		return
	if(locate(/datum/wound/disfigurement/missing_jaw) in limb.wounds)
		return
	var/chance = min(5 + ((brute - 25) * 0.6), 30)
	if(!prob(chance))
		return
	var/datum/wound/disfigurement/missing_jaw/jaw_wound = new()
	jaw_wound.apply_wound(limb, wound_source = "severe head trauma")

/// Resets physiology values back to nominal baselines on rejuvenation.
/datum/component/physiology/proc/on_revive(mob/living/living_parent, full_heal_flags)
	SIGNAL_HANDLER
	blood_pressure = MED_BP_NORMAL
	heart_rate = MED_HR_NORMAL
	spo2 = MED_SPO2_NORMAL
	blood_viscosity = MED_VISCOSITY_NORMAL
	vascular_tone = MED_VASCULAR_TONE_NORMAL
	immunity = MED_IMMUNITY_NORMAL
	gut_sickness = MED_GUT_SICKNESS_MIN
	opiate_load = MED_OPIATE_MIN
	respiration_rate = 16
	pulmonary_embolism = FALSE
	slow_tick_accumulator = 0
	warning_cooldown = 0

/datum/component/physiology/proc/on_life(mob/living/living_parent, seconds_per_tick, times_fired)
	SIGNAL_HANDLER
	var/mob/living/carbon/human/human_parent = living_parent
	if(human_parent.stat == DEAD)
		heart_rate = 0
		blood_pressure = 0
		respiration_rate = 0
		if(immunity > MED_IMMUNITY_MIN && !human_parent.has_reagent(/datum/reagent/toxin/formaldehyde, needs_metabolizing = FALSE))
			immunity = round(max(immunity - (2.5 * seconds_per_tick), MED_IMMUNITY_MIN), 0.1)

		SEND_SIGNAL(human_parent, COMSIG_MED_PHYSIOLOGY_UPDATED, src)
		return

	if(warning_cooldown > 0)
		warning_cooldown = max(warning_cooldown - seconds_per_tick, 0)

	if(opiate_load > MED_OPIATE_MIN)
		opiate_load = max(opiate_load - (MED_OPIATE_DECAY_PER_SEC * seconds_per_tick), MED_OPIATE_MIN)

	if(vascular_tone != MED_VASCULAR_TONE_NORMAL)
		var/tone_drift = 0.015 * seconds_per_tick
		if(vascular_tone > MED_VASCULAR_TONE_NORMAL)
			vascular_tone = max(vascular_tone - tone_drift, MED_VASCULAR_TONE_NORMAL)
		else
			vascular_tone = min(vascular_tone + tone_drift, MED_VASCULAR_TONE_NORMAL)

	slow_tick_accumulator += seconds_per_tick
	if(slow_tick_accumulator < MED_PHYSIO_SLOW_TICK_INTERVAL)
		return

	var/dt = slow_tick_accumulator
	slow_tick_accumulator = 0

	update_vitals(human_parent, dt)
	apply_vital_effects(human_parent, dt)
	SEND_SIGNAL(human_parent, COMSIG_MED_PHYSIOLOGY_UPDATED, src)

/// Recomputes dynamic vitals over the elapsed slow-tick delta time.
/datum/component/physiology/proc/update_vitals(mob/living/carbon/human/human_parent, dt)
	var/default_blood = human_parent.default_blood_volume || BLOOD_VOLUME_NORMAL
	var/blood_ratio = clamp(human_parent.blood_volume / default_blood, 0, 1.25)

	var/obj/item/organ/heart/heart = human_parent.get_organ_slot(ORGAN_SLOT_HEART)
	var/obj/item/organ/lungs/lungs = human_parent.get_organ_slot(ORGAN_SLOT_LUNGS)
	var/datum/component/hemothorax/hemo = human_parent.GetComponent(/datum/component/hemothorax)
	var/hemo_volume = hemo ? hemo.volume : 0
	var/datum/quirk/item_quirk/asthma/asthma = human_parent.get_quirk(/datum/quirk/item_quirk/asthma)
	var/asthma_ratio = asthma ? clamp(asthma.inflammation / max(asthma.max_inflammation, 1), 0, 1) : 0
	var/asthma_attack = (asthma && !isnull(asthma.current_attack))

	var/target_viscosity = MED_VISCOSITY_NORMAL
	if(human_parent.bodytemperature < (T0C + 35))
		target_viscosity += 0.15
	if(human_parent.nutrition < NUTRITION_LEVEL_HUNGRY)
		target_viscosity += 0.12
	blood_viscosity = clamp(blood_viscosity + ((target_viscosity - blood_viscosity) * 0.05 * dt), MED_VISCOSITY_MIN, MED_VISCOSITY_MAX)

	var/target_hr = MED_HR_NORMAL
	if(isnull(heart) || (heart.organ_flags & ORGAN_FAILING))
		target_hr = 0
	else
		target_hr += max(0, (1 - blood_ratio) * 95)
		target_hr += max(0, (MED_SPO2_NORMAL - spo2) * 1.1)
		target_hr += min(human_parent.get_oxy_loss() * 0.05, 30)
		target_hr += min(human_parent.get_brute_loss() * 0.25, 30)
		target_hr += clamp(human_parent.get_stamina_loss() / 100, 0, 1) * 45
		target_hr += asthma_ratio * 16
		if(asthma_attack)
			target_hr += 12
		if(opiate_load > MED_OPIATE_WARN)
			target_hr -= (opiate_load - MED_OPIATE_WARN) * 0.9
		if(IS_UNCONSCIOUS(human_parent))
			target_hr -= 10
	heart_rate = round(clamp(heart_rate + ((target_hr - heart_rate) * 0.25 * dt), MED_HR_MIN, MED_HR_MAX), 1)

	var/hr_factor = clamp(heart_rate / MED_HR_NORMAL, 0.25, 1.45)
	var/target_bp = MED_BP_NORMAL * blood_ratio * vascular_tone * (0.65 + (hr_factor * 0.35))
	if(heart_rate <= 0)
		target_bp = 0
	blood_pressure = round(clamp(blood_pressure + ((target_bp - blood_pressure) * 0.25 * dt), MED_BP_MIN, MED_BP_MAX), 1)

	var/target_resp = 16
	if(isnull(lungs) || (lungs.organ_flags & ORGAN_FAILING))
		target_resp = 0
	else
		target_resp += max(0, (MED_SPO2_NORMAL - spo2) * 0.35)
		target_resp += min(hemo_volume * 0.15, 14)
		target_resp += asthma_ratio * 10
		if(asthma_attack)
			target_resp += 8
		if(opiate_load > MED_OPIATE_WARN)
			target_resp -= (opiate_load - MED_OPIATE_WARN) * 0.45
	respiration_rate = round(clamp(respiration_rate + ((target_resp - respiration_rate) * 0.25 * dt), 0, 40), 1)

	var/target_spo2 = MED_SPO2_NORMAL
	if(isnull(lungs) || (lungs.organ_flags & ORGAN_FAILING))
		target_spo2 = 0
	else
		var/oxy_loss = human_parent.get_oxy_loss()
		target_spo2 -= oxy_loss * 0.65
		target_spo2 -= (hemo_volume / MED_HEMOTHORAX_MAX) * MED_HEMOTHORAX_SPO2_PENALTY_MAX
		if(blood_ratio < 0.7)
			target_spo2 -= (0.7 - blood_ratio) * 55
		if(opiate_load >= MED_OPIATE_OD_THRESHOLD)
			target_spo2 -= (opiate_load - MED_OPIATE_OD_THRESHOLD) * 1.4
		if(asthma)
			target_spo2 -= asthma_ratio * 28
			if(asthma_attack)
				target_spo2 -= 18
			if(opiate_load >= MED_OPIATE_WARN)
				target_spo2 -= 6
		if(pulmonary_embolism)
			target_spo2 -= 30
	spo2 = round(clamp(spo2 + ((target_spo2 - spo2) * 0.2 * dt), MED_SPO2_MIN, MED_SPO2_MAX), 1)

	var/target_immunity = MED_IMMUNITY_NORMAL
	if(human_parent.nutrition >= NUTRITION_LEVEL_FED)
		target_immunity += 25
	else if(human_parent.nutrition < NUTRITION_LEVEL_STARVING)
		target_immunity -= 45
	else if(human_parent.nutrition < NUTRITION_LEVEL_HUNGRY)
		target_immunity -= 20
	if(gut_sickness > 30)
		target_immunity -= gut_sickness * 0.3
	immunity = round(clamp(immunity + ((target_immunity - immunity) * 0.02 * dt), MED_IMMUNITY_MIN, MED_IMMUNITY_MAX), 0.1)

	var/med_count = 0
	var/total_med_vol = 0
	for(var/datum/reagent/medicine/med in human_parent.reagents?.reagent_list)
		if(istype(med, /datum/reagent/medicine/c2/multiver) || istype(med, /datum/reagent/medicine/salglu_solution) || istype(med, /datum/reagent/medicine/cryoxadone))
			continue
		med_count += 1
		total_med_vol += med.volume
	var/gut_gain = (max(0, total_med_vol - 35) * 0.04) + (max(0, med_count - 4) * 0.35)
	if(gut_gain > 0)
		adjust_gut_sickness(gut_gain * dt)
	else if(gut_sickness > MED_GUT_SICKNESS_MIN)
		gut_sickness = max(gut_sickness - (0.12 * dt), MED_GUT_SICKNESS_MIN)

/// Applies physiological consequences when vitals cross configured thresholds.
/datum/component/physiology/proc/apply_vital_effects(mob/living/carbon/human/human_parent, dt)
	if(blood_pressure < MED_BP_HYPOTENSION_CRIT && heart_rate > 0)
		human_parent.adjust_oxy_loss(0.35 * dt)
		human_parent.adjust_organ_loss(ORGAN_SLOT_BRAIN, 0.2 * dt)
		maybe_warn(human_parent, span_userdanger("The room spins violently, your vision goes dark at the edges."), 18)
	else if(blood_pressure < MED_BP_HYPOTENSION_WARN && heart_rate > 0)
		maybe_warn(human_parent, span_warning("You feel lightheaded and cold."), 25)

	if(blood_pressure >= MED_BP_HYPERTENSION_CRIT)
		maybe_warn(human_parent, span_userdanger("Your pulse hammers painfully behind your eyes!"), 20)

	if(heart_rate >= 175)
		human_parent.adjust_organ_loss(ORGAN_SLOT_HEART, 0.2 * dt)
		human_parent.adjust_oxy_loss(0.4 * dt)
		maybe_warn(human_parent, span_userdanger("Your heart slams painfully against your ribs, struggling to keep pace!"), 16)
	else if(heart_rate >= 145)
		human_parent.adjust_stamina_loss(0.8 * dt)
		maybe_warn(human_parent, span_warning("Your chest pounds hard from your racing pulse."), 22)

	if(gut_sickness >= 40)
		human_parent.adjust_stamina_loss(0.8 * dt)
	if(gut_sickness >= 60 && prob(4 * dt))
		human_parent.vomit(purge_ratio = 0.15)
		adjust_gut_sickness(-6)

	if(spo2 < MED_SPO2_CRIT)
		human_parent.adjust_oxy_loss(0.5 * dt)
		human_parent.adjust_stamina_loss(1.2 * dt)
		maybe_warn(human_parent, span_userdanger("You can't catch your breath, black spots close in on your sight!"), 15)
	else if(spo2 < MED_SPO2_WARN)
		maybe_warn(human_parent, span_warning("Your chest tightens as you gasp for air."), 22)

	if(opiate_load >= MED_OPIATE_OD_THRESHOLD)
		human_parent.adjust_oxy_loss(2.5 * dt)
		human_parent.adjust_stamina_loss(1.5 * dt)
		maybe_warn(human_parent, span_userdanger("Your breathing turns dangerously shallow as numbness overwhelms you!"), 15)

	if(blood_viscosity >= MED_VISCOSITY_PE_THRESHOLD && !pulmonary_embolism && prob(2 * dt))
		pulmonary_embolism = TRUE
		human_parent.adjust_oxy_loss(12)
		var/obj/item/bodypart/chest = human_parent.get_bodypart(BODY_ZONE_CHEST)
		chest?.receive_damage(brute = 10)
		maybe_warn(human_parent, span_userdanger("A crushing stab erupts in your chest, you can barely breathe!"), 10)

/datum/component/physiology/proc/maybe_warn(mob/living/carbon/human/human_parent, message, cooldown_seconds = 20)
	if(warning_cooldown > 0 || human_parent.stat != STABLE || IS_UNCONSCIOUS(human_parent))
		return
	to_chat(human_parent, message)
	warning_cooldown = cooldown_seconds

/// Adds or subtracts opiate load (`op`).
/datum/component/physiology/proc/adjust_opiate_load(amount)
	opiate_load = clamp(opiate_load + amount, MED_OPIATE_MIN, MED_OPIATE_MAX)

/// Adjusts the blood viscosity multiplier.
/datum/component/physiology/proc/adjust_viscosity(amount)
	blood_viscosity = clamp(blood_viscosity + amount, MED_VISCOSITY_MIN, MED_VISCOSITY_MAX)

/// Adjusts the vascular tone multiplier.
/datum/component/physiology/proc/adjust_vascular_tone(amount)
	vascular_tone = clamp(vascular_tone + amount, MED_VASCULAR_TONE_MIN, MED_VASCULAR_TONE_MAX)

/// Adjusts immunity within 0-200%.
/datum/component/physiology/proc/adjust_immunity(amount)
	immunity = clamp(immunity + amount, MED_IMMUNITY_MIN, MED_IMMUNITY_MAX)

/// Adjusts gut sickness within 0-100%.
/datum/component/physiology/proc/adjust_gut_sickness(amount)
	gut_sickness = clamp(gut_sickness + amount, MED_GUT_SICKNESS_MIN, MED_GUT_SICKNESS_MAX)

/// Returns qualitative self-feel lines for non-nominal vitals without exact numbers.
/datum/component/physiology/proc/get_self_inspect_feedback()
	var/mob/living/carbon/human/human_parent = parent
	var/list/lines = list()

	if(heart_rate >= MED_HR_TACHYCARDIA)
		lines += span_warning("Your heart is racing wildly.")
	else if(heart_rate > 0 && heart_rate <= MED_HR_BRADYCARDIA)
		lines += span_warning("Your pulse feels sluggish and heavy.")

	if(blood_pressure < MED_BP_HYPOTENSION_CRIT && heart_rate > 0)
		lines += span_userdanger("You feel faint and terribly cold.")
	else if(blood_pressure < MED_BP_HYPOTENSION_WARN && heart_rate > 0)
		lines += span_warning("You feel lightheaded.")
	else if(blood_pressure >= MED_BP_HYPERTENSION_CRIT)
		lines += span_userdanger("Your pulse hammers painfully in your temples.")
	else if(blood_pressure >= MED_BP_HYPERTENSION_WARN)
		lines += span_warning("Your pulse feels uncomfortably tense.")

	if(spo2 < MED_SPO2_CRIT)
		lines += span_userdanger("You feel desperately short of breath.")
	else if(spo2 < MED_SPO2_WARN)
		lines += span_warning("Your breathing feels tight and shallow.")

	var/datum/component/hemothorax/hemo = human_parent.GetComponent(/datum/component/hemothorax)
	if(hemo && hemo.volume >= MED_HEMOTHORAX_CRITICAL)
		lines += span_userdanger("A crushing, wet pressure traps your lungs.")
	else if(hemo && hemo.volume >= MED_HEMOTHORAX_MODERATE)
		lines += span_warning("A heavy pressure sits deep inside your chest.")
	else if(hemo && hemo.volume >= MED_HEMOTHORAX_MILD)
		lines += span_notice("Your chest aches when you inhale deeply.")

	if(opiate_load >= MED_OPIATE_OD_THRESHOLD)
		lines += span_userdanger("Your limbs feel leaden and your head swims in numbness.")
	else if(opiate_load >= MED_OPIATE_WARN)
		lines += span_warning("A heavy, drowsy numbness dulls your senses.")

	if(gut_sickness >= 60)
		lines += span_userdanger("Your stomach churns violently.")
	else if(gut_sickness >= 30)
		lines += span_warning("Your stomach feels uneasy.")

	if(pulmonary_embolism)
		lines += span_userdanger("A sharp, stabbing pain grips your chest with every breath.")

	var/datum/quirk/item_quirk/asthma/asthma = human_parent.get_quirk(/datum/quirk/item_quirk/asthma)
	if(asthma)
		var/asthma_ratio = clamp(asthma.inflammation / max(asthma.max_inflammation, 1), 0, 1)
		if(asthma.current_attack)
			lines += span_userdanger("Your airways feel clamped shut, every breath is a harsh wheeze!")
		else if(asthma_ratio >= 0.5)
			lines += span_warning("Your chest feels tight and your breathing whistles faintly.")
		else if(asthma_ratio >= 0.25)
			lines += span_notice("Your airways feel slightly irritated and tight.")

	var/obj/item/bodypart/head/head = human_parent.get_bodypart(BODY_ZONE_HEAD)
	if(istype(head))
		if(locate(/datum/wound/disfigurement/missing_jaw) in head.wounds)
			lines += span_userdanger("Your lower jaw is missing, making speech and eating painful.")

	for(var/zone in human_parent.get_all_limbs())
		var/obj/item/bodypart/limb = human_parent.get_bodypart(zone)
		if(isnull(limb))
			continue
		var/datum/component/med_infection/infection = limb.GetComponent(/datum/component/med_infection)
		if(!infection || infection.level < MED_INFECTION_STEALTH_THRESHOLD)
			continue
		if(infection.level >= 75)
			lines += span_userdanger("Your [limb.plaintext_zone] throbs hot and feverish, feeling deeply infected.")
		else if(infection.level >= 50)
			lines += span_warning("Your [limb.plaintext_zone] feels swollen, hot, and tender.")
		else
			lines += span_notice("Your [limb.plaintext_zone] feels unusually warm and sore.")

	return lines

/// Returns lines for the health analyzer.
/datum/component/physiology/proc/get_healthscan()
	var/mob/living/carbon/human/human_parent = parent
	var/datum/component/hemothorax/hemo = human_parent.GetComponent(/datum/component/hemothorax)
	var/hemo_volume = hemo ? round(hemo.volume, 1) : 0
	var/list/lines = list()

	lines += "<hr>"
	lines += "<span class='info ml-1'>Physiology:</span>\n"

	var/heart_rate_class = (heart_rate < MED_HR_BRADYCARDIA || heart_rate > MED_HR_TACHYCARDIA) ? "alert" : "info"
	var/blood_pressure_class = (blood_pressure < MED_BP_HYPOTENSION_WARN || blood_pressure > MED_BP_HYPERTENSION_WARN) ? "alert" : "info"
	var/oxygen_class = (spo2 < MED_SPO2_WARN) ? "alert" : "info"
	var/viscosity_class = (blood_viscosity >= MED_VISCOSITY_PE_THRESHOLD) ? "alert" : "info"
	var/opiate_class = (opiate_load >= MED_OPIATE_OD_THRESHOLD) ? "alert" : (opiate_load >= MED_OPIATE_WARN ? "warning" : "info")

	lines += "<span class='[heart_rate_class] ml-2'>Heart rate: [heart_rate] BPM</span>\n"
	lines += "<span class='[blood_pressure_class] ml-2'>Blood pressure: [blood_pressure] mmHg</span>\n"
	lines += "<span class='[oxygen_class] ml-2'>Oxygen saturation: [spo2]%</span>\n"
	lines += "<span class='info ml-2'>Respiration rate: [respiration_rate]/min</span>\n"
	lines += "<span class='[viscosity_class] ml-2'>Blood viscosity: [round(blood_viscosity, 0.01)]x</span>\n"
	lines += "<span class='info ml-2'>Immunity: [round(immunity, 1)]%</span>\n"

	if(opiate_load)
		lines += "<span class='[opiate_class] ml-2'>Opiate load: [round(opiate_load, 1)][opiate_load >= MED_OPIATE_OD_THRESHOLD ? " (overdose risk)" : ""]</span>\n"

	if(hemo_volume >= MED_HEMOTHORAX_MILD)
		lines += "<span class='alert ml-2'>Hemothorax: [hemo_volume] mL pooled in chest cavity.</span>\n"
	if(gut_sickness >= 30)
		lines += "<span class='alert ml-2'>Gut sickness: [round(gut_sickness, 1)]%</span>\n"
	if(pulmonary_embolism)
		lines += "<span class='alert ml-2'><b>Pulmonary embolism detected!</b></span>\n"

	var/datum/quirk/item_quirk/asthma/asthma = human_parent.get_quirk(/datum/quirk/item_quirk/asthma)
	if(asthma)
		var/asthma_pct = round(clamp(asthma.inflammation / max(asthma.max_inflammation, 1), 0, 1) * 100, 1)
		var/asthma_class = (asthma_pct >= 50) ? "alert" : (asthma_pct >= 25 ? "warning" : "info")
		lines += "<span class='[asthma_class] ml-2'>Airway inflammation: [asthma_pct]%</span>\n"

	return lines

/// Returns a health analyzer line describing non-nominal skin, muscle, and bone integrity.
/obj/item/bodypart/proc/get_quarrymed_limb_layers_line()
	var/max_damage_val = max(max_damage, 1)
	var/burn_ratio = clamp(burn_dam / max_damage_val, 0, 1)
	var/brute_ratio = clamp(brute_dam / max_damage_val, 0, 1)
	var/skin_health = round(clamp(MED_LAYER_HEALTH_MAX - ((burn_ratio * 85) + (brute_ratio * 45)), 0, MED_LAYER_HEALTH_MAX), 1)
	var/muscle_health = round(clamp(MED_LAYER_HEALTH_MAX - ((brute_ratio * 90) + (burn_ratio * 25)), 0, MED_LAYER_HEALTH_MAX), 1)
	var/bone_health = MED_LAYER_HEALTH_MAX

	for(var/datum/wound/wound as anything in wounds)
		if(istype(wound, /datum/wound/blunt/bone/critical))
			bone_health = min(bone_health, 15)
		else if(istype(wound, /datum/wound/blunt/bone/severe))
			bone_health = min(bone_health, 45)
		else if(istype(wound, /datum/wound/blunt/bone/moderate))
			bone_health = min(bone_health, 70)
		else if(istype(wound, /datum/wound/slash))
			skin_health = max(skin_health - 12, 0)
		else if(istype(wound, /datum/wound/pierce))
			skin_health = max(skin_health - 10, 0)
			muscle_health = max(muscle_health - 12, 0)

	var/list/parts = list()
	if(skin_health < MED_LAYER_HEALTH_MAX)
		parts += "Skin [skin_health]%"
	if(muscle_health < MED_LAYER_HEALTH_MAX)
		parts += "Muscle [muscle_health]%"
	if(bone_health < MED_LAYER_HEALTH_MAX)
		parts += "Bone [bone_health]%"

	var/datum/component/med_infection/infection = GetComponent(/datum/component/med_infection)
	if(infection && infection.level > 0)
		parts += "Infection [round(infection.level, 1)]%"

	if(!length(parts))
		return null
	return parts.Join(", ")

/// Returns a TGUI data list of current vitals.
/datum/component/physiology/proc/get_ui_vitals()
	var/mob/living/carbon/human/human_parent = parent
	var/datum/component/hemothorax/hemo = human_parent.GetComponent(/datum/component/hemothorax)
	return list(
		"blood_pressure" = blood_pressure,
		"heart_rate" = heart_rate,
		"spo2" = spo2,
		"respiration_rate" = respiration_rate,
		"blood_viscosity" = round(blood_viscosity, 0.01),
		"vascular_tone" = round(vascular_tone, 0.01),
		"immunity" = round(immunity, 1),
		"gut_sickness" = round(gut_sickness, 1),
		"opiate_load" = round(opiate_load, 1),
		"opiate_od" = (opiate_load >= MED_OPIATE_OD_THRESHOLD),
		"hemothorax" = hemo ? round(hemo.volume, 1) : 0,
		"pulmonary_embolism" = pulmonary_embolism,
		"temperature" = round(human_parent.bodytemperature, 0.1),
		"blood_volume" = round(human_parent.blood_volume, 1),
		"default_blood_volume" = human_parent.default_blood_volume || BLOOD_VOLUME_NORMAL,
	)
