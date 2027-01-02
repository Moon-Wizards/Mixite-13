/// Base wound subtype for persistent facial disfigurements.
/datum/wound/disfigurement
	name = "Facial Disfigurement"
	desc = "The patient's facial structure has suffered severe, permanent trauma."
	treat_text_short = "Reconstruct via plastic surgery."
	severity = WOUND_SEVERITY_SEVERE
	sound_effect = null
	processes = FALSE

/datum/wound_pregen_data/disfigurement
	abstract = TRUE
	can_be_randomly_generated = FALSE
	required_limb_biostate = BIO_FLESH
	viable_zones = list(BODY_ZONE_HEAD)
	compete_for_wounding = FALSE

/datum/wound_pregen_data/disfigurement/missing_jaw
	abstract = FALSE
	wound_path_to_generate = /datum/wound/disfigurement/missing_jaw

/datum/wound_pregen_data/disfigurement/missing_eye
	abstract = FALSE
	wound_path_to_generate = /datum/wound/disfigurement/missing_eye

/// Persistent disfigurement wound representing a missing lower jaw.
/datum/wound/disfigurement/missing_jaw
	name = "Missing Lower Jaw"
	desc = "The patient's lower jaw is mangled and missing, impairing speech, eating, and mask seals."
	examine_desc = "has a mangled, missing lower jaw"
	treat_text_short = "Reconstruct via plastic surgery."
	sound_effect = 'sound/effects/wounds/crack2.ogg'
	severity = WOUND_SEVERITY_CRITICAL

/datum/wound/disfigurement/missing_jaw/apply_wound(obj/item/bodypart/target_limb, silent = FALSE, datum/wound/old_wound = null, smited = FALSE, attack_direction = null, wound_source = "Unknown", replacing = FALSE, damage_flags)
	. = ..()
	if(!.)
		return
	ADD_TRAIT(target_limb, TRAIT_QUARRYMED_MISSING_JAW, BODYPART_TRAIT)
	if(ishuman(victim))
		var/mob/living/carbon/human/human_victim = victim
		RegisterSignal(human_victim, COMSIG_HUMAN_EQUIPPING_ITEM, PROC_REF(on_equipping_item))
		if(human_victim.wear_mask)
			human_victim.dropItemToGround(human_victim.wear_mask, force = TRUE)
		if(!silent)
			to_chat(human_victim, span_userdanger("Your lower jaw hangs mangled and ruined, speech are badly impaired!"))

/datum/wound/disfigurement/missing_jaw/remove_wound(ignore_limb, replaced = FALSE, destroying = FALSE)
	if(limb)
		REMOVE_TRAIT(limb, TRAIT_QUARRYMED_MISSING_JAW, BODYPART_TRAIT)
	if(ishuman(victim))
		UnregisterSignal(victim, COMSIG_HUMAN_EQUIPPING_ITEM)
	return ..()

/// Blocks equipping masks while the lower jaw is missing.
/datum/wound/disfigurement/missing_jaw/proc/on_equipping_item(mob/living/carbon/human/source, obj/item/item, slot)
	SIGNAL_HANDLER
	if(slot == ITEM_SLOT_MASK)
		return COMPONENT_BLOCK_EQUIP

/// Persistent disfigurement wound representing a single lost eye using native eye scarring.
/datum/wound/disfigurement/missing_eye
	name = "Missing Eye"
	desc = "One of the patient's eyes has been destroyed, leaving half of their vision lost."
	examine_desc = "is missing an eye"
	treat_text_short = "Reconstruct via plastic surgery."
	severity = WOUND_SEVERITY_SEVERE
	sound_effect = 'sound/effects/wounds/pierce1.ogg'
	/// Which eye scar bitflag this wound applied.
	var/scar_side = LEFT_EYE_SCAR

/datum/wound/disfigurement/missing_eye/apply_wound(obj/item/bodypart/target_limb, silent = FALSE, datum/wound/old_wound = null, smited = FALSE, attack_direction = null, wound_source = "Unknown", replacing = FALSE, damage_flags)
	. = ..()
	if(!.)
		return
	ADD_TRAIT(target_limb, TRAIT_QUARRYMED_MISSING_EYE, BODYPART_TRAIT)
	if(ishuman(victim))
		var/mob/living/carbon/human/human_victim = victim
		var/obj/item/organ/eyes/eyes = human_victim.get_organ_slot(ORGAN_SLOT_EYES)
		if(eyes)
			var/current_scars = human_victim.get_eye_scars()
			if((current_scars & LEFT_EYE_SCAR) && !(current_scars & RIGHT_EYE_SCAR))
				scar_side = RIGHT_EYE_SCAR
			else if((current_scars & RIGHT_EYE_SCAR) && !(current_scars & LEFT_EYE_SCAR))
				scar_side = LEFT_EYE_SCAR
			else
				scar_side = pick(LEFT_EYE_SCAR, RIGHT_EYE_SCAR)
			eyes.apply_scar(scar_side)
		if(!silent)
			to_chat(human_victim, span_userdanger("Darkness claims half your vision as one eye is lost!"))

/datum/wound/disfigurement/missing_eye/remove_wound(ignore_limb, replaced = FALSE, destroying = FALSE)
	if(limb)
		REMOVE_TRAIT(limb, TRAIT_QUARRYMED_MISSING_EYE, BODYPART_TRAIT)
	if(ishuman(victim))
		var/mob/living/carbon/human/human_victim = victim
		var/obj/item/organ/eyes/eyes = human_victim.get_organ_slot(ORGAN_SLOT_EYES)
		eyes?.fix_scar(scar_side)
	return ..()

/// Applies the missing lower jaw wound to this biological human's head.
/mob/living/carbon/human/proc/apply_missing_jaw()
	if(!is_med_rework_bio())
		return FALSE
	var/obj/item/bodypart/head/head = get_bodypart(BODY_ZONE_HEAD)
	if(!istype(head) || HAS_TRAIT(head, TRAIT_QUARRYMED_MISSING_JAW))
		return FALSE
	var/datum/wound/disfigurement/missing_jaw/jaw_wound = new()
	jaw_wound.apply_wound(head)
	return TRUE

/// Removes the missing lower jaw wound from this human's head.
/mob/living/carbon/human/proc/remove_missing_jaw()
	var/obj/item/bodypart/head/head = get_bodypart(BODY_ZONE_HEAD)
	if(!istype(head))
		return FALSE
	var/datum/wound/disfigurement/missing_jaw/jaw_wound = locate(/datum/wound/disfigurement/missing_jaw) in head.wounds
	if(!jaw_wound)
		return FALSE
	jaw_wound.remove_wound()
	return TRUE

/// Applies the single missing eye wound to this biological human's head.
/mob/living/carbon/human/proc/apply_missing_eye()
	if(!is_med_rework_bio())
		return FALSE
	var/obj/item/bodypart/head/head = get_bodypart(BODY_ZONE_HEAD)
	if(!istype(head) || HAS_TRAIT(head, TRAIT_QUARRYMED_MISSING_EYE))
		return FALSE
	var/datum/wound/disfigurement/missing_eye/eye_wound = new()
	eye_wound.apply_wound(head)
	return TRUE

/// Removes the single missing eye wound from this human's head.
/mob/living/carbon/human/proc/remove_missing_eye()
	var/obj/item/bodypart/head/head = get_bodypart(BODY_ZONE_HEAD)
	if(!istype(head))
		return FALSE
	var/datum/wound/disfigurement/missing_eye/eye_wound = locate(/datum/wound/disfigurement/missing_eye) in head.wounds
	if(!eye_wound)
		return FALSE
	eye_wound.remove_wound()
	return TRUE

/// Returns TRUE if this bodypart is a head with a QuarryMed disfigurement wound.
/obj/item/bodypart/proc/has_quarrymed_disfigurement()
	if(!istype(src, /obj/item/bodypart/head))
		return FALSE
	return !isnull(locate(/datum/wound/disfigurement) in wounds)
