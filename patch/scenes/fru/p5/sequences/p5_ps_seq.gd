extends "res://scenes/fru/p5/sequences/p5_ps_seq_upstream.gd"

const FRONT_PAIRS := [["t1", "t2"], ["m1", "m2"], ["r1", "r2"], ["h1", "h2"]]
var round_index := 0


func cast_polarizing():
	# The original track calls the opening 6.7s cast again on hits 3 and 4.
	# Only the first cast is long. Keep all four damage snapshots unchanged.
	if round_index > 0:
		cast_paths()
	else:
		super()


func strike_hit():
	if not owner.original_route() and round_index < FRONT_PAIRS.size():
		check_formation(round_index)
	round_index += 1
	super()


func check_formation(index: int) -> void:
	# The original checks the number of players in each line. Verify who
	# is in front and who has already crossed, even if both groups have four.
	var wrong_side := PackedStringArray()
	var closest := ["", ""]
	var distance := [INF, INF]
	for role: String in party:
		var point := v2(party[role].global_position)
		var side := 0 if point.y <= 0 else 1
		var expected := 0 if owner.left_group(role) else 1
		for previous in index:
			if role in FRONT_PAIRS[previous]:
				expected = 1 - expected
		if side != expected or point.x >= 0:
			wrong_side.append("%s 應在%s後方" % [owner.role_label(role), "左" if expected == 0 else "右"])
		if point.length_squared() < distance[side]:
			closest[side] = role
			distance[side] = point.length_squared()
	if not wrong_side.is_empty():
		var action := "換邊" if index > 0 else "分組"
		fail_list.add_fail("星靈之劍第 %d 輪%s：%s。" % [index + 1, action, "、".join(wrong_side)])
	for side in 2:
		var front: String = FRONT_PAIRS[index][side]
		if closest[side] != front:
			fail_list.add_fail("星靈之劍第 %d 輪：%s應由 %s 擋槍。" % [
				index + 1, "左側" if side == 0 else "右側", owner.role_label(front)])
