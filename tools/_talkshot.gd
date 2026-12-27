extends Node
## 开发用：把一段对话从头拍到尾（--talkshot --char= --boss=）→ /tmp/ts_编号.png
func _ready() -> void:
	await get_tree().create_timer(0.5).timeout
	var c := "youmu"
	var b := "eiki"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--char="): c = a.trim_prefix("--char=")
		if a.begins_with("--boss="): b = a.trim_prefix("--boss=")
	G.new_run(c)
	G.main.goto("talk", {"boss": b, "kind": "boss"})
	var s = G.main.screen
	await get_tree().create_timer(0.7).timeout
	for i in 6:
		get_viewport().get_texture().get_image().save_png("/tmp/ts_%s_%d.png" % [c, i])
		if G.main.screen != s or not s._buttons.is_empty():
			break
		s._text.visible_ratio = 1.0
		s._advance()
		await get_tree().create_timer(0.7).timeout
	get_tree().quit()
