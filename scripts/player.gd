class_name Player
extends CharacterBody3D
## Third-person fighter: move, light/heavy attacks, block, dodge. Placeholder capsule visuals.

signal hit_landed(strength: float)

const SPEED := 5.0
const DODGE_SPEED := 11.0
const GRAVITY := 20.0

var camera_rig: CameraRig
var health := 100.0
var max_health := 100.0
var state := "idle"   # idle, light, heavy, dodge, hurt
var state_time := 0.0
var blocking := false
var dodge_dir := Vector3.ZERO
var hit_done := false
var body_mesh: MeshInstance3D
var fist: MeshInstance3D
var mat: StandardMaterial3D

func _ready() -> void:
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.4
	cap.height = 1.8
	col.shape = cap
	add_child(col)
	body_mesh = MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.4
	cm.height = 1.8
	mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.2, 0.5, 0.9)
	cm.material = mat
	body_mesh.mesh = cm
	add_child(body_mesh)
	fist = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.15
	sm.height = 0.3
	fist.mesh = sm
	fist.position = Vector3(0.3, 0.3, -0.5)
	add_child(fist)

func _physics_process(delta: float) -> void:
	state_time += delta
	blocking = Input.is_action_pressed("block") and state == "idle"
	mat.albedo_color = Color(0.9, 0.8, 0.2) if blocking else Color(0.2, 0.5, 0.9)

	if not is_on_floor():
		velocity.y -= GRAVITY * delta

	match state:
		"idle":
			_move(delta)
			if Input.is_action_just_pressed("light"): _start("light")
			elif Input.is_action_just_pressed("heavy"): _start("heavy")
			elif Input.is_action_just_pressed("dodge"): _start_dodge()
		"light": _attack(delta, 0.10, 0.25, 15.0, 0.5)
		"heavy": _attack(delta, 0.30, 0.55, 35.0, 1.0)
		"dodge":
			velocity.x = dodge_dir.x * DODGE_SPEED
			velocity.z = dodge_dir.z * DODGE_SPEED
			if state_time > 0.3: _start("idle")
		"hurt":
			velocity.x = move_toward(velocity.x, 0, 20 * delta)
			velocity.z = move_toward(velocity.z, 0, 20 * delta)
			if state_time > 0.3: _start("idle")
	move_and_slide()

func _start(s: String) -> void:
	state = s
	state_time = 0.0
	hit_done = false

func _start_dodge() -> void:
	dodge_dir = _input_dir()
	if dodge_dir == Vector3.ZERO:
		dodge_dir = global_transform.basis.z   # back-step
	_start("dodge")

func _input_dir() -> Vector3:
	var v := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var yaw := camera_rig.yaw if camera_rig else 0.0
	return (Basis(Vector3.UP, yaw) * Vector3(v.x, 0, v.y)).limit_length(1.0)

func _move(_delta: float) -> void:
	var d := _input_dir()
	var spd := SPEED * (0.4 if blocking else 1.0)
	velocity.x = d.x * spd
	velocity.z = d.z * spd
	if d.length() > 0.1:
		rotation.y = lerp_angle(rotation.y, atan2(-d.x, -d.z), 0.25)

func _attack(_delta: float, windup: float, total: float, damage: float, reach_mul: float) -> void:
	velocity.x = 0
	velocity.z = 0
	fist.position.z = -0.5 - (1.0 * reach_mul if state_time > windup and state_time < total else 0.0)
	if state_time >= windup and not hit_done:
		hit_done = true
		for e in get_tree().get_nodes_in_group("enemies"):
			var to: Vector3 = e.global_position - global_position
			to.y = 0
			var fwd := -global_transform.basis.z
			if to.length() < 2.2 and fwd.dot(to.normalized()) > 0.4:
				e.take_hit(damage, to.normalized())
				hit_landed.emit(damage)
	if state_time >= total:
		fist.position.z = -0.5
		_start("idle")

func take_hit(damage: float, from_dir: Vector3) -> void:
	if state == "dodge":
		return   # i-frames
	if blocking:
		damage *= 0.2
	else:
		_start("hurt")
		velocity += from_dir * 6.0
	health = max(0.0, health - damage)
