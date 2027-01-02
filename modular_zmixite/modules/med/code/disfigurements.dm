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

/// Persistent disfigurement wound representing a missing lower jaw.
/datum/wound/disfigurement/missing_jaw
	name = "Missing Lower Jaw"
	desc = "The patient's lower jaw is mangled and missing, impairing speech, eating, and mask seals."
	examine_desc = "has a mangled, missing lower jaw"
	treat_text_short = "Reconstruct via plastic surgery."
	occur_text = "gives way as the lower jaw is torn loose"
	sound_effect = 'sound/effects/wounds/crack2.ogg'
	severity = WOUND_SEVERITY_CRITICAL

/datum/wound/disfigurement/missing_jaw/apply_wound(obj/item/bodypart/target_limb, silent = FALSE, datum/wound/old_wound = null, smited = FALSE, attack_direction = null, wound_source = "Unknown", replacing = FALSE, damage_flags)
	. = ..()
	if(!.)
		return
	if(ishuman(victim))
		var/mob/living/carbon/human/human_victim = victim
		RegisterSignal(human_victim, COMSIG_HUMAN_EQUIPPING_ITEM, PROC_REF(on_equipping_item))
		if(human_victim.wear_mask)
			human_victim.dropItemToGround(human_victim.wear_mask, force = TRUE)

/datum/wound/disfigurement/missing_jaw/remove_wound(ignore_limb, replaced = FALSE, destroying = FALSE)
	if(ishuman(victim))
		UnregisterSignal(victim, COMSIG_HUMAN_EQUIPPING_ITEM)
	return ..()

/// Blocks equipping masks while the lower jaw is missing.
/datum/wound/disfigurement/missing_jaw/proc/on_equipping_item(mob/living/carbon/human/source, obj/item/item, slot)
	SIGNAL_HANDLER
	if(slot == ITEM_SLOT_MASK)
		return COMPONENT_BLOCK_EQUIP
