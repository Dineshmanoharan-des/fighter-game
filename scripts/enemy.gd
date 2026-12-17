class_name Enemy
extends CharacterBody3D
## Basic enemy: chases the player, telegraphs, then strikes.

var target: Player
var health := 60.0
var state := "chase"   # chase, windup, strike, recover, hurt
var state_time := 0.0
var mat: StandardMaterial3D
const SPEED := 2.8
const GRAVITY := 20.0

func _ready() -> void:
	add_to_group("enemies")
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.4
	cap.height = 1.8
	col.shape = cap
	add_child(col)
	var m := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.4
	cm.height = 1.8
	mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.8, 0.2, 0.2)
	cm.material = mat
	m.mesh = cm
	add_child(m)

func _physics_process(delta: float) -> void:
	state_time += delta
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	if target == null or health <= 0.0:
		return
	var to := target.global_position - global_position
	to.y = 0
	var dist := to.length()
	match state:
		"chase":
			mat.albedo_color = Color(0.8, 0.2, 0.2)
			if dist > 1.6:
				var d := to.normalized()
				velocity.x = d.x * SPEED
				velocity.z = d.z * SPEED
				rotation.y = atan2(-d.x, -d.z)
			else:
				velocity.x = 0
				velocity.z = 0
				_go("windup")
		"windup":   # telegraph so the player can parry/dodge
			mat.albedo_color = Color(1.0, 0.9, 0.1)
			velocity.x = 0
			velocity.z = 0
			if state_time > 0.6: _go("strike")
		"strike":
			if dist < 2.0:
				target.take_hit(10.0, to.normalized())
			_go("recover")
		"recover":
			if state_time > 0.8: _go("chase")
		"hurt":
			velocity.x = move_toward(velocity.x, 0, 15 * delta)
			velocity.z = move_toward(velocity.z, 0, 15 * delta)
			if state_time > 0.35: _go("chase")
	move_and_slide()

func _go(s: String) -> void:
	state = s
	state_time = 0.0

func take_hit(damage: float, dir: Vector3) -> void:
	health -= damage
	velocity += dir * 7.0
	_go("hurt")
	mat.albedo_color = Color(1, 1, 1)
	if health <= 0.0:
		queue_free()
