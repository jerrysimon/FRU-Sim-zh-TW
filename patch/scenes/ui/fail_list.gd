extends MovableCanvasLayer
class_name FailList

const MOVE_UI_BG_SIZE = Vector2(226, 234)

@export var label_scene: PackedScene

@onready var move_ui_bg: Panel = %MoveUIBG
@onready var v_box_container: VBoxContainer = $MarginContainer/VBoxContainer


func _ready():
	section_key = "fail_list"
	GameEvents.ui_ready.connect(on_ui_ready)


func add_fail(text: String) -> void :

	var fail_label: Label = label_scene.instantiate()
	fail_label.text = localize_failure(text)
	v_box_container.add_child(fail_label)


func clear_list() -> void :
	for label: Label in v_box_container.get_children():
		label.queue_free()


func _on_margin_container_gui_input(event: InputEvent) -> void :
	if not Global.is_moving_ui:
		return
	if event is InputEventMouseButton:
		on_container_mouse_button_event(event)


func on_move_ui_on():
	margin_container.size = MOVE_UI_BG_SIZE
	move_ui_bg.show()


func on_move_ui_off():
	move_ui_bg.hide()
	margin_container.size = Vector2.ZERO

func participant(value: String) -> String:
	return tr(value.get_slice(":<", 0))

func localize_failure(message: String) -> String:
	if message.begins_with("Not enough targets hit by "):
		return "「%s」分攤人數不足。" % tr(message.trim_prefix("Not enough targets hit by ").trim_suffix("."))
	if message.begins_with("Multiple targets were hit by "):
		return "多人同時被「%s」擊中。" % tr(message.trim_prefix("Multiple targets were hit by ").trim_suffix("."))
	if message.contains(" was hit by "):
		var parts := message.trim_suffix(".").split(" was hit by ", true, 1)
		return "%s 被「%s」擊中。" % [participant(parts[0]), tr(parts[1])]
	if message.contains(" looked at "):
		var parts := message.trim_suffix("'s Gaze.").split(" looked at ", true, 1)
		return "%s 看向了 %s 的視線攻擊。" % [participant(parts[0]), participant(parts[1])]
	var endings := {
		" hit deathwall.": "碰到了場邊的即死區。",
		" got too many stacks.": "累積了過多狀態層數。",
		" got too many stacks of Lightsteeped.": "的過量光層數過高。",
		" failed to cleanse their debuff.": "未能解除負面狀態。",
		" was closest to Hallowed Wings (non-tank)": "距離神聖之翼最近，應由坦克引導。",
		" failed Hallowed Wings (2 stacks of Magic Vuln)": "承受神聖之翼時已有兩層魔法受傷加重。"
	}
	for ending: String in endings:
		if message.ends_with(ending):
			return participant(message.trim_suffix(ending)) + endings[ending]
	return tr(message)
