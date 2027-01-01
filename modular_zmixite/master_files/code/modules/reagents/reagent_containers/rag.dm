/obj/item/rag/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	if(!ishuman(interacting_with) || !reagents?.total_volume)
		return ..()

	var/mob/living/carbon/human/patient = interacting_with
	if(!patient.is_med_rework_bio())
		return ..()

	var/obj/item/bodypart/limb = patient.get_bodypart(user.zone_selected)
	var/datum/component/med_infection/infection = limb?.GetComponent(/datum/component/med_infection)
	if(!infection)
		return ..()

	var/ethanol_volume = 0
	var/weighted_boozepower = 0
	for(var/datum/reagent/consumable/ethanol/booze in reagents.reagent_list)
		ethanol_volume += booze.volume
		weighted_boozepower += booze.boozepower * booze.volume

	if(ethanol_volume <= 0)
		return ..()

	var/avg_boozepower = weighted_boozepower / ethanol_volume
	user.visible_message(
		span_warning("[user] begins scrubbing [patient]'s [limb.plaintext_zone] with an alcohol-soaked [name]..."),
		span_notice("You begin scrubbing [patient]'s [limb.plaintext_zone] with the alcohol-soaked [name]..."),
	)
	playsound(patient, 'sound/items/handling/surgery/hemostat1.ogg', 40, TRUE)
	if(!do_after(user, MED_TOOL_TIME_IMPROVISED, target = patient))
		to_chat(user, span_warning("You fail to disinfect [patient]'s [limb.plaintext_zone]."))
		return ITEM_INTERACT_BLOCKING

	infection = limb.GetComponent(/datum/component/med_infection)
	if(!infection)
		return ITEM_INTERACT_BLOCKING

	var/infection_cut = clamp(avg_boozepower * 0.25, 3, 24)
	var/sanitization_bonus = clamp(avg_boozepower * 0.3, 4, 28)
	var/burn_sting = clamp(avg_boozepower * 0.12, 1, 10)
	var/pain_stam = clamp(avg_boozepower * 0.25, 3, 20)

	infection.adjust_level(-infection_cut)
	infection.add_sanitization(sanitization_bonus)
	limb.receive_damage(burn = burn_sting)
	patient.adjust_stamina_loss(pain_stam)
	reagents.clear_reagents()
	blood_level += 1
	add_mob_blood(patient)

	playsound(patient, 'sound/effects/splat.ogg', 40, TRUE)
	shake_camera(patient, 1, 1)
	if(patient.stat == STABLE && !IS_UNCONSCIOUS(patient))
		to_chat(patient, span_userdanger("The alcohol burns furiously inside your [limb.plaintext_zone]!"))
		if(avg_boozepower >= 40)
			INVOKE_ASYNC(patient, TYPE_PROC_REF(/mob, emote), "scream")
	user.balloon_alert(user, "wound scrubbed")
	user.visible_message(
		span_green("[user] scrubs [patient]'s [limb.plaintext_zone] with the alcohol-soaked [name]."),
		span_green("You scrub [patient]'s [limb.plaintext_zone] with the alcohol-soaked [name]."),
	)
	return ITEM_INTERACT_SUCCESS
