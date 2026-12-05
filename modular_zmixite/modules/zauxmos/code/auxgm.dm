// auxmos reads gas data from a global datum with a datums list.
// let's reuse tg's /datum/gas templates, registering each one with auxmos by its string id.

/datum/gas
	/// Bitflags read by auxmos (GAS_FLAG_*)
	var/flags = NONE
	/// Molar mass, used for specific impulse in thrusters.
	var/molar_mass = 1
	/// Temperature above which auxmos treats this gas as an oxidizer. High default = never.
	var/oxidation_temperature = 1e30
	/// How much a mole of this gas can oxidize.
	var/oxidation_rate = 1
	/// Temperature above which auxmos treats this gas as fuel. High default = never.
	var/fire_temperature = 1e30
	/// Inverse burn rate for auxmos' generic fire.
	var/fire_burn_rate = 1
	/// Assoc list of product gas id -> moles produced per mole burned.
	var/list/fire_products
	/// Standard enthalpy of formation, joules.
	var/enthalpy = 0
	/// Radiation released per mole burned.
	var/fire_radiation_released = 0


/datum/auxgm
	/// String id -> /datum/gas instance, read directly by auxmos.
	var/list/datums = list()
	/// String id -> string id
	var/list/ids = list()
	/// String id -> display name
	var/list/names = list()
	/// String id -> visibility threshold
	var/list/visibility = list()
	/// String id -> list of /obj/effect/overlay/gas, indexed by visibility step
	var/list/overlays = list()
	var/initialized = FALSE
	/// Overlay atoms can only be created after SSatoms is up, so they're built lazily.
	var/overlays_ready = FALSE

/datum/auxgm/New()
	for(var/gas_path in subtypesof(/datum/gas))
		var/datum/gas/gas = new gas_path
		if(!gas.id)
			continue
		datums[gas.id] = gas
		ids[gas.id] = gas.id
		names[gas.id] = gas.name
		visibility[gas.id] = gas.moles_visible || 0
		overlays[gas.id] = 0
	initialized = TRUE

/// Builds the gas overlay atoms. Safe to call more than once.
/datum/auxgm/proc/ensure_overlays()
	if(overlays_ready)
		return
	for(var/gas_id in datums)
		var/datum/gas/gas = datums[gas_id]
		if(!gas.moles_visible)
			continue
		var/list/gas_overlays = list()
		for(var/i in 1 to FACTOR_GAS_VISIBLE_MAX)
			var/obj/effect/overlay/gas/overlay = new(gas.gas_overlay, i * 255 / FACTOR_GAS_VISIBLE_MAX)
			gas_overlays += overlay
		overlays[gas_id] = gas_overlays
	overlays_ready = TRUE

GLOBAL_DATUM_INIT(gas_data, /datum/auxgm, new)

/proc/gas_id_of(gas)
	if(ispath(gas))
		if(!GLOB.meta_gas_info)
			return ""
		return GLOB.meta_gas_info[META_GAS_ID][gas] || ""
	return gas

/proc/gas_path_of(id)
	return gas_id2path(id)
