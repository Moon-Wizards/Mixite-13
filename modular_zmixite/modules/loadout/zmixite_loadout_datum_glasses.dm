/datum/loadout_item/glasses/techno_visor
	name = "Techno-Visor"
	item_path = /obj/item/clothing/glasses/techno_visor

/datum/loadout_item/glasses/get_item_information()
	. = ..()
	.[FA_ICON_LINK] = "Takes in properties of other glasses!"
