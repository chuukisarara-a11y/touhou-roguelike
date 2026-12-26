extends Node
## 开发用：有后续的事件（--followtest）→ /tmp/follow/*.png。每个选项走一遍，查文字和按钮有没有超出屏幕；再查「种下 → 下一章才出现 → 只出现一次」
var bad := 0
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("FOLLOWTEST 失败 ", s)

func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout

func snap(n: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/follow/%s.png" % n)

func _ready() -> void:
	run.call_deferred()

func low() -> float:
	var y := 0.0
	for c in G.main.screen.get_children():
		if c is Button:
			y = maxf(y, c.position.y + c.size.y)
	return y

func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/follow")
	await wait(0.5)
	logic()
	var chars := Db.CHARS.keys()
	var all: Array = Follow.START + Follow.NEXT
	for i in all.size():
		var e: Dictionary = all[i]
		ok(ResourceLoader.exists("res://assets/sprites/%s.png" % e.art), "没有插图 " + e.art)
		for who in chars:
			if who == e.get("npc", ""):
				continue
			G.new_run(who)
			G.run.chapter = 2
			ok(Follow.talk_of(e).all(func(l): return l[1] != ""), "%s 台词空了" % e.title)
		for c in e.choices.size():
			G.new_run(chars[(i + c) % chars.size()])
			G.run.chapter = 2
			G.run.money = 200
			G.main.goto("event", {"id": e.title})
			await wait(0.35)
			var s = G.main.screen
			ok(s.ev.title == e.title, "打开的不是 " + e.title)
			if c == 0:
				for ln in s._talk:   # 每句话都要放得下
					UI.put(s._line, ln[1] if ln[0] == "旁白" else "%s：「%s」" % [ln[0], ln[1]])
					UI.fit(s._line, 60.0)
					ok(UI.text_h(s._line.text, s._line.size.x, s._line.get_theme_font_size("font_size")) <= 62.0, "%s 这句太长：%s" % [e.title, ln[1]])
			while s._next_btn != null:
				s._next_line()
			await wait(0.2)
			ok(low() <= G.field_h(), "%s 按钮超出屏幕 %.0f" % [e.title, low()])
			if c == 0: await snap("%02d_a" % i)
			s._choose(e.choices[c])
			await wait(0.3)
			ok(low() <= G.field_h(), "%s 结果超出屏幕 %.0f" % [e.title, low()])
			if c == 0: await snap("%02d_b" % i)
			for op in e.choices[c].ops:
				if op[0] == "later":
					ok(G.run.follow.has(op[1].get_slice(":", 0)), "没记下 " + op[1])
	print("FOLLOWTEST 完成，失败 %d 条" % bad)
	get_tree().quit()

func logic() -> void:
	var keys := []
	for e in Follow.START + Follow.NEXT:
		for c in e.choices:
			for op in c.ops + c.get("alt", []):
				if op[0] == "later":
					keys.append(op[1])
	for e in Follow.NEXT:
		ok(keys.has(e.after), "没有选项通向 " + e.title)
	for k in keys:
		ok(Follow.NEXT.any(func(e): return e.after == k), "没有后续 " + k)
	G.new_run("reimu")
	G.bot = true
	Follow.plant("sake:one")
	ok(Follow.due().is_empty(), "同一章就出现了")
	ok(not Follow.starts().any(func(e): return e.line == "sake"), "同一条线又开始了一次")
	G.run.chapter = 2
	ok(Follow.due().size() == 1, "下一章没出现")
	var n := 0
	while n < 60 and not Follow.due().is_empty():
		Follow.pick()
		n += 1
	ok(n < 60 and Follow.due().is_empty() and G.run.follow.has("sake"), "没有只出现一次")
	Follow.plant("sake:two")
	ok(Follow.due().is_empty(), "第三段提前出现了")
	G.run.chapter = 3
	ok(Follow.due().size() == 1, "第三段没出现")
	G.run["way"] = "moon"
	ok(Follow.starts().is_empty(), "月都还会遇到开头")
	# 一局大概能遇到几次：每章 3 个「？」
	var got := [0, 0]
	for r in 400:
		G.new_run("marisa")
		for ch in range(1, 5):
			G.run.chapter = ch
			for k in 3:
				var e := Follow.pick()
				if e.is_empty():
					continue
				got[0 if e.has("line") else 1] += 1
				var c: Dictionary = e.choices[G.rng.randi_range(0, e.choices.size() - 1)]
				for op in c.ops:
					if op[0] == "later" and ch <= int(c.get("max_ch", 9)):
						Follow.plant(op[1])
	print("FOLLOWTEST 每局平均：开头 %.2f 后续 %.2f（每章 3 个事件）" % [got[0] / 400.0, got[1] / 400.0])
	G.bot = false
