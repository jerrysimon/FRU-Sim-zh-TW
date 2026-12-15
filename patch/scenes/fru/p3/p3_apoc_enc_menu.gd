extends CanvasLayer

@onready var encounter_config_button: TextureButton = %EncounterConfigButton
@onready var strat_margin_container: MarginContainer = %StratMarginContainer
@onready var mit_check_margin_container: MarginContainer = %MitCheckMarginContainer

@onready var strat_button: OptionButton = %StratButton
@onready var spread_pos_button: OptionButton = %SpreadPosButton
@onready var t1_bait_button: CheckButton = %T1BaitButton
@onready var swap_button: CheckButton = %SwapButton


func _ready() -> void :
	strat_button.add_item("安區基準(台服野團)", 4)
	strat_button.fit_to_longest_item = true
	strat_button.selected = FruSavedVariables.save_data["settings"]["p3_sa_strat"]
	spread_pos_button.selected = FruSavedVariables.save_data["settings"]["p3_sa_swap"]
	t1_bait_button.button_pressed = FruGlobal.p3_t1_bait
	swap_button.button_pressed = FruGlobal.p3_apoc_force_swap
	update_safe_strat_controls(strat_button.selected)
	if strat_button.selected == 4:
		select_saved_waymarks.call_deferred()


func _on_encounter_config_button_pressed() -> void :
	toggle_encounter_menu()


func _on_close_button_pressed() -> void :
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


func _on_strat_button_item_selected(index: int) -> void :
	GameEvents.emit_encounter_variable_saved("settings", "p3_sa_strat", index)
	update_safe_strat_controls(index)
	if index == 4:
		select_saved_waymarks()


func _on_spread_pos_button_item_selected(index: int) -> void :
	GameEvents.emit_encounter_variable_saved("settings", "p3_sa_swap", index)


func _on_t_1_bait_button_pressed() -> void :
	FruGlobal.p3_t1_bait = t1_bait_button.button_pressed


func _on_swap_button_pressed() -> void :
	FruGlobal.p3_apoc_force_swap = swap_button.button_pressed

func update_safe_strat_controls(index: int) -> void:
	spread_pos_button.disabled = index == 4
	if index == 4:
		spread_pos_button.set_item_text(1, "換組到底（Z 字）")
		strat_button.tooltip_text = "以第一輪安全區分組。坦補組去紅紫側，輸出組去黃藍側。"
		spread_pos_button.selected = 1
		spread_pos_button.tooltip_text = "依水分組後維持到機制結束。散開時依職責排 Z 字。"
	else:
		strat_button.tooltip_text = ""
		spread_pos_button.set_item_text(1, "Permaswap (EU)")
		spread_pos_button.selected = FruSavedVariables.save_data["settings"]["p3_sa_swap"]
		spread_pos_button.tooltip_text = ""

func select_saved_waymarks() -> void:
	var controller := get_tree().get_first_node_in_group("waymark_controller") as WaymarkController
	if controller:
		controller.select_tw_waymarks()
