# Injected only into the temporary Windows build used by tests/verify.py.
const QA_SCENES := ["uid://ds3wx4lmthkq0", "uid://d3i10nfsr3ych", "uid://050gfu5rnkwe",
	"uid://72xsy2riqeef", "uid://hg8cllrtgwu6", "uid://dn43lysx7adqc"]
const ARROWS := [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]
const IJKL := [KEY_I, KEY_K, KEY_J, KEY_L]
var qa_errors := []
var menu
var saves
var completed := 0


func check_move(condition, context):
	if not condition:
		qa_errors.append(context)
		print("FAILED ", context)


func wait_frames(frames: int):
	for i in frames:
		await get_tree().process_frame


func send_key(code: int, down: bool, ctrl := false):
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = down
	event.ctrl_pressed = ctrl
	Input.parse_input_event(event)
	await wait_frames(3)


func tap(code: int):
	await send_key(code, true)
	await send_key(code, false)


func send_mouse(button: int, down: bool):
	var event := InputEventMouseButton.new()
	event.position = Vector2(600, 460)
	event.global_position = event.position
	event.button_index = button
	event.pressed = down
	Input.parse_input_event(event)
	await wait_frames(4)


func bind_one(action: String, code: int):
	menu.movement_buttons[action].pressed.emit()
	check_move(menu.awaited_key == action, ["listening", action])
	await tap(code)
	check_move(menu.awaited_key == null and not get_tree().paused, ["capture finished", code])


func set_layout(codes: Array):
	var index := 0
	for action in saves.DIRECTIONS:
		await bind_one(action, codes[index])
		index += 1
	check_layout(codes)


func check_layout(codes: Array):
	var index := 0
	for action in saves.DIRECTIONS:
		var code = codes[index]
		check_move(saves.save_data.settings.movement_keys[action] == code, ["saved", action, code])
		check_move(menu.movement_buttons[action].text == menu.key_name(code), ["caption", action, code])
		var events := InputMap.action_get_events(action)
		var keys := events.filter(func(e): return e is InputEventKey)
		check_move(keys.size() == 1 and keys[0].physical_keycode == code, ["bound", action, events])
		check_move(events.filter(func(e): return e is InputEventJoypadMotion).size() == 1, ["stick", action])
		index += 1
	check_move(InputMap.action_get_events("move_forward").any(func(e):
		return e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_MIDDLE), "middle button")


func check_menu():
	await tap(KEY_ESCAPE)
	check_move(menu.visible, "open controls")
	check_layout(saves.DEFAULT_MOVEMENT.values())
	await send_key(KEY_W, true)
	menu.movement_buttons.move_forward.pressed.emit()
	await send_key(KEY_W, false)
	await tap(KEY_S)
	check_move(not Input.is_action_pressed("move_forward"), "no stuck key during swap")
	check_layout([KEY_S, KEY_W, KEY_A, KEY_D])
	check_move(menu.hint.text.contains("互換"), "swap feedback")
	menu.restore_button.pressed.emit()
	check_layout(saves.DEFAULT_MOVEMENT.values())
	await bind_one("move_forward", KEY_ESCAPE)
	check_move(menu.visible, "Esc cancels binding without closing controls")
	check_layout(saves.DEFAULT_MOVEMENT.values())
	for conflict in [KEY_Q, KEY_2, KEY_3, KEY_R, KEY_P, KEY_TAB, KEY_HOME, KEY_5, KEY_ALT]:
		await bind_one("move_forward", conflict)
		check_move(menu.hint.text.contains("已用於"), ["conflict", conflict, menu.hint.text])
		check_layout(saves.DEFAULT_MOVEMENT.values())
	menu.movement_buttons.move_forward.pressed.emit()
	await send_key(KEY_J, true, true)
	await send_key(KEY_J, false, true)
	check_layout(saves.DEFAULT_MOVEMENT.values())
	await bind_one("move_forward", KEY_KP_5)
	check_layout([KEY_KP_5, KEY_S, KEY_A, KEY_D])
	await bind_one("move_forward", KEY_8)
	check_layout([KEY_8, KEY_S, KEY_A, KEY_D])
	await bind_one("move_forward", KEY_SPACE)
	await bind_one("move_right", KEY_L)
	check_layout([KEY_SPACE, KEY_S, KEY_A, KEY_D])
	await set_layout(IJKL)
	await bind_one("move_backward", KEY_SPACE)
	check_layout(IJKL)
	check_move(menu.hint.text.contains("跳躍"), "at least one jump key")
	await send_key(KEY_L, true)
	check_move(Input.is_action_pressed("move_right") and not Input.is_action_pressed("jump"), "IJKL no jump")
	await send_key(KEY_L, false)
	await send_key(KEY_SPACE, true)
	check_move(Input.is_action_pressed("jump"), "Space still jumps")
	await send_key(KEY_SPACE, false)
	await set_layout(ARROWS)
	await send_key(KEY_L, true)
	check_move(Input.is_action_pressed("jump") and not Input.is_action_pressed("move_right"), "L restored")
	await send_key(KEY_L, false)
	menu.sprint_key_button.pressed.emit()
	await tap(KEY_UP)
	check_move(saves.save_data.keybinds.ab1_sprint == KEY_Q, "reverse conflict")
	menu.sprint_key_button.pressed.emit()
	await tap(KEY_W)
	check_move(saves.save_data.keybinds.ab1_sprint == KEY_W, "old movement key is free")
	menu.restore_button.pressed.emit()
	check_layout(ARROWS)
	check_move(menu.hint.text.contains("衝刺"), "restore conflict")
	menu.sprint_key_button.pressed.emit()
	await tap(KEY_Q)
	menu.restore_button.pressed.emit()
	check_layout(saves.DEFAULT_MOVEMENT.values())
	check_move(saves.save_data.keybinds.ab1_sprint == KEY_Q, "keep sprint")
	check_move(is_equal_approx(saves.save_data.settings.mouse_sens, 1.2), "keep sensitivity")
	await set_layout(ARROWS)
	menu.movement_buttons.move_backward.pressed.emit()
	menu.hide()
	await wait_frames(2)
	check_move(menu.awaited_key == null, "cancel hidden controls")
	check_layout(ARROWS)
	completed += 1
	print("Movement menu, swaps, conflicts, jump, restore, old settings OK")


func check_devices():
	await send_key(KEY_UP, true)
	await send_mouse(MOUSE_BUTTON_LEFT, true)
	await send_mouse(MOUSE_BUTTON_RIGHT, true)
	await send_mouse(MOUSE_BUTTON_RIGHT, false)
	check_move(Input.is_action_pressed("move_forward"), "forward remains held after mouse release")
	await send_key(KEY_UP, false)
	await send_mouse(MOUSE_BUTTON_LEFT, false)
	check_move(not Input.is_action_pressed("move_forward"), "forward released")
	await send_key(KEY_W, true)
	await send_mouse(MOUSE_BUTTON_LEFT, true)
	await send_mouse(MOUSE_BUTTON_RIGHT, true)
	await send_mouse(MOUSE_BUTTON_LEFT, false)
	await send_mouse(MOUSE_BUTTON_RIGHT, false)
	check_move(not Input.is_action_pressed("move_forward"), "old W cannot latch mouse movement")
	await send_key(KEY_W, false)
	await send_mouse(MOUSE_BUTTON_MIDDLE, true)
	check_move(Input.is_action_pressed("move_forward"), "middle forward")
	await send_mouse(MOUSE_BUTTON_MIDDLE, false)
	check_move(not Input.is_action_pressed("move_forward"), "middle release")
	var stick := InputEventJoypadMotion.new()
	stick.axis = JOY_AXIS_LEFT_Y
	stick.axis_value = -1.0
	Input.parse_input_event(stick)
	await wait_frames(4)
	check_move(Input.is_action_pressed("move_forward"), "left stick up")
	stick.axis_value = 0
	Input.parse_input_event(stick)
	await wait_frames(4)
	check_move(not Input.is_action_pressed("move_forward"), "left stick centered")
	completed += 1
	print("Movement mixed keyboard, mouse and left stick OK")


func check_scene(idx: int):
	var tree := get_tree()
	check_move(tree.change_scene_to_file(QA_SCENES[idx]) == OK, ["scene", idx])
	await wait_frames(14)
	menu = tree.current_scene.get_node("ControlMenu")
	check_layout(ARROWS)
	var player = tree.get_first_node_in_group("player")
	var ctrl = player.player_movement_controller
	for code in [KEY_W, KEY_S, KEY_A, KEY_D]:
		await send_key(code, true)
		check_move(Input.get_vector("move_left", "move_right", "move_forward", "move_backward").is_zero_approx(),
			["old binding", idx, code])
		await send_key(code, false)
	for i in ARROWS.size():
		var before = player.global_position
		var direction = [Vector3.FORWARD, Vector3.BACK, Vector3.LEFT, Vector3.RIGHT][i]
		await send_key(ARROWS[i], true)
		await wait_frames(9)
		var displacement = (player.global_position - before) * ctrl.twist_pivot.transform.basis
		check_move(displacement.dot(direction) > 0.3, ["physical movement", idx, i, displacement])
		await send_key(ARROWS[i], false)
		await wait_frames(10)
		check_move(not Input.is_action_pressed(saves.DIRECTIONS.keys()[i]), ["key released", idx, i])
	await send_key(KEY_UP, true)
	await send_key(KEY_RIGHT, true)
	var vec := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	check_move(vec.is_equal_approx(Vector2(1, -1).normalized()), ["diagonal", idx, vec])
	await send_key(KEY_RIGHT, false)
	await send_key(KEY_UP, false)
	completed += 1
	print("Movement scene ", idx, " OK")


func qa_run():
	await wait_frames(16)
	spectate_mode = false
	saves = get_tree().root.get_node("SavedVariables")
	menu = get_tree().current_scene.get_node("ControlMenu")
	if OS.get_environment("CT_MODE") == "movement_reload":
		check_layout(ARROWS)
		check_move(saves.save_data.keybinds.ab1_sprint == KEY_Q, "old sprint after relaunch")
		await check_scene(5)
		check_move(completed == 1, "second process finished")
	else:
		await check_menu()
		await check_devices()
		for idx in 6:
			await check_scene(idx)
		check_move(completed == 8, "menu, devices and six scenes finished")
	print("QA DONE ", qa_errors)
	get_tree().quit(0 if qa_errors.is_empty() else 1)
