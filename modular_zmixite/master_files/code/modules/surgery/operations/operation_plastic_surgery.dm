/datum/surgery_operation/limb/plastic_surgery/pre_preop(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	if(istype(limb, /obj/item/bodypart/head) && (locate(/datum/wound/disfigurement) in limb.wounds))
		return TRUE
	return ..()

/datum/surgery_operation/limb/plastic_surgery/on_success(obj/item/bodypart/head/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	if(istype(limb) && (locate(/datum/wound/disfigurement) in limb.wounds))
		for(var/datum/wound/disfigurement/wound in limb.wounds)
			wound.remove_wound()
		display_results(
			surgeon,
			limb.owner,
			span_notice("You successfully reconstruct [limb.owner || limb]'s facial injuries."),
			span_notice("[surgeon] successfully reconstructs [limb.owner || limb]'s facial injuries!"),
			span_notice("[surgeon] finishes reconstructing [limb.owner ? "[limb.owner]'s face." : limb]"),
		)
		display_pain(limb.owner, "The ache fades as your face feels whole again!")
		return
	return ..()
