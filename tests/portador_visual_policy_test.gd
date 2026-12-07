extends SceneTree

func _initialize() -> void:
	# One visible source per weapon. The legacy fallback remains intentionally available.
	for weapon in range(4):
		for rig in [false, true]:
			var layers := PortadorVisualPolicy.visible_layers(weapon, rig)
			var count := int(layers["articulated"]) + int(layers["canonical"]) + int(layers["proxy"])
			assert(count == 1)
			assert(layers["articulated"] == rig)
			if not rig:
				assert(layers["canonical"] == (weapon == 0))
				assert(layers["proxy"] == (weapon != 0))
	# Dodge must take priority over the weapon pose, without mutating gameplay state.
	var moving := PortadorVisualPolicy.animation_frame(&"run_forward", 0.42, 11.0, -1.0, 0.18, false)
	assert(moving["state"] == &"run_forward")
	assert(is_equal_approx(moving["progress"], 0.42))
	var dodging := PortadorVisualPolicy.animation_frame(&"bow_shot", 0.25, 10.10, 10.18, 0.18, false)
	assert(dodging["state"] == &"dodge")
	assert(dodging["progress"] > 0.0 and dodging["progress"] < 1.0)
	var finished := PortadorVisualPolicy.animation_frame(&"idle_ready", 0.0, 10.18, 10.18, 0.18, false)
	assert(finished["state"] == &"idle_ready")
	var longer := PortadorVisualPolicy.animation_frame(&"bow_punch", 0.0, 10.1, 10.25, 0.18, true)
	assert(longer["state"] == &"dodge")
	assert(longer["progress"] >= 0.0 and longer["progress"] <= 1.0)
	assert(PortadorVisualPolicy.effective_bow_charge(1, &"bow_shot", 0.0, 0.9) == 0.9)
	assert(PortadorVisualPolicy.effective_bow_charge(1, &"bow_draw", 0.5, 0.9) == 0.5)
	assert(PortadorVisualPolicy.effective_bow_charge(0, &"bow_shot", 0.2, 0.9) == 0.2)
	print("Phase 03 pure Portador visual policy PASS")
	quit(0)
