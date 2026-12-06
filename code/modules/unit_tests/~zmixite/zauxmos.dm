/datum/unit_test/zauxmos_gas_pressure

/datum/unit_test/zauxmos_gas_pressure/Run()
	var/datum/gas_mixture/turf/target = allocate(/datum/gas_mixture/turf)
	target.set_moles(/datum/gas/oxygen, 35)
	target.set_temperature(270)

	var/summed_capacity = target.partial_heat_capacity(/datum/gas/oxygen)
	TEST_ASSERT(abs(target.heat_capacity() - summed_capacity) <= max(summed_capacity * 0.01, 1), \
		"Turf heat capacity [target.heat_capacity()] did not match its gases' capacity [summed_capacity].")

	// A full canister venting into a partly filled, cold turf used to fail the pressure
	// quadratic and fall back to the crude approximation.
	var/datum/gas_mixture/canister = allocate(/datum/gas_mixture)
	canister.set_moles(/datum/gas/oxygen, 5000)
	canister.set_temperature(T20C)

	var/target_pressure = 40
	canister.release_gas_to(target, target_pressure)
	TEST_ASSERT(abs(target.return_pressure() - target_pressure) <= 1, \
		"Venting to [target_pressure] kPa yielded [target.return_pressure()] kPa.")
