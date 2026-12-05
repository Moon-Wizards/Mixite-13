/obj/machinery/door/firedoor/proc/has_current_atmos_issue()
	var/turf/our_turf = get_turf(src)
	if(!our_turf)
		return FALSE
	for(var/dir in GLOB.cardinals)
		var/turf/checked_turf = get_step(our_turf, dir)
		if(istype(checked_turf, /turf/open) && TURF_SHARES(checked_turf) && check_atmos(checked_turf))
			return TRUE
	return FALSE

/obj/machinery/door/firedoor/proc/reconsider_air_alarm()
	if(!active || QDELETED(src))
		return
	for(var/area/place in affecting_areas)
		if(place.fault_status == AREA_FAULT_MANUAL)
			return
	if(has_current_atmos_issue())
		return
	alarm_type = null
	reset()

/obj/machinery/door/firedoor/release_constraints()
	ignore_alarms = FALSE
	if(!alarm_type || active)
		return
	for(var/area/place in affecting_areas)
		if(!place.fire_detect)
			return
	if(!has_current_atmos_issue())
		alarm_type = null
		reset()
		return
	start_activation_process(alarm_type)

/obj/machinery/airalarm/proc/update_firelocks()
	if(!my_area || !my_area.fire_detect)
		return
	for(var/obj/machinery/door/firedoor/firelock in my_area.firedoors)
		if(danger_level > AIR_ALARM_ALERT_NONE)
			firelock.activate(FIRELOCK_ALARM_TYPE_GENERIC)
		else
			firelock.reconsider_air_alarm()
