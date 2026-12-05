#define MIN_PROGRESS_AMOUNT 3
#define MIN_DEVIATION_RATE 0.90
#define MAX_DEVIATION_RATE 1.1
#define HIGH_CONDUCTIVITY_RATIO 0.95

/obj/machinery/atmospherics/components/binary/crystallizer/check_temp_requirements()
	var/internal_temperature = internal.return_temperature()
	return internal_temperature >= selected_recipe.min_temp * MIN_DEVIATION_RATE \
		&& internal_temperature <= selected_recipe.max_temp * MAX_DEVIATION_RATE

/obj/machinery/atmospherics/components/binary/crystallizer/inject_gases()
	var/datum/gas_mixture/contents = airs[2]
	for(var/gas_type in selected_recipe.requirements)
		var/available_moles = contents.get_moles(gas_type)
		if(available_moles <= 0)
			continue
		if(internal.get_moles(gas_type) >= selected_recipe.requirements[gas_type] * 2)
			continue
		internal.merge(contents.remove_specific(gas_type, available_moles * gas_input))

/obj/machinery/atmospherics/components/binary/crystallizer/internal_check()
	var/gas_check = 0
	for(var/gas_type in selected_recipe.requirements)
		var/available_moles = internal.get_moles(gas_type)
		if(!available_moles)
			return FALSE
		if(available_moles >= selected_recipe.requirements[gas_type])
			gas_check++
	if(gas_check == selected_recipe.requirements.len)
		return TRUE
	return FALSE

/obj/machinery/atmospherics/components/binary/crystallizer/heat_calculations()
	var/progress_amount_to_quality = MIN_PROGRESS_AMOUNT * 4.5 / (round(log(10, total_recipe_moles * 0.1), 0.01))
	var/internal_temperature = internal.return_temperature()
	if((internal_temperature >= (selected_recipe.min_temp * MIN_DEVIATION_RATE) && internal_temperature <= selected_recipe.min_temp) || \
		(internal_temperature >= selected_recipe.max_temp && internal_temperature <= (selected_recipe.max_temp * MAX_DEVIATION_RATE)))
		quality_loss = min(quality_loss + progress_amount_to_quality, 100)

	var/median_temperature = (selected_recipe.max_temp + selected_recipe.min_temp) / 2
	if(internal_temperature >= (median_temperature * MIN_DEVIATION_RATE) && internal_temperature <= (median_temperature * MAX_DEVIATION_RATE))
		quality_loss = max(quality_loss - progress_amount_to_quality, -85)

	internal.set_temperature(max(internal_temperature + (selected_recipe.energy_release / internal.heat_capacity()), TCMB))
	update_parents()

/obj/machinery/atmospherics/components/binary/crystallizer/heat_conduction()
	var/datum/gas_mixture/cooling_port = airs[1]
	if(cooling_port.total_moles() > MINIMUM_MOLE_COUNT)
		if(internal.total_moles() > 0)
			var/coolant_temperature = cooling_port.return_temperature()
			var/internal_temperature = internal.return_temperature()
			var/cooling_heat_capacity = cooling_port.heat_capacity()
			var/internal_heat_capacity = internal.heat_capacity()
			var/cooling_heat_amount = HIGH_CONDUCTIVITY_RATIO * (coolant_temperature - internal_temperature) \
				* (cooling_heat_capacity * internal_heat_capacity / (cooling_heat_capacity + internal_heat_capacity))
			cooling_port.set_temperature(max(coolant_temperature - cooling_heat_amount / cooling_heat_capacity, TCMB))
			internal.set_temperature(max(internal_temperature + cooling_heat_amount / internal_heat_capacity, TCMB))
		update_parents()

/obj/machinery/atmospherics/components/binary/crystallizer/ui_data()
	var/data = list()
	data["on"] = on

	if(selected_recipe)
		data["selected"] = selected_recipe.id
	else
		data["selected"] = ""

	var/list/internal_gas_data = list()
	var/list/cached_gas_name = GAS_META[META_GAS_NAME]
	var/list/cached_gas_id = GAS_META[META_GAS_ID]
	if(internal.total_moles())
		for(var/gasid in internal.get_gases())
			internal_gas_data.Add(list(list(
				"name" = cached_gas_name[gasid],
				"id" = cached_gas_id[gasid],
				"amount" = round(internal.get_moles(gasid), 0.01),
			)))
	data["internal_gas_data"] = internal_gas_data

	var/list/requirements
	if(!selected_recipe)
		requirements = list("Select a recipe to see the requirements")
	else
		requirements = list("To create [selected_recipe.name] you will need:")
		for(var/gas_type in selected_recipe.requirements)
			var/amount_consumed = selected_recipe.requirements[gas_type]
			requirements += "-[amount_consumed] moles of [GAS_META[META_GAS_NAME][gas_type]]"
		requirements += "In a temperature range between [selected_recipe.min_temp] K and [selected_recipe.max_temp] K"
		requirements += "The crystallization reaction will be [selected_recipe.energy_release ? (selected_recipe.energy_release > 0 ? "exothermic" : "endothermic") : "thermally neutral"]"
	data["requirements"] = requirements.Join("\n")

	data["internal_temperature"] = internal.total_moles() ? internal.return_temperature() : 0
	data["progress_bar"] = progress_bar
	data["gas_input"] = gas_input
	return data

#undef MIN_PROGRESS_AMOUNT
#undef MIN_DEVIATION_RATE
#undef MAX_DEVIATION_RATE
#undef HIGH_CONDUCTIVITY_RATIO
