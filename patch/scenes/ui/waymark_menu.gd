extends CanvasLayer

class_name WaymarkMenu


@onready var menu_container: MarginContainer = %MenuContainer
@onready var wm_ground_marker: MeshInstance3D = %WMGroundMarker
@onready var waymark_controller: WaymarkController = %WaymarkController
@onready var import_container: MarginContainer = %ImportContainer
@onready var preset_labels: Dictionary = {
	"preset_1": %Preset1Label, "preset_2": %Preset2Label, "preset_3": %Preset3Label, 
		"custom_1": %Custom1Label, "custom_2": %Custom2Label
}

var camera: Camera3D
var circle_active: = false
var selected_key: String
var ray_collision: Dictionary


func _ready() -> void :
	localize_waymark_panel()
	set_all_names()
	if Global.encounter == Global.Encounter.FRU:
		var original: TextureButton = %Preset3Label.get_parent()
		var row := original.duplicate(0) as TextureButton
		row.name = "TwWaymark12"
		var label := row.get_child(0) as Label
		label.text = "繁中版場標"
		original.get_parent().add_child(row)
		original.get_parent().move_child(row, original.get_index() + 1)
		row.pressed.connect(waymark_controller.select_tw_waymarks)


func _process(_delta: float) -> void :
	if !circle_active:
		set_process(false)
		return

	if Input.is_action_just_pressed("left_click"):

		if !ray_collision.is_empty():
			place_waymark()
			return
	if Input.is_action_just_pressed("right_click"):
		clear_waymark()
		return
	ray_collision = camera.get_first_ray_collision_with_floor(get_viewport().get_mouse_position())

	if ray_collision.is_empty():
		wm_ground_marker.visible = false
		return

	wm_ground_marker.visible = true
	wm_ground_marker.global_position.x = ray_collision["position"].x
	wm_ground_marker.global_position.z = ray_collision["position"].z


func place_waymark():
	circle_active = false
	wm_ground_marker.visible = false
	waymark_controller.move_waymark(selected_key, Vector2(ray_collision["position"].x, ray_collision["position"].z))


func clear_waymark():
	circle_active = false
	wm_ground_marker.visible = false
	waymark_controller.clear_wm(selected_key)



func _on_collapse_button_pressed() -> void :
	menu_container.visible = !menu_container.visible


func wm_button_pressed(wm_key: String):
	if !camera:
		camera = get_tree().get_first_node_in_group("player").get_camera()
	circle_active = true
	selected_key = wm_key
	set_process(true)


func set_all_names():
	for i in waymark_controller.menu_slot_keys.size():
		set_slot_name(i)


func set_slot_name(menu_slot_key: int):
	var key = waymark_controller.menu_slot_keys[menu_slot_key]

	if Global.get_encounter_waymarks().has(key):
		if Global.get_encounter_waymarks()[key].has("name"):
			preset_labels[key].set_text(Global.get_encounter_waymarks()[key]["name"])

	else:
		if SavedVariables.get_encounter_data("waymarks", key).has("name"):
			preset_labels[key].set_text(
				SavedVariables.get_encounter_data("waymarks", key)["name"])


func reset_slot_name(menu_slot_key: int):
	var slot_name = "Custom 1" if menu_slot_key == 3 else "Custom 2"
	var dict: Dictionary = SavedVariables.get_encounter_data("waymarks", waymark_controller.menu_slot_keys[menu_slot_key])
	dict.set("name", slot_name)
	set_slot_name(menu_slot_key)


func _on_button_a_pressed() -> void :
	wm_button_pressed("wm_a")


func _on_button_b_pressed() -> void :
	wm_button_pressed("wm_b")


func _on_button_c_pressed() -> void :
	wm_button_pressed("wm_c")


func _on_button_d_pressed() -> void :
	wm_button_pressed("wm_d")


func _on_button_1_pressed() -> void :
	wm_button_pressed("wm_1")


func _on_button_2_pressed() -> void :
	wm_button_pressed("wm_2")


func _on_button_3_pressed() -> void :
	wm_button_pressed("wm_3")


func _on_button_4_pressed() -> void :
	wm_button_pressed("wm_4")


func _on_button_clear_pressed() -> void :
	waymark_controller.clear_all_wm()


func _on_button_slot_1_pressed() -> void :
	waymark_controller.set_preset_markers(0)


func _on_button_slot_2_pressed() -> void :
	waymark_controller.set_preset_markers(1)


func _on_button_slot_3_pressed() -> void :
	waymark_controller.set_preset_markers(2)


func _on_button_slot_4_pressed() -> void :
	waymark_controller.set_preset_markers(3)


func _on_button_slot_5_pressed() -> void :
	waymark_controller.set_preset_markers(4)


func _on_save_button_4_pressed() -> void :
	waymark_controller.save_custom_preset(3)
	reset_slot_name(3)


func _on_save_button_5_pressed() -> void :
	waymark_controller.save_custom_preset(4)
	reset_slot_name(4)


func _on_import_button_pressed() -> void :
	import_container.show()

func localize_waymark_panel() -> void:
	var background := menu_container.get_node("TextureRect") as TextureRect
	background.texture = null
	var panel := Panel.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.045, 0.075, 0.16, 0.94)
	style.set_border_width_all(1)
	style.border_color = Color(0.34, 0.46, 0.66)
	panel.add_theme_stylebox_override("panel", style)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var title := Label.new()
	title.text = "場地標記"
	title.position = Vector2(9, 2)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(title)
	var slots := Label.new()
	slots.text = "場標預設"
	slots.position = Vector2(9, -23)
	slots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	%Preset1Label.get_parent().add_child(slots)
