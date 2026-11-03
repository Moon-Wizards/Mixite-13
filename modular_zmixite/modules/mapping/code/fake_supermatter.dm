// Fake SM that's made out of rock candy, to scare the people that see it. (:
/obj/structure/fake_supermatter
	name = "supermatter crystal"
	desc = "A strangely translucent and iridescent crystal. This one seems to be made out of rock candy housing an internal lamp, with a tiny speaker attached."
	icon = 'icons/obj/machines/engine/supermatter.dmi'
	density = TRUE
	anchored = TRUE
	layer = MOB_LAYER
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF | FREEZE_PROOF | BOMB_PROOF
	base_icon_state = "sm"
	icon_state = "sm"

	light_on = TRUE
	light_range = MINIMUM_USEFUL_LIGHT_RANGE * 2
	light_power = 2
	light_color = SUPERMATTER_COLOUR

	/// SM's soundloop
	var/datum/looping_sound/supermatter/soundloop
	/// If the SM is decorated with holiday lights
	var/holiday_lights = FALSE

/obj/structure/fake_supermatter/Initialize(mapload)
	. = ..()

	soundloop = new(src, TRUE)
	soundloop.volume *= 0.5 // hush down.

	if(!isnull(check_holidays(FESTIVE_SEASON)))
		holiday_lights = TRUE
		RegisterSignal(src, COMSIG_ATOM_ITEM_INTERACTION, PROC_REF(holiday_item_interaction))
		update_appearance()

/obj/structure/fake_supermatter/update_overlays()
	. = ..()
	if(holiday_lights)
		. += mutable_appearance(icon, "holiday_lights")
		. += emissive_appearance(icon, "holiday_lights_e", src, alpha = src.alpha)
	if(light_mask_icon)
		. += emissive_appearance(icon, "sm-emissive", src, alpha = src.alpha)

/// Consume the santa hat and add it as an overlay
/obj/structure/fake_supermatter/proc/holiday_item_interaction(source, mob/living/user, obj/item/item, list/modifiers)
	SIGNAL_HANDLER
	if(istype(item, /obj/item/clothing/head/costume/santa) || istype(item, /obj/item/clothing/head/costume/nova/christmas))
		QDEL_NULL(item)
		RegisterSignal(src, COMSIG_ATOM_EXAMINE, PROC_REF(holiday_hat_examine))
		add_overlay(mutable_appearance(icon, "santa_hat"))
		return COMPONENT_CANCEL_ATTACK_CHAIN
	return NONE

/// Adds the hat flavor text when examined
/obj/structure/fake_supermatter/proc/holiday_hat_examine(atom/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	examine_list += span_info("There's a santa hat placed atop it.")
