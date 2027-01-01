/// Tracks internal thoracic blood pooling for biological humanoids.
/datum/component/hemothorax
	dupe_mode = COMPONENT_DUPE_UNIQUE_PASSARGS

	/// Current pooled blood volume in the chest cavity (0-100).
	var/volume = MED_HEMOTHORAX_MIN
	/// Ongoing passive accumulation rate per second.
	var/leak_rate = 0

/datum/component/hemothorax/Initialize(initial_volume = 0, initial_leak_rate = 0)
	if(!ishuman(parent))
		return COMPONENT_INCOMPATIBLE

	var/mob/living/carbon/human/human_parent = parent
	if(!human_parent.is_med_rework_bio())
		return COMPONENT_INCOMPATIBLE

	volume = clamp(initial_volume, MED_HEMOTHORAX_MIN, MED_HEMOTHORAX_MAX)
	leak_rate = max(initial_leak_rate, 0)
	if(volume <= MED_HEMOTHORAX_MIN && leak_rate <= 0)
		return COMPONENT_REDUNDANT

	RegisterSignal(parent, COMSIG_LIVING_LIFE, PROC_REF(on_life))
	RegisterSignal(parent, COMSIG_LIVING_REVIVE, PROC_REF(on_revive))
	SEND_SIGNAL(parent, COMSIG_MED_HEMOTHORAX_CHANGED, volume, initial_volume)

/datum/component/hemothorax/InheritComponent(datum/component/hemothorax/new_component, i_am_original, initial_volume = 0, initial_leak_rate = 0)
	if(new_component)
		initial_volume = new_component.volume
		initial_leak_rate = new_component.leak_rate

	var/old_volume = volume
	volume = clamp(volume + initial_volume, MED_HEMOTHORAX_MIN, MED_HEMOTHORAX_MAX)
	leak_rate = max(leak_rate, initial_leak_rate)
	SEND_SIGNAL(parent, COMSIG_MED_HEMOTHORAX_CHANGED, volume, volume - old_volume)

/datum/component/hemothorax/Destroy(force)
	UnregisterSignal(parent, list(COMSIG_LIVING_LIFE, COMSIG_LIVING_REVIVE))
	return ..()

/// Clears pooled chest blood and leak rate.
/datum/component/hemothorax/proc/on_revive(mob/living/living_parent, full_heal_flags)
	SIGNAL_HANDLER
	drain(volume, stop_leak = TRUE)

/datum/component/hemothorax/proc/on_life(mob/living/living_parent, seconds_per_tick, times_fired)
	SIGNAL_HANDLER
	if(living_parent.stat == DEAD)
		return

	if(leak_rate > 0)
		adjust_volume(leak_rate * seconds_per_tick)

	if(volume <= MED_HEMOTHORAX_MIN && leak_rate <= 0)
		qdel(src)

/// Adjusts pooled blood volume.
/datum/component/hemothorax/proc/adjust_volume(delta)
	var/old_volume = volume
	volume = clamp(volume + delta, MED_HEMOTHORAX_MIN, MED_HEMOTHORAX_MAX)
	var/actual_delta = volume - old_volume
	if(actual_delta != 0)
		SEND_SIGNAL(parent, COMSIG_MED_HEMOTHORAX_CHANGED, volume, actual_delta)
	if(volume <= MED_HEMOTHORAX_MIN && leak_rate <= 0)
		qdel(src)

/// Drains pooled chest blood and optionally stops passive accumulation.
/datum/component/hemothorax/proc/drain(amount, stop_leak = TRUE)
	if(stop_leak)
		leak_rate = 0
	adjust_volume(-abs(amount))
