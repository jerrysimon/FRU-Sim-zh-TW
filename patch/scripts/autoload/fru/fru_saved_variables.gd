extends Node


const CONFIG_FILE_PATH = "user://fru_config.cfg"

var config_file: ConfigFile
var save_data: Dictionary = {

	"settings": {
		"selected_seq": 0,
		"p2_lr_strat": 3,
		"p3_sa_strat": 4,
		"p3_sa_swap": 0,
		"p3_ur_strat": 2,
		"p4_dd_strat": 3,
		"p4_dd_am_strat": 0,
		"p4_dd_dance_strat": 0,
		"p4_ct_strat": 3,
		"p4_ct_am_strat": 0,
		"p4_ct_aero_plant": false,
		"p4_ct_mmw_red": 0,
		"p4_ct_nuke_red": 1,
		"p4_ct_manual_numbers": false,
		"p4_ct_na_y_kb": false,
		"p4_ct_mur_y_kb": false,
		"p4_ct_mmw_y_kb": false,
		"p4_ct_nuke_y_kb": true,
		"p4_ct_mmw_am": 0,
		"p4_ct_nuke_am": 2,
		"p5_strat": 2,
		"p5_mmw_dodge": 1,
		"p5_nuke_dodge": 0,
		"tw_pf_defaults": 1,
	},

	"waymarks": {
		"active": "preset_1",
		"custom_1": {
			"name": "Custom 1",
			"wm_a": Waymarks.HIDE_VECTOR, "wm_b": Waymarks.HIDE_VECTOR, "wm_c": Waymarks.HIDE_VECTOR, "wm_d": Waymarks.HIDE_VECTOR,
			"wm_1": Waymarks.HIDE_VECTOR, "wm_2": Waymarks.HIDE_VECTOR, "wm_3": Waymarks.HIDE_VECTOR, "wm_4": Waymarks.HIDE_VECTOR,
		},
		"custom_2": {
			"name": "Custom 2",
			"wm_a": Waymarks.HIDE_VECTOR, "wm_b": Waymarks.HIDE_VECTOR, "wm_c": Waymarks.HIDE_VECTOR, "wm_d": Waymarks.HIDE_VECTOR,
			"wm_1": Waymarks.HIDE_VECTOR, "wm_2": Waymarks.HIDE_VECTOR, "wm_3": Waymarks.HIDE_VECTOR, "wm_4": Waymarks.HIDE_VECTOR,
		}
	}
}


func _ready() -> void:
	GameEvents.fru_variable_saved.connect(on_variable_saved)

	config_file = ConfigFile.new()
	load_save_file()
	set_defaults()
	save()


func get_data(category: String, key: String) -> Variant:
	return save_data[category][key]


func has_data(category: String, key: String) -> bool:
	if save_data.has(category):
		return save_data[category].has(key)
	return false


func load_save_file() -> void:
	config_file.load(CONFIG_FILE_PATH)
	# The previous version persisted every default, even on first launch.
	# Only skip the five strategy keys on that first upgrade.
	var upgrading := not config_file.has_section_key("settings", "tw_pf_defaults")
	var strategies := ["p2_lr_strat", "p3_sa_strat", "p3_ur_strat", "p4_dd_strat", "p4_ct_strat"]

	for section in config_file.get_sections():
		for key in config_file.get_section_keys(section):
			if upgrading and section == "settings" and key in strategies:
				continue
			if not save_data.has(section):
				save_data[section] = {}
			save_data[section][key] = config_file.get_value(section, key)


func save() -> void:
	var err:= config_file.save(CONFIG_FILE_PATH)
	if err != OK:
		print("Error saving config file: ", err)


func set_defaults() -> void:
	for section: String in save_data:
		for key: String in save_data[section]:
			config_file.set_value(section, key, save_data[section][key])


func on_variable_saved(section: String, key: String, value: Variant) -> void:
	if not save_data.has(section):
		save_data[section] = {}
	save_data[section][key] = value
	config_file.set_value(section, key, value)
	save()


# Keep the original shared split setting for NAUR/MUR. Each preset has its own Y toggle.
func ct_option(strat: int, option: String) -> String:
	if strat == 3:
		return "p4_ct_nuke_" + option
	if strat == 2:
		return "p4_ct_mmw_" + option
	if option == "am":
		return "p4_ct_am_strat"
	return "p4_ct_mur_y_kb" if strat == 1 else "p4_ct_na_y_kb"
