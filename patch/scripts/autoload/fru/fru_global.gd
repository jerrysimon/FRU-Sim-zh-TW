extends Node






































var p2_force_puddles: = false


var p3_selected_debuff: = 0
var p3_ur_hide_bots: = false


var p3_t1_bait: = false
var p3_apoc_force_swap: = false


var p4_dd_force_tether: = false
var p4_dd_force_spirit: = false


var p4_ct_selected_debuff: = 0
var p4_ct_force_spirit: = false
var p4_ct_hide_bots: = false


var p5_selected_seq: = 0
var p5_ew_hide_bots: = false


var waymarks: = {
	"preset_1": {
		"name": "Inner (NA/EU)", 
		"wm_a": Vector2(22, 0), "wm_b": Vector2(0, 22), "wm_c": Vector2(-22, 0), "wm_d": Vector2(0, -22), 
		"wm_1": Vector2(15.554, -15.554), "wm_2": Vector2(15.554, 15.554), "wm_3": Vector2(-15.554, 15.554), "wm_4": Vector2(-15.554, -15.554), 
	}, 
	"preset_2": {
		"name": "Outter", 
		"wm_a": Vector2(26, 0), "wm_b": Vector2(0, 26), "wm_c": Vector2(-26, 0), "wm_d": Vector2(0, -26), 
		"wm_1": Vector2(18.38, -18.38), "wm_2": Vector2(18.38, 18.38), "wm_3": Vector2(-18.38, 18.38), "wm_4": Vector2(-18.38, -18.38), 
	}, 
	"preset_3": {
		"name": "Far Out", 
		"wm_a": Vector2(40, 0), "wm_b": Vector2(0, 40), "wm_c": Vector2(-40, 0), "wm_d": Vector2(0, -40), 
		"wm_1": Vector2(28.28, -28.28), "wm_2": Vector2(28.28, 28.28), "wm_3": Vector2(-28.28, 28.28), "wm_4": Vector2(-28.28, -28.28), 
	}, 
	"tw_12": {"name": "繁中版場標", "wm_a": Vector2(21.639200, -0.090200), "wm_b": Vector2(0.030800, 21.428000), "wm_c": Vector2(-21.335600, -0.044000), "wm_d": Vector2(-0.138600, -21.573200), "wm_1": Vector2(15.452800, 15.254800), "wm_2": Vector2(-15.261400, 15.158000), "wm_3": Vector2(-15.151400, -15.224000), "wm_4": Vector2(15.034800, -15.435200)},
	"current": {}
}
