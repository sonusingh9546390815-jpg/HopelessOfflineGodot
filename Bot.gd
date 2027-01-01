extends CharacterBody3D

var hp = 100
var speed = 4.2
var target_pos = Vector3.ZERO
var change_timer = 0.0
var mgr = null

func _ready():
	_pick_target()

func _pick_target():
	var r = mgr.zone_radius * 0.8 if mgr else 40.0
	var a = randf() * TAU
	var d = randf() * r
	target_pos = Vector3(cos(a) * d, 0, sin(a) * d)
	change_timer = randf_range(2.5, 6.0)

func take_damage(dmg):
	hp -= dmg
	if hp <= 0:
		if mgr: mgr.on_bot_died()
		queue_free()

func _physics_process(delta):
	if not is_on_floor(): velocity.y -= 15.0 * delta
	change_timer -= delta
	var to_t = target_pos - global_position
	to_t.y = 0
	if change_timer <= 0.0 or to_t.length() < 2.0:
		_pick_target()
	else:
		var dir = to_t.normalized()
		velocity.x = dir.x * speed
		velocity.z = dir.z * speed
		look_at(global_position + dir, Vector3.UP)
	move_and_slide()
	if mgr and Vector2(global_position.x, global_position.z).length() > mgr.zone_radius:
		take_damage(8.0 * delta)
