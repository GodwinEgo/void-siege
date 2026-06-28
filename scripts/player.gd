extends CharacterBody2D

const SPEED = 220.0
const SCREEN_W = 1280.0
const SCREEN_H = 720.0

func _physics_process(delta: float) -> void:
	# WASD / arrow key movement
	var input_dir = Vector2(
		Input.get_axis("ui_left", "ui_right"),
		Input.get_axis("ui_up", "ui_down")
	)

	if input_dir != Vector2.ZERO:
		velocity = input_dir.normalized() * SPEED
	else:
		velocity = velocity.move_toward(Vector2.ZERO, SPEED * 8.0 * delta)

	move_and_slide()

	# Clamp player within screen bounds
	position.x = clamp(position.x, 24.0, SCREEN_W - 24.0)
	position.y = clamp(position.y, 24.0, SCREEN_H - 24.0)

	# Rotate ship to face mouse cursor
	var mouse_pos = get_global_mouse_position()
	var target_angle = (mouse_pos - position).angle() + PI / 2.0
	rotation = lerp_angle(rotation, target_angle, 0.25)

	# Engine glow pulse based on movement speed
	var glow = get_node_or_null("Glow")
	if glow and glow is ColorRect:
		var speed_ratio = velocity.length() / SPEED
		glow.color = Color(0.0, 1.0, 1.0, 0.4 + speed_ratio * 0.6)
		glow.size = Vector2(8.0 + speed_ratio * 4.0, 8.0 + speed_ratio * 4.0)
		glow.position = Vector2(-(glow.size.x / 2.0), 14.0)
