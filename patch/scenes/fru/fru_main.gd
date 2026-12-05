extends Node

const WINDOW_TITLE: = "絕伊甸模擬器 v1.8.0｜繁體中文"

var seq_scene_paths: = {
	0: "uid://ds3wx4lmthkq0", 
	1: "uid://d3i10nfsr3ych", 
	2: "uid://050gfu5rnkwe", 
	3: "uid://72xsy2riqeef", 
	4: "uid://hg8cllrtgwu6", 
	5: "uid://dn43lysx7adqc"
}


func _ready() -> void :
	Global.set_encounter(Global.Encounter.FRU)
	get_window().set_title(WINDOW_TITLE)
	var selected_seq: int = FruSavedVariables.get_data("settings", "selected_seq")
	var loaded_scene = load(seq_scene_paths[selected_seq])
	await get_tree().process_frame
	get_tree().change_scene_to_packed(loaded_scene)
