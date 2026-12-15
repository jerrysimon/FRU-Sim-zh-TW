extends CanvasLayer

@onready var encounter_config_button: TextureButton = %EncounterConfigButton
@onready var strat_margin_container: MarginContainer = %StratMarginContainer
@onready var mit_check_margin_container: MarginContainer = %MitCheckMarginContainer

@onready var strat_button: OptionButton = %StratButton
@onready var akh_morn_split_button: OptionButton = %AkhMornSplitButton
@onready var debuff_button: OptionButton = %DebuffButton
@onready var aero_plant_button: CheckButton = %AeroPlantButton
@onready var force_spirit_button: CheckButton = %ForceSpiritButton


const MMW := 2
const NUKEMARU := 3
const RED_ORDERS := ["H1 H2 MT ST D1 D2 D3 D4", "H1 MT ST D1 D2 D3 D4 H2"]
var red_button := OptionButton.new()
var blue_button := OptionButton.new()
var y_button := CheckButton.new()


func _ready() -> void:
	var box := strat_button.get_parent().get_parent() as VBoxContainer
	box.add_theme_constant_override("separation", 12)
	var panel := %EncounterMenuContainer as MarginContainer
	for side in ["left", "right"]:
		panel.add_theme_constant_override("margin_" + side, 42)
	panel.custom_minimum_size = Vector2(740, 600)
	panel.resized.connect(_center_panel)
	_center_panel.call_deferred()
	strat_button.get_parent().get_node("Opt1Label").text = "時間結晶打法"
	force_spirit_button.get_parent().get_node("Opt5Label").text = "指定碎靈一擊"
	akh_morn_split_button.set_item_text(1, "7 人／MT 單吃")
	akh_morn_split_button.set_item_text(2, "7 人／ST 單吃")
	strat_button.add_item("MMW", MMW)
	strat_button.add_item("ぬけまる(台服野團)", NUKEMARU)
	for button in [strat_button, akh_morn_split_button, debuff_button, red_button, blue_button]:
		button.custom_minimum_size = Vector2(304, 34)
		button.focus_mode = Control.FOCUS_NONE
		button.fit_to_longest_item = true
	for order in RED_ORDERS:
		red_button.add_item(order)
	blue_button.add_item("隨機分配 1～4")
	blue_button.add_item("手動搶號（5 或點擊）")
	y_button.focus_mode = Control.FOCUS_NONE
	y_button.custom_minimum_size = aero_plant_button.custom_minimum_size
	y_button.offset_transform_enabled = true
	y_button.offset_transform_position = aero_plant_button.offset_transform_position
	y_button.offset_transform_scale = aero_plant_button.offset_transform_scale
	add_row(box, 2, "紅色優先順序", red_button, "紅冰、紅風各自比順位。排前的紅冰去西，紅風去西南。")
	add_row(box, 3, "藍色編號", blue_button, "依頭頂編號踩白圈。1 東、2 東南、3 西南、4 西。")
	add_row(box, 4, "Y 字擊退", y_button, "面向第二道光波來源放回返點。碎靈一擊後手動防擊退，只擋第一道。")
	red_button.item_selected.connect(_on_red_selected)
	blue_button.item_selected.connect(_on_blue_selected)
	y_button.pressed.connect(_on_y_pressed)
	strat_button.selected = FruSavedVariables.save_data["settings"]["p4_ct_strat"]
	refresh_options()
	debuff_button.selected = FruGlobal.p4_ct_selected_debuff
	aero_plant_button.button_pressed = FruSavedVariables.save_data["settings"]["p4_ct_aero_plant"]
	force_spirit_button.button_pressed = FruGlobal.p4_ct_force_spirit


func _on_encounter_config_button_pressed() -> void:
	toggle_encounter_menu()


func _on_close_button_pressed() -> void:
	hide_menu()


func close_mit_menu():
	mit_check_margin_container.hide()
	strat_margin_container.show()


func toggle_encounter_menu():
	close_mit_menu()
	self.visible = !self.visible


func hide_menu():
	close_mit_menu()
	self.hide()


func _on_strat_button_item_selected(index: int) -> void:
	GameEvents.emit_encounter_variable_saved("settings", "p4_ct_strat", index)
	refresh_options()


func _on_akh_morn_split_button_item_selected(index: int) -> void:
	GameEvents.emit_encounter_variable_saved("settings", option("am"), index)


func _on_debuff_button_item_selected(index: int) -> void:
	FruGlobal.p4_ct_selected_debuff = index


func _on_aero_plant_button_pressed() -> void:
	GameEvents.emit_encounter_variable_saved("settings", "p4_ct_aero_plant", aero_plant_button.button_pressed)


func _on_force_spirit_button_pressed() -> void:
	FruGlobal.p4_ct_force_spirit = force_spirit_button.button_pressed

func _center_panel() -> void:
	var panel := %EncounterMenuContainer as MarginContainer
	panel.position = (get_viewport().get_visible_rect().size - panel.size * panel.scale) * 0.5


func add_row(box: VBoxContainer, idx: int, title: String, button: Control, hint: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var info := strat_button.get_parent().get_child(0).duplicate(0) as TextureRect
	info.tooltip_text = hint
	info.mouse_filter = Control.MOUSE_FILTER_STOP
	var label := strat_button.get_parent().get_child(1).duplicate(0) as Label
	label.text = title
	label.tooltip_text = hint
	button.tooltip_text = hint
	button.size_flags_horizontal = Control.SIZE_SHRINK_END
	row.add_child(info)
	row.add_child(label)
	row.add_child(button)
	box.add_child(row)
	box.move_child(row, idx)


func option(key: String) -> String:
	return FruSavedVariables.ct_option(strat_button.selected, key)


func refresh_options() -> void:
	var settings: Dictionary = FruSavedVariables.save_data.settings
	akh_morn_split_button.select(settings[option("am")])
	y_button.set_pressed_no_signal(settings[option("y_kb")])
	red_button.get_parent().visible = strat_button.selected >= MMW
	blue_button.get_parent().visible = strat_button.selected == NUKEMARU
	if strat_button.selected >= MMW:
		red_button.select(settings[option("red")])
	blue_button.select(int(settings.p4_ct_manual_numbers))
	strat_button.tooltip_text = "藍色按分攤、水、冰、噴發固定編為 1～4。" if strat_button.selected == MMW else ""


func _on_red_selected(index: int) -> void:
	GameEvents.emit_encounter_variable_saved("settings", option("red"), index)


func _on_blue_selected(index: int) -> void:
	GameEvents.emit_encounter_variable_saved("settings", "p4_ct_manual_numbers", index == 1)


func _on_y_pressed() -> void:
	GameEvents.emit_encounter_variable_saved("settings", option("y_kb"), y_button.button_pressed)
