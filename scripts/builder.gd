class_name Builder
## Small helpers for building stylised geometry and characters from primitives.

static func mat(color: Color, rough := 0.8, metal := 0.0, emit := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metal
	if emit > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = emit
	return m

static func box(parent: Node, pos: Vector3, size: Vector3, m: Material, collide := false, rot := Vector3.ZERO) -> Node3D:
	var root: Node3D
	if collide:
		var sb := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = size
		cs.shape = bs
		sb.add_child(cs)
		root = sb
	else:
		root = Node3D.new()
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	bm.material = m
	mi.mesh = bm
	root.add_child(mi)
	root.position = pos
	root.rotation_degrees = rot
	parent.add_child(root)
	return root

static func cyl(parent: Node, pos: Vector3, radius: float, height: float, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = radius
	c.bottom_radius = radius
	c.height = height
	c.material = m
	mi.mesh = c
	mi.position = pos
	parent.add_child(mi)
	return mi

static func ball(parent: Node, pos: Vector3, radius: float, m: Material, squash := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = radius
	s.height = radius * 2.0
	s.material = m
	mi.mesh = s
	mi.position = pos
	mi.scale = squash
	parent.add_child(mi)
	return mi

static func light(parent: Node, pos: Vector3, color: Color, energy: float, range_m: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = color
	l.light_energy = energy
	l.omni_range = range_m
	parent.add_child(l)
	return l

## Stylised martial-artist built from primitives. Origin = capsule centre (feet at y = -0.9).
## Returns {"fist": Node3D, "shirt": StandardMaterial3D}.
static func humanoid(parent: Node3D, shirt_color: Color, topknot := true) -> Dictionary:
	var skin := mat(Color(0.93, 0.78, 0.62), 0.7)
	var pants := mat(Color(0.12, 0.12, 0.16), 0.9)
	var shirt := mat(shirt_color, 0.85)
	var sash := mat(Color(0.75, 0.2, 0.15), 0.8)
	var hair := mat(Color(0.05, 0.04, 0.05), 0.6)
	box(parent, Vector3(-0.12, -0.5, 0), Vector3(0.18, 0.8, 0.22), pants)
	box(parent, Vector3(0.12, -0.5, 0), Vector3(0.18, 0.8, 0.22), pants)
	box(parent, Vector3(0, -0.05, 0), Vector3(0.5, 0.12, 0.28), sash)
	box(parent, Vector3(0, 0.28, 0), Vector3(0.52, 0.55, 0.26), shirt)
	box(parent, Vector3(-0.34, 0.25, 0), Vector3(0.14, 0.55, 0.15), skin)
	box(parent, Vector3(0.34, 0.25, 0), Vector3(0.14, 0.55, 0.15), skin)
	box(parent, Vector3(0, 0.6, 0), Vector3(0.1, 0.1, 0.1), skin)
	ball(parent, Vector3(0, 0.72, 0), 0.14, skin, Vector3(0.9, 1.1, 0.95))
	ball(parent, Vector3(0, 0.77, 0.02), 0.145, hair, Vector3(0.95, 0.8, 1.0))
	if topknot:
		ball(parent, Vector3(0, 0.9, 0.02), 0.07, hair)
	var fist := ball(parent, Vector3(0.34, 0.0, -0.1), 0.1, skin)
	return {"fist": fist, "shirt": shirt}
