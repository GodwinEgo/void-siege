extends CharacterBody2D

const SCREEN_W = 1280.0
const SCREEN_H = 720.0

func _physics_process(delta: float) -> void:
	var player = get_tree().get_first_node_in_group("player")
	if not player or not is_instance_valid(player):
		return

	var spd: float = get_meta("speed", 80.0)
	var dir = (player.position - position).normalized()

	# Sinusoidal weave for visual variety
	var time = Time.get_ticks_msec() / 1000.0
	var weave = Vector2(
		sin(time * 2.2 + position.x * 0.012),
		cos(time * 1.7 + position.y * 0.012)
	) * 0.28
	dir = (dir + weave).normalized()

	# Soft screen-edge avoidance
	var margin = 40.0
	if position.x < margin:
		dir.x += (margin - position.x) / margin * 0.5
	elif position.x > SCREEN_W - margin:
		dir.x -= (position.x - (SCREEN_W - margin)) / margin * 0.5
	if position.y < margin:
		dir.y += (margin - position.y) / margin * 0.5
	elif position.y > SCREEN_H - margin:
		dir.y -= (position.y - (SCREEN_H - margin)) / margin * 0.5

	velocity = dir.normalized() * spd
	move_and_slide()

	# Face toward the player
	rotation = (player.position - position).angle() + PI / 2.0

	# Tint visual toward yellow as health drops (damage indicator)
	var hp: int = get_meta("health", 1)
	var max_hp: int = get_meta("max_health", 1)
	if hp < max_hp:
		var base_col: Color = get_meta("base_color", Color(0.9, 0.15, 0.15))
		var damage_ratio = 1.0 - float(hp) / float(max_hp)
		var target_col = base_col.lerp(Color(1.0, 1.0, 0.1, 1.0), damage_ratio * 0.6)
		var visual = get_node_or_null("Visual")
		if visual and visual is ColorRect:
			visual.color = target_col
