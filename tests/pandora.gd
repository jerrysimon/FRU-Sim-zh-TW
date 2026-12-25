# Injected into Global only in an isolated test copy of the Windows build.
const P5_SCENE := "uid://dn43lysx7adqc"
var qa_errors := []
var fps := 60
var tree: SceneTree
var fru
var fg
var room
var fb
var pr
var ps


func check5(condition, context):
	if not condition:
		print("P5 FAILED ", context)
		qa_errors.append(context)


func wait5(count: int):
	for i in count:
		await tree.process_frame


func load5(strat: int, start: int, route: int, role_index: int = 0):
	fru.save_data.settings.p5_strat = strat
	if strat > 0:
		fru.save_data.settings["p5_mmw_dodge" if strat == 1 else "p5_nuke_dodge"] = route
	fg.p5_selected_seq = start
	tree.root.get_node("SavedVariables").save_data.settings.player_role = role_index
	check5(tree.change_scene_to_file(P5_SCENE) == OK, "P5 scene")
	await wait5(7)
	room = tree.current_scene
	fb = room.find_child("P5FBSeq", true, false)
	pr = room.find_child("P5PRSeq", true, false)
	ps = room.find_child("P5PSSeq", true, false)
	check5(room.strategy == strat and room.paw == (strat > 0 and route == 1), "strategy snapshot")


func errors5():
	return fb.fail_list.v_box_container.get_children().map(func(c): return c.text)


func waves5(n: int):
	var wave = fb.exawave_controller
	var pos = n % 4
	var angle = deg_to_rad(90.0 * ((n / 4) % 4))
	wave.position = wave.RAND_POS[pos]
	wave.rotation.y = angle
	wave.east_first = n >= 16
	wave.exawave_varaibles = {"pos": wave.position, "pos_index": pos,
		"rota_y_rad": angle, "east_first": wave.east_first}


func towers5(n: int):
	pr.arena_rotation_deg = 120.0 * (n % 3)
	pr.ne_tower = (n / 3) % 2 == 0
	pr.dark_first = n >= 6


func qa_waves(trial: int):
	# Both routes, both orientations, four starts, four rotations.
	var n := trial % 32
	var mode := trial / 32
	var strat: int = [2, 1, 2, 1, 0][mode]
	var route: int = [0, 1, 1, 0, 0][mode]
	await load5(strat, 0, route, trial % 8)
	waves5(n)
	await wait5(17 * fps)
	var first = fb.party.m1.target
	await wait5(2 * fps)
	check5((first == fb.party.m1.target) == room.paw, ["first slide", trial])
	await wait5(2 * fps)
	var second = fb.party.m1.target
	await wait5(2 * fps)
	check5((second == fb.party.m1.target) == room.paw, ["second slide", trial])
	await wait5(6 * fps)
	check5(fb.p5_anim.current_animation_position >= 28.7, ["Akh Morn", trial])
	check5(errors5().is_empty(), ["waves", trial, errors5()])
	print("P5 waves ", trial, " strat=", strat, " route=", route, " errors=", errors5())


func qa_towers(trial: int):
	var strat: int = [2, 1, 0][trial / 12]
	var n := trial % 12
	await load5(strat, 1, 0, trial % 8)
	towers5(n)
	await wait5(14 * fps)
	if strat > 0:
		var rot = -deg_to_rad(pr.arena_rotation_deg)
		var mt = v2(pr.party.t1.global_position).rotated(rot)
		var st = v2(pr.party.t2.global_position).rotated(rot)
		var d1 = v2(pr.party.m1.global_position).rotated(rot)
		var d3 = v2(pr.party.r1.global_position).rotated(rot)
		check5(mt.distance_to(Vector2(16.7, 0)) < 0.6, ["MT 12", trial, mt])
		check5(st.length() < 3 if pr.dark_first else st.length() > 30, ["ST bait", trial, st])
		check5((d1.x < 0) == (strat == 1), ["melee waiting", trial, d1])
		check5((d3.y < 0) == pr.dark_first, ["ranged safe", trial, d3])
	await wait5(4 * fps + int(fps * 0.95))
	if strat > 0:
		var rot = -deg_to_rad(pr.arena_rotation_deg)
		var melee = v2(pr.party.m2.global_position).rotated(rot)
		var ranged = v2(pr.party.r2.global_position).rotated(rot)
		check5((melee.y > 0) == pr.dark_first and (ranged.y < 0) == pr.dark_first, ["towers", trial])
		var mt = pr.party.t1.global_position.length()
		check5(mt > 30 if pr.dark_first else mt < 3, ["MT bait", trial, mt])
	await wait5(5 * fps)
	check5(errors5().is_empty(), ["tower", trial, errors5()])
	print("P5 towers ", trial, " strat=", strat, " errors=", errors5())


func qa_choose(btn, index: int):
	btn.select(index)
	btn.item_selected.emit(index)


func qa_menu():
	room = tree.current_scene
	check5(fru.save_data.settings.p5_strat == 2, "default for previous installs")
	check5(fru.save_data.settings.p2_lr_strat == 0 and fru.save_data.settings.p4_ct_strat == 2,
		"keep previous fight settings")
	check5(fru.save_data.waymarks.active == "preset_2", "keep previous waymarks")
	var menu = room.strategy_button
	var dodge = room.dodge_button
	check5(menu.get_item_count() == 3 and menu.selected == 2 and dodge.selected == 0, "Nukemaru defaults")
	for i in 3:
		check5(menu.get_item_text(i) == ["LPDU", "MMW", "ぬけまる(台服野團)"][i], "strategy " + str(i))
	qa_choose(dodge, 1)
	qa_choose(menu, 1)
	check5(dodge.selected == 1 and not dodge.disabled, "MMW default")
	qa_choose(dodge, 0)
	qa_choose(menu, 0)
	check5(dodge.disabled and dodge.get_item_text(0) == "原版", "LPDU original")
	qa_choose(menu, 2)
	check5(dodge.selected == 1 and not dodge.disabled, "remember Nukemaru")
	qa_choose(menu, 1)
	check5(dodge.selected == 0 and room.pending.visible, "remember MMW")
	check5(room.strategy == 2 and not room.paw, "current run did not change")
	var file := ConfigFile.new()
	check5(file.load(fru.CONFIG_FILE_PATH) == OK, "load settings")
	check5(file.get_value("settings", "p5_strat") == 1 and file.get_value("settings", "p5_nuke_dodge") == 1
		and file.get_value("settings", "p5_mmw_dodge") == 0, "separate saved routes")
	qa_choose(room.get_node("Buttons/P5SubSequenceSelectButton"), 1)
	room.get_node("Buttons/ResetButton").pressed.emit()
	await wait5(12)
	room = tree.current_scene
	check5(room.mmw() and not room.paw and not room.pending.visible, "apply on reset")
	check5(room.find_child("P5PRSeq", true, false).p5_pr_anim.is_playing(), "tower start")
	spectate_mode = false
	for role in 8:
		await load5(2, role % 3, role % 2, role)
		var team = [fb, pr, ps][role % 3].party
		check5(team[ROLE_KEYS[role]].is_player(), "manual " + ROLE_KEYS[role])
		check5(team.values().filter(func(c): return not c.is_player()).size() == 7, "seven bots")
	spectate_mode = true
	print("P5 menu and manual roles passed")


func qa_bad_towers(strat: int):
	await load5(strat, 1, 0)
	towers5(0)
	await wait5(14 * fps)
	pr.p5_pr_anim.pause()
	var team = pr.party
	var spot = team.h1.global_position
	team.h1.global_position = team.m1.global_position
	team.m1.global_position = spot
	await wait5(6)
	check5(pr.towers.s.bodies == 2, "two occupants after swap")
	pr.tower_hit("s")
	if strat == 0:
		check5(errors5().is_empty(), "LPDU original tower check")
		return
	check5(str(errors5()).contains("D1 踩錯塔"), "wrong tower even with two occupants")
	team.h2.global_position = Vector3(-20, 0, 39)
	pr.resolve_wings(false, "t1", "t2")
	check5(str(errors5()).contains("ST 應引遠線，實際點到 H2"), "wrong far bait")
	team.h2.global_position = Vector3(0, 0, 0.1)
	pr.resolve_wings(true, "t2", "t1")
	check5(str(errors5()).contains("MT 應引近線，實際點到 H2"), "wrong near bait")
	print("P5 expected tower errors ", errors5())


func qa_bad_lines():
	await load5(2, 2, 0)
	await wait5(9 * fps)
	ps.p5_ps_anim.pause()
	var team = ps.party
	var spot = team.m1.global_position
	team.m1.global_position = team.t1.global_position
	team.t1.global_position = spot
	ps.check_formation(0)
	check5(str(errors5()).contains("左側應由 MT 擋槍"), "wrong front")
	ps.check_formation(1)
	check5(str(errors5()).contains("換邊") and str(errors5()).contains("MT 應在右後方"), "wrong side")
	print("P5 expected strike errors ", errors5())


func qa_chain(case_id: int):
	var strat := case_id / 3
	var start := case_id % 3
	await load5(strat, start, 1 if strat == 1 else 0, case_id % 8)
	if start == 0:
		waves5((case_id * 11) % 32)
		await wait5(fps * 31)
	if start != 2:
		check5(pr.p5_pr_anim.is_playing(), "tower sequence")
		towers5((case_id * 5) % 12)
		await wait5(fps * (24 if start == 0 else 25))
	check5(ps.p5_ps_anim.is_playing(), "strike sequence")
	await wait5(fps * 28)
	check5(not ps.p5_ps_anim.is_playing(), "final echo")
	check5(ps.round_index == 4, "four front pairs")
	check5(errors5().is_empty(), ["complete", case_id, errors5()])
	print("P5 complete ", case_id, " strat=", strat, " start=", start, " errors=", errors5())


func qa_run():
	tree = get_tree()
	await wait5(14)
	spectate_mode = true
	fru = tree.root.get_node("FruSavedVariables")
	fg = tree.root.get_node("FruGlobal")
	fps = int(OS.get_environment("CT_FPS"))
	seed(84205)
	await qa_menu()
	await qa_bad_towers(0)
	await qa_bad_towers(1)
	await qa_bad_towers(2)
	await qa_bad_lines()
	var full := OS.get_environment("P5_FULL") == "1"
	for i in (160 if full else 4):
		await qa_waves(i if full else [0, 53, 76, 115][i])
	for i in (36 if full else 4):
		await qa_towers(i if full else [0, 8, 16, 21][i])
	for i in (9 if full else 3):
		await qa_chain(i if full else [2, 4, 6][i])
	print("QA DONE ", qa_errors)
	tree.quit(0 if qa_errors.is_empty() else 1)
