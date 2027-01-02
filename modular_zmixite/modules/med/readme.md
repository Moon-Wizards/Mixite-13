https://github.com/Moon-Wizards/Mixite-13/pulls/

## Quarry Medical

Module ID: QUARRYMED

### Description:

A rework of the ***biological***<!-- SO SHY YOU DON'T KILL ME --> medical loop, basically Casualties: Unknown while preserving existing medical mechanics.

Key features:
- **Dynamic Vitals & Hemodynamics (`/datum/component/physiology`):** biological species only (IPCs, plasmamen, golems, and holograms remain untouched). Tracks blood pressure (BP), heart rate (HR), $\text{SpO}_2$, blood viscosity, immunity ($0\text{–}200\%$), gut sickness ($0\text{–}100\%$), and opiate load (`op`), tuned for readable death spirals rather than sudden instant death.
- **Hemothorax (`/datum/component/hemothorax`):** Internal thoracic blood pooling that reduces lung capacity and $\text{SpO}_2$, requiring needle decompression or chest drain treatment.
- **Unified Limb Infections (`/datum/component/med_infection`):** Single per-bodypart infection component for burns, slashes, and pierces. Stealth below $25/100$ progression unless scanned or UV-checked, and spreads to adjacent limbs when Immunity is low. Existing burn wound infection ticks in `burns.dm` are overridden and routed into this system.
- **Derived Skin / Muscle / Bone Readouts:** Limb layer states are derived directly from existing `brute_dam`, `burn_dam`, and `/datum/wound/*` datums (including `/datum/wound/blunt/bone/moderate` dislocations and fractures).
- **Tool-Tiered Procedures:** Adds missing tool tiers for shrapnel extraction (bare hands → knife/wirecutters → hemostat), hemothorax drainage (improvised needle → chest drain / decompression needle), and wound debridement/disinfection (cloth/water → alcohol/saline → chlorhexidine/surgical).
- **Pharmacology:** Hooks existing painkillers (`Morphine`, `Tramadol`, `Oxycodone`, etc.) into opiate load, BP, and viscosity; adds Vasopressin, Sodium Nitroprusside, Streptokinase, and a procoagulant.
- **Disfigurements:** Adds toggleable **missing lower jaw** (slurred speech, blocked mask slot, reduced eating) and **single missing eye** (directional half-blindness overlay) traits on `/obj/item/bodypart/head` alongside existing `TRAIT_DISFIGURED` and organ loss.
- **Integrated Health Analyzer & Self-Inspect Readouts:** Vitals and non-nominal limb integrity (`Skin`, `Muscle`, `Bone`) show directly inside the existing Health Analyzer readout, while self-inspect outputs qualitative feel-based prose.

### Upstream Proc/File Changes:

- `code/datums/embedding.dm`: `/datum/embedding/proc/try_pluck` (fixes inverted `safe_pluck` check so hemostats are fast/clean and wirecutters are slower/damaging).
- `code/game/objects/items/devices/scanners/health_analyzer.dm`: `/proc/healthscan` (adds Quarry Medical vitals readout and non-nominal limb layer integrity lines inside the existing health analyzer chat box).
- `code/modules/surgery/operations/_operation.dm`: `/datum/surgery_operation/proc/success` (operating without `/obj/item/clothing/gloves/latex` or subtype risks contaminating the operated limb; wearing them guarantees sterile surgery).
- `code/modules/vending/medical.dm`: `/obj/machinery/vending/medical` (`products` stocked with chest drain kits and chlorhexidine wipe boxes).
- `code/modules/mob/living/carbon/human/human_defense.dm`: `/mob/living/carbon/human/check_self_for_injuries` (appends qualitative feel-based vital feedback in a separate blue box).

### Modular Overrides:

- `modular_zmixite/master_files/code/datums/components/food/edible.dm`: `/datum/component/edible/CanConsume` (blocks self-feeding when missing lower jaw so another player must feed them).
- `modular_zmixite/master_files/code/datums/wounds/burns.dm`: `/datum/wound/burn/flesh/handle_process` (reroutes native burn infection buildup/sanitization into `/datum/component/med_infection`).
- `modular_zmixite/master_files/code/datums/wounds/slash.dm`: `/datum/wound/slash/flesh/wound_injury` (seeds `/datum/component/med_infection` on open slash wounds).
- `modular_zmixite/master_files/code/datums/wounds/pierce.dm`: `/datum/wound/pierce/bleed/wound_injury` (seeds `/datum/component/med_infection` on open pierce wounds).
- `modular_zmixite/master_files/code/modules/mob/living/carbon/human/human_say.dm`: `/mob/living/carbon/human/say`
- `modular_zmixite/master_files/code/modules/reagents/reagent_containers/rag.dm`: `/obj/item/rag/interact_with_atom` (adds alcohol-soaked damp rag ghetto disinfection scaling with `boozepower`).
- `modular_zmixite/master_files/code/modules/surgery/operations/operation_plastic_surgery.dm`: `/datum/surgery_operation/limb/plastic_surgery/pre_preop`, `/datum/surgery_operation/limb/plastic_surgery/on_success` (allows reconstructing missing lower jaw and single missing eye without name selection).
- `modular_zmixite/master_files/code/reagents/medicine.dm`: `/datum/reagent/medicine/spaceacillin/on_mob_life`, `/datum/reagent/medicine/cryoxadone/on_mob_life`, `/datum/reagent/medicine/morphine/on_mob_life`, `/datum/reagent/toxin/fentanyl/on_mob_life`, `/datum/reagent/medicine/sansufentanyl/on_mob_life`, `/datum/reagent/medicine/sansufentanyl_base/on_mob_life`, `/datum/reagent/drug/opium/on_mob_life`, `/datum/reagent/drug/opium/heroin/on_mob_life`, `/datum/reagent/drug/opium/blacktar/on_mob_life`, `/datum/reagent/drug/krokodil/on_mob_life`, `/datum/reagent/medicine/coagulant/on_mob_life`, `/datum/reagent/medicine/epinephrine/on_mob_life`, `/datum/reagent/medicine/atropine/on_mob_life` (hooks into opiate load, viscosity, and vascular tone alongside existing `coagulant/fabricated` override).

### Defines:

- `code/__DEFINES/~zmixite_defines/medical.dm`:
  - Vitals thresholds (`MED_BP_*`, `MED_HR_*`, `MED_SPO2_*`, `MED_VISCOSITY_*`, `MED_VASCULAR_TONE_*`, `MED_IMMUNITY_*`, `MED_GUT_SICKNESS_*`)
  - Opiate load limits (`MED_OPIATE_*`)
  - Hemothorax thresholds (`MED_HEMOTHORAX_*`)
  - Infection & stealth thresholds (`MED_INFECTION_*`)
  - Panel & timing constants (`MED_PHYSIO_SLOW_TICK_INTERVAL`, `MED_LAYER_HEALTH_MAX`, `MED_PANEL_MODE_*`, `MED_TOOL_TIME_*`, `MED_DRAIN_TIME_*`)
  - Disfigurement traits (`TRAIT_QUARRYMED_MISSING_JAW`, `TRAIT_QUARRYMED_MISSING_EYE`)
  - DCS signals (`COMSIG_MED_PHYSIOLOGY_UPDATED`, `COMSIG_MED_HEMOTHORAX_CHANGED`, `COMSIG_MED_INFECTION_CHANGED`)

### Included files that are not contained in this module:

- `code/__DEFINES/~zmixite_defines/medical.dm`

### Credits:

- Casualties: Unknown
- MisleadingName
