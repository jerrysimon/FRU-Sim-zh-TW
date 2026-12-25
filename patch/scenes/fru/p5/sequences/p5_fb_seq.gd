extends "res://scenes/fru/p5/sequences/p5_fb_seq_upstream.gd"

# Local coordinates relative to the exawave crossing, before the random rotation.
# The smooth path stops inside each diamond then slides to its safe corner.
# The paw path lands directly in the overlap between successive safe regions.
const EAST_PAW := [Vector2(-1.6, 4.6), Vector2(4.6, 1.6)]
const WEST_PAW := [Vector2(-4.6, -1.6), Vector2(1.6, -4.6)]


func dodge_offset(index: int) -> Vector2:
	var east: bool = exawave_variables.east_first
	if owner.paw and index in [1, 3]:
		return (EAST_PAW if east else WEST_PAW)[index >> 1]
	var pattern: Array = FBPos.EAST_DODGE_PATTERN if east else FBPos.WEST_DODGE_PATTERN
	return FBPos.EXA_DODGES[pattern[index]] * 1.7


func move_exa_dodge(move_index: int):
	if owner.original_route():
		super(move_index)
		return
	if owner.paw and move_index in [2, 4]:
		return
	var center: Vector2 = EXAWAVE_POS[exawave_variables.pos_index]
	var offset := dodge_offset(move_index).rotated(-exawave_variables.rota_y_rad)
	for role in party:
		# Keep the boss facing close to the crossing until the Akh Morn snapshot.
		var scale_factor := 0.6 if role == "t1" and move_index < 5 else 1.0
		party[role].move_to(center + offset * scale_factor)


func akh_morn_hit():
	if not owner.original_route():
		for role: String in party:
			var local := v2(party[role].global_position).rotated(-boss_angle)
			var left: bool = owner.left_group(role)
			if (local.y > 0) != left:
				fail_list.add_fail("死亡輪迴：%s 面對王應在%s分攤。" % [
					owner.role_label(role), "左側" if left else "右側"])
	super()
