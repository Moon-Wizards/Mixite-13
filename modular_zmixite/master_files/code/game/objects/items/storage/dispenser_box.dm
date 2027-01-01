/// Generic one-way dispenser box that yields one top item on alt-click.
/obj/item/storage/box/dispenser
	icon_state = "box"

/obj/item/storage/box/dispenser/Initialize(mapload)
	. = ..()
	QDEL_NULL(atom_storage)

/obj/item/storage/box/dispenser/examine(mob/user)
	. = ..()
	if(length(contents))
		. += span_notice("Alt-click to pull one item out. There [length(contents) == 1 ? "is 1 item" : "are [length(contents)] items"] left inside.")
	else
		. += span_warning("It's empty.")

/obj/item/storage/box/dispenser/click_alt(mob/user)
	if(!isliving(user))
		return CLICK_ACTION_BLOCKING
	if(!length(contents))
		balloon_alert(user, "empty!")
		return CLICK_ACTION_BLOCKING
	var/obj/item/top_item = contents[1]
	user.put_in_hands(top_item)
	balloon_alert(user, "pulled out [top_item.name]")
	return CLICK_ACTION_SUCCESS
