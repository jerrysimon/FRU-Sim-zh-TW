# Appended to Global only in the isolated test pack.
const DD_SLOTS := ["nw_tether", "ne_tether", "se_tether", "sw_tether",
	"nw_bait", "ne_bait", "se_bait", "sw_bait"]
const DD_BAITS := [Vector2(2.71, -4.69), Vector2(2.71, 4.69),
	Vector2(-2.71, 4.69), Vector2(-2.71, -4.69)]
const DD_SPREAD := [Vector2(13.6, -13.7), Vector2(13.6, 13.7),
	Vector2(-31.4, 9), Vector2(-31.4, -9), Vector2(0, -19), Vector2(0, 19),
	Vector2(-15, 19), Vector2(-15, -19)]
var dd_errors := []
var dd_case: String
var dd_min := INF
var dd_max := 0.0
var dd_north := 0.0


func dd_check(ok, message):
	if not ok:
		dd_errors.append(dd_case + " " + message)


func dd_position(seq, index, expected: Vector2):
	var slot = DD_SLOTS[index]
	var pos = seq.v2(seq.get_char(slot).global_position)
	# Bots stop within sqrt(0.1) of their destination.
	dd_check(pos.distance_to(expected) < 0.34, "%s at %s, expected %s" % [slot, pos, expected])


func dd_fight(settings, preset, east, target):
	var tree = get_tree()
	var inner = preset in [2, 3]
	dd_case = "preset=%d east=%s jump=%s" % [preset, east, DD_SLOTS[target]]
	settings.p4_dd_strat = preset
	settings.p4_dd_dance_strat = target % 3
	seed(84122 + target * 11 + preset * 79 + int(east))
	tree.change_scene_to_file("uid://72xsy2riqeef")
	for frame in 9:
		await tree.process_frame
	var seq = tree.current_scene.find_child("DarklitSeq", true, false)
	seq.east_wing = east
	seq.spirit_jump_target = seq.party_dd[DD_SLOTS[target]]
	dd_check(seq.strat == preset, "wrong strategy")
	var samples = 0
	var checked = 0
	var north = 0.0
	var complete = true
	# Sample the four live chains throughout movement, including the tank handoff.
	for frame in 61 * Engine.physics_ticks_per_second:
		await tree.physics_frame
		var t = seq.darklit_anim.current_animation_position
		if t >= 29.25 and t < 43.45:
			samples += 1
			var chains = seq.lr_chains_controller.active_chains
			complete = complete and chains.size() == 4
			for chain in chains:
				var length = chain.source.global_position.distance_to(chain.target.global_position)
				complete = complete and chain.chain_active and length >= 22 and length <= 61
				if inner:
					dd_min = min(dd_min, length)
					dd_max = max(dd_max, length)
		if inner and t >= 32.3 and t <= 40.5:
			for pc in seq.party.values():
				north = max(north, pc.global_position.x)
		if checked == 0 and t >= 27.9:
			for i in 4:
				var slot = DD_SLOTS[i + 4]
				var pc = seq.party[seq.pre_swap_party_dd[slot]]
				var expected = DD_BAITS[i] if inner else DDPos.BOWTIE_DD[slot]
				dd_check(seq.v2(pc.target).is_equal_approx(expected), "pre-swap " + slot)
			checked += 1
		elif checked == 1 and t >= 32.1:
			for i in 8:
				var expected = DDPos.BOWTIE_DD[DD_SLOTS[i]]
				if inner and i < 2:
					expected.x = 14.0
				if inner and i >= 4:
					expected = DD_BAITS[i - 4]
				dd_position(seq, i, expected)
			checked += 1
		elif checked == 2 and t >= 35.5:
			if inner:
				for i in 8:
					dd_position(seq, i, DD_SPREAD[i])
			else:
				dd_position(seq, 0, Vector2(19, -17.2))
				dd_position(seq, 1, Vector2(19, 17.2))
			checked += 1
		elif checked == 3 and t >= 40.3:
			# Check the destination before the original 40.4s tank handoff.
			var water = DDPos.WATER_W_DD if east else DDPos.WATER_E_DD
			for i in 8:
				var expected = water[DD_SLOTS[i]]
				if inner and i in [0, 1, 4, 5]:
					expected = DD_SPREAD[0 if east else 1]
				var pc = seq.get_char(DD_SLOTS[i])
				dd_check(seq.v2(pc.target).is_equal_approx(expected), "stack target " + DD_SLOTS[i])
			checked += 1
		elif checked == 4 and t >= 40.48:
			if inner:
				for i in [0, 1, 4, 5]:
					dd_position(seq, i, DD_SPREAD[0 if east else 1])
			checked += 1
	dd_check(complete and samples > 14 * Engine.physics_ticks_per_second, "chain interval")
	dd_check(checked == 5, "incomplete sequence")
	dd_check(north < 15.03, "crossed north line " + str(north))
	dd_north = max(dd_north, north)
	var fails = seq.fail_list.v_box_container.get_children().map(func(node): return node.text)
	dd_check(fails.is_empty(), str(fails))


func qa_run():
	var tree = get_tree()
	for i in 15:
		await tree.process_frame
	spectate_mode = true
	var fru = tree.root.get_node("FruSavedVariables")
	var count = 0
	for preset in [3, 2, 0, 1, 4]:
		var cases = 8 if OS.get_environment("DD_FULL") == "1" else 2
		for east in [true, false]:
			for target in (cases if preset in [2, 3] else 1):
				await dd_fight(fru.save_data.settings, preset, east, target)
				count += 1
				dd_check(fru.save_data.waymarks.active == "preset_1", "changed waymarks")
				print("TRIAL ", count, " ", dd_case, " errors=", dd_errors.size())
	print("P4-1 %d battles, inner chains %.3f..%.3f, north %.3f" % [count, dd_min, dd_max, dd_north])
	print("QA DONE ", dd_errors)
	tree.quit(0 if dd_errors.is_empty() else 1)
