// auxmos reads id, priority and min_requirements from each entry in SSair.gas_reactions.
// init_gas_reactions() populates these before auxtools_update_reactions() is called.

/datum/gas_reaction
	/// Numeric priority for auxmos. Lower runs later.
	var/priority = 0
	/// auxmos-format requirements: gas string id -> moles, plus TEMP/MAX_TEMP.
	var/list/min_requirements

// auxmos citadel reactions (plasmafire/tritfire/fusion) call these global hooks.
/proc/fire_expose(turf/open/location, datum/gas_mixture/air, temperature)
	if(!istype(location) || temperature <= FIRE_MINIMUM_TEMPERATURE_TO_EXIST)
		return
	location.hotspot_expose(temperature, CELL_VOLUME)
	for(var/atom/movable/item in location)
		item.temperature_expose(air, temperature, CELL_VOLUME)
	location.temperature_expose(air, temperature, CELL_VOLUME)

/proc/radiation_burn(turf/open/location, rad_power)
	if(!istype(location) || !prob(10))
		return
	radiation_pulse(location, max_range = min(max(rad_power, 1), GAS_REACTION_MAXIMUM_RADIATION_PULSE_RANGE))

/proc/fusion_ball(datum/holder, reaction_energy, standard_energy)
	var/turf/open/location
	if(istype(holder, /datum/pipeline))
		var/datum/pipeline/fusion_pipenet = holder
		location = get_turf(pick(fusion_pipenet.members))
	else
		location = get_turf(holder)
	if(!location)
		return
	if(prob(PERCENT((PARTICLE_CHANCE_CONSTANT / max(reaction_energy - PARTICLE_CHANCE_CONSTANT, 1)) + 1)))
		location.fire_nuclear_particle()
	if(standard_energy > 0)
		radiation_pulse(location, max_range = min(max(sqrt(standard_energy) / 1000, 1), GAS_REACTION_MAXIMUM_RADIATION_PULSE_RANGE))
