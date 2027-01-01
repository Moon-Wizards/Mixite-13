/// Medical supply crate containing chest drain kits and chlorhexidine wipe boxes.
/datum/supply_pack/medical/quarrymed_trauma
	name = "Trauma & Sterilization Crate"
	desc = "Contains chest drain kits for hemothorax drainage and boxes of sterile chlorhexidine wipes."
	cost = CARGO_CRATE_VALUE * 3
	contains = list(
		/obj/item/chest_drain_kit = 3,
		/obj/item/storage/box/dispenser/antiseptic_wipes = 3,
	)
	crate_name = "trauma sterilization crate"
