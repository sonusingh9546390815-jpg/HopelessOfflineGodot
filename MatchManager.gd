extends Node3D

var alive_bots = 24
var zone_radius = 75.0
var min_radius = 8.0
var zone_mesh: MeshInstance3D
var bot_script = preload("res://Bot.gd")
var player: CharacterBody3D

func _ready():
	player = get_node("/root/Main/Player")
	_spawn_zone()
	_spawn_buildings()
	_spawn_bots(24)

func _spawn_zone():
	zone_mesh = MeshInstance3D.new()
	var cyl = CylinderMesh.new()
	cyl.top_radius = 1.0
	cyl.bottom_radius = 1.0
	cyl.height = 40.0
	cyl.radial_segments = 48
	zone_mesh.mesh = cyl
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.1, 0.5, 1.0, 0.25)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	zone_mesh.material_override = mat
	zone_mesh.position.y = 20.0
	add_child(zone_mesh)


func _fit_mesh(mi: MeshInstance3D, target_height: float, y_rot_deg: float = 0.0):
	if not mi.mesh: return
	var aabb = mi.mesh.get_aabb()
	var h = max(aabb.size.y, 0.001)
	var s = target_height / h
	mi.scale = Vector3(s, s, s)
	mi.position.y = -aabb.position.y * s
	mi.rotation_degrees.y = y_rot_deg

func _spawn_buildings():
	var blds = [["res://assets/bld_0.obj", "res://assets/bld_0.png"], ["res://assets/bld_1.obj", ""], ["res://assets/bld_2.obj", "res://assets/bld_2.png"], ["res://assets/bld_3.obj", "res://assets/bld_3.png"], ["res://assets/bld_4.obj", "res://assets/bld_4.png"], ["res://assets/bld_5.obj", ""]]
	for i in range(12):
		var sb = StaticBody3D.new()
		var a = (TAU / 12.0) * i + randf_range(-0.2, 0.2)
		var d = randf_range(18.0, 62.0)
		sb.position = Vector3(cos(a) * d, 0, sin(a) * d)
		sb.rotation.y = randf() * TAU
		var mi = MeshInstance3D.new()
		var col = CollisionShape3D.new()
		if blds.size() > 0:
			var pair = blds[i % blds.size()]
			var m = load(pair[0])
			if m is Mesh:
				mi.mesh = m
				_fit_mesh(mi, 7.0, 0.0)
				col.shape = m.create_trimesh_shape()
				col.scale = mi.scale
				col.position = mi.position
			if pair[1] != "":
				var mat = StandardMaterial3D.new()
				mat.albedo_texture = load(pair[1])
				mi.material_override = mat
		else:
			var bm = BoxMesh.new(); bm.size = Vector3(6, 5, 6); mi.mesh = bm; mi.position.y = 2.5
			var bs = BoxShape3D.new(); bs.size = Vector3(6, 5, 6); col.shape = bs; col.position.y = 2.5
		sb.add_child(mi)
		sb.add_child(col)
		add_child(sb)

func _spawn_bots(count):
	var bm = load("res://assets/bot_model.obj") if "res://assets/bot_model.obj" != "" else null
	var bt = load("res://assets/bot_tex.png") if "res://assets/bot_tex.png" != "" else null
	var bmat = StandardMaterial3D.new()
	if bt: bmat.albedo_texture = bt
	else: bmat.albedo_color = Color(0.9, 0.25, 0.2)
	for i in range(count):
		var b = CharacterBody3D.new()
		b.set_script(bot_script)
		b.mgr = self
		var a = randf() * TAU
		var d = randf_range(14.0, 65.0)
		b.position = Vector3(cos(a) * d, 1.5, sin(a) * d)
		var col = CollisionShape3D.new()
		var cs = CapsuleShape3D.new(); cs.radius = 0.4; cs.height = 1.8
		col.shape = cs; b.add_child(col)
		var mi = MeshInstance3D.new()
		if bm is Mesh:
			mi.mesh = bm
			_fit_mesh(mi, 1.8, 180.0)
			mi.position.y -= 0.9
		else:
			var cm = CapsuleMesh.new(); cm.radius = 0.4; cm.height = 1.8; mi.mesh = cm
		mi.material_override = bmat
		b.add_child(mi)
		add_child(b)

func on_bot_died():
	alive_bots = max(0, alive_bots - 1)

func _process(delta):
	zone_radius = max(min_radius, zone_radius - 0.8 * delta)
	zone_mesh.scale = Vector3(zone_radius, 1.0, zone_radius)
	if player and player.hp > 0:
		if Vector2(player.global_position.x, player.global_position.z).length() > zone_radius:
			player.hp = max(0.0, player.hp - 6.0 * delta)
