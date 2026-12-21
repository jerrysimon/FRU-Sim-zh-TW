# Load the shared meshes on the main thread. The Godot 4.7 beta 3 headless
# renderer can allocate duplicate DummyMesh IDs when building them in parallel.
# The game still issues its own threaded requests and must collect every result.
var qa_effects := [
	load("res://scenes/common/ground_markers/circle_aoe.tscn"),
	load("res://scenes/common/ground_markers/line_aoe.tscn"),
	load("res://scenes/common/ground_markers/cone_aoe.tscn"),
	load("res://scenes/common/ground_markers/donut_aoe.tscn"),
	load("res://scenes/common/ground_markers/lr_tower_solo.tscn"),
	load("res://scenes/common/player_characters/lockon/lr_chain.tscn"),
	load("res://scenes/common/player_characters/lockon/stack_marker.tscn"),
	load("res://scenes/fru/p3/lockon/cd_cog.tscn"),
]
