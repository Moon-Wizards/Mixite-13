#define VV_HK_APPLY_WOUND "apply_wound"

/mob/living/carbon/vv_get_dropdown()
	. = ..()
	VV_DROPDOWN_OPTION(VV_HK_APPLY_WOUND, "Apply Wound")

/mob/living/carbon/vv_do_topic(list/href_list)
	. = ..()
	if(!.)
		return

	if(href_list[VV_HK_APPLY_WOUND])
		if(!check_rights(R_SPAWN))
			return

		var/list/limb_picks = list()
		for(var/obj/item/bodypart/iter_part as anything in get_bodyparts())
			limb_picks[parse_zone_with_bodypart(iter_part.body_zone)] = iter_part

		if(!length(limb_picks))
			to_chat(usr, span_boldwarning("[src] has no bodyparts to wound."))
			return

		var/limb_choice = tgui_input_list(usr, "Choose which bodypart to wound", "Apply Wound", sort_list(limb_picks))
		if(!usr || QDELETED(src) || !limb_choice)
			return

		var/obj/item/bodypart/target_limb = limb_picks[limb_choice]
		if(QDELETED(target_limb))
			to_chat(usr, span_boldwarning("That bodypart no longer exists."))
			return

		var/list/wound_picks = list()
		for(var/datum/wound/wound_type as anything in GLOB.all_wound_pregen_data)
			var/datum/wound_pregen_data/pregen_data = GLOB.all_wound_pregen_data[wound_type]
			if(pregen_data.viable_zones && !(target_limb.body_zone in pregen_data.viable_zones))
				continue
			wound_picks["[initial(wound_type.name)] ([wound_type])"] = wound_type

		if(!length(wound_picks))
			to_chat(usr, span_boldwarning("No registered wounds are valid for [target_limb.plaintext_zone]."))
			return

		var/wound_choice = tgui_input_list(usr, "Choose the wound to apply to [target_limb.plaintext_zone]", "Apply Wound", sort_list(wound_picks))
		if(!usr || QDELETED(src) || QDELETED(target_limb) || !wound_choice)
			return

		var/datum/wound/chosen_type = wound_picks[wound_choice]
		var/datum/wound/new_wound = new chosen_type()
		var/wound_name = new_wound.name
		if(new_wound.apply_wound(target_limb) == FALSE)
			to_chat(usr, span_boldwarning("Could not apply [wound_name] to [src]'s [target_limb.plaintext_zone]."))
			return

		log_admin("[key_name(usr)] applied wound [wound_name] to [key_name(src)]'s [target_limb.plaintext_zone].")
		message_admins(span_notice("[key_name_admin(usr)] applied wound [wound_name] to [key_name_admin(src)]'s [target_limb.plaintext_zone]."))

#undef VV_HK_APPLY_WOUND
