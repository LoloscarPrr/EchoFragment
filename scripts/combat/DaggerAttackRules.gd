class_name DaggerAttackRules
extends RefCounted

# Pure, deterministic combat configuration. Player retains effects and state.
const COMBO_WINDOW := 0.38

static func next_combo_step(previous_step: int, now: float, last_attack: float) -> int:
	if now - last_attack <= COMBO_WINDOW:
		return (previous_step % 4) + 1
	return 1

static func melee_data(step: int, flurry: bool, precision: bool, execution: bool, lunge: bool) -> Dictionary:
	var damage := 9 + step * 2
	if precision:
		damage += 4
	if step == 4 and execution:
		damage += 8
	return {
		"stamina": 5.0 if flurry else 8.0,
		"damage": damage,
		"knockback": 90.0,
		"reach": 46.0,
		"lock_seconds": 0.10 if flurry else 0.14,
		"lunge": 68.0 if lunge else 35.0,
		"visual_angle": 0.14 * (1 if step % 2 == 1 else -1)
	}

static func thrown_data(flurry: bool, precision: bool) -> Dictionary:
	return {
		"stamina": 8.0,
		"recharge": 3.05 if flurry else WeaponActionRules.DAGGER_RECHARGE,
		"damage": 22 + (5 if precision else 0),
		"speed": 760.0,
		"knockback": 180.0,
		"lock_seconds": 0.21
	}
