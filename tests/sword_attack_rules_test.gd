extends SceneTree

# Characterization of sword combo before progressive component extraction.
func _initialize() -> void:
	assert(SwordAttackRules.next_combo_step(0, 10.0, -99.0, 0.55) == 1)
	assert(SwordAttackRules.next_combo_step(1, 10.2, 10.0, 0.55) == 2)
	assert(SwordAttackRules.next_combo_step(2, 10.5, 10.2, 0.55) == 3)
	assert(SwordAttackRules.next_combo_step(3, 10.7, 10.5, 0.55) == 1)
	assert(SwordAttackRules.next_combo_step(2, 11.0, 10.0, 0.55) == 1)
	var first := SwordAttackRules.attack_data(1, false, false, false, false)
	assert(first["damage"] == 18 and first["knockback"] == 215.0)
	assert(first["reach"] == 58.0 and first["lock_seconds"] == 0.24)
	var second := SwordAttackRules.attack_data(2, false, false, false, false)
	assert(second["damage"] == 22 and second["knockback"] == 250.0)
	assert(second["visual_angle"] == -0.26)
	var third := SwordAttackRules.attack_data(3, false, false, false, false)
	assert(third["damage"] == 34 and third["knockback"] == 285.0)
	assert(third["reach"] == 72.0 and third["lock_seconds"] == 0.40)
	var skilled := SwordAttackRules.attack_data(3, true, true, true, true)
	assert(skilled["damage"] == 64)
	assert(skilled["knockback"] == 425.0)
	assert(skilled["reach"] == 72.0)
	print("Phase 02 SwordAttackRules PASS")
	quit(0)
