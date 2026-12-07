class_name StaffAttackRules
extends RefCounted

# Pure spell/barrier numbers. Godot scene changes remain inside Player.
static func spell_data(focus: bool, channel: bool, overcharge: bool, echo: bool) -> Dictionary:
	var damage := 40 if overcharge else 28
	var knockback := 320.0 if overcharge else 230.0
	var speed := 430.0
	if echo:
		damage += 10
		knockback += 90.0
		speed += 80.0
	return {
		"stamina": 14.0 if focus else 20.0,
		"lock_seconds": 0.50 if channel else 0.62,
		"damage": damage,
		"knockback": knockback,
		"speed": speed
	}

static func barrier_data(focus: bool, channel: bool) -> Dictionary:
	return {
		"stamina": 19.0 if focus else 25.0,
		"hits": 3,
		"duration": WeaponActionRules.STAFF_BARRIER_DURATION,
		"cooldown": 7.0 if channel else 9.0
	}
