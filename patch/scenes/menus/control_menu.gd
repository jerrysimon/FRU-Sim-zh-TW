extends "res://scenes/menus/control_menu_upstream.gd"

const NORMAL_HINT := "點選按鍵即可更改。兩個方向選到同一鍵時會互換。"
const HINT := Color("c4d5ee")
const ACCENT := Color("ffdb97")
const ERROR_COLOR := Color("ffb3a8")
const MODIFIERS := [KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META]
var movement_buttons := {}
var restore_button: Button
var hint: Label
var suspended := {}
var pending_modifier := 0

@onready var frame: MarginContainer = %KeybindsMenuContainer


func _ready() -> void:
	super()
	build_movement_panel()
	for i in buttons.size():
		buttons[i].focus_mode = Control.FOCUS_NONE
		buttons[i].pressed.connect(start_capture.bind(i))
	visibility_changed.connect(stop_capture)
	control_margin_container.visibility_changed.connect(stop_capture)
	get_viewport().focus_exited.connect(stop_capture)
	get_viewport().size_changed.connect(fit_panel)
	frame.resized.connect(fit_panel)
	fit_panel.call_deferred()
	refresh_keys()


func build_movement_panel() -> void:
	var list: VBoxContainer = control_margin_container.get_node("LeftButtonsVBox")
	list.add_theme_constant_override("separation", 8)
	var block := PanelContainer.new()
	block.name = "MovementKeys"
	var style := StyleBoxFlat.new()
	style.bg_color = Color("142345a8")
	style.set_corner_radius_all(9)
	style.set_content_margin_all(12)
	block.add_theme_stylebox_override("panel", style)
	list.add_child(block)
	list.move_child(block, 1)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	block.add_child(content)
	var title := HBoxContainer.new()
	content.add_child(title)
	var caption := Label.new()
	caption.text = "角色移動鍵"
	caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	caption.add_theme_font_size_override("font_size", 22)
	caption.add_theme_color_override("font_color", ACCENT)
	title.add_child(caption)
	restore_button = Button.new()
	restore_button.name = "RestoreWASD"
	restore_button.text = "還原 WASD"
	restore_button.tooltip_text = "只還原角色移動鍵，保留其他操作設定。"
	restore_button.focus_mode = Control.FOCUS_NONE
	restore_button.custom_minimum_size.x = 128
	restore_button.pressed.connect(restore_movement)
	title.add_child(restore_button)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 7)
	content.add_child(grid)
	for action in SavedVariables.DIRECTIONS:
		var label := Label.new()
		label.text = SavedVariables.DIRECTIONS[action]
		label.add_theme_font_size_override("font_size", 20)
		label.custom_minimum_size.x = 48
		grid.add_child(label)
		var btn := Button.new()
		btn.name = action
		btn.focus_mode = Control.FOCUS_NONE
		btn.custom_minimum_size = Vector2(140, 34)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size", 18)
		btn.clip_text = true
		btn.pressed.connect(start_capture.bind(action))
		grid.add_child(btn)
		movement_buttons[action] = btn
	hint = Label.new()
	hint.add_theme_font_size_override("font_size", 16)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.custom_minimum_size.x = 405
	content.add_child(hint)
	notify_user(NORMAL_HINT)


func fit_panel() -> void:
	var viewport := get_viewport().get_visible_rect().size
	var ratio := minf(0.8, minf(viewport.x / frame.size.x, viewport.y / frame.size.y))
	frame.scale = Vector2.ONE * ratio
	frame.position = ((viewport - frame.size * ratio) * 0.5).round()


func notify_user(message: String, color: Color = HINT) -> void:
	hint.text = message
	hint.add_theme_color_override("font_color", color)


func key_name(physical: int) -> String:
	var code := SavedVariables.logical_key(physical)
	return {KEY_UP: "↑", KEY_DOWN: "↓", KEY_LEFT: "←", KEY_RIGHT: "→",
		KEY_SPACE: "空白鍵"}.get(code, OS.get_keycode_string(code))


func refresh_keys() -> void:
	for i in buttons.size():
		buttons[i].text = OS.get_keycode_string(SavedVariables.save_data.keybinds[saved_var_keys[i]])
	for action in movement_buttons:
		var value: int = SavedVariables.save_data.settings.movement_keys[action]
		movement_buttons[action].text = key_name(value)
		movement_buttons[action].tooltip_text = "%s　%s" % [SavedVariables.DIRECTIONS[action], key_name(value)]


# The original five shortcuts use integer slots. Movement uses action names.
func start_capture(slot: Variant) -> void:
	refresh_keys()
	awaited_key = slot
	awaiting_ui = slot is int and slot == MOVE_UI
	pending_modifier = 0
	var button: Button = movement_buttons[slot] if slot is String else buttons[slot]
	button.text = "請按下按鍵"
	notify_user("按下新按鍵，或按 Esc 取消。", ACCENT)
	if not suspended.is_empty():
		return
	# The game polls movement, jump and targeting even when a UI event is consumed.
	# Suspend only their keyboard inputs until this one key has been captured.
	var actions := SavedVariables.DIRECTIONS.keys()
	actions.append_array(["jump", "pause", "tab", SavedVariables.HELD_FORWARD])
	for action in actions:
		suspended[action] = []
		for event in InputMap.action_get_events(action):
			if event is InputEventKey:
				suspended[action].append(event)
				InputMap.action_erase_event(action, event)


func stop_capture() -> void:
	for action in suspended:
		for event in suspended[action]:
			InputMap.action_add_event(action, event)
	suspended.clear()
	awaited_key = null
	awaiting_ui = false
	pending_modifier = 0
	if is_node_ready():
		refresh_keys()
		notify_user(NORMAL_HINT)
		# Preserve legacy skills on WASD and tell the player about the overlap.
		if visible:
			for key in SavedVariables.save_data.settings.movement_keys.values():
				var conflict := SavedVariables.movement_conflict(key)
				if not conflict.is_empty():
					notify_user("%s 同時用於移動與「%s」，請更改其中一項。" % [key_name(key), conflict], ERROR_COLOR)
					break


func _exit_tree() -> void:
	if not suspended.is_empty():
		stop_capture()


func _input(event: InputEvent) -> void:
	if awaited_key == null or not event is InputEventKey:
		return
	get_viewport().set_input_as_handled()
	if event.echo:
		return
	var code: int = event.keycode
	if code == KEY_ESCAPE:
		if event.pressed:
			stop_capture()
		return
	var physical: int = event.physical_keycode if event.physical_keycode else code
	if code in MODIFIERS:
		if event.pressed:
			pending_modifier = code
			return
		if pending_modifier != code or (not awaited_key is String and not awaiting_ui):
			return
	elif not event.pressed:
		return
	var slot = awaited_key
	stop_capture()
	if slot is String:
		if code not in MODIFIERS and event.get_modifiers_mask() != 0:
			notify_user("移動請使用單一按鍵，已保留原設定。", ERROR_COLOR)
			return
		bind_movement(slot, physical)
	else:
		var shortcut: int = code if code in MODIFIERS else event.get_keycode_with_modifiers()
		bind_shortcut(slot, shortcut, physical)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.echo:
		return
	super(event)


func bind_movement(action: String, code: int) -> void:
	if code <= 0 or code >= KEY_UNKNOWN:
		notify_user("無法識別這個按鍵，請改用其他鍵。", ERROR_COLOR)
		return
	var conflict := SavedVariables.movement_conflict(code)
	if not conflict.is_empty():
		notify_user("%s 已用於「%s」，已保留原設定。" % [key_name(code), conflict], ERROR_COLOR)
		return
	var keys: Dictionary = SavedVariables.save_data.settings.movement_keys.duplicate()
	var other = keys.find_key(code)
	if other != null and other != action:
		keys[other] = keys[action]
	keys[action] = code
	if not SavedVariables.valid_movement(keys):
		notify_user("空白鍵和 L 至少要留一個給跳躍。", ERROR_COLOR)
		return
	SavedVariables.save_movement(keys)
	refresh_keys()
	if other != null and other != action:
		notify_user("已互換「%s」和「%s」。" % [SavedVariables.DIRECTIONS[action], SavedVariables.DIRECTIONS[other]], ACCENT)
	elif code in SavedVariables.JUMP_KEYS:
		notify_user("已變更移動鍵。跳躍請按%s。" % ("空白鍵" if code == KEY_L else " L"), ACCENT)
	else:
		notify_user("已儲存「%s」的移動鍵。" % SavedVariables.DIRECTIONS[action], ACCENT)


func bind_shortcut(slot: int, code: int, physical: int) -> void:
	var action = SavedVariables.save_data.settings.movement_keys.find_key(physical)
	if action != null:
		notify_user("%s 已用於「%s」，已保留原設定。" % [key_name(physical), SavedVariables.DIRECTIONS[action]], ERROR_COLOR)
		return
	GameEvents.emit_variable_saved("keybinds", saved_var_keys[slot], code)
	refresh_keys()


func restore_movement() -> void:
	stop_capture()
	for code in SavedVariables.DEFAULT_MOVEMENT.values():
		var conflict := SavedVariables.movement_conflict(code)
		if not conflict.is_empty():
			notify_user("%s 已用於「%s」，請先更改該快捷鍵。" % [key_name(code), conflict], ERROR_COLOR)
			return
	SavedVariables.save_movement(SavedVariables.DEFAULT_MOVEMENT.duplicate())
	refresh_keys()
	notify_user("已還原 WASD，其他操作設定不變。", ACCENT)
