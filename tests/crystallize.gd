var ct_tree: SceneTree
var ct_fails := []
var ct_scenes := ["uid://ds3wx4lmthkq0", "uid://d3i10nfsr3ych", "uid://050gfu5rnkwe", "uid://72xsy2riqeef", "uid://hg8cllrtgwu6", "uid://dn43lysx7adqc"]

func qa_check(v, message):
	if not v:
		print("FAIL ", message)
		ct_fails.append(message)

func qa_frames(n):
	for frame in n:
		await ct_tree.process_frame

func qa_load(i):
	qa_check(ct_tree.change_scene_to_file(ct_scenes[i]) == OK, "load")
	await qa_frames(6)
	return ct_tree.current_scene.find_child("EncounterMenu", true, false)

func qa_run():
	ct_tree = get_tree()
	await qa_frames(14)
	spectate_mode = true
	var fru = ct_tree.root.get_node("FruSavedVariables")
	var settings = fru.save_data.settings
	match OS.get_environment("CT_MODE"):
		"manual": await qa_manual(fru, settings)
		"resist": await qa_resist()
		"matrix": await qa_matrix(fru, settings)
		_: qa_check(false, "Unknown test")
	print("QA DONE ", ct_fails)
	ct_tree.quit(0 if ct_fails.is_empty() else 1)


func qa_manual(fru, settings):
	var fg = ct_tree.root.get_node("FruGlobal")
	var prefs = [settings.p2_lr_strat, settings.p3_ur_strat, settings.p3_sa_strat, settings.p4_dd_strat, settings.p4_ct_strat]
	print("INITIAL ", prefs, " ", fru.save_data.waymarks.active, " am = ", settings.p4_ct_am_strat)
	qa_check(prefs == [3, 2, 4, 3, 3], "migration")
	qa_check(fru.save_data.waymarks.active == "preset_2", "existing waymarks")
	qa_check(settings.p4_ct_am_strat == 1, "existing split")
	for i in [0, 1, 2, 3, 4]:
		var screen = await qa_load(i)
		var btn = screen.strat_button if i in [0, 2, 4] else screen.lineup_button
		var title = btn.atr(btn.get_item_text(btn.selected))
		qa_check(title == ["Mana", "Grey-9", "安區基準", "Mana", "ぬけまる"][i]+"(台服野團)", "title "+title)
	var menu = ct_tree.current_scene.find_child("EncounterMenu", true, false)
	qa_check(menu.red_button.selected == 1 and menu.blue_button.selected == 0 and menu.y_button.button_pressed and menu.akh_morn_split_button.selected == 2, "PF defaults")
	qa_select(menu.red_button, 0)
	qa_select(menu.blue_button, 1)
	qa_select(menu.akh_morn_split_button, 0)
	menu.y_button.button_pressed = false
	menu.y_button.pressed.emit()
	qa_select(menu.strat_button, 2)
	qa_check(menu.red_button.selected == 0 and not menu.blue_button.get_parent().visible, "MMW")
	qa_select(menu.red_button, 1)
	menu.y_button.button_pressed = true
	menu.y_button.pressed.emit()
	qa_select(menu.strat_button, 1)
	qa_check(not menu.red_button.get_parent().visible and menu.akh_morn_split_button.selected == 1, "MUR")
	qa_select(menu.strat_button, 3)
	qa_check(menu.red_button.selected == 0 and menu.blue_button.selected == 1 and not menu.y_button.button_pressed and menu.akh_morn_split_button.selected == 0, "keep PF choices")
	qa_select(menu.strat_button, 2)
	qa_check(menu.red_button.selected == 1 and menu.y_button.button_pressed, "keep MMW choices")
	qa_select(menu.strat_button, 3)
	menu.y_button.button_pressed = true
	menu.y_button.pressed.emit()
	fru.on_variable_saved("settings", "p3_sa_strat", 1)
	fru.load_save_file()
	qa_check(settings.p3_sa_strat == 1 and settings.p4_ct_manual_numbers, "persistent")
	for trial in 5:
		spectate_mode = (trial == 3)
		fg.p4_ct_selected_debuff = 3 if trial!=4 else 1
		await qa_load(4)
		var seq = ct_tree.current_scene.find_child("CrystalTimeSeq", true, false)
		await qa_frames(401)
		qa_check(seq.party.values().filter(func(c): return c.is_player()).size() == 1, "seven bots")
		if trial == 3:
			qa_check(seq.blue_order.size() == 4 and seq.claim_key.is_empty(), "auto spectator")
			continue
		if trial == 4:
			qa_check(seq.claim_key.is_empty() and not is_instance_valid(seq.claim_button), "red player no prompt")
			await qa_frames(60*7+30)
			qa_check(seq.blue_order.size() == 4, "all bots numbered")
			continue
		qa_check(seq.claim_key == "b_erupt", "chosen blue player")
		if trial == 0:
			var ev = InputEventKey.new()
			ev.keycode = KEY_5
			ev.pressed = true
			Input.parse_input_event(ev)
			await qa_frames(5)
			ev.pressed = false
			Input.parse_input_event(ev)
			qa_check(seq.blue_order.find("b_erupt") == 0, "5 key")
			seq.claim_number()
			qa_check(seq.blue_order.size() == 1, "no duplicate")
		if trial == 1:
			await qa_frames(120)
			seq.claim_button.pressed.emit()
			qa_check(seq.blue_order.find("b_erupt") in [1, 2], "button order")
		if trial == 2:
			await qa_frames(60*18)
			var msgs = seq.fail_list.v_box_container.get_children().filter(func(c): return c.text.contains("攻擊我"))
			qa_check(msgs.size() == 1 and seq.blue_order.find("b_erupt") == 3, "missed claim")
		else:
			await qa_frames(60*8)
			qa_check(seq.blue_order.size() == 4 and seq.claim_button.disabled, "manual numbers")
		print("CLAIM ", trial, " ", seq.blue_order)

func qa_select(btn, index):
	btn.select(index)
	btn.item_selected.emit(index)


func qa_resist():
	for use_arms in [true, false]:
		spectate_mode = true
		var menu = await qa_load(4)
		var seq = ct_tree.current_scene.find_child("CrystalTimeSeq", true, false)
		var player = ct_tree.get_first_node_in_group("player")
		await qa_frames(60*43)
		spectate_mode = false
		await qa_frames(100)
		qa_check(not player.kb_resist, "manual player")
		qa_check(seq.party.values().filter(func(pc): return pc.kb_resist).size() == 7, "seven teammates")
		if use_arms:
			var ev = InputEventKey.new()
			ev.keycode = KEY_2
			ev.pressed = true
			Input.parse_input_event(ev)
			await qa_frames(3)
			ev.pressed = false
			Input.parse_input_event(ev)
			qa_check(player.kb_resist, "resist input")
		await qa_frames(60*6)
		var errors = seq.fail_list.v_box_container.get_children().map(func(node): return node.text)
		print("RESIST ", use_arms, " ", errors)
		qa_check(errors.is_empty() == use_arms, "manual resist result")
		if not use_arms:
			qa_check(errors.any(func(n): return n.contains("未擋住第一道光波")), "manual failure reason")

func qa_matrix(fru, settings):
	var fps := OS.get_environment("CT_FPS").to_int()
	var offset = OS.get_environment("CT_OFFSET").to_int()
	var ncases = OS.get_environment("CT_N").to_int()
	for trial in range(offset, offset+ncases):
		var n = trial%8
		var preset = [3, 2, 3, 2, 0, 1, 0, 1][trial/8]
		var use_y = trial/8 in [0, 1, 4, 5]
		settings.p4_ct_strat = preset
		settings[fru.ct_option(preset, "y_kb")] = use_y
		settings.p4_ct_aero_plant = trial%2 == 1
		if preset>=2:
			settings[fru.ct_option(preset, "red")] = trial%2
		seed(5665+trial*11)
		var menu = await qa_load(4)
		var seq = ct_tree.current_scene.find_child("CrystalTimeSeq", true, false)
		seq.nw_tether = n>=4
		seq.exaline_spawns = n%4
		seq.north_exa = n%4<2
		seq.east_exa = n%4 == 1 or n%4 == 2
		seq.jump_target = ROLE_KEYS[n]
		qa_check(seq.strat == preset and seq.y_kb == use_y, "selected")
		if preset>=2:
			var pr = seq.RED_ORDERS[trial%2]
			for pair in [["r_ice_w", "r_ice_e"], ["r_aero_sw", "r_aero_se"]]:
				qa_check(pr.find(seq.party_ct[pair[0]])<pr.find(seq.party_ct[pair[1]]), "red priority")
		await qa_frames(fps*9)
		if preset == 2: qa_check(seq.blue_order == seq.BLUE_ROUTES, "MMW numbers")
		if preset>=2: qa_check(seq.marker_labels.size() == 4, "blue marks")
		await qa_frames(fps*32)
		if use_y:
			for key in seq.party_ct:
				qa_check(seq.rewind_positions[key].distance_to(seq.y_rewind(seq.party_ct[key]))<1.0, "Y point "+str(trial)+key)
		await qa_frames(fps*8+int(fps*0.55))
		if use_y: qa_check(seq.party.values().all(func(pc): return pc.kb_resist), "first resist")
		await qa_frames(fps*5+int(fps*0.25))
		qa_check(seq.party.values().all(func(pc): return not pc.kb_resist), "second push")
		await qa_frames(fps*10)
		var errors = seq.fail_list.v_box_container.get_children().map(func(node): return node.text)
		print("TRIAL ", trial, " preset = ", preset, " y = ", use_y, " blue = ", seq.blue_order, " errors = ", errors)
		qa_check(errors.is_empty(), "battle "+str(trial))
