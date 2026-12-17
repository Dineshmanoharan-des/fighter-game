extends Node3D
## Builds the test arena in code: floor, light, player, camera, training enemies.

func _ready() -> void:
	Inputs.setup()
	Alley.build(self)

	var player := Player.new()
	player.name = "Player"
	add_child(player)
	player.position = Vector3(0, 1, 2)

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
		e.position = Vector3(-1.8 + i * 1.8, 1, -9)

	var hud := Hud.new()
	hud.player = player
	add_child(hud)
