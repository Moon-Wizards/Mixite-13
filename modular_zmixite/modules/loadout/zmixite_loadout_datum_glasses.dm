/datum/loadout_item/glasses/stealing
	abstract_type = /datum/loadout_item/glasses/stealing

/datum/loadout_item/glasses/stealing/get_item_information()
	. = ..()
	.[FA_ICON_LINK] = "Takes in properties of other glasses!"


/datum/loadout_item/glasses/stealing/techno_visor
	name = "Techno-Visor"
	item_path = /obj/item/clothing/glasses/techno_visor
