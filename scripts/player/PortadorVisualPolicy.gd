class_name PortadorVisualPolicy
extends RefCounted

# Pure presentation decisions for the currently selected character renderer.
# No Player, SceneTree, Sprite2D, texture loading or game mutations.
# This preserves existing v0.5.4 fallback behavior until canonical art is approved.
static func visible_layers(weapon_mode: int, rig_ready: bool) -> Dictionary:
	var sword_equipped := weapon_mode == 0
	return {
		"articulated": rig_ready,
		"canonical": sword_equipped and not rig_ready,
		"proxy": not sword_equipped and not rig_ready
	}

static func animation_frame(state: StringName, progress: float, now: float, dodge_until: float, dodge_duration: float, cunning_step: bool) -> Dictionary:
	var result_state := state
	var result_progress := progress
	if now < dodge_until:
		result_state = &"dodge"
		var duration := dodge_duration + (0.05 if cunning_step else 0.0)
		result_progress = clampf(1.0 - (dodge_until - now) / maxf(0.01, duration), 0.0, 1.0)
	return {"state": result_state, "progress": result_progress}

static func effective_bow_charge(weapon_mode: int, state: StringName, current_charge: float, last_shot_charge: float) -> float:
	if weapon_mode == 1 and state == &"bow_shot":
		return last_shot_charge
	return current_charge
