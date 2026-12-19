/obj/item/crowbar/drone
	name = "built-in crowbar"
	desc = "A crowbar built into your chassis."
	icon = 'icons/obj/items_cyborg.dmi'
	icon_state = "toolkit_engiborg_crowbar"
	icon_angle = 0
	inhand_icon_state = "crowbar"
	item_flags = NO_MAT_REDEMPTION
	toolspeed = 0.5

/obj/item/screwdriver/drone
	name = "built-in screwdriver"
	desc = "A screwdriver built into your chassis."
	icon = 'icons/obj/items_cyborg.dmi'
	icon_state = "toolkit_engiborg_screwdriver"
	inhand_icon_state = "screwdriver"
	item_flags = NO_MAT_REDEMPTION
	random_color = FALSE
	toolspeed = 0.5

/obj/item/screwdriver/drone/worn_overlays(mutable_appearance/standing, isinhands = FALSE, icon_file, bodyshape = NONE)
	. = ..()
	if(!isinhands)
		return

	var/mutable_appearance/head = mutable_appearance(icon_file, "screwdriver_head")
	head.appearance_flags = RESET_COLOR
	. += head

/obj/item/wrench/drone
	name = "built-in wrench"
	desc = "A wrench built into your chassis."
	icon = 'icons/obj/items_cyborg.dmi'
	icon_state = "toolkit_engiborg_wrench"
	icon_angle = 0
	inhand_icon_state = "wrench"
	item_flags = NO_MAT_REDEMPTION
	toolspeed = 0.5

/obj/item/weldingtool/drone
	name = "built-in welding tool"
	desc = "A welding tool built into your chassis."
	icon = 'icons/obj/items_cyborg.dmi'
	icon_state = "indwelder_cyborg"
	item_flags = NO_MAT_REDEMPTION
	toolspeed = 0.5
	max_fuel = 40 //And have large welding tanks.

/obj/item/wirecutters/drone
	name = "built-in wirecutters"
	desc = "Wirecutters built into your chassis."
	icon = 'icons/obj/items_cyborg.dmi'
	icon_state = "toolkit_engiborg_cutters"
	inhand_icon_state = "cutters"
	item_flags = NO_MAT_REDEMPTION
	random_color = FALSE
	toolspeed = 0.5

/obj/item/multitool/drone
	name = "built-in multitool"
	desc = "A multitool built into your chassis."
	icon = 'icons/obj/items_cyborg.dmi'
	icon_state = "toolkit_engiborg_multitool"
	icon_angle = 0
	item_flags = NO_MAT_REDEMPTION
	toolspeed = 0.5
