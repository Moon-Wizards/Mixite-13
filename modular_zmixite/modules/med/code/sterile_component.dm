/// Tracks sterility for medical items and contaminates them when needed.
/datum/component/sterile_item
	dupe_mode = COMPONENT_DUPE_UNIQUE

	/// Whether the item is still sterile and uncontaminated.
	var/sterile = TRUE
	/// Optional icon_state overlay applied when unsterile.
	var/unsterile_overlay
	/// Optional color tint applied when unsterile and no overlay is set.
	var/dirty_color
	/// Cached original name before contamination prefixes.
	var/base_name
	/// Cached original description before contamination warnings.
	var/base_desc
	/// Allowed storage container typepaths that preserve sterility.
	var/static/list/sterile_storage_types = list(
		/obj/item/storage/box/dispenser/antiseptic_wipes,
		/obj/item/storage/medkit,
		/obj/item/storage/belt/medical,
		/obj/item/storage/organbox,
		/obj/machinery/vending/medical,
		/obj/structure/closet/crate/medical,
		/obj/structure/closet/crate/deforest,
	)

/datum/component/sterile_item/Initialize(unsterile_overlay = null, dirty_color = null)
	if(!isitem(parent))
		return COMPONENT_INCOMPATIBLE

	var/obj/item/item_parent = parent
	src.unsterile_overlay = unsterile_overlay
	src.dirty_color = dirty_color
	base_name = item_parent.name
	base_desc = item_parent.desc

	RegisterSignal(parent, COMSIG_MOVABLE_MOVED, PROC_REF(on_moved))
	RegisterSignal(parent, COMSIG_ITEM_DROPPED, PROC_REF(on_dropped))
	RegisterSignal(parent, COMSIG_ATOM_UPDATE_OVERLAYS, PROC_REF(on_update_overlays))

/datum/component/sterile_item/Destroy(force)
	UnregisterSignal(parent, list(COMSIG_MOVABLE_MOVED, COMSIG_ITEM_DROPPED, COMSIG_ATOM_UPDATE_OVERLAYS))
	return ..()

/// Checks for non-sterile contamination when the item moves.
/datum/component/sterile_item/proc/on_moved(atom/movable/source, atom/old_loc, movement_dir, forced, list/old_locs, momentum_change)
	SIGNAL_HANDLER
	if(!sterile || isnull(old_loc))
		return
	check_location(source.loc)

/// Checks for floor contamination when dropped by a mob.
/datum/component/sterile_item/proc/on_dropped(obj/item/source, mob/user)
	SIGNAL_HANDLER
	if(!sterile)
		return
	check_location(source.loc)

/// Appends the unsterile overlay when contaminated.
/datum/component/sterile_item/proc/on_update_overlays(atom/source, list/overlays)
	SIGNAL_HANDLER
	if(!sterile && unsterile_overlay)
		overlays += unsterile_overlay

/// Evaluates whether the given location contaminates the item.
/datum/component/sterile_item/proc/check_location(atom/new_loc)
	if(isnull(new_loc) || ismob(new_loc))
		return
	if(isturf(new_loc))
		if(locate(/obj/structure/table) in new_loc)
			return
		make_unsterile()
		return
	if(!is_type_in_list(new_loc, sterile_storage_types))
		make_unsterile()

/// Marks the parent item as unsterile and updates its appearance.
/datum/component/sterile_item/proc/make_unsterile(prefix = "unsterile")
	if(!sterile)
		return
	sterile = FALSE
	var/obj/item/item_parent = parent
	item_parent.name = "[prefix] [base_name]"
	item_parent.desc = "[base_desc] It is no longer sterile and risks causing infection."
	if(!unsterile_overlay && dirty_color)
		item_parent.color = dirty_color
	item_parent.update_appearance(UPDATE_OVERLAYS)
