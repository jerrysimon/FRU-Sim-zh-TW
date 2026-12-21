extends "res://scenes/fru/p4/sequences/darklit_seq_upstream.gd"

# Vector2(north, east). The central floor pattern gives a scale of about
# 9.9 reference pixels per unit. The bait offsets are 27 px and 46 px.
const INNER_BAIT := Vector2(2.71, 4.69)
const NORTH_TOWER := Vector2(14.0, 5.2)
# One step toward mid from TW markers 4 and 1. Also the two water anchors.
const NORTH_WEST := Vector2(13.6, -13.7)
const NORTH_EAST := Vector2(13.6, 13.7)
const NORTH_GROUP := ["nw_tether", "ne_tether", "nw_bait", "ne_bait"]
const INNER_BOWTIE := {
	"nw_tether": NORTH_TOWER * DDPos.NW, "ne_tether": NORTH_TOWER * DDPos.NE,
	"sw_tether": DDPos.BOWTIE_DD["sw_tether"], "se_tether": DDPos.BOWTIE_DD["se_tether"],
	"nw_bait": INNER_BAIT * DDPos.NW, "ne_bait": INNER_BAIT * DDPos.NE,
	"sw_bait": INNER_BAIT * DDPos.SW, "se_bait": INNER_BAIT * DDPos.SE,
}

var north_bait_pending := false


func uses_inner_positions() -> bool:
	return strat in [Strat.MANA, Strat.JP]


func move_lr_pos():
	if not uses_inner_positions():
		super()
		return
	# Only the non-tethers can swap north/south when both waters start together.
	for slot: String in pre_swap_party_dd:
		party[pre_swap_party_dd[slot]].move_to(INNER_BOWTIE[slot])


func move_water_swap():
	if uses_inner_positions():
		move_party_dd(INNER_BOWTIE)
	else:
		super()


func move_spirit_spread():
	if not uses_inner_positions():
		super()
		return
	var spread := DDPos.SPIRIT_DD_JP.duplicate()
	spread["nw_tether"] = NORTH_WEST
	spread["ne_tether"] = NORTH_EAST
	move_party_dd(spread)


func jump_hit():
	# Only the Spirit Taker snapshot uses this hit. The later tank jumps keep their name.
	ground_aoe_controller.spawn_circle(v2(spirit_jump_pos), JUMP_RADIUS,
		JUMP_LIFETIME, JUMP_COLOR, [1, 1, "Spirit Taker", [party[spirit_jump_target]]])


func move_hallowed_stacks():
	if not uses_inner_positions():
		super()
		return
	var stacks := (DDPos.WATER_W_DD if east_wing else DDPos.WATER_E_DD).duplicate()
	for slot in NORTH_GROUP:
		stacks[slot] = NORTH_WEST if east_wing else NORTH_EAST
	move_party_dd(stacks)


func move_tank_1_inter_bait():
	# JP can send the tank across mid at 40.4s, before water snapshots at 40.5s.
	# Hold only the north tank. The original method still chooses the bait side.
	if strat == Strat.JP:
		var dance = FruSavedVariables.save_data["settings"]["p4_dd_dance_strat"]
		var tank = party["t2" if dance == DanceStrat.T2SOLO else "t1"]
		if tank.global_position.x > 0:
			north_bait_pending = true
			return
	super()


func water_hallowed_hit():
	super()
	if north_bait_pending:
		north_bait_pending = false
		super.move_tank_1_inter_bait()
