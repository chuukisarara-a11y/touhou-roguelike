extends Node
## 幕间对话：--intertest。逐段走完，检查每句放得下，截第一句和最后一句 → /tmp/in_*.png

func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout

func snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/in_%s.png" % n)

func _ready() -> void:
	await wait(0.4)
	var bad := 0
	for c in Db.INTER:
		G.new_run(c)
		for ch in Db.INTER[c]:
			var d: Dictionary = Db.INTER[c][ch]
			if not ResourceLoader.exists("res://assets/sprites/p_%s.png" % d.who):
				bad += 1
				print("INTERTEST 失败 没有立绘 ", d.who)
			for l in d.lines:
				if UI.text_h(l[1], G.FIELD_W - 20.0) > 62.0:
					bad += 1
					print("INTERTEST 失败 太长 ", l[1])
			G.run.chapter = ch % 10
			G.main.goto("inter", {"ch": ch})
			await wait(0.8)
			await snap("%s%d" % [c, ch])
			for i in d.lines.size():
				G.main.screen._text.visible_ratio = 1.0
				G.main.screen._advance()
			await wait(0.1)
			if G.main.screen_name != "map":
				bad += 1
				print("INTERTEST 失败 没有回到地图 ", c, ch, " ", G.main.screen_name)
	load("res://scripts/screens/chars.gd").tab = 1
	G.main.goto("chars", {"inter": true})
	await wait(1.6)
	await snap("list")
	print("INTERTEST 失败 %d 条" % bad)
	get_tree().quit()
