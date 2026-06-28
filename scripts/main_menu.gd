extends Node2D

const SCREEN_W = 1280.0
const SCREEN_H = 720.0

func _ready():
	_setup_background()
	_setup_ui()

func _setup_background():
	# Dark space background
	var bg = ColorRect.new()
	bg.size = Vector2(SCREEN_W, SCREEN_H)
	bg.color = Color(0.02, 0.02, 0.06, 1.0)
	add_child(bg)

	# Animated star field
	for i in range(150):
		var star = ColorRect.new()
		var sz = randf_range(1.0, 3.5)
		star.size = Vector2(sz, sz)
		star.color = Color(1.0, 1.0, 1.0, randf_range(0.15, 0.95))
		star.position = Vector2(randf_range(0, SCREEN_W), randf_range(0, SCREEN_H))
		star.name = "Star_" + str(i)
		add_child(star)

	# Decorative ship silhouette (center-top area)
	var ship_body = ColorRect.new()
	ship_body.size = Vector2(40, 60)
	ship_body.color = Color(0.0, 0.6, 0.9, 0.18)
	ship_body.position = Vector2(SCREEN_W / 2.0 - 20, 80)
	add_child(ship_body)

	var ship_wing_l = ColorRect.new()
	ship_wing_l.size = Vector2(18, 28)
	ship_wing_l.color = Color(0.0, 0.4, 0.7, 0.18)
	ship_wing_l.position = Vector2(SCREEN_W / 2.0 - 38, 104)
	add_child(ship_wing_l)

	var ship_wing_r = ColorRect.new()
	ship_wing_r.size = Vector2(18, 28)
	ship_wing_r.color = Color(0.0, 0.4, 0.7, 0.18)
	ship_wing_r.position = Vector2(SCREEN_W / 2.0 + 20, 104)
	add_child(ship_wing_r)

func _setup_ui():
	var canvas = CanvasLayer.new()
	canvas.layer = 5
	add_child(canvas)

	# Main container
	var center = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(center)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 18)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(vbox)

	# Title
	var title = Label.new()
	title.text = "VOID SIEGE"
	title.add_theme_font_size_override("font_size", 72)
	title.add_theme_color_override("font_color", Color(0.0, 0.85, 1.0, 1.0))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	# Subtitle
	var subtitle = Label.new()
	subtitle.text = "Top-Down Space Shooter"
	subtitle.add_theme_font_size_override("font_size", 22)
	subtitle.add_theme_color_override("font_color", Color(0.5, 0.8, 1.0, 0.85))
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(subtitle)

	# Spacer
	var spacer1 = Control.new()
	spacer1.custom_minimum_size = Vector2(0, 30)
	vbox.add_child(spacer1)

	# PLAY button
	var btn_play = Button.new()
	btn_play.text = "  PLAY GAME  "
	btn_play.add_theme_font_size_override("font_size", 28)
	btn_play.add_theme_color_override("font_color", Color(0.0, 0.0, 0.05))
	btn_play.add_theme_color_override("font_hover_color", Color(0.0, 0.0, 0.05))
	btn_play.add_theme_color_override("font_pressed_color", Color(0.0, 0.0, 0.05))
	btn_play.custom_minimum_size = Vector2(260, 60)
	_style_button(btn_play, Color(0.0, 0.85, 1.0), Color(0.0, 1.0, 1.0))
	btn_play.pressed.connect(_on_play_pressed)
	vbox.add_child(btn_play)

	# High Score label
	var hs_val = _load_high_score()
	var lbl_hs = Label.new()
	lbl_hs.text = "HIGH SCORE: " + str(hs_val)
	lbl_hs.add_theme_font_size_override("font_size", 20)
	lbl_hs.add_theme_color_override("font_color", Color(1.0, 0.85, 0.0, 0.9))
	lbl_hs.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(lbl_hs)

	# Spacer
	var spacer2 = Control.new()
	spacer2.custom_minimum_size = Vector2(0, 10)
	vbox.add_child(spacer2)

	# QUIT button
	var btn_quit = Button.new()
	btn_quit.text = "  QUIT  "
	btn_quit.add_theme_font_size_override("font_size", 20)
	btn_quit.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
	btn_quit.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0))
	btn_quit.custom_minimum_size = Vector2(160, 48)
	_style_button(btn_quit, Color(0.3, 0.05, 0.05), Color(0.6, 0.1, 0.1))
	btn_quit.pressed.connect(_on_quit_pressed)
	vbox.add_child(btn_quit)

	# Spacer
	var spacer3 = Control.new()
	spacer3.custom_minimum_size = Vector2(0, 20)
	vbox.add_child(spacer3)

	# Instructions
	var instructions = Label.new()
	instructions.text = "WASD to move  |  Mouse to aim  |  Left Click to shoot\nR to restart  |  M / ESC for menu"
	instructions.add_theme_font_size_override("font_size", 16)
	instructions.add_theme_color_override("font_color", Color(0.6, 0.7, 0.85, 0.8))
	instructions.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(instructions)

	# Version tag bottom-right
	var ver = Label.new()
	ver.text = "v1.0  |  5 Waves"
	ver.add_theme_font_size_override("font_size", 13)
	ver.add_theme_color_override("font_color", Color(0.3, 0.4, 0.5, 0.6))
	ver.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	ver.offset_left = -160
	ver.offset_top = -30
	canvas.add_child(ver)

func _style_button(btn: Button, normal_color: Color, hover_color: Color) -> void:
	var normal_style = StyleBoxFlat.new()
	normal_style.bg_color = normal_color
	normal_style.corner_radius_top_left = 8
	normal_style.corner_radius_top_right = 8
	normal_style.corner_radius_bottom_left = 8
	normal_style.corner_radius_bottom_right = 8
	normal_style.border_width_left = 2
	normal_style.border_width_right = 2
	normal_style.border_width_top = 2
	normal_style.border_width_bottom = 2
	normal_style.border_color = hover_color
	btn.add_theme_stylebox_override("normal", normal_style)

	var hover_style = StyleBoxFlat.new()
	hover_style.bg_color = hover_color
	hover_style.corner_radius_top_left = 8
	hover_style.corner_radius_top_right = 8
	hover_style.corner_radius_bottom_left = 8
	hover_style.corner_radius_bottom_right = 8
	hover_style.border_width_left = 2
	hover_style.border_width_right = 2
	hover_style.border_width_top = 2
	hover_style.border_width_bottom = 2
	hover_style.border_color = Color.WHITE
	btn.add_theme_stylebox_override("hover", hover_style)

	var pressed_style = StyleBoxFlat.new()
	pressed_style.bg_color = normal_color.darkened(0.3)
	pressed_style.corner_radius_top_left = 8
	pressed_style.corner_radius_top_right = 8
	pressed_style.corner_radius_bottom_left = 8
	pressed_style.corner_radius_bottom_right = 8
	btn.add_theme_stylebox_override("pressed", pressed_style)

func _load_high_score() -> int:
	var config = ConfigFile.new()
	if config.load("user://save.cfg") == OK:
		return config.get_value("scores", "high_score", 0)
	return 0

func _on_play_pressed():
	get_tree().change_scene_to_file("res://scenes/game.tscn")

func _on_quit_pressed():
	get_tree().quit()

func _unhandled_input(event: InputEvent):
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			get_tree().quit()
		elif event.keycode == KEY_ENTER or event.keycode == KEY_SPACE:
			_on_play_pressed()
