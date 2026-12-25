extends "res://scenes/fru/p5/p5_main_upstream.gd"

enum Strat { LPDU, MMW, NUKEMARU }
enum Dodge { DIAMOND, PAW }
const STRATEGIES := ["LPDU", "MMW", "ぬけまる(台服野團)"]
const DODGES := ["進菱形再側移", "貓爪式"]
const DODGE_KEYS := {Strat.MMW: "p5_mmw_dodge", Strat.NUKEMARU: "p5_nuke_dodge"}
const ROLE_LABELS := {"t1": "MT", "t2": "ST", "m1": "D1", "m2": "D2",
	"r1": "D3", "r2": "D4", "h1": "H1", "h2": "H2"}
const LEFT_GROUP := ["t1", "h1", "m1", "r1"]

var strategy: int
var paw: bool
var strategy_button: OptionButton
var dodge_button: OptionButton
var pending: Label


func start_new_sequence() -> void:
	# Snapshot both options once, including when starting at towers or strikes.
	var settings: Dictionary = FruSavedVariables.save_data.settings
	strategy = settings.p5_strat
	if strategy < Strat.LPDU or strategy > Strat.NUKEMARU:
		strategy = Strat.NUKEMARU
	paw = strategy != Strat.LPDU and settings[DODGE_KEYS[strategy]] == Dodge.PAW
	strategy_button = make_choice("P5Strategy", "P5 打法", -430, -255)
	for title in STRATEGIES:
		strategy_button.add_item(title)
	strategy_button.select(strategy)
	strategy_button.item_selected.connect(select_strategy)
	dodge_button = make_choice("P5Dodge", "地火跑法", -236, -45)
	dodge_button.item_selected.connect(select_dodge)
	pending = make_caption("按「重設」套用新設定", -430, 110)
	pending.add_theme_color_override("font_color", Color("ffdb97"))
	refresh_dodge()
	super()


func make_caption(title: String, left: int, top: int) -> Label:
	var label := Label.new()
	label.text = title
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_constant_override("outline_size", 4)
	label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	label.offset_left = left
	label.offset_top = top
	label.offset_right = left + 175
	label.offset_bottom = top + 20
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$Buttons.add_child(label)
	return label


func make_choice(id: String, title: String, left: int, right: int) -> OptionButton:
	make_caption(title, left + 3, 55)
	var btn := OptionButton.new()
	btn.name = id
	btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	btn.offset_left = left
	btn.offset_right = right
	btn.offset_top = 75
	btn.offset_bottom = 106
	btn.focus_mode = Control.FOCUS_NONE
	btn.fit_to_longest_item = false
	$Buttons.add_child(btn)
	return btn


func select_strategy(index: int) -> void:
	GameEvents.emit_encounter_variable_saved("settings", "p5_strat", index)
	refresh_dodge()


func refresh_dodge() -> void:
	var choice := strategy_button.selected
	dodge_button.clear()
	dodge_button.disabled = choice == Strat.LPDU
	if choice == Strat.LPDU:
		dodge_button.add_item("原版")
		dodge_button.tooltip_text = "LPDU 保留原版地火跑位。"
	else:
		for title in DODGES:
			dodge_button.add_item(title)
		var key: String = DODGE_KEYS[choice]
		dodge_button.select(FruSavedVariables.save_data.settings[key])
		dodge_button.tooltip_text = "只影響電腦隊友與觀戰。手動操作可自由閃避。"
	strategy_button.tooltip_text = [
		"雙補首塔，D1、D3 左上，D2、D4 右上。",
		"雙補首塔。近戰在首塔和安全塔間待機，首刀後穿王。",
		"雙補首塔。近戰在安全塔靠南處待機，首刀後穿王。"
	][choice]
	update_pending()


func select_dodge(index: int) -> void:
	if not dodge_button.disabled:
		GameEvents.emit_encounter_variable_saved("settings", DODGE_KEYS[strategy_button.selected], index)
		update_pending()


func update_pending() -> void:
	pending.visible = strategy_button.selected != strategy or (
		strategy != Strat.LPDU and (dodge_button.selected == Dodge.PAW) != paw)


func original_route() -> bool:
	return strategy == Strat.LPDU


func mmw() -> bool:
	return strategy == Strat.MMW


func role_label(role: String) -> String:
	return ROLE_LABELS[role]


func left_group(role: String) -> bool:
	return role in LEFT_GROUP
