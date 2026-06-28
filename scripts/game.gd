extends Node2D

const SCREEN_W = 1280.0
const SCREEN_H = 720.0

var score: int = 0
var wave: int = 1
var max_waves: int = 5
var enemies_alive: int = 0
var enemies_to_spawn: int = 0
var player_node: CharacterBody2D = null
var is_game_over: bool = false
var wave_in_progress: bool = false
var shoot_cooldown: float = 0.0
var spawn_timer: float = 0.0
var spawn_interval: float = 1.5

# HUD nodes
var lbl_score: Label = null
var lbl_wave: Label = null
var lbl_health: Label = null
var lbl_center: Label = null
var hud_canvas: CanvasLayer = null

# Container nodes
var bullets_node: Node2D = null
var enemies_node: Node2D = null
var particles_node: Node2D = null

# -----------------------------------------------------------------------
# SETUP
# -----------------------------------------------------------------------

func _ready() -> void:
	randomize()
	_setup_background()
	_setup_hud()
	_create_player()

	bullets_node = Node2D.new()
	bullets_node.name = "Bullets"
	add_child(bullets_node)

	enemies_node = Node2D.new()
	enemies_node.name = "Enemies"
	add_child(enemies_node)

	particles_node = Node2D.new()
	particles_node.name = "Particles"
	add_child(particles_node)

	await get_tree().create_timer(0.5).timeout
	_start_wave(wave)

func _setup_background() -> void:
	var bg = ColorRect.new()
	bg.size = Vector2(SCREEN_W, SCREEN_H)
	bg.color = Color(0.02, 0.02, 0.06, 1.0)
	add_child(bg)

	# Star field
	for i in range(120):
		var star = ColorRect.new()
		var sz = randf_range(1.0, 3.0)
		star.size = Vector2(sz, sz)
		star.color = Color(1.0, 1.0, 1.0, randf_range(0.2, 0.9))
		star.position = Vector2(randf_range(0, SCREEN_W), randf_range(0, SCREEN_H))
		add_child(star)

func _setup_hud() -> void:
	hud_canvas = CanvasLayer.new()
	hud_canvas.layer = 10
	add_child(hud_canvas)

	# Score (top-left)
	lbl_score = Label.new()
	lbl_score.add_theme_font_size_override("font_size", 22)
	lbl_score.add_theme_color_override("font_color", Color(0.0, 0.85, 1.0))
	lbl_score.position = Vector2(16, 12)
	hud_canvas.add_child(lbl_score)

	# Wave (top-center)
	lbl_wave = Label.new()
	lbl_wave.add_theme_font_size_override("font_size", 22)
	lbl_wave.add_theme_color_override("font_color", Color(1.0, 0.85, 0.0))
	lbl_wave.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_wave.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	lbl_wave.offset_bottom = 40
	hud_canvas.add_child(lbl_wave)

	# Health (top-right)
	lbl_health = Label.new()
	lbl_health.add_theme_font_size_override("font_size", 22)
	lbl_health.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
	lbl_health.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	lbl_health.offset_left = -200
	lbl_health.offset_bottom = 40
	hud_canvas.add_child(lbl_health)

	# Center announcement label
	lbl_center = Label.new()
	lbl_center.add_theme_font_size_override("font_size", 36)
	lbl_center.add_theme_color_override("font_color", Color.WHITE)
	lbl_center.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_center.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_center.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_center.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	lbl_center.offset_left = -360
	lbl_center.offset_right = 360
	lbl_center.offset_top = -80
	lbl_center.offset_bottom = 80
	lbl_center.visible = false
	hud_canvas.add_child(lbl_center)

	# Controls hint (bottom)
	var lbl_hint = Label.new()
	lbl_hint.text = "WASD move  |  Mouse aim  |  LClick shoot  |  ESC menu"
	lbl_hint.add_theme_font_size_override("font_size", 14)
	lbl_hint.add_theme_color_override("font_color", Color(0.4, 0.5, 0.6, 0.7))
	lbl_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	lbl_hint.offset_top = -28
	hud_canvas.add_child(lbl_hint)

	_update_hud()

func _update_hud() -> void:
	if lbl_score:
		lbl_score.text = "SCORE: " + str(score)
	if lbl_wave:
		lbl_wave.text = "WAVE " + str(wave) + " / " + str(max_waves)
	if lbl_health:
		if player_node and is_instance_valid(player_node):
			var hp: int = player_node.get_meta("health", 3)
			var hearts = ""
			for i in range(hp):
				hearts += "♥ "
			lbl_health.text = "HP: " + hearts.strip_edges()
		else:
			lbl_health.text = "HP: ---"

# -----------------------------------------------------------------------
# PLAYER CREATION
# -----------------------------------------------------------------------

func _create_player() -> void:
	player_node = CharacterBody2D.new()
	player_node.name = "Player"
	player_node.position = Vector2(SCREEN_W / 2.0, SCREEN_H - 120.0)
	player_node.add_to_group("player")
	player_node.set_meta("health", 3)
	player_node.set_meta("invincible_timer", 0.0)

	# Collision
	var shape = CollisionShape2D.new()
	var capsule = CapsuleShape2D.new()
	capsule.radius = 14.0
	capsule.height = 18.0
	shape.shape = capsule
	player_node.add_child(shape)

	# Ship body
	var body = ColorRect.new()
	body.name = "Body"
	body.size = Vector2(24, 36)
	body.color = Color(0.0, 0.75, 1.0, 1.0)
	body.position = Vector2(-12, -18)
	player_node.add_child(body)

	# Left wing
	var wing_l = ColorRect.new()
	wing_l.name = "WingL"
	wing_l.size = Vector2(10, 14)
	wing_l.color = Color(0.0, 0.5, 0.8, 1.0)
	wing_l.position = Vector2(-22, -4)
	player_node.add_child(wing_l)

	# Right wing
	var wing_r = ColorRect.new()
	wing_r.name = "WingR"
	wing_r.size = Vector2(10, 14)
	wing_r.color = Color(0.0, 0.5, 0.8, 1.0)
	wing_r.position = Vector2(12, -4)
	player_node.add_child(wing_r)

	# Engine glow
	var glow = ColorRect.new()
	glow.name = "Glow"
	glow.size = Vector2(8, 8)
	glow.color = Color(0.0, 1.0, 1.0, 0.8)
	glow.position = Vector2(-4, 18)
	player_node.add_child(glow)

	var script = load("res://scripts/player.gd")
	player_node.set_script(script)
	add_child(player_node)

# -----------------------------------------------------------------------
# WAVE MANAGEMENT
# -----------------------------------------------------------------------

func _start_wave(wave_num: int) -> void:
	wave_in_progress = true
	enemies_alive = 0

	lbl_center.text = "- WAVE " + str(wave_num) + " -"
	lbl_center.add_theme_color_override("font_color", Color(1.0, 0.85, 0.0))
	lbl_center.visible = true

	await get_tree().create_timer(1.5).timeout
	if not is_instance_valid(lbl_center):
		return
	lbl_center.visible = false

	# Enemy count scales with wave
	var count = 4 + (wave_num - 1) * 3
	enemies_to_spawn = count
	spawn_interval = max(0.4, 1.5 - wave_num * 0.2)
	spawn_timer = 0.0
	_update_hud()

func _wave_complete() -> void:
	wave_in_progress = false
	var bonus = 50 * wave
	score += bonus
	_save_high_score()
	_update_hud()

	if wave >= max_waves:
		lbl_center.text = "YOU WIN!\nFinal Score: " + str(score) + "\n\n[R] Play Again     [M] Menu"
		lbl_center.add_theme_color_override("font_color", Color(0.0, 1.0, 0.5))
		lbl_center.visible = true
		is_game_over = true
	else:
		lbl_center.text = "WAVE " + str(wave) + " CLEARED!\n+" + str(bonus) + " BONUS"
		lbl_center.add_theme_color_override("font_color", Color(0.0, 1.0, 0.5))
		lbl_center.visible = true

		await get_tree().create_timer(2.0).timeout
		if not is_instance_valid(lbl_center):
			return
		lbl_center.visible = false
		wave += 1
		_start_wave(wave)

func _game_over() -> void:
	is_game_over = true
	wave_in_progress = false
	_save_high_score()
	if lbl_center:
		lbl_center.text = "GAME OVER\nScore: " + str(score) + "\n\n[R] Restart     [M] Menu"
		lbl_center.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
		lbl_center.visible = true

# -----------------------------------------------------------------------
# SPAWNING
# -----------------------------------------------------------------------

func _spawn_enemy() -> void:
	# Pick a random screen edge to spawn from
	var side = randi_range(0, 3)
	var spawn_pos: Vector2
	match side:
		0: spawn_pos = Vector2(randf_range(50, SCREEN_W - 50), -35.0)
		1: spawn_pos = Vector2(randf_range(50, SCREEN_W - 50), SCREEN_H + 35.0)
		2: spawn_pos = Vector2(-35.0, randf_range(50, SCREEN_H - 50))
		3: spawn_pos = Vector2(SCREEN_W + 35.0, randf_range(50, SCREEN_H - 50))

	# Determine enemy type based on wave
	var enemy_type: int = 0
	if wave >= 4:
		enemy_type = randi_range(0, 2)
	elif wave >= 2:
		enemy_type = randi_range(0, 1)

	var enemy = CharacterBody2D.new()
	enemy.position = spawn_pos
	enemy.add_to_group("enemy")

	var shape = CollisionShape2D.new()
	var circle = CircleShape2D.new()

	var hp: int
	var spd: float
	var size_mult: float
	var col: Color
	var shoot_rate: float

	match enemy_type:
		0:  # Basic — red, moderate speed
			hp = 1
			spd = 80.0 + wave * 12.0
			size_mult = 1.0
			col = Color(0.9, 0.15, 0.15, 1.0)
			shoot_rate = 2.5
		1:  # Fast — orange, high speed, small
			hp = 1
			spd = 140.0 + wave * 15.0
			size_mult = 0.75
			col = Color(0.9, 0.5, 0.0, 1.0)
			shoot_rate = 3.5
		2:  # Heavy — purple, slow, tanky
			hp = 3
			spd = 50.0 + wave * 8.0
			size_mult = 1.5
			col = Color(0.5, 0.0, 0.9, 1.0)
			shoot_rate = 1.8
		_:
			hp = 1; spd = 80.0; size_mult = 1.0
			col = Color(0.9, 0.2, 0.2); shoot_rate = 2.5

	circle.radius = 16.0 * size_mult
	shape.shape = circle
	enemy.add_child(shape)

	# Main visual body
	var vsz = Vector2(28, 28) * size_mult
	var visual = ColorRect.new()
	visual.name = "Visual"
	visual.size = vsz
	visual.color = col
	visual.position = -vsz / 2.0
	enemy.add_child(visual)

	# Inner highlight detail
	var inner = ColorRect.new()
	inner.name = "Inner"
	inner.size = vsz * 0.35
	inner.color = Color(1.0, 1.0, 1.0, 0.35)
	inner.position = vsz * 0.1
	enemy.add_child(inner)

	enemy.set_meta("health", hp)
	enemy.set_meta("max_health", hp)
	enemy.set_meta("speed", spd)
	enemy.set_meta("base_color", col)
	enemy.set_meta("shoot_timer", randf_range(0.5, shoot_rate))
	enemy.set_meta("shoot_rate", shoot_rate)
	enemy.set_meta("type", enemy_type)

	var escript = load("res://scripts/enemy.gd")
	enemy.set_script(escript)

	enemies_node.add_child(enemy)
	enemies_alive += 1

func _spawn_bullet(from: Vector2, to: Vector2, is_player: bool) -> void:
	var bullet = ColorRect.new()
	var dir = (to - from).normalized()

	if is_player:
		bullet.size = Vector2(5, 16)
		bullet.color = Color(0.0, 1.0, 0.85, 1.0)
		bullet.set_meta("speed", 680.0)
	else:
		bullet.size = Vector2(8, 8)
		bullet.color = Color(1.0, 0.35, 0.0, 1.0)
		bullet.set_meta("speed", 280.0)

	bullet.pivot_offset = bullet.size / 2.0
	bullet.position = from - bullet.size / 2.0
	bullet.set_meta("direction", dir)
	bullet.set_meta("player_bullet", is_player)
	bullet.rotation = dir.angle() + PI / 2.0

	bullets_node.add_child(bullet)

# -----------------------------------------------------------------------
# HIT DETECTION & EFFECTS
# -----------------------------------------------------------------------

func _hit_enemy(enemy: Node, bullet: Node) -> void:
	if not is_instance_valid(bullet) or not is_instance_valid(enemy):
		return
	bullet.queue_free()

	var hp: int = enemy.get_meta("health", 1) - 1
	enemy.set_meta("health", hp)

	_spawn_hit_flash(enemy.position, Color(1.0, 1.0, 0.6, 0.9))

	if hp <= 0:
		var etype: int = enemy.get_meta("type", 0)
		_spawn_explosion(enemy.position, etype)
		enemy.queue_free()
		enemies_alive = max(0, enemies_alive - 1)

		var pts: int
		match etype:
			0: pts = 10
			1: pts = 15
			2: pts = 30
			_: pts = 10
		score += pts * wave
		_update_hud()

func _hit_player(bullet: Node) -> void:
	if not is_instance_valid(bullet):
		return
	bullet.queue_free()

	if not player_node or not is_instance_valid(player_node):
		return

	var hp: int = player_node.get_meta("health", 3) - 1
	player_node.set_meta("health", hp)
	player_node.set_meta("invincible_timer", 1.8)

	_spawn_hit_flash(player_node.position, Color(1.0, 0.1, 0.1, 0.9))
	_update_hud()

	if hp <= 0:
		_spawn_explosion(player_node.position, 2)
		player_node.queue_free()
		player_node = null
		await get_tree().create_timer(0.4).timeout
		_game_over()

func _spawn_hit_flash(pos: Vector2, color: Color) -> void:
	var flash = ColorRect.new()
	flash.size = Vector2(22, 22)
	flash.color = color
	flash.position = pos - Vector2(11, 11)
	particles_node.add_child(flash)
	await get_tree().create_timer(0.08).timeout
	if is_instance_valid(flash):
		flash.queue_free()

func _spawn_explosion(pos: Vector2, etype: int) -> void:
	var count = 10 if etype == 2 else 6
	var now = Time.get_ticks_msec() / 1000.0
	for i in range(count):
		var particle = ColorRect.new()
		var sz = randf_range(3.0, 11.0)
		particle.size = Vector2(sz, sz)
		particle.color = Color(
			randf_range(0.85, 1.0),
			randf_range(0.25, 0.65),
			0.0,
			1.0
		)
		particle.position = pos + Vector2(randf_range(-16, 16), randf_range(-16, 16))
		particle.set_meta("velocity", Vector2(randf_range(-130, 130), randf_range(-130, 130)))
		particle.set_meta("lifetime", randf_range(0.3, 0.75))
		particle.set_meta("born", now)
		particles_node.add_child(particle)

# -----------------------------------------------------------------------
# PROCESS & PHYSICS
# -----------------------------------------------------------------------

func _process(delta: float) -> void:
	_update_particles(delta)
	_process_invincibility(delta)
	_process_enemy_shooting(delta)

	if is_game_over or not wave_in_progress:
		return

	# Spawn queue
	if enemies_to_spawn > 0:
		spawn_timer -= delta
		if spawn_timer <= 0.0:
			spawn_timer = spawn_interval
			_spawn_enemy()
			enemies_to_spawn -= 1

	# Wave completion check
	if enemies_to_spawn <= 0 and enemies_alive <= 0:
		_wave_complete()

	# Player shooting
	if player_node and is_instance_valid(player_node):
		shoot_cooldown -= delta
		var fire_rate = 0.16 if wave >= 3 else 0.22
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and shoot_cooldown <= 0.0:
			shoot_cooldown = fire_rate
			_spawn_bullet(player_node.position, get_global_mouse_position(), true)

func _physics_process(delta: float) -> void:
	# Move bullets and check collisions
	for bullet in bullets_node.get_children():
		if not is_instance_valid(bullet):
			continue

		var dir: Vector2 = bullet.get_meta("direction", Vector2.UP)
		var spd: float = bullet.get_meta("speed", 600.0)
		bullet.position += dir * spd * delta

		# Remove off-screen bullets
		var bpos = bullet.position
		if bpos.x < -30 or bpos.x > SCREEN_W + 30 or bpos.y < -30 or bpos.y > SCREEN_H + 30:
			bullet.queue_free()
			continue

		var is_player_bullet: bool = bullet.get_meta("player_bullet", false)

		if is_player_bullet:
			# Check vs enemies
			for enemy in enemies_node.get_children():
				if not is_instance_valid(enemy) or not is_instance_valid(bullet):
					continue
				var radius = 16.0 * (1.0 if enemy.get_meta("type", 0) != 2 else 1.5)
				if bullet.position.distance_to(enemy.position) < radius + 10.0:
					_hit_enemy(enemy, bullet)
					break
		else:
			# Check vs player
			if player_node and is_instance_valid(player_node):
				var inv: float = player_node.get_meta("invincible_timer", 0.0)
				if inv <= 0.0 and bullet.position.distance_to(player_node.position) < 22.0:
					_hit_player(bullet)

func _process_enemy_shooting(delta: float) -> void:
	for enemy in enemies_node.get_children():
		if not is_instance_valid(enemy):
			continue
		if not player_node or not is_instance_valid(player_node):
			continue

		var timer: float = enemy.get_meta("shoot_timer", 2.0) - delta
		enemy.set_meta("shoot_timer", timer)

		if timer <= 0.0:
			enemy.set_meta("shoot_timer", enemy.get_meta("shoot_rate", 2.5))
			_spawn_bullet(enemy.position, player_node.position, false)

func _update_particles(delta: float) -> void:
	var now = Time.get_ticks_msec() / 1000.0
	for p in particles_node.get_children():
		if not is_instance_valid(p):
			continue
		var born: float = p.get_meta("born", 0.0)
		var lifetime: float = p.get_meta("lifetime", 0.5)
		var age = now - born
		if age >= lifetime:
			p.queue_free()
			continue
		var vel: Vector2 = p.get_meta("velocity", Vector2.ZERO)
		p.position += vel * delta
		p.modulate.a = 1.0 - (age / lifetime)

func _process_invincibility(delta: float) -> void:
	if player_node and is_instance_valid(player_node):
		var inv: float = player_node.get_meta("invincible_timer", 0.0)
		if inv > 0.0:
			inv -= delta
			player_node.set_meta("invincible_timer", inv)
			# Blink effect
			player_node.visible = fmod(inv * 10.0, 1.0) > 0.5
		else:
			player_node.visible = true

# -----------------------------------------------------------------------
# INPUT
# -----------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_R:
				if is_game_over:
					get_tree().reload_current_scene()
			KEY_M:
				get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
			KEY_ESCAPE:
				get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

# -----------------------------------------------------------------------
# PERSISTENCE
# -----------------------------------------------------------------------

func _save_high_score() -> void:
	var config = ConfigFile.new()
	config.load("user://save.cfg")
	var prev: int = config.get_value("scores", "high_score", 0)
	if score > prev:
		config.set_value("scores", "high_score", score)
		config.save("user://save.cfg")
