/// Surgical chest drain kit for fast, clean hemothorax decompression.
/obj/item/chest_drain_kit
	name = "chest drain kit"
	desc = "A sterile decompression needle and chest tube kit used to drain hemothoraces cleanly."
	icon = 'modular_zmixite/modules/med/icons/med_tools.dmi'
	icon_state = "chest_drain_kit"
	lefthand_file = 'modular_zmixite/modules/med/icons/med_tools_lefthand.dmi'
	righthand_file = 'modular_zmixite/modules/med/icons/med_tools_righthand.dmi'
	inhand_icon_state = "chest_drain_kit"
	w_class = WEIGHT_CLASS_SMALL
	item_flags = NOBLUDGEON
	/// Remaining sterile uses before the kit is exhausted.
	var/uses = 3
	/// Whether the kit is still sterile and uncontaminated.
	var/sterile = TRUE

/obj/item/chest_drain_kit/Moved(atom/old_loc, movement_dir, forced, list/old_locs, momentum_change = TRUE)
	. = ..()
	if(sterile && old_loc && isturf(loc))
		make_unsterile()

/obj/item/chest_drain_kit/dropped(mob/user, silent = FALSE)
	. = ..()
	if(sterile && isturf(loc))
		make_unsterile()

/// Marks the chest drain kit as unsterile and refreshes its appearance.
/obj/item/chest_drain_kit/proc/make_unsterile()
	if(!sterile)
		return
	sterile = FALSE
	update_appearance(UPDATE_NAME | UPDATE_DESC | UPDATE_OVERLAYS)

/obj/item/chest_drain_kit/update_name(updates)
	. = ..()
	name = sterile ? initial(name) : "unsterile [initial(name)]"

/obj/item/chest_drain_kit/update_desc(updates)
	. = ..()
	desc = sterile ? initial(desc) : "[initial(desc)] It is no longer sterile and risks causing infection."

/obj/item/chest_drain_kit/update_overlays()
	. = ..()
	if(!sterile)
		. += "chest_drain_kit_unsterile"

/obj/item/chest_drain_kit/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	if(!ishuman(interacting_with))
		return NONE
	var/mob/living/carbon/human/patient = interacting_with
	if(!patient.is_med_rework_bio())
		return NONE
	if(user.zone_selected != BODY_ZONE_CHEST)
		to_chat(user, span_notice("Target the chest to perform hemothorax drainage."))
		return ITEM_INTERACT_BLOCKING
	if(uses <= 0)
		to_chat(user, span_warning("[src] is spent."))
		return ITEM_INTERACT_BLOCKING

	user.visible_message(
		span_warning("[user] begins inserting [src] into [patient]'s chest..."),
		span_notice("You begin inserting [src] into [patient]'s chest..."),
	)
	playsound(patient, 'sound/items/handling/surgery/scalpel1.ogg', 50, TRUE)
	if(!do_after(user, MED_DRAIN_TIME_SURGICAL, target = patient))
		to_chat(user, span_warning("You fail to complete the chest drain on [patient]."))
		return ITEM_INTERACT_BLOCKING

	var/obj/item/bodypart/chest = patient.get_bodypart(BODY_ZONE_CHEST)
	var/datum/component/hemothorax/hemo = patient.GetComponent(/datum/component/hemothorax)
	if(!hemo || hemo.volume <= MED_HEMOTHORAX_MIN)
		chest?.receive_damage(brute = 8)
		patient.adjust_oxy_loss(5)
		playsound(patient, 'sound/items/handling/surgery/scalpel2.ogg', 75, TRUE)
		playsound(patient, 'sound/effects/dismember.ogg', 40, TRUE)
		patient.add_splatter_floor(get_turf(patient))
		shake_camera(patient, 2, 1.5)
		if(patient.stat == STABLE && !IS_UNCONSCIOUS(patient))
			INVOKE_ASYNC(patient, TYPE_PROC_REF(/mob, emote), "scream")
		user.visible_message(
			span_danger("[user] punctures [patient]'s chest cavity with [src], no blood drains!"),
			span_userdanger("You puncture [patient]'s chest cavity with [src], there was nothing to drain!"),
		)
		to_chat(patient, span_userdanger("Agonizing pain stabs through your chest!"))
	else
		hemo.drain(65, stop_leak = TRUE)
		playsound(patient, 'sound/misc/splort.ogg', 65, TRUE)
		patient.add_splatter_floor(get_turf(patient))
		if(patient.stat == STABLE && !IS_UNCONSCIOUS(patient))
			INVOKE_ASYNC(patient, TYPE_PROC_REF(/mob, emote), "gasp")
		to_chat(patient, span_green("Pressure lifts from your chest as the pooled blood drains away."))
		user.visible_message(
			span_green("[user] drains [patient]'s chest with [src]."),
			span_green("You drain [patient]'s chest with [src]."),
		)

	if(!sterile && chest)
		chest.ensure_med_infection(18, 0.12)
		to_chat(user, span_warning("Using the unsterile [src] risks contaminating [patient]'s chest!"))

	uses -= 1
	if(uses <= 0)
		make_unsterile()
	return ITEM_INTERACT_SUCCESS

/// Sterile chlorhexidine antiseptic wipe for rapid limb infection clearance.
/obj/item/antiseptic_wipe
	name = "chlorhexidine wipe"
	desc = "A hospital-grade antiseptic pad that strongly suppresses and clears limb infections."
	icon = 'modular_zmixite/modules/med/icons/med_tools.dmi'
	icon_state = "antiseptic_wipe"
	lefthand_file = 'modular_zmixite/modules/med/icons/med_tools_lefthand.dmi'
	righthand_file = 'modular_zmixite/modules/med/icons/med_tools_righthand.dmi'
	inhand_icon_state = "antiseptic_wipe"
	w_class = WEIGHT_CLASS_TINY
	item_flags = NOBLUDGEON
	/// Whether the wipe is still sterile and uncontaminated.
	var/sterile = TRUE
	/// Whether the wipe has already been used up.
	var/used = FALSE

/obj/item/antiseptic_wipe/Moved(atom/old_loc, movement_dir, forced, list/old_locs, momentum_change = TRUE)
	. = ..()
	if(sterile && old_loc && isturf(loc))
		make_unsterile()

/obj/item/antiseptic_wipe/dropped(mob/user, silent = FALSE)
	. = ..()
	if(sterile && isturf(loc))
		make_unsterile()

/// Marks the wipe as unsterile and refreshes its appearance.
/obj/item/antiseptic_wipe/proc/make_unsterile()
	if(!sterile)
		return
	sterile = FALSE
	update_appearance(UPDATE_NAME | UPDATE_DESC | UPDATE_OVERLAYS)

/obj/item/antiseptic_wipe/update_name(updates)
	. = ..()
	if(used)
		name = "used [initial(name)]"
	else if(!sterile)
		name = "unsterile [initial(name)]"
	else
		name = initial(name)

/obj/item/antiseptic_wipe/update_desc(updates)
	. = ..()
	if(used)
		desc = "[initial(desc)] It has been used up and is no longer sterile."
	else if(!sterile)
		desc = "[initial(desc)] It is no longer sterile."
	else
		desc = initial(desc)

/obj/item/antiseptic_wipe/update_overlays()
	. = ..()
	if(!sterile && !used)
		color = "#b8b0a0"
	else
		color = null

/obj/item/antiseptic_wipe/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	if(!ishuman(interacting_with))
		return NONE
	var/mob/living/carbon/human/patient = interacting_with
	if(!patient.is_med_rework_bio())
		return NONE
	if(used)
		to_chat(user, span_warning("[src] is already used up."))
		return ITEM_INTERACT_BLOCKING
	var/obj/item/bodypart/limb = patient.get_bodypart(user.zone_selected)
	if(!limb)
		return ITEM_INTERACT_BLOCKING
	var/datum/component/med_infection/infection = limb.GetComponent(/datum/component/med_infection)
	if(!infection)
		to_chat(user, span_notice("[patient]'s [limb.plaintext_zone] shows no signs of infection."))
		return ITEM_INTERACT_BLOCKING

	user.visible_message(
		span_notice("[user] begins cleaning [patient]'s [limb.plaintext_zone] with [src]..."),
		span_notice("You begin cleaning [patient]'s [limb.plaintext_zone] with [src]..."),
	)
	if(!do_after(user, MED_TOOL_TIME_SURGICAL, target = patient))
		to_chat(user, span_warning("You fail to clean [patient]'s [limb.plaintext_zone]."))
		return ITEM_INTERACT_BLOCKING

	infection = limb.GetComponent(/datum/component/med_infection)
	if(!infection)
		return ITEM_INTERACT_BLOCKING
	if(sterile)
		infection.adjust_level(-22)
		infection.add_sanitization(25)
	else
		infection.adjust_level(-5)
		infection.add_sanitization(5)
		to_chat(user, span_warning("The unsterile [src] barely cleans the wound."))

	user.balloon_alert(user, "limb sanitized")
	user.visible_message(
		span_green("[user] cleans and treats the infection on [patient]'s [limb.plaintext_zone]."),
		span_green("You clean and treat the infection on [patient]'s [limb.plaintext_zone]."),
	)
	add_mob_blood(patient)
	used = TRUE
	make_unsterile()
	update_appearance(UPDATE_NAME | UPDATE_DESC | UPDATE_OVERLAYS)
	return ITEM_INTERACT_SUCCESS

/// Small box containing sterile chlorhexidine wipes.
/obj/item/storage/box/antiseptic_wipes
	name = "box of chlorhexidine wipes"
	desc = "A compact box stocked with sterile chlorhexidine antiseptic wipes."
	icon_state = "box"

/obj/item/storage/box/antiseptic_wipes/PopulateContents()
	for(var/index in 1 to 6)
		new /obj/item/antiseptic_wipe(src)
