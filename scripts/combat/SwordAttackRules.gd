class_name SwordAttackRules
extends RefCounted

# Pure sword combo rules. A SceneTree, Player, Hitbox or animation is not needed.
# Preserve balance and timing of the pre-refactor Player._attack_sword().
static func next_combo_step(previous_step: int, now: float, last_attack_time: float, combo_window: float) -> int:
	if now - last_attack_time <= combo_window:
		return (previous_step % 3) + 1
	return 1

static func attack_data(step: int, riposte: bool, edge: bool, stagger: bool, finale: bool) -> Dictionary:
	var index := clampi(step, 1, 3) - 1
	var finisher_damage := 46 if riposte else 34
	var damage_values := [18, 22, finisher_damage]
	var lock_values := [0.24, 0.28, 0.40]
	var reach_values := [58.0, 64.0, 72.0]
	var angles := [0.18, -0.26, 0.42]
	var damage: int = damage_values[index] + (4 if edge else 0) + (14 if index == 2 and finale else 0)
	var knockback := 180.0 + float(index + 1) * 35.0
	if stagger:
		knockback += 60.0
	if index == 2 and riposte:
		knockback += 80.0
	return {
		"damage": damage,
		"knockback": knockback,
		"reach": reach_values[index],
		"lock_seconds": lock_values[index],
		"visual_angle": angles[index]
	}
