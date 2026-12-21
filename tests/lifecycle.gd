# Added to Global only in the temporary verification pack.
const QA_FRU_SCENES := ["uid://ds3wx4lmthkq0", "uid://d3i10nfsr3ych", "uid://050gfu5rnkwe",
	"uid://72xsy2riqeef", "uid://hg8cllrtgwu6", "uid://dn43lysx7adqc"]
var qa_errors := []


func qa_wait(frames: int):
	for i in frames:
		await get_tree().process_frame


func qa_crystal_hit(spirit: bool):
	var scene = get_tree().current_scene
	var seq = scene.find_child("DarklitSeq", true, false)
	var hit = scene.get_node("GroundMarkers/Roomates").global_position - Vector3(18, 0, 1)
	seq.darklit_anim.pause()
	# Trigger the actual area collision and inspect the localized label on screen.
	var key = seq.spirit_jump_target
	seq.party[key].global_position = hit
	seq.party[key].at_target = true
	await qa_wait(4)
	if spirit:
		seq.spirit_jump_pos = hit
		seq.jump_hit()
	else:
		seq.jump_snap_key = key
		seq.jump_snap_pos = hit
		seq.oracle_far_jump()
	await qa_wait(10)
	var messages = seq.fail_list.v_box_container.get_children().map(func(label): return label.text)
	var spell = "碎靈一擊" if spirit else "暗夜舞蹈（暗之巫女跳躍）"
	if messages != ["未來的碎片 被「%s」擊中。" % spell]:
		qa_errors.append([spell, messages])


func qa_run():
	var tree = get_tree()
	await qa_wait(14)
	spectate_mode = true
	# Leave each encounter before its first queued resources have all been consumed.
	for idx in [0, 1, 2, 3, 4, 5, 3]:
		if tree.change_scene_to_file(QA_FRU_SCENES[idx]) != OK:
			qa_errors.append("scene " + str(idx))
		await qa_wait(8)
	for i in 3:
		tree.current_scene._on_reset_button_pressed()
		await qa_wait(8)
	# Each scene owns one request per path, even when multiple resets use the same UID.
	await qa_crystal_hit(true)
	tree.current_scene._on_reset_button_pressed()
	await qa_wait(8)
	await qa_crystal_hit(false)
	# Leave the last scene loaded to exercise cleanup at application shutdown.
	print("QA DONE ", qa_errors)
	tree.quit(0 if qa_errors.is_empty() else 1)
