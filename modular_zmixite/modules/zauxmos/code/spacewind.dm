/obj/effect/temp_visual/dir_setting/space_wind
	icon = 'modular_zmixite/modules/zauxmos/icons/atmospherics.dmi'
	icon_state = "space_wind"
	layer = FLY_LAYER
	duration = 20
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/obj/effect/temp_visual/dir_setting/space_wind/Initialize(mapload, set_dir, set_alpha = 255)
	if(set_alpha)
		alpha = set_alpha
	return ..()

/turf/open/proc/display_space_wind()
	if(pressure_difference <= 100)
		return
	var/wind_alpha = clamp(round(sqrt(pressure_difference) * 2), 10, 255)
	new /obj/effect/temp_visual/dir_setting/space_wind(src, pressure_direction, wind_alpha)
	if(prob(15))
		playsound(src, 'sound/effects/space_wind.ogg', 40, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)
