// auxmos is the truth. DM-side moles, temperature and volume are kept as a
// read mirror so existing code that only reads them keeps working. Direct writes must go through
// set_moles()/adjust_moles()/set_temperature()/set_volume() so shit works.

GLOBAL_VAR_INIT(auxtools_atmos_initialized, FALSE)
GLOBAL_VAR_INIT(auxtools_atmos_shutting_down, FALSE)

/proc/gas_types()
	var/list/L = subtypesof(/datum/gas)
	for(var/datum/gas/G as anything in L)
		L[G] = initial(G.specific_heat)
	return L

/datum/gas_mixture
	/// Volume passed to auxmos when the mixture was created.
	var/initial_volume = CELL_VOLUME
	/// Index into the auxmos gas vector. Never touch this.
	var/_extools_pointer_gasmixture
	/// Analyzer feedback written by auxmos' fusion reaction.
	var/list/analyzer_results

/datum/gas_mixture/proc/set_analyzer_results(instability)
	if(!analyzer_results)
		analyzer_results = list()
	analyzer_results["fusion"] = instability

/datum/gas_mixture/New(volume)
	initial_volume = isnull(volume) ? CELL_VOLUME : volume
	if(!GLOB.gas_data)
		GLOB.gas_data = new /datum/auxgm
	// SSair doesn't exist during global init (static mixtures), so defer gas registration
	// until the subsystem is up. SSair/Initialize also calls this as a fallback.
	if(!GLOB.auxtools_atmos_initialized && SSair && auxtools_atmos_init(GLOB.gas_data))
		GLOB.auxtools_atmos_initialized = TRUE
	call_ext(AUXMOS, "byond:register_gasmixture_hook_ffi")(src)
	set_volume(initial_volume)
	reaction_results = new
	temperature = TCMB
	moles = list()
	moles_archive = list()

/datum/gas_mixture/Del()
	if(!GLOB.auxtools_atmos_shutting_down)
		call_ext(AUXMOS, "byond:unregister_gasmixture_hook_ffi")(src)
	return ..()

/datum/gas_mixture/turf
	volume = CELL_VOLUME

/datum/gas_mixture/turf/heat_capacity()
	// auxmos uses the real heat capacity internally; a floor here desyncs gas_pressure_calculate.
	return ..() || HEAT_CAPACITY_VACUUM

/datum/gas_mixture/proc/refresh_mirror()
	temperature = call_ext(AUXMOS, "byond:return_temperature_hook_ffi")(src)
	volume = call_ext(AUXMOS, "byond:return_volume_hook_ffi")(src)
	var/list/new_moles = list()
	for(var/id in call_ext(AUXMOS, "byond:get_gases_hook_ffi")(src))
		var/path = gas_id2path(id)
		if(path)
			new_moles[path] = call_ext(AUXMOS, "byond:get_moles_hook_ffi")(src, id)
	moles = new_moles
	return src

// Core reads

/datum/gas_mixture/proc/total_moles()
	return call_ext(AUXMOS, "byond:total_moles_hook_ffi")(src)

/datum/gas_mixture/proc/return_pressure()
	return call_ext(AUXMOS, "byond:return_pressure_hook_ffi")(src)

/datum/gas_mixture/proc/return_temperature()
	return temperature

/datum/gas_mixture/proc/return_volume()
	volume = call_ext(AUXMOS, "byond:return_volume_hook_ffi")(src)
	return volume

/datum/gas_mixture/proc/heat_capacity()
	return call_ext(AUXMOS, "byond:heat_cap_hook_ffi")(src)

/datum/gas_mixture/proc/thermal_energy()
	return call_ext(AUXMOS, "byond:thermal_energy_hook_ffi")(src)

/datum/gas_mixture/proc/partial_heat_capacity(gas_id)
	return call_ext(AUXMOS, "byond:partial_heat_capacity_ffi")(src, gas_id_of(gas_id))

/datum/gas_mixture/proc/get_moles(gas_id)
	var/id = gas_id_of(gas_id)
	var/amount = call_ext(AUXMOS, "byond:get_moles_hook_ffi")(src, id)
	var/path = gas_id2path(id)
	if(path)
		if(amount > 0)
			moles[path] = amount
		else
			moles -= path
	return amount

/datum/gas_mixture/proc/get_gases()
	var/list/gases = list()
	for(var/id in call_ext(AUXMOS, "byond:get_gases_hook_ffi")(src))
		var/path = gas_id2path(id)
		if(path)
			gases += path
	refresh_mirror()
	return gases

/datum/gas_mixture/proc/has_gas(gas_id, amount = 0)
	return amount < get_moles(gas_id)

// Core writes

/datum/gas_mixture/proc/set_temperature(target_temp)
	if(!isnum(target_temp))
		target_temp = TCMB
	temperature = call_ext(AUXMOS, "byond:set_temperature_hook_ffi")(src, target_temp)
	return temperature

/datum/gas_mixture/proc/set_volume(new_volume)
	volume = new_volume
	return call_ext(AUXMOS, "byond:set_volume_hook_ffi")(src, new_volume)

/datum/gas_mixture/proc/set_moles(gas_id, amount)
	var/id = gas_id_of(gas_id)
	. = call_ext(AUXMOS, "byond:set_moles_hook_ffi")(src, id, amount)
	var/path = gas_id2path(id)
	if(path)
		if(amount > 0)
			moles[path] = amount
		else
			moles -= path

/datum/gas_mixture/proc/adjust_moles(gas_id, amount)
	var/id = gas_id_of(gas_id)
	. = call_ext(AUXMOS, "byond:adjust_moles_hook_ffi")(src, id, QUANTIZE(amount))
	var/path = gas_id2path(id)
	if(path)
		var/new_amount = call_ext(AUXMOS, "byond:get_moles_hook_ffi")(src, id)
		if(new_amount > 0)
			moles[path] = new_amount
		else
			moles -= path

/datum/gas_mixture/proc/adjust_moles_temp(gas_id, amount, temp)
	. = call_ext(AUXMOS, "byond:adjust_moles_temp_hook_ffi")(src, gas_id_of(gas_id), amount, temp)
	refresh_mirror()

/datum/gas_mixture/proc/adjust_multi(...)
	var/list/args_copy = args.Copy()
	for(var/i in 2 to length(args_copy) step 2)
		args_copy[i] = gas_id_of(args_copy[i])
	args_copy.Insert(1, src)
	. = call_ext(AUXMOS, "byond:adjust_multi_hook_ffi")(arglist(args_copy))
	refresh_mirror()

/datum/gas_mixture/proc/set_gas(gas_specie, amount)
	set_moles(gas_specie, amount)

/datum/gas_mixture/proc/adjust_gas(gas, amount)
	adjust_moles(gas, amount)

/datum/gas_mixture/proc/adjust_multiple_gases(list/gases_moles)
	for(var/gas_id, value in gases_moles)
		adjust_moles(gas_id, value)

/datum/gas_mixture/proc/convert_gas(reactant, product, conversion_amount)
	adjust_moles(reactant, -conversion_amount)
	adjust_moles(product, conversion_amount)

/datum/gas_mixture/proc/clear()
	moles = list()
	return call_ext(AUXMOS, "byond:clear_hook_ffi")(src)

/datum/gas_mixture/proc/mark_immutable()
	return call_ext(AUXMOS, "byond:mark_immutable_hook_ffi")(src)

/datum/gas_mixture/proc/garbage_collect()
	// auxmos collects on its own
	return

/datum/gas_mixture/proc/assert_gas(gas_id)
	return

/datum/gas_mixture/proc/assert_gases(...)
	return

/datum/gas_mixture/proc/add_gas(gas_id)
	set_moles(gas_id, 0)

/datum/gas_mixture/proc/add_gases(...)
	return

/// Update the dm mirror. Kept for code that calls archive(); auxmos stores its own state.
/datum/gas_mixture/proc/archive()
	refresh_mirror()

/datum/gas_mixture/proc/react(datum/holder)
	. = call_ext(AUXMOS, "byond:react_hook_ffi")(src, holder)
	refresh_mirror()

/datum/gas_mixture/proc/heat_capacity_archive()
	return heat_capacity()

/// turf share. auxmos does it; this exists for immutable mixtures.
/datum/gas_mixture/proc/share(datum/gas_mixture/sharer, our_coeff, sharer_coeff)
	if(!sharer)
		return 0
	var/our_moles = total_moles()
	var/their_moles = sharer.total_moles()
	var/total = our_moles + their_moles
	if(!total)
		return 0
	var/old_temp = temperature
	var/our_ratio = total_moles() / total
	for(var/gas_id in get_gases() | sharer.get_gases())
		var/moles = get_moles(gas_id) + sharer.get_moles(gas_id)
		set_moles(gas_id, moles * our_ratio)
		sharer.set_moles(gas_id, moles * (1 - our_ratio))
	set_temperature((old_temp * our_moles + sharer.temperature * their_moles) / total)
	return 0

// Transfers

/datum/gas_mixture/proc/merge(datum/gas_mixture/giver)
	if(!giver)
		return FALSE
	call_ext(AUXMOS, "byond:merge_hook_ffi")(src, giver)
	refresh_mirror()
	SEND_SIGNAL(src, COMSIG_GASMIX_MERGED)
	return TRUE

/datum/gas_mixture/proc/remove(amount)
	var/datum/gas_mixture/removed = new type(return_volume())
	call_ext(AUXMOS, "byond:remove_hook_ffi")(src, removed, amount)
	refresh_mirror()
	removed.refresh_mirror()
	SEND_SIGNAL(src, COMSIG_GASMIX_REMOVED)
	return removed

/datum/gas_mixture/proc/remove_ratio(ratio)
	var/datum/gas_mixture/removed = new type(return_volume())
	call_ext(AUXMOS, "byond:remove_ratio_hook_ffi")(src, removed, ratio)
	refresh_mirror()
	removed.refresh_mirror()
	SEND_SIGNAL(src, COMSIG_GASMIX_REMOVED)
	return removed

/datum/gas_mixture/proc/remove_by_flag(flag, amount)
	var/datum/gas_mixture/removed = new type(return_volume())
	call_ext(AUXMOS, "byond:remove_by_flag_hook_ffi")(src, removed, flag, amount)
	refresh_mirror()
	removed.refresh_mirror()
	return removed

/datum/gas_mixture/proc/remove_specific(gas_id, amount)
	var/have = get_moles(gas_id)
	amount = min(amount, have)
	if(amount <= 0)
		return null
	var/datum/gas_mixture/removed = new type(return_volume())
	removed.set_temperature(temperature)
	removed.set_moles(gas_id, amount)
	adjust_moles(gas_id, -amount)
	return removed

/datum/gas_mixture/proc/remove_specific_ratio(gas_id, ratio)
	if(ratio <= 0)
		return null
	ratio = min(ratio, 1)
	return remove_specific(gas_id, get_moles(gas_id) * ratio)

/datum/gas_mixture/proc/transfer_to(datum/gas_mixture/other, moles)
	call_ext(AUXMOS, "byond:transfer_hook_ffi")(src, other, moles)
	refresh_mirror()
	other.refresh_mirror()

/datum/gas_mixture/proc/transfer_ratio_to(datum/gas_mixture/other, ratio)
	call_ext(AUXMOS, "byond:transfer_ratio_hook_ffi")(src, other, ratio)
	refresh_mirror()
	other.refresh_mirror()

/datum/gas_mixture/proc/scrub_into(datum/gas_mixture/into, ratio, gas_list)
	var/list/scrub_list = list()
	for(var/gas in gas_list)
		scrub_list += gas_id_of(gas)
	. = call_ext(AUXMOS, "byond:scrub_into_hook_ffi")(src, into, ratio, scrub_list)
	refresh_mirror()
	into.refresh_mirror()

/datum/gas_mixture/proc/get_by_flag(flag)
	return call_ext(AUXMOS, "byond:get_by_flag_hook_ffi")(src, flag)

/datum/gas_mixture/proc/__remove_by_flag(into, flag, amount)
	return call_ext(AUXMOS, "byond:remove_by_flag_hook_ffi")(src, into, flag, amount)

/datum/gas_mixture/proc/__remove(into, amount)
	return call_ext(AUXMOS, "byond:remove_hook_ffi")(src, into, amount)

/datum/gas_mixture/proc/__remove_ratio(into, ratio)
	return call_ext(AUXMOS, "byond:remove_ratio_hook_ffi")(src, into, ratio)

/datum/gas_mixture/proc/copy()
	var/datum/gas_mixture/copy = new type(return_volume())
	copy.copy_from(src)
	return copy

/datum/gas_mixture/proc/copy_from(datum/gas_mixture/giver)
	if(!giver)
		return FALSE
	call_ext(AUXMOS, "byond:copy_from_hook_ffi")(src, giver)
	refresh_mirror()
	return TRUE

/datum/gas_mixture/proc/copy_from_ratio(datum/gas_mixture/sample, partial = 1)
	copy_from(sample)
	call_ext(AUXMOS, "byond:multiply_hook_ffi")(src, partial)
	refresh_mirror()
	return TRUE

/datum/gas_mixture/proc/copy_from_turf(turf/model)
	parse_gas_string(model.initial_gas_mix)
	return TRUE

/datum/gas_mixture/proc/parse_gas_string(gas_string)
	gas_string = SSair.preprocess_gas_string(gas_string)
	. = call_ext(AUXMOS, "byond:parse_gas_string_ffi")(src, gas_string)
	refresh_mirror()

/datum/gas_mixture/proc/equalize(datum/gas_mixture/other)
	if(!other)
		return FALSE
	var/total_volume = return_volume() + other.return_volume()
	if(total_volume <= 0)
		return FALSE
	var/total_moles = total_moles() + other.total_moles()
	if(total_moles <= 0)
		return FALSE
	var/total_energy = thermal_energy() + other.thermal_energy()
	var/our_ratio = return_volume() / total_volume
	var/other_ratio = other.return_volume() / total_volume
	var/new_temp = max(total_energy / max(heat_capacity() + other.heat_capacity(), MINIMUM_HEAT_CAPACITY), TCMB)
	for(var/gas_id in get_gases() | other.get_gases())
		var/amount = get_moles(gas_id) + other.get_moles(gas_id)
		set_moles(gas_id, amount * our_ratio)
		other.set_moles(gas_id, amount * other_ratio)
	set_temperature(new_temp)
	other.set_temperature(new_temp)
	return TRUE

/datum/gas_mixture/proc/temperature_share(datum/gas_mixture/sharer, conduction_coefficient, sharer_temperature, sharer_heat_capacity)
	var/list/share_args = list(src, conduction_coefficient, sharer_temperature, sharer_heat_capacity)
	if(sharer)
		share_args = list(src, sharer, conduction_coefficient)
	. = call_ext(AUXMOS, "byond:temperature_share_hook_ffi")(arglist(share_args))
	refresh_mirror()
	if(sharer)
		sharer.refresh_mirror()

/datum/gas_mixture/proc/adjust_heat(heat)
	. = call_ext(AUXMOS, "byond:adjust_heat_hook_ffi")(src, heat)
	refresh_mirror()

/datum/gas_mixture/proc/compare(datum/gas_mixture/sample, cmp_archive)
	return call_ext(AUXMOS, "byond:compare_hook_ffi")(src, sample)

/datum/gas_mixture/proc/get_oxidation_power(temp)
	return call_ext(AUXMOS, "byond:oxidation_power_hook_ffi")(src, temp)

/datum/gas_mixture/proc/get_fuel_amount(temp)
	return call_ext(AUXMOS, "byond:fuel_amount_hook_ffi")(src, temp)

/datum/gas_mixture/proc/set_min_heat_capacity(min_heat_cap)
	return call_ext(AUXMOS, "byond:min_heat_cap_hook_ffi")(src, min_heat_cap)

// Old gas_mixture API kept for callers

/datum/gas_mixture/proc/return_visuals(turf/z_context)
	var/list/output
	var/list/cached_moles = moles
	GAS_OVERLAYS(cached_moles, output, z_context)
	return output

/datum/gas_mixture/proc/get_breath_partial_pressure(gas_mole_count)
	return (gas_mole_count * R_IDEAL_GAS_EQUATION * temperature) / BREATH_VOLUME

/datum/gas_mixture/proc/gas_pressure_minimum_transfer(datum/gas_mixture/output_air)
	var/resulting_energy = output_air.thermal_energy() + (MOLAR_ACCURACY / total_moles() * thermal_energy())
	var/resulting_capacity = output_air.heat_capacity() + (MOLAR_ACCURACY / total_moles() * heat_capacity())
	return (output_air.total_moles() + MOLAR_ACCURACY) * R_IDEAL_GAS_EQUATION * (resulting_energy / resulting_capacity) / output_air.return_volume()

/datum/gas_mixture/proc/gas_pressure_calculate(datum/gas_mixture/output_air, target_pressure, ignore_temperature = FALSE)
	var/our_moles = total_moles()
	var/output_moles = output_air.total_moles()
	var/output_pressure = output_air.return_pressure()

	if(our_moles <= 0 || temperature <= 0)
		return FALSE

	var/pressure_delta = 0
	if(output_air.temperature <= 0 || output_moles <= 0)
		ignore_temperature = TRUE
		pressure_delta = target_pressure
	else
		pressure_delta = target_pressure - output_pressure

	if(pressure_delta < 0.01 || gas_pressure_minimum_transfer(output_air) > target_pressure)
		return FALSE

	if(ignore_temperature)
		return (pressure_delta*output_air.return_volume())/(temperature * R_IDEAL_GAS_EQUATION)

	var/pv = target_pressure * output_air.return_volume()
	var/pvr = pv / R_IDEAL_GAS_EQUATION
	var/lower_limit = max((pvr / max(temperature, output_air.temperature)) - output_moles, 0)
	var/upper_limit = (pvr / min(temperature, output_air.temperature)) - output_moles

	lower_limit = max(lower_limit - ATMOS_PRESSURE_ERROR_TOLERANCE, 0)
	upper_limit += ATMOS_PRESSURE_ERROR_TOLERANCE

	var/w2 = thermal_energy()
	var/n2 = our_moles
	var/c2 = heat_capacity()

	var/w1 = output_air.thermal_energy()
	var/n1 = output_moles
	var/c1 = output_air.heat_capacity()

	var/a_value = w2/n2
	var/b_value = ((n1*w2)/n2) + w1 - (pvr*c2/n2)
	var/c_value = (-1*pvr*c1) + n1 * w1

	. = gas_pressure_quadratic(a_value, b_value, c_value, lower_limit, upper_limit)
	if(.)
		return
	. = gas_pressure_approximate(a_value, b_value, c_value, lower_limit, upper_limit)
	if(.)
		return
	return (pressure_delta*output_air.return_volume())/(temperature * R_IDEAL_GAS_EQUATION)

/datum/gas_mixture/proc/gas_pressure_quadratic(a, b, c, lower_limit, upper_limit)
	var/solution
	if(IS_FINITE(a) && IS_FINITE(b) && IS_FINITE(c))
		solution = max(SolveQuadratic(a, b, c))
		if(solution > lower_limit && solution < upper_limit)
			return solution
	stack_trace("DUN FUCKED UP!! A: [a]. B: [b]. C:[c]. Current value = [solution]. Expected lower limit: [lower_limit]. Expected upper limit: [upper_limit].")
	return FALSE

/datum/gas_mixture/proc/gas_pressure_approximate(a, b, c, lower_limit, upper_limit)
	var/solution
	if(IS_FINITE(a) && IS_FINITE(b) && IS_FINITE(c))
		solution = (-b / (2 * a)) + 200
		for (var/iteration in 1 to ATMOS_PRESSURE_APPROXIMATION_ITERATIONS)
			var/diff = (a*solution**2 + b*solution + c) / (2*a*solution + b)
			solution -= diff
			if(abs(diff) < MOLAR_ACCURACY && (solution > lower_limit) && (solution < upper_limit))
				return solution
	stack_trace("Newton's Approximation for pressure shat itself after [ATMOS_PRESSURE_APPROXIMATION_ITERATIONS] iterations. A: [a]. B: [b]. C:[c]. Current value: [solution]. Expected lower limit: [lower_limit]. Expected upper limit: [upper_limit].")
	return FALSE

/datum/gas_mixture/proc/pump_gas_to(datum/gas_mixture/output_air, target_pressure, specific_gas = null, datum/gas_mixture/output_pipenet_air = null)
	var/datum/gas_mixture/input_air = specific_gas ? remove_specific_ratio(specific_gas, 1) : src
	var/temperature_delta = abs(input_air.temperature - output_air.temperature)
	var/datum/gas_mixture/removed

	var/transfer_moles_output = input_air.gas_pressure_calculate(output_air, target_pressure, temperature_delta <= 5)
	var/transfer_moles_pipenet = output_pipenet_air?.return_volume() ? input_air.gas_pressure_calculate(output_pipenet_air, target_pressure, temperature_delta <= 5) : 0
	var/transfer_moles = max(transfer_moles_output, transfer_moles_pipenet)

	if(specific_gas)
		removed = input_air.remove_specific(specific_gas, transfer_moles)
		merge(input_air)
	else
		removed = input_air.remove(transfer_moles)

	if(!removed)
		return FALSE

	output_air.merge(removed)
	return removed

/datum/gas_mixture/proc/release_gas_to(datum/gas_mixture/output_air, target_pressure, rate=1, datum/gas_mixture/output_pipenet_air = null)
	var/output_starting_pressure = output_air.return_pressure()
	var/input_starting_pressure = return_pressure()

	if(output_starting_pressure >= min(target_pressure, input_starting_pressure-10))
		return FALSE
	target_pressure = output_starting_pressure + min(target_pressure - output_starting_pressure, (input_starting_pressure - output_starting_pressure)/2)
	var/temperature_delta = abs(temperature - output_air.temperature)

	var/transfer_moles_output = gas_pressure_calculate(output_air, target_pressure, temperature_delta <= 5)
	var/transfer_moles_pipenet = output_pipenet_air?.return_volume() ? gas_pressure_calculate(output_pipenet_air, target_pressure, temperature_delta <= 5) : 0
	var/transfer_moles = max(transfer_moles_output, transfer_moles_pipenet)

	var/datum/gas_mixture/removed = remove(transfer_moles * rate)

	if(!removed)
		return FALSE

	output_air.merge(removed)
	return TRUE

/datum/gas_mixture/proc/add_gas_up_to_pressure(gas_type, mol_count, max_pressure = ONE_ATMOSPHERE)
	adjust_moles(gas_type, mol_count)
	return remove_moles_beyond_excess_pressure(max_pressure)

/datum/gas_mixture/proc/add_gases_up_to_pressure(gas_list, max_pressure = ONE_ATMOSPHERE)
	adjust_multiple_gases(gas_list)
	return remove_moles_beyond_excess_pressure(max_pressure)

/datum/gas_mixture/proc/remove_moles_beyond_excess_pressure(max_pressure = ONE_ATMOSPHERE)
	if(return_pressure() <= max_pressure)
		return null
	var/expected_mols = (max_pressure * return_volume()) / (R_IDEAL_GAS_EQUATION * temperature)
	var/datum/gas_mixture/excess_air = remove(total_moles() - expected_mols)
	garbage_collect()
	return excess_air

/datum/gas_mixture/proc/electrolyze(working_power = 0, electrolyzer_args = list())
	for(var/reaction in GLOB.electrolyzer_reactions)
		var/datum/gas_reaction/electrolyzer/current_reaction = GLOB.electrolyzer_reactions[reaction]
		if(!current_reaction.reaction_check(air_mixture = src, electrolyzer_args = electrolyzer_args))
			continue
		current_reaction.react(air_mixture = src, working_power = working_power, electrolyzer_args = electrolyzer_args)
	garbage_collect()

/datum/gas_mixture/proc/to_string()
	var/list/cached_moles = moles
	var/rounded_temp = round(temperature, 0.01)
	var/list/atmos_contents = list()
	var/temperature_str = "TEMP=[num2text(rounded_temp)]"

	if(!length(cached_moles) || total_moles() < 0.01)
		return temperature_str

	var/list/cached_gas_id = GAS_META[META_GAS_ID]
	for(var/gas_id, gas_moles in cached_moles)
		gas_moles = round(gas_moles, 0.01)
		if(gas_moles >= 0.01)
			atmos_contents += "[cached_gas_id[gas_id]]=[num2text(gas_moles)]"

	atmos_contents += temperature_str
	return atmos_contents.Join(";")

/datum/gas_mixture/proc/check_gases(list/acceptable_gas_bounds, extraneous_gas_limit = 0.1)
	// SHOULD_BE_PURE(TRUE) // M13 EDIT REMOVAL
	var/list/gases_to_check = acceptable_gas_bounds.Copy()
	for(var/id in get_gases())
		var/gas_moles = get_moles(id)
		if(!(id in gases_to_check))
			if(gas_moles > extraneous_gas_limit)
				return FALSE
			continue
		var/list/boundaries = gases_to_check[id]
		if(boundaries && !ISINRANGE(gas_moles, boundaries[1], boundaries[2]))
			return FALSE
		gases_to_check -= id
	for(var/id in gases_to_check)
		var/list/boundaries = gases_to_check[id]
		if(boundaries && boundaries[1] > 0)
			return FALSE
	return TRUE

// VV wrappers
/datum/gas_mixture/proc/vv_set_moles(gas_type, moles)
	return set_moles(gas_type, moles)

/datum/gas_mixture/proc/vv_get_moles(gas_type)
	return get_moles(gas_type)

/datum/gas_mixture/proc/vv_set_temperature(new_temp)
	return set_temperature(new_temp)

/datum/gas_mixture/proc/vv_set_volume(new_volume)
	return set_volume(new_volume)

/datum/gas_mixture/proc/vv_react(datum/holder)
	return react(holder)

/datum/gas_mixture/vv_edit_var(var_name, var_value)
	if(var_name == NAMEOF(src, _extools_pointer_gasmixture))
		return FALSE
	return ..()

/datum/gas_mixture/vv_get_var(var_name)
	. = ..()
	if(var_name == "moles")
		refresh_mirror()
		return debug_variable("gases (READ ONLY)", moles, 0, src)
