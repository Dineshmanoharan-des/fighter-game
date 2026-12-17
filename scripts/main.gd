extends Node3D
## Builds the test arena in code: floor, light, player, camera, training enemies.

func _ready() -> void:
	Inputs.setup()
	_make_environment()
	_make_floor()

	var player := Player.new()
	player.name = "Player"
	add_child(player)
	player.position = Vector3(0, 1, 0)

	var rig := CameraRig.new()
	rig.name = "CameraRig"
	rig.target = player
	add_child(rig)
	player.camera_rig = rig

	for i in 3:
		var e := Enemy.new()
		e.name = "Enemy%d" % i
		e.target = player
		add_child(e)
		e.position = Vector3(-4 + i * 4, 1, -8)

	var hud := Hud.new()
	hud.player = player
	add_child(hud)

func _make_environment() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, 30, 0)
	sun.shadow_enabled = true
	add_child(sun)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.08, 0.09, 0.12)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.5, 0.5, 0.6)
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

func _make_floor() -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(60, 1, 60)
	shape.shape = box
	body.add_child(shape)
	var mesh := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = box.size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.25, 0.27, 0.3)
	bm.material = mat
	mesh.mesh = bm
	body.add_child(mesh)
	body.position = Vector3(0, -0.5, 0)
	add_child(body)
