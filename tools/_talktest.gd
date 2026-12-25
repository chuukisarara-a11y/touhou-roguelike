extends Node
## 开发用：某个 Boss 和每个角色的对话截图，并逐句检查放不放得下（--talktest --boss=eirin）→ /tmp/tk_*.png
func _ready() -> void:
	var boss := "eirin"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--boss="):
			boss = a.trim_prefix("--boss=")
	await get_tree().create_timer(0.6).timeout
	for ch in Db.CHARS:
		G.new_run(ch)
		G.run["alt_boss"] = true
		var c := 0
		for n in [1, 2, 3, 4]:
			if G.chap(n).boss == boss or G.chap(n).elites.has(boss):
				c = n
		if c == 0:
			continue
		G.run.chapter = c
		G.main.goto("talk", {"boss": boss, "kind": "boss"})
		await get_tree().create_timer(1.6).timeout
		get_viewport().get_texture().get_image().save_png("/tmp/tk_%s.png" % ch)
		var d: Dictionary = Db.TALKS_BY.get(ch, {}).get(boss, Db.TALKS.get(boss, {}))
		for l in d.lines:
			if UI.text_h(l[1], G.FIELD_W - 28.0) > 62.0:
				print("TALKTEST 太长：", ch, " ", l[1])
	print("TALKTEST 完成")
	get_tree().quit()
