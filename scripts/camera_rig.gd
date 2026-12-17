class_name CameraRig
extends Node3D
## Third-person orbit camera driven by the right stick.

var target: Node3D
var yaw := 0.0
var pitch := -0.12
var distance := 3.4
var sens := 2.6
var cam: Camera3D

func _ready() -> void:
	cam = Camera3D.new()
	add_child(cam)
	cam.position = Vector3(0.7, 0.25, distance)  # over-the-shoulder
	cam.fov = 62.0

func _process(delta: float) -> void:
	if target == null:
		return
	var x := Input.get_axis("cam_left", "cam_right")
	var y := Input.get_axis("cam_up", "cam_down")
	yaw -= x * sens * delta
	pitch = clamp(pitch - y * sens * delta, -1.1, 0.2)
	global_position = global_position.lerp(target.global_position + Vector3(0, 1.45, 0), 12.0 * delta)
	rotation = Vector3(pitch, yaw, 0)
