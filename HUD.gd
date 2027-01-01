extends Control

var joy_idx = -1
var look_idx = -1
var joy_center = Vector2(180, 500)
var joy_pos = Vector2(180, 500)
var joy_radius = 90.0
var player: CharacterBody3D
var mgr: Node3D
var shoot_btn: Button
var info_lbl: Label
var fire_timer = 0.0
var firing = false

func _ready():
	player = get_node("/root/Main/Player")
	mgr = get_node("/root/Main/MatchManager")
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_lbl = Label.new()
	info_lbl.position = Vector2(24, 24)
	info_lbl.add_theme_font_size_override("font_size", 28)
	add_child(info_lbl)
	shoot_btn = Button.new()
	shoot_btn.text = "SHOOT"
	shoot_btn.custom_minimum_size = Vector2(140, 140)
	shoot_btn.modulate = Color(1, 0.3, 0.3, 0.85)
	add_child(shoot_btn)
	shoot_btn.button_down.connect(func(): firing = true; player.shoot(); fire_timer = 0.14)
	shoot_btn.button_up.connect(func(): firing = false)

func _process(delta):
	var s = get_viewport_rect().size
	joy_center = Vector2(180, s.y - 180)
	if joy_idx == -1: joy_pos = joy_center
	shoot_btn.position = Vector2(s.x - 200, s.y - 220)
	if mgr and player:
		var status = "ALIVE: %d  |  HP: %d  |  ZONE: %dm" % [mgr.alive_bots + (1 if player.hp > 0 else 0), int(player.hp), int(mgr.zone_radius)]
		if player.hp <= 0: status = "GAME OVER - ZONE ELIMINATED!"
		elif mgr.alive_bots == 0: status = "BOOYAH! VICTORY!"
		info_lbl.text = status
	if firing:
		fire_timer -= delta
		if fire_timer <= 0.0:
			player.shoot()
			fire_timer = 0.14
	queue_redraw()

func _unhandled_input(event):
	var half_x = get_viewport_rect().size.x * 0.5
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < half_x and joy_idx == -1:
				joy_idx = event.index; joy_center = event.position; joy_pos = event.position
			elif event.position.x >= half_x and look_idx == -1:
				look_idx = event.index
		else:
			if event.index == joy_idx: joy_idx = -1; player.move_input = Vector2.ZERO
			elif event.index == look_idx: look_idx = -1
	elif event is InputEventScreenDrag:
		if event.index == joy_idx:
			var diff = event.position - joy_center
			if diff.length() > joy_radius: diff = diff.normalized() * joy_radius
			joy_pos = joy_center + diff
			player.move_input = diff / joy_radius
		elif event.index == look_idx:
			player.apply_look(event.relative)

func _draw():
	var c = get_viewport_rect().size * 0.5
	draw_line(c - Vector2(12, 0), c + Vector2(12, 0), Color.WHITE, 2.0)
	draw_line(c - Vector2(0, 12), c + Vector2(0, 12), Color.WHITE, 2.0)
	draw_circle(joy_center, joy_radius, Color(1, 1, 1, 0.2))
	draw_circle(joy_pos, 38.0, Color(1, 1, 1, 0.6))
