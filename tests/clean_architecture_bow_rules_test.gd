extends SceneTree

# Phase 00 characterization test: rules must not require a Player/scene.
func _initialize() -> void:
	var now := 100.0
	# Contextual first press: near = punches, far = direct arrow.
	assert(BowCombo.next_step(0, now, -1.0, true) == BowCombo.PUNCH_COMBO)
	assert(BowCombo.next_step(0, now, -1.0, false) == BowCombo.DIRECT_SHOT)

	# After punches, kick happens even if the target has moved away.
	assert(BowCombo.next_step(BowCombo.PUNCH_COMBO, now + 0.3, now + 1.0, false) == BowCombo.PUSH_KICK)
	# After kick, the same button emits the final arrow at long range.
	assert(BowCombo.next_step(BowCombo.PUSH_KICK, now + 0.5, now + 1.0, false) == BowCombo.FINISHER_SHOT)

	# At the exact deadline the current combo is still valid.
	assert(BowCombo.next_step(BowCombo.PUSH_KICK, 101.0, 101.0, false) == BowCombo.FINISHER_SHOT)
	# Expired combo starts a fresh contextual attack.
	assert(BowCombo.next_step(BowCombo.PUNCH_COMBO, 101.001, 101.0, true) == BowCombo.PUNCH_COMBO)
	assert(BowCombo.next_step(BowCombo.PUSH_KICK, 101.001, 101.0, false) == BowCombo.DIRECT_SHOT)

	# A defeated or out-of-front-range enemy must not count as close.
	assert(BowCombo.is_target_close(Vector2(48.0, 12.0), 1.0, 112.0))
	assert(not BowCombo.is_target_close(Vector2(-48.0, 12.0), 1.0, 112.0))
	assert(not BowCombo.is_target_close(Vector2(48.0, 120.0), 1.0, 112.0))
	assert(BowCharge.fraction(0.0) == 0.0)
	assert(BowCharge.fraction(BowCharge.MAX_DURATION) == 1.0)
	assert(BowCharge.damage(20, 0.0) == 20)
	assert(BowCharge.damage(20, 1.0) == 50)

	print("Clean Architecture Phase 00: pure bow rules PASS")
	quit(0)
