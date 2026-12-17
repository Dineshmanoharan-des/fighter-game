class_name Alley
## Neon-lit rainy back-alley: dusk haze, wet reflective ground, glowing signs.

static func build(root: Node3D) -> void:
	_environment(root)
	_geometry(root)
	_lights(root)

static func _environment(root: Node3D) -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.12, 0.06, 0.12)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.5, 0.35, 0.55)
	env.ambient_light_energy = 0.45
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.35, 0.16, 0.25)
	env.fog_density = 0.012
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.012
	env.volumetric_fog_albedo = Color(0.9, 0.5, 0.6)
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_bloom = 0.15
	env.glow_hdr_threshold = 1.2
	env.ssr_enabled = true
	env.ssr_max_steps = 64
	env.ssao_enabled = true
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.15
	env.adjustment_contrast = 1.08
	var we := WorldEnvironment.new()
	we.environment = env
	root.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 160, 0)
	sun.light_color = Color(1.0, 0.65, 0.5)
	sun.light_energy = 0.3
	sun.shadow_enabled = true
	root.add_child(sun)

static func _geometry(root: Node3D) -> void:
	var ground := Builder.mat(Color(0.3, 0.25, 0.3), 0.2, 0.15)
	var wall_l := Builder.mat(Color(0.22, 0.11, 0.13), 0.9)
	var wall_r := Builder.mat(Color(0.2, 0.1, 0.12), 0.9)
	# Ground (top surface at y = 0) and walls with collision
	Builder.box(root, Vector3(0, -0.5, -20), Vector3(7, 1, 80), ground, true)
	Builder.box(root, Vector3(-4, 7, -20), Vector3(1, 14, 80), wall_l, true)
	Builder.box(root, Vector3(4, 7, -20), Vector3(1, 14, 80), wall_r, true)
	Builder.box(root, Vector3(0, 3, 6), Vector3(7, 6, 1), wall_l, true)   # block behind spawn
	# Puddle: near-mirror plane for reflections
	var puddle := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(3.2, 2.6)
	pm.material = Builder.mat(Color(0.08, 0.1, 0.16), 0.02, 0.4)
	puddle.mesh = pm
	puddle.position = Vector3(0.6, 0.012, -4.5)
	root.add_child(puddle)
	# Maroon roller shutter on the right
	var shutter := Builder.mat(Color(0.55, 0.13, 0.12), 0.6, 0.3)
	Builder.box(root, Vector3(3.45, 1.6, -7), Vector3(0.12, 3.2, 5), shutter)
	for i in 8:
		Builder.box(root, Vector3(3.38, 0.4 + i * 0.4, -7), Vector3(0.05, 0.05, 5), Builder.mat(Color(0.3, 0.07, 0.07), 0.7))
	# Purple awning (left) + AC unit + pipes
	Builder.box(root, Vector3(-2.9, 3.7, -3), Vector3(1.8, 0.1, 4.5), Builder.mat(Color(0.6, 0.22, 0.5), 0.9), false, Vector3(0, 0, 14))
	Builder.box(root, Vector3(-3.3, 5.2, -5), Vector3(0.7, 0.7, 0.5), Builder.mat(Color(0.7, 0.7, 0.75), 0.5, 0.4))
	Builder.cyl(root, Vector3(-3.4, 6, -10), 0.1, 12, Builder.mat(Color(0.2, 0.2, 0.22), 0.5, 0.6))
	Builder.cyl(root, Vector3(3.4, 6, -12), 0.12, 12, Builder.mat(Color(0.2, 0.2, 0.22), 0.5, 0.6))
	# Bins, barrels, crates
	var metal := Builder.mat(Color(0.3, 0.3, 0.33), 0.4, 0.6)
	for p in [Vector3(2.8, 0.45, -10), Vector3(3.1, 0.45, -10.8), Vector3(-3.0, 0.45, -13), Vector3(2.6, 0.45, -15)]:
		Builder.cyl(root, p, 0.32, 0.9, metal)
	Builder.box(root, Vector3(-2.8, 0.4, -9), Vector3(0.9, 0.8, 0.9), Builder.mat(Color(0.45, 0.3, 0.2), 0.9), true)
	Builder.box(root, Vector3(-2.9, 1.05, -9.1), Vector3(0.6, 0.5, 0.6), Builder.mat(Color(0.5, 0.33, 0.22), 0.9))
	# Distant glowing exit at the end of the alley
	Builder.box(root, Vector3(0, 3, -58), Vector3(3, 5, 0.2), Builder.mat(Color(1.0, 0.6, 0.35), 0.5, 0.0, 1.4))

static func _lights(root: Node3D) -> void:
	# Big vertical red-pink neon sign (right) with its glow
	Builder.box(root, Vector3(3.1, 6, -17), Vector3(0.3, 3.2, 1.0), Builder.mat(Color(1.0, 0.25, 0.3), 0.4, 0.0, 3.0))
	Builder.light(root, Vector3(2.4, 6, -17), Color(1.0, 0.3, 0.4), 2.5, 14)
	# Violet / blue sign (left)
	Builder.box(root, Vector3(-3.1, 5, -11), Vector3(0.3, 0.7, 1.8), Builder.mat(Color(0.7, 0.35, 1.0), 0.4, 0.0, 5.0))
	Builder.light(root, Vector3(-2.4, 5, -11), Color(0.7, 0.4, 1.0), 1.6, 10)
	# Warm orange street lamps down the alley
	for z in [-2.0, -10.0, -20.0, -30.0]:
		Builder.ball(root, Vector3(3.2, 4.5, z), 0.18, Builder.mat(Color(1.0, 0.6, 0.25), 0.5, 0.0, 3.0))
		Builder.light(root, Vector3(2.8, 4.5, z), Color(1.0, 0.6, 0.3), 1.4, 7)
	# Cool fill + soft pink near the player
	Builder.light(root, Vector3(0, 4, -26), Color(0.4, 0.55, 1.0), 1.5, 12)
	Builder.light(root, Vector3(-1.5, 3.5, 1.5), Color(1.0, 0.5, 0.6), 2.0, 9)
