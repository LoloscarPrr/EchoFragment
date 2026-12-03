class_name BowAttackRules
extends RefCounted

# Pure data-only balance rules. No Player, SceneTree, Sprite2D or input.
# Values preserved from the v0.5.4 implementation.
const MELEE_HIT_DELAY := 0.13
const PUNCH_STAMINA := 5.0
const KICK_STAMINA := 7.0
const SHOT_STAMINA := 12.0
const CHARGE_STAMINA_BONUS := 6.0

static func stamina_cost(step: int, charge: float = 0.0) -> float:
	match step:
		BowCombo.PUNCH_COMBO:
			return PUNCH_STAMINA
		BowCombo.PUSH_KICK:
			return KICK_STAMINA
		_:
			return SHOT_STAMINA + CHARGE_STAMINA_BONUS * charge

static func melee_data(step: int) -> Dictionary:
	if step == BowCombo.PUSH_KICK:
		return {"lock_seconds": 0.36, "delay": MELEE_HIT_DELAY, "damage": 18, "knockback": 480.0, "reach": 62.0}
	return {"lock_seconds": 0.31, "delay": MELEE_HIT_DELAY, "damage": 15, "knockback": 85.0, "reach": 48.0}

static func shot_data(finisher: bool, charge: float, piercing: bool, quickdraw: bool, finisher_skill: bool) -> Dictionary:
	var recovery := (0.38 if finisher else 0.36) if quickdraw else (0.46 if finisher else 0.48)
	var base_damage := (34 if finisher else 28) if piercing else (26 if finisher else 20)
	var base_speed := 780.0 if piercing else 650.0
	var base_knockback := (220.0 if finisher else 160.0) if piercing else (200.0 if finisher else 130.0)
	var damage := BowCharge.damage(base_damage, charge)
	var speed := BowCharge.speed(base_speed, charge)
	if finisher and finisher_skill:
		damage += 12
		speed += 65.0
	return {
		"recovery": recovery,
		"damage": damage,
		"speed": speed,
		"knockback": BowCharge.knockback(base_knockback, charge),
		"spawn_delay": 0.11 if quickdraw else 0.17
	}
