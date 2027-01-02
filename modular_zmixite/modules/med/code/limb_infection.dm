/// Tracks unified limb infection level on a biological bodypart.
/datum/component/med_infection
	dupe_mode = COMPONENT_DUPE_UNIQUE_PASSARGS

	/// Current infection progression (0-100).
	var/level = MED_INFECTION_MIN
	/// Current base growth rate per second when unsanitized.
	var/growth_rate = 0
	/// Remaining sanitization buffer that freezes and reverses infection.
	var/sanitization = 0
	/// Weakref to the current human owner receiving physiology updates.
	var/datum/weakref/owner_ref
	/// Cached timestamp or accumulator for staggered adjacent-limb spread checks.
	var/spread_accumulator = 0

/datum/component/med_infection/Initialize(initial_level = 0, initial_rate = 0.08, initial_sanitization = 0)
	if(!isbodypart(parent))
		return COMPONENT_INCOMPATIBLE

	var/obj/item/bodypart/limb = parent
	if(limb.bodytype & BODYTYPE_ROBOTIC)
		return COMPONENT_INCOMPATIBLE

	level = clamp(initial_level, MED_INFECTION_MIN, MED_INFECTION_MAX)
	growth_rate = max(initial_rate, 0)
	sanitization = max(initial_sanitization, 0)

	if(level <= MED_INFECTION_MIN && growth_rate <= 0 && sanitization <= 0)
		return COMPONENT_REDUNDANT

	bind_owner(limb.owner)

/datum/component/med_infection/InheritComponent(datum/component/med_infection/new_component, i_am_original, initial_level = 0, initial_rate = 0.08, initial_sanitization = 0)
	if(new_component)
		initial_level = new_component.level
		initial_rate = new_component.growth_rate
		initial_sanitization = new_component.sanitization

	level = clamp(max(level, initial_level), MED_INFECTION_MIN, MED_INFECTION_MAX)
	growth_rate = max(growth_rate, initial_rate)
	sanitization = max(sanitization, initial_sanitization)

	var/obj/item/bodypart/limb = parent
	if(limb?.owner && owner_ref?.resolve() != limb.owner)
		bind_owner(limb.owner)

/datum/component/med_infection/Destroy(force)
	unbind_owner()
	return ..()

/// Binds physiology and revive signals to the given owner mob.
/datum/component/med_infection/proc/bind_owner(mob/living/carbon/human/new_owner)
	unbind_owner()
	if(!istype(new_owner) || !new_owner.is_med_rework_bio())
		return
	new_owner.ensure_med_physiology()
	owner_ref = WEAKREF(new_owner)
	RegisterSignal(new_owner, COMSIG_MED_PHYSIOLOGY_UPDATED, PROC_REF(on_physiology_updated))
	RegisterSignal(new_owner, COMSIG_LIVING_REVIVE, PROC_REF(on_revive))

/// Unregisters all signals from the cached owner mob.
/datum/component/med_infection/proc/unbind_owner()
	var/mob/living/carbon/human/old_owner = owner_ref?.resolve()
	if(old_owner)
		UnregisterSignal(old_owner, list(COMSIG_MED_PHYSIOLOGY_UPDATED, COMSIG_LIVING_REVIVE))
	owner_ref = null

/// Clears the infection completely when the owner is rejuvenated.
/datum/component/med_infection/proc/on_revive(mob/living/living_parent, full_heal_flags)
	SIGNAL_HANDLER
	qdel(src)

/// Updates infection progression, immunity regression, and adjacent-limb spread.
/datum/component/med_infection/proc/on_physiology_updated(mob/living/carbon/human/owner, datum/component/physiology/physio)
	SIGNAL_HANDLER
	var/obj/item/bodypart/limb = parent
	if(!istype(limb) || limb.owner != owner)
		return

	var/dt = MED_PHYSIO_SLOW_TICK_INTERVAL
	if(HAS_TRAIT(owner, TRAIT_STASIS))
		return

	if(HAS_TRAIT(owner, TRAIT_VIRUS_RESISTANCE))
		sanitization += 0.5 * dt

	if(sanitization > 0)
		adjust_level(-0.45 * dt)
		sanitization = max(sanitization - (0.35 * dt), 0)
		return

	var/immunity_ratio = physio ? (physio.immunity / MED_IMMUNITY_NORMAL) : 1
	var/effective_rate = growth_rate
	if(HAS_TRAIT(owner, TRAIT_IMMUNODEFICIENCY))
		effective_rate += 0.08

	if(immunity_ratio >= 1.2 && level < MED_INFECTION_SPREAD_THRESHOLD)
		adjust_level(-0.18 * (immunity_ratio - 1) * dt)
	else
		var/immunity_mult = clamp(1.5 - (immunity_ratio * 0.65), 0.35, 1.8)
		adjust_level(effective_rate * immunity_mult * dt)

	if(level >= 30)
		owner.adjust_stamina_loss(0.8 * dt)
		if(prob(8) && owner.stat == STABLE && !IS_UNCONSCIOUS(owner))
			to_chat(owner, span_warning("Your infected [limb.plaintext_zone] aches warmly."))
	if(level >= 50)
		owner.adjust_tox_loss(0.45 * dt)
		owner.adjust_stamina_loss(1.4 * dt)
		limb.receive_damage(brute = 0.25 * dt)
		if(owner.bodytemperature < (T0C + 40))
			owner.bodytemperature = min(owner.bodytemperature + (0.3 * dt), T0C + 40)
	if(level >= 75)
		owner.adjust_tox_loss(0.95 * dt)
		limb.receive_damage(brute = 0.55 * dt)
		if(prob(10) && owner.stat == STABLE && !IS_UNCONSCIOUS(owner))
			to_chat(owner, span_userdanger("Feverish pain shoots through your festering [limb.plaintext_zone]!"))

	if(limb.body_zone == BODY_ZONE_CHEST && level >= 30)
		var/organ_dmg = (level >= 60 ? 0.35 : 0.15) * dt
		for(var/slot in list(ORGAN_SLOT_HEART, ORGAN_SLOT_LUNGS, ORGAN_SLOT_LIVER, ORGAN_SLOT_STOMACH))
			var/obj/item/organ/chest_organ = owner.get_organ_slot(slot)
			if(chest_organ && !(chest_organ.organ_flags & ORGAN_ROBOTIC))
				chest_organ.apply_organ_damage(organ_dmg)

	spread_accumulator += dt
	if(level >= MED_INFECTION_SPREAD_THRESHOLD && immunity_ratio < 1.1 && spread_accumulator >= 12)
		spread_accumulator = 0
		try_spread_to_adjacent(owner, limb)

/// Attempts to seed infection onto an adjacent biological bodypart.
/datum/component/med_infection/proc/try_spread_to_adjacent(mob/living/carbon/human/owner, obj/item/bodypart/source_limb)
	var/list/adjacent_zones = get_adjacent_zones(source_limb.body_zone)
	if(!length(adjacent_zones))
		return
	var/target_zone = pick(adjacent_zones)
	var/obj/item/bodypart/target_limb = owner.get_bodypart(target_zone)
	if(!istype(target_limb) || (target_limb.bodytype & BODYTYPE_ROBOTIC))
		return
	var/datum/component/med_infection/existing = target_limb.GetComponent(/datum/component/med_infection)
	if(existing && existing.level >= 15)
		return
	target_limb.ensure_med_infection(8, 0.06)
	to_chat(owner, span_warning("A dull, feverish ache creeps from your [source_limb.plaintext_zone] into your [target_limb.plaintext_zone]."))

/// Adjusts infection level and deletes the component when fully cleared.
/datum/component/med_infection/proc/adjust_level(delta)
	var/old_level = level
	level = clamp(level + delta, MED_INFECTION_MIN, MED_INFECTION_MAX)
	if(level != old_level)
		var/obj/item/bodypart/limb = parent
		if(limb?.owner)
			SEND_SIGNAL(limb.owner, COMSIG_MED_INFECTION_CHANGED, limb, level)
	if(level <= MED_INFECTION_MIN && sanitization <= 0 && growth_rate <= 0)
		qdel(src)

/// Adds sanitization buffer to pause and reduce limb infection.
/datum/component/med_infection/proc/add_sanitization(amount)
	sanitization = max(sanitization + amount, 0)

/// Ensures this biological bodypart has a med_infection component and returns it.
/obj/item/bodypart/proc/ensure_med_infection(initial_level = 0, initial_rate = 0.08, initial_sanitization = 0)
	if(bodytype & BODYTYPE_ROBOTIC)
		return null
	if(ishuman(owner))
		var/mob/living/carbon/human/human_owner = owner
		if(!human_owner.is_med_rework_bio())
			return null
	var/datum/component/med_infection/existing = GetComponent(/datum/component/med_infection)
	if(existing)
		if(initial_level > existing.level)
			existing.adjust_level(initial_level - existing.level)
		if(initial_rate > existing.growth_rate)
			existing.growth_rate = initial_rate
		if(initial_sanitization > 0)
			existing.add_sanitization(initial_sanitization)
		return existing
	return AddComponent(/datum/component/med_infection, initial_level, initial_rate, initial_sanitization)

/// Returns TRUE if any bodypart on this carbon mob has an active med_infection component.
/mob/living/carbon/proc/has_quarrymed_infections()
	for(var/obj/item/bodypart/limb as anything in bodyparts)
		var/datum/component/med_infection/infection = limb.GetComponent(/datum/component/med_infection)
		if(infection && infection.level > 0)
			return TRUE
	return FALSE

/// Returns the body zones adjacent to the given zone for infection spread.
/datum/component/med_infection/proc/get_adjacent_zones(zone)
	switch(zone)
		if(BODY_ZONE_HEAD, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
			return list(BODY_ZONE_CHEST)
		if(BODY_ZONE_CHEST)
			return list(BODY_ZONE_HEAD, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
	return list()
