extends "res://scripts/autoload/saved_variables_upstream.gd"

# Keep physical movement keys out of [keybinds]. The upstream skill rebind
# routine erases every device assigned to an action, including the left stick.
const DEFAULT_MOVEMENT := {
	"move_forward": KEY_W, "move_backward": KEY_S, "move_left": KEY_A, "move_right": KEY_D,
}
const DIRECTIONS := {
	"move_forward": "前進", "move_backward": "後退", "move_left": "左移", "move_right": "右移",
}
const SHORTCUTS := {
	"ab1_sprint": "衝刺", "ab2_arms": "親疏自行", "ab3_dash": "前衝步",
	"reset": "重設", "move_ui": "移動介面",
}
const FIXED_KEYS := {KEY_P: "暫停", KEY_TAB: "切換目標", KEY_HOME: "切換目標", KEY_ESCAPE: "操作設定"}
const JUMP_KEYS := [KEY_SPACE, KEY_L]
const HELD_FORWARD := "held_forward"


func _ready() -> void:
	process_physics_priority = 1 # After the player controller's mouse movement.
	save_data.settings.movement_keys = DEFAULT_MOVEMENT.duplicate()
	super()
	if not valid_movement(save_data.settings.movement_keys):
		on_variable_saved("settings", "movement_keys", DEFAULT_MOVEMENT.duplicate())
	# Track real input separately from the temporary forward press generated
	# by holding both mouse buttons in the upstream movement controller.
	InputMap.add_action(HELD_FORWARD, InputMap.action_get_deadzone("move_forward"))
	for event in InputMap.action_get_events("move_forward"):
		if not event is InputEventKey:
			InputMap.action_add_event(HELD_FORWARD, event)
	apply_movement()


func valid_movement(keys: Variant) -> bool:
	if not keys is Dictionary or keys.size() != DEFAULT_MOVEMENT.size():
		return false
	var used := []
	for action in DEFAULT_MOVEMENT:
		var code = keys.get(action)
		if not code is int or code <= 0 or code >= KEY_UNKNOWN or code in used:
			return false
		if code in FIXED_KEYS or code == KEY_5:
			return false
		used.append(code)
	return not (KEY_L in used and KEY_SPACE in used)


func logical_key(physical: int) -> int:
	if DisplayServer.get_name() == "headless":
		return physical
	var code := DisplayServer.keyboard_get_keycode_from_physical(physical)
	return code if code != KEY_NONE else physical


func movement_conflict(physical: int) -> String:
	if physical in FIXED_KEYS:
		return FIXED_KEYS[physical]
	var key := logical_key(physical)
	if physical == KEY_5 or key == KEY_5:
		return "攻擊我（搶號）"
	for action in SHORTCUTS:
		if key == (save_data.keybinds[action] & KEY_CODE_MASK):
			return SHORTCUTS[action]
	return ""


func save_movement(keys: Dictionary) -> void:
	on_variable_saved("settings", "movement_keys", keys)
	apply_movement()


func apply_movement() -> void:
	var keys: Dictionary = save_data.settings.movement_keys
	for action in keys:
		replace_keyboard(action, [keys[action]])
	replace_keyboard(HELD_FORWARD, [keys.move_forward])
	var jumps := []
	for code in JUMP_KEYS:
		if not keys.values().has(code):
			jumps.append(code)
	replace_keyboard("jump", jumps)


func replace_keyboard(action: String, codes: Array) -> void:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			InputMap.action_erase_event(action, event)
	for code in codes:
		var event := InputEventKey.new()
		event.physical_keycode = code
		InputMap.action_add_event(action, event)


func _physics_process(_delta: float) -> void:
	# The original controller tests W when releasing its simulated mouse
	# press. Restore the actual forward sources, even if W now means left.
	if Input.is_action_pressed("right_click") and Input.is_action_pressed("left_click"):
		var held := Input.get_action_raw_strength(HELD_FORWARD)
		if held > 0.0:
			Input.action_press("move_forward", held)
		else:
			Input.action_release("move_forward")
