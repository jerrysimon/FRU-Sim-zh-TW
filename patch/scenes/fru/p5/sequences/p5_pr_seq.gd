extends "res://scenes/fru/p5/sequences/p5_pr_seq_upstream.gd"

# First tower at relative south. All points use (north, east).
const NORTH_RING := Vector2(16.7, 0)
const HEALERS := ["h1", "h2"]
const MELEE := ["m1", "m2"]
const RANGED := ["r1", "r2"]


func spawn_tower_1():
	super()
	if not owner.original_route():
		move_party_pr_rotated({"t1": NORTH_RING, "h1": TOWER_POS["s"], "h2": TOWER_POS["s"]})


func move_pos_1():
	if owner.original_route():
		super()
		return
	var side := -1.0 if dark_first else 1.0
	var mirror := Vector2(1, side)
	var bait := Vector2(-0.9, 1.56) if dark_first else Vector2(-18.5, 32.04)
	# MMW holds the melee between towers. Nukemaru gathers near the south
	# edge of the safe tower. Neither the DPS nor ST should clip tower one.
	var melee := Vector2(-8.3, 14.38) if owner.mmw() else Vector2(2.5, 16.6)
	var ranged := Vector2(2.5, 16.6) if owner.mmw() else Vector2(4.4, 16.2)
	move_party_pr_rotated({
		"t1": NORTH_RING, "t2": bait * mirror,
		"h1": Vector2(-16.6, 3.1) * mirror, "h2": Vector2(-16.2, 4.4) * mirror,
		"m1": melee * mirror, "m2": (melee + Vector2(0.5, 0.4)) * mirror,
		"r1": ranged * mirror, "r2": (ranged + Vector2(0.5, 0.4)) * mirror,
	})


func move_pos_2():
	if owner.original_route():
		super()
		return
	var side := -1.0 if dark_first else 1.0
	var inner: Vector2 = TOWER_POS["ne"] + Vector2(4.6, -4.1)
	var partner := inner + Vector2(0.5, 0.2)
	move_party_pr_rotated({
		"t1": Vector2(37, 0) if dark_first else Vector2(1.8, 0),
		"t2": Vector2(-8.3, 14.38 * side),
		"h1": NORTH_RING + Vector2(0, -1.6), "h2": NORTH_RING + Vector2(0, 1.6),
		"m1": inner * Vector2(1, -side), "m2": partner * Vector2(1, -side),
		"r1": inner * Vector2(1, side), "r2": partner * Vector2(1, side),
	})


func tower_roles(key: String) -> Array:
	if key == "s":
		return HEALERS
	var safe := "nw" if dark_first else "ne"
	return RANGED if key == safe else MELEE


func check_tower(key: String, occupants: Array) -> void:
	var wanted := tower_roles(key)
	var present := []
	for pc in occupants:
		present.append(pc.get_role())
	if present.size() == 2 and present.has(wanted[0]) and present.has(wanted[1]):
		return
	var pos: String = {"s": "首塔", "nw": "10 點塔", "ne": "2 點塔"}[key]
	var extra := PackedStringArray()
	for role in present:
		if role not in wanted:
			extra.append(owner.role_label(role))
	var detail := "，%s 踩錯塔" % "、".join(extra) if not extra.is_empty() else ""
	fail_list.add_fail("覆樂園：%s 應由 %s、%s 踩塔%s。" % [
		pos, owner.role_label(wanted[0]), owner.role_label(wanted[1]), detail])


func tower_hit(tower_key) -> void:
	if not owner.original_route():
		check_tower(tower_key, towers[tower_key].get_bodies())
	super(tower_key)


func tower_1_hit():
	if owner.original_route():
		super()
		return
	light_wing_anim.stop()
	dark_wing_anim.stop()
	light_wing_effect.hide()
	dark_wing_effect.hide()
	tower_hit("s")
	resolve_wings(dark_first, "t1", "t2")


func tower_2_hit():
	if owner.original_route():
		super()
		return
	tower_hit("ne" if ne_tower else "nw")
	resolve_wings(not dark_first, "t2", "t1")


func resolve_wings(dark: bool, slash: String, bait: String) -> void:
	# The player taking the cleave cannot also receive the distance tether.
	var ordered := get_nearest_target_list(Vector2.ZERO, 8)
	ordered.erase(slash)
	var target: String = ordered.front() if dark else ordered.back()
	var direction := v2(party[slash].global_position)
	var hit_name := "Wings of Dark and Light (Far Tank Buster)"
	if dark:
		direction = direction.rotated(deg_to_rad(DARK_WINGS_ANGLE_OFFSET_DEG))
		hit_name = "Wings of Dark and Light (Near Tank Buster)"
	if target != bait:
		fail_list.add_fail("光與暗的孤翼：%s 應引%s線，實際點到 %s。" % [
			owner.role_label(bait), "近" if dark else "遠", owner.role_label(target)])
	ground_aoe_controller.spawn_wide_cone(Vector2.ZERO, direction, WINGS_LIFETIME,
		DARK_WINGS_COLOR if dark else LIGHT_WINGS_COLOR,
		[1, 1, "Wings of Dark and Light (Cleave)", [party[slash]]])
	ground_aoe_controller.spawn_circle(v2(party[target].global_position), WINGS_TB_RADIUS,
		WINGS_TB_LIFETIME, WINGS_TB_COLOR, [1, 1, hit_name, [party[target]]])
