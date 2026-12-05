/datum/controller/subsystem/air
	var/equalize_enabled = TRUE
	var/share_max_steps = 3
	var/planet_share_ratio = 0.25
	var/equalize_hard_turf_limit = 2000
	var/low_pressure_turfs = 0
	var/high_pressure_turfs = 0
	var/num_equalize_processed = 0
	var/num_group_turfs_processed = 0
	var/excited_group_pressure_goal = 1
	var/cost_equalize = 0
	var/cost_post_process = 0
	var/thread_wait_ticks = 0
	var/cur_thread_wait_ticks = 0

/datum/controller/subsystem/air/Initialize()
	. = ..()
	// make sure auxmos has gases before handing it the reaction list.
	if(!GLOB.gas_data)
		GLOB.gas_data = new /datum/auxgm
	GLOB.gas_data.ensure_overlays()
	if(!GLOB.auxtools_atmos_initialized)
		GLOB.auxtools_atmos_initialized = auxtools_atmos_init(GLOB.gas_data)
	auxtools_update_reactions()

/datum/controller/subsystem/air/stat_entry(msg)
	. = ..()
	. += " LP:[low_pressure_turfs]|HP:[high_pressure_turfs]|GA:[get_amt_gas_mixes()]"

/datum/controller/subsystem/air/Shutdown()
	GLOB.auxtools_atmos_shutting_down = TRUE
	__auxmos_shutdown()
	. = ..()

/datum/controller/subsystem/air/process_active_turfs(resumed = FALSE)
	if(process_turfs_auxtools(TICK_DELTA_TO_MS(TICK_LIMIT_RUNNING - TICK_USAGE)))
		pause()

/datum/controller/subsystem/air/process_excited_groups(resumed = FALSE)
	if(process_excited_groups_auxtools(TICK_DELTA_TO_MS(TICK_LIMIT_RUNNING - TICK_USAGE)))
		pause()

/datum/controller/subsystem/air/proc/process_turf_equalize(resumed = FALSE)
	if(process_turf_equalize_auxtools(TICK_DELTA_TO_MS(TICK_LIMIT_RUNNING - TICK_USAGE)))
		pause()

/datum/controller/subsystem/air/proc/finish_turf_processing(resumed = FALSE)
	if(finish_turf_processing_auxtools(TICK_DELTA_TO_MS(TICK_LIMIT_RUNNING - TICK_USAGE)))
		pause()
