/obj/machinery/atmospherics/components/unary/vent_pump
	var/fast_fill = TRUE
	var/last_moles = 0
	var/last_moles_added = 0

/obj/machinery/atmospherics/components/unary/vent_pump/Initialize(mapload)
	. = ..()
	airs[1].set_volume(1000)

/obj/machinery/atmospherics/components/unary/vent_pump/process_atmos()
	if(!is_operational)
		last_moles_added = 0
		last_moles = 0
		return
	if(!nodes[1])
		set_on(FALSE)
	if(!on || welded)
		last_moles_added = 0
		last_moles = 0
		return
	var/turf/open/us = loc
	if(!istype(us))
		last_moles_added = 0
		last_moles = 0
		return

	if(fan_overclocked)
		take_damage(fan_damage_rate, sound_effect = FALSE)

	var/datum/gas_mixture/air_contents = airs[1]
	var/datum/gas_mixture/environment = us.return_air()
	var/environment_pressure = environment.return_pressure()
	var/environment_moles = environment.total_moles()
	var/last_moles_real_added = environment_moles - last_moles

	if(pump_direction & ATMOS_DIRECTION_RELEASING) // internal -> external
		var/pressure_delta = 10000
		var/air_temperature = air_contents.temperature

		if(pressure_checks & ATMOS_EXTERNAL_BOUND)
			var/ext_difference = external_pressure_bound - environment_pressure
			if(fast_fill && ext_difference <= 100 && ext_difference > 0)
				// Exponential boost for small pressure differences
				pressure_delta = min(pressure_delta, (2 ** ((ext_difference / 30) + 7)) - 128)
			else if(fast_fill && last_moles_added > 0 && last_moles_real_added > 0)
				// Scale up based on how much of the last tick's gas left the tile
				pressure_delta = min(pressure_delta, ext_difference * clamp((last_moles_added / last_moles_real_added) * 0.25, 1, 100))
			else if(fast_fill && last_moles_added > 0 && last_moles_real_added < 0)
				pressure_delta = min(pressure_delta, ext_difference * 10)
			else
				pressure_delta = min(pressure_delta, ext_difference)

		if(pressure_checks & ATMOS_INTERNAL_BOUND)
			pressure_delta = min(pressure_delta, (air_contents.return_pressure() - internal_pressure_bound))

		if(pressure_delta > 0)
			if(air_temperature > 0)
				if(!fan_overclocked && (environment_pressure >= 50 * ONE_ATMOSPHERE))
					return FALSE

				var/transfer_moles = (pressure_delta * environment.volume) / (air_temperature * R_IDEAL_GAS_EQUATION)
				if(!fan_overclocked)
					transfer_moles *= transfer_rate_modifier

				var/datum/gas_mixture/removed = air_contents.remove(transfer_moles)
				if(!removed || !removed.total_moles())
					last_moles_added = 0
					last_moles = environment_moles
					update_parents()
					return

				last_moles_added = removed.total_moles()
				loc.assume_air(removed)
				last_moles = environment_moles
				update_parents()
				return
		last_moles_added = 0

	else // external -> internal
		last_moles_added = 0
		var/pressure_delta = 10000
		if(pressure_checks & ATMOS_EXTERNAL_BOUND)
			pressure_delta = min(pressure_delta, (environment_pressure - external_pressure_bound))
		if(pressure_checks & ATMOS_INTERNAL_BOUND)
			pressure_delta = min(pressure_delta, (internal_pressure_bound - air_contents.return_pressure()))

		var/environment_temperature = environment.temperature
		if(pressure_delta > 0 && environment_temperature > 0)
			if(!fan_overclocked && (air_contents.return_pressure() >= 50 * ONE_ATMOSPHERE))
				return FALSE

			var/transfer_moles = (pressure_delta * air_contents.volume) / (environment_temperature * R_IDEAL_GAS_EQUATION)
			if(!fan_overclocked)
				transfer_moles *= transfer_rate_modifier

			var/datum/gas_mixture/removed = loc.remove_air(transfer_moles)
			if(!removed || !removed.total_moles())
				last_moles = environment_moles
				return

			air_contents.merge(removed)
			update_parents()

	last_moles = environment_moles

