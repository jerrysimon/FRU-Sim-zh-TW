extends Node

var res_paths: = {
	"dkt": "uid://bul486qjg22n4"
}

var res_data: = {}


func _ready() -> void :
	get_tree().scene_changed.connect(_watch_encounter)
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


# The scene's controllers request these resources in the background. A reset can
# remove the scene before the first use that would normally collect each result.
func _watch_encounter() -> void:
	var scene := get_tree().current_scene
	if not scene is Sequence:
		return
	var paths := []
	for controller in scene.get_children():
		if controller is GroundAoeController:
			paths.append_array(controller.res_path.values())
		elif controller is LockonController:
			paths.append_array(controller.res_paths.values())
		elif controller is LRChainsController:
			paths.append(controller.chain_path)
	scene.tree_exiting.connect(_finish_preloads.bind(paths), CONNECT_ONE_SHOT)


func _finish_preloads(paths: Array) -> void:
	for path: String in paths:
		# The shared controllers also list markers absent from the FRU pack.
		if not ResourceUID.has_id(ResourceUID.text_to_id(path)):
			continue
		if ResourceLoader.load_threaded_get_status(path) != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			ResourceLoader.load_threaded_get(path)
