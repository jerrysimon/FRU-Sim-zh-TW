extends Node

var res_paths: = {
	"dkt": "uid://bul486qjg22n4"
}

var res_data: = {}


func _ready() -> void :
	for key: String in res_paths:
		if ResourceUID.has_id(ResourceUID.text_to_id(res_paths[key])):
			ResourceLoader.load_threaded_request(res_paths[key])


func get_scene(scene_key: String) -> PackedScene:
	if res_data.has(scene_key):
		return res_data[scene_key]
	else:
		if ResourceLoader.load_threaded_get_status(res_paths[scene_key]) != \
		ResourceLoader.THREAD_LOAD_LOADED:
			print("Global Res scene not loaded.")
		res_data[scene_key] = ResourceLoader.load_threaded_get(res_paths[scene_key])
		return res_data[scene_key]
