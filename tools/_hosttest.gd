extends Node
## 开发用：神社的主人和宝箱（--hosttest）：十二位 × 六个角色放得下、拜托以后真的有变化、一局里不重复 → /tmp/host/*.png
var bad := 0
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("HOSTTEST 失败 ", s)
func snap(n: String) -> void:
	await get_tree().create_timer(0.7).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/host/%s.png" % n)
func _ready() -> void:
	run.call_deferred()

func state() -> String:
	var r: Dictionary = G.run
	return str([r.hearts, r.max_hearts, r.money, r.shield, r.bomb, r.power, r.relics, r.skills, r.weapons, r.dolls, r.max_skills, r.get("bet", false), r.get("engr", [])])

func setup(ch: String, id: String) -> void:
	G.new_run(ch)
	G.run.pos = 0
	G.run.money = 200
	G.run.hearts = 3
	G.run.bomb = 0.0
	G.add_skill("k_potato" if ch == "mokou" else Db.SKILLS.keys().filter(func(k): return Db.SKILLS[k].rar == 0 and not Db.SKILLS[k].has("chars") and not Db.SKILLS[k].has("fam"))[0])
	G.run["host"] = [Host.key(), id]

func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/host")
	var i := 0
	for id in Host.LIST:
		for ch in Db.CHARS:
			setup(ch, id)
			G.main.goto("rest")
			await get_tree().process_frame
			var low := 0.0
			for b in G.main.screen.get_children():
				if b is Button:
					low = maxf(low, b.position.y + b.size.y)
			ok(low <= 354.0, "%s %s 排到了 %.0f" % [id, ch, low])
			ok(Host.LIST[id].by.has(ch) or id == "", "%s 没有对 %s 说的话" % [id, ch])
			var s0 := state()
			var m0: int = G.run.money
			var lines := Host.ask(id)
			ok(state() != s0 and not lines.is_empty(), "%s 什么都没给" % id)
			if ch == "reimu":
				print("HOSTTEST %s：%s（花 %d 钱）" % [id, " / ".join(lines), Host.LIST[id].cost])
		setup(Db.CHARS.keys()[i % 6], id)
		G.main.goto("rest")
		await snap("a_" + id)
		if i % 3 == 0:
			G.main.screen._ask(id)
			await snap("b_" + id)
			G.main.goto("rest")
			await snap("c_" + id)
		i += 1
	G.new_run("reimu")
	var got := []
	for k in 8:
		G.run.pos = k
		got.append(Host.who())
		ok(Host.who() == got[-1], "同一座神社换了人")
	ok(got.size() == 8 and got.all(func(x): return got.count(x) == 1), "一局里重复了 %s" % [got])
	ok(G.meta.ach.get("host_all", false), "十二位都拜托过，没有给成就")
	# 宝箱：七种各开一遍，看给的东西对不对
	var load_sc: GDScript = load("res://scripts/screens/chest.gd")
	for id in load_sc.BOXES:
		for k in 6:
			G.new_run(Db.CHARS.keys()[k])
			G.run.pos = 0
			G.run.money = 100
			G.run.hearts = 3
			for r in ["charm", "yatagarasu", "chime"]:
				if Db.RELICS.has(r):
					G.add_relic(r)
			G.add_relic(G.roll_relic(0, 0))
			G.add_relic(G.roll_relic(1, 1))
			G.main.goto("chest")
			var sc = G.main.screen
			ok(sc.boxes.size() == 2 and sc.boxes[0] != sc.boxes[1], "箱子重复 %s" % [sc.boxes])
			var low := 0.0
			for b in sc.get_children():
				if b is Button:
					low = maxf(low, b.position.y + b.size.y)
			ok(low <= 354.0, "宝箱 %s 排到了 %.0f" % [sc.boxes, low])
			if k == 0:
				await snap("k_ask_" + id)
			ok(sc.can(id), "%s 打不开" % id)
			var s1 := state()
			var n1: int = G.run.relics.size()
			sc.take(id)
			if k == 0:
				await snap("k_" + id)
			if id in ["lock", "swap"]:
				sc._choices[0].call()
				if k == 0 and id == "swap":
					await snap("k_swap2")
			ok(state() != s1 or id == "dark", "%s 没有变化" % id)
			ok(G.run.relics.size() - n1 == {"lock": 1, "seal": 1, "bite": 2, "swap": 0}.get(id, G.run.relics.size() - n1), "%s 宝具数目不对 %d" % [id, G.run.relics.size() - n1])
			ok(G.run.relics.all(func(x): return x != ""), "空的宝具")
			await get_tree().process_frame
	ok(G.meta.ach.get("box_all", false), "箱子都开过，没有给成就")
	print("HOSTTEST 完成，失败 %d" % bad)
	get_tree().quit()
