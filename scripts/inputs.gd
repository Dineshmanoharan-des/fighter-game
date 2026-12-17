class_name Inputs
## Registers all actions: DualSense (SDL "Xbox-style" mapping) + keyboard fallback.
## Godot maps DualSense: Cross=A(0) Circle=B(1) Square=X(2) Triangle=Y(3)
## L1=LEFT_SHOULDER R1=RIGHT_SHOULDER, L2/R2 = TRIGGER_LEFT/RIGHT axes.

static func _btn(action: String, button: JoyButton) -> void:
	var e := InputEventJoypadButton.new()
	e.button_index = button
	InputMap.action_add_event(action, e)

static func _axis(action: String, axis: JoyAxis, value: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.axis = axis
	e.axis_value = value
	InputMap.action_add_event(action, e)

static func _key(action: String, key: Key) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = key
	InputMap.action_add_event(action, e)

static func setup() -> void:
	for a in ["move_left", "move_right", "move_forward", "move_back",
			"cam_left", "cam_right", "cam_up", "cam_down",
			"light", "heavy", "block", "dodge", "lock"]:
		if not InputMap.has_action(a):
			InputMap.add_action(a, 0.25)
	# Left stick
	_axis("move_left", JOY_AXIS_LEFT_X, -1.0)
	_axis("move_right", JOY_AXIS_LEFT_X, 1.0)
	_axis("move_forward", JOY_AXIS_LEFT_Y, -1.0)
	_axis("move_back", JOY_AXIS_LEFT_Y, 1.0)
	# Right stick = camera
	_axis("cam_left", JOY_AXIS_RIGHT_X, -1.0)
	_axis("cam_right", JOY_AXIS_RIGHT_X, 1.0)
	_axis("cam_up", JOY_AXIS_RIGHT_Y, -1.0)
	_axis("cam_down", JOY_AXIS_RIGHT_Y, 1.0)
	# Face buttons
	_btn("light", JOY_BUTTON_X)       # Square
	_btn("heavy", JOY_BUTTON_Y)       # Triangle
	_btn("dodge", JOY_BUTTON_A)       # Cross
	_btn("block", JOY_BUTTON_LEFT_SHOULDER)  # L1
	_btn("lock", JOY_BUTTON_RIGHT_STICK)     # R3
	# Keyboard fallback
	_key("move_left", KEY_A); _key("move_right", KEY_D)
	_key("move_forward", KEY_W); _key("move_back", KEY_S)
	_key("cam_left", KEY_LEFT); _key("cam_right", KEY_RIGHT)
	_key("cam_up", KEY_UP); _key("cam_down", KEY_DOWN)
	_key("light", KEY_J); _key("heavy", KEY_K)
	_key("dodge", KEY_SPACE); _key("block", KEY_SHIFT); _key("lock", KEY_TAB)
