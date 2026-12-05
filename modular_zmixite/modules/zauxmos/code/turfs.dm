#define AUXMOS_ADJACENT_FIRELOCK 2

/turf/open
	/// Target turf for explosive decompression / spacewind, read and written by auxmos.
	var/turf/pressure_specific_target

/turf/proc/handle_decompression_floor_rip()

/turf/proc/clear_adjacencies()
	for(var/turf/neighbor as anything in atmos_adjacent_turfs)
		LAZYREMOVE(neighbor.atmos_adjacent_turfs, src)
		if(!GLOB.auxtools_atmos_shutting_down)
			neighbor.__update_auxtools_turf_adjacency_info()
	LAZYNULL(atmos_adjacent_turfs)
	if(!GLOB.auxtools_atmos_shutting_down)
		__update_auxtools_turf_adjacency_info()

/turf/proc/auxtools_adjacency_flags(turf/other_turf)
	if(locate(/obj/machinery/door/firedoor) in src || locate(/obj/machinery/door/firedoor) in other_turf)
		return 1 | AUXMOS_ADJACENT_FIRELOCK
	return 1

/// Called by auxmos when a decompression flood-fill crosses a firelocked edge.
/// Only relevant once adjacency entries set the ATMOS_ADJACENT_FIRELOCK flag.
/turf/proc/consider_firelocks(turf/other_turf)
	for(var/obj/machinery/door/firedoor/firelock in src)
		firelock.process_results(other_turf)

/obj/machinery/door/air_update_turf(update = FALSE, remove = FALSE)
	. = ..()
	if(multi_tile && filler)
		filler.air_update_turf(update, remove)

/turf/open/space/proc/ensure_air_ref()
	if(!space_gas)
		space_gas = new
	air = space_gas
	air.mark_immutable()
	update_air_ref(0)

/turf/open/Assimilate_Air()
	var/turf_count = LAZYLEN(atmos_adjacent_turfs)
	if(blocks_air || !turf_count)
		return

	var/list/turf_list = list(src)
	var/list/mix_list = list(air)
	for(var/turf/open/neighbor as anything in atmos_adjacent_turfs)
		if(!neighbor.air || istype(neighbor.air, /datum/gas_mixture/immutable))
			continue
		turf_list += neighbor
		mix_list += neighbor.air
	if(length(turf_list) <= 1)
		return

	if(!planetary_atmos)
		equalize_all_gases_in_list(mix_list)
	for(var/turf/open/neighbor as anything in turf_list)
		neighbor.update_visuals()
		SSair.add_to_active(neighbor)

/turf/open/proc/refresh_auxmos_mirror()
	if(air)
		air.refresh_mirror()

/// Only called by auxmos builds with the superconductivity feature.
/turf/proc/should_conduct_to_space()
	for(var/direction in GLOB.cardinals_multiz)
		var/turf/neighbor = get_step_multiz(src, direction)
		if(neighbor && isspaceturf(neighbor))
			return TRUE
	return FALSE

/turf/open/proc/consider_space_heat_transfer()
	if(blocks_air || !air || !should_conduct_to_space() || !air.total_moles())
		return FALSE

	SSair.active_super_conductivity |= src
	return TRUE

/turf/conductivity_directions()
	if(archived_cycle < SSair.times_fired)
		archive()
	return ALL_CARDINALS | UP | DOWN

/turf/open/conductivity_directions()
	if(blocks_air)
		return ..()
	for(var/direction in GLOB.cardinals_multiz)
		var/turf/checked_turf = get_step_multiz(src, direction)
		if(!(checked_turf in atmos_adjacent_turfs) && !(atmos_supeconductivity & direction))
			. |= direction

/turf/super_conduct()
	var/conductivity_directions = conductivity_directions()
	if(conductivity_directions)
		for(var/direction in GLOB.cardinals_multiz)
			if(!(conductivity_directions & direction))
				continue
			var/turf/neighbor = get_step_multiz(src, direction)
			if(!neighbor?.thermal_conductivity)
				continue
			if(neighbor.archived_cycle < SSair.times_fired)
				neighbor.archive()
			neighbor.neighbor_conduct_with_src(src)
			neighbor.consider_superconductivity()
	radiate_to_spess()
	finish_superconduction()

/turf/open/finish_superconduction()
	var/air_temperature = blocks_air || !air ? src.temperature : air.temperature
	if(..(air_temperature) != FALSE && !blocks_air)
		temperature = air.temperature_share(null, thermal_conductivity, temperature, heat_capacity)

	if(!blocks_air && air && should_conduct_to_space() && air.total_moles() && air.temperature > TCMB + MINIMUM_TEMPERATURE_DELTA_TO_CONSIDER)
		air.temperature_share(null, thermal_conductivity, TCMB, HEAT_CAPACITY_VACUUM)
		SSair.active_super_conductivity |= src

/turf/open/floor/handle_decompression_floor_rip(sum)
	if(!blocks_air && sum > 20 && prob(clamp(sum / 10, 0, 30)))
		remove_tile()

/turf/open/proc/set_visuals(list/new_overlay_types)
	var/list/atmos_overlay_types = src.atmos_overlay_types
	if(atmos_overlay_types)
		for(var/overlay in atmos_overlay_types - new_overlay_types)
			vis_contents -= overlay
	if(length(new_overlay_types))
		if(atmos_overlay_types)
			vis_contents += new_overlay_types - atmos_overlay_types
		else
			vis_contents += new_overlay_types
	UNSETEMPTY(new_overlay_types)
	src.atmos_overlay_types = new_overlay_types


/turf/open/Destroy()
	clear_adjacencies()
	. = ..()

#undef AUXMOS_ADJACENT_FIRELOCK
