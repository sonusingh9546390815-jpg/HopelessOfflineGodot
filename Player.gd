extends CharacterBody3D

const SPEED = 7.0
const GRAVITY = 15.0
var hp = 100.0
var move_input = Vector2.ZERO
var pitch = 0.0
@onready var cam = $Camera3D
@onready var gun = $Camera3D/AK47
@onready var ray = $Camera3D/RayCast3D
var gun_rest_z = -0.55

func _ready():
	if gun and gun.mesh:
		var sz = gun.mesh.get_aabb().size
		var max_dim = max(sz.x, max(sz.y, sz.z))
		if max_dim > 0.001:
			var s = 0.75 / max_dim
			gun.scale = Vector3(s, s, s)
		gun.position = Vector3(0.28, -0.25, -0.55)
		gun.rotation_degrees = Vector3(0, 180, 0)
	gun_rest_z = gun.position.z

func apply_look(delta_xy: Vector2):
	rotate_y(-delta_xy.x * 0.005)
	pitch = clamp(pitch - delta_xy.y * 0.005, -1.2, 1.2)
	cam.rotation.x = pitch

func shoot():
	if hp <= 0: return
	gun.position.z = gun_rest_z + 0.08
	if ray.is_colliding():
		var hit = ray.get_collider()
		if hit and hit.has_method("take_damage"):
			hit.take_damage(34)

func _physics_process(delta):
	if hp <= 0: return
	if not is_on_floor(): velocity.y -= GRAVITY * delta
	var dir = (transform.basis * Vector3(move_input.x, 0, move_input.y)).normalized()
	velocity.x = dir.x * SPEED
	velocity.z = dir.z * SPEED
	move_and_slide()
	gun.position.z = lerp(gun.position.z, gun_rest_z, delta * 12.0)
