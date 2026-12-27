extends Node
## 开发用：难题（--riddletest）：规则都有定义、开放顺序、接题、通关记录、规则真的生效，截图 /tmp/riddle/
var bad := 0
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("RIDDLETEST 失败 ", s)
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/riddle/%s.png" % n)
func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/riddle")
	run.call_deferred()
func run() -> void:
	G.dev_god = true
	G.meta.wins = 1
	G.meta.runs = 9
	G.meta.dev = false
	G.meta["riddle"] = {}
	for c in Db.CHARS:
		G.meta.chars[c] = true
	await wait(0.4)
	for r in Riddles.LIST:
		for x in r[4]:
			ok(not Db.rule_def(x).is_empty(), "没有这条规则 " + x)
			for p in Db.RULE_NOT:
				ok(r[4].filter(func(q): return p.has(q)).size() < 2, r[0] + " 规则互相矛盾")
	ok(Riddles.open("two") and not Riddles.open("bowl") and not Riddles.open("branch"), "一开始只开八道")
	G.main.goto("riddle")
	await wait(0.6)
	await snap("list0")
	for r in Riddles.LIST:
		G.main.goto("riddle")
		await wait(0.3)
		G.main.screen._ask(r[0])
		await wait(0.4)
		var ov = get_tree().get_nodes_in_group("overlay")[-1]
		ok(ov.y <= ov.panel.size.y + 2.0 and ov.panel.position.y >= 0.0, "%s 的说明放不下 %d / %d" % [r[0], ov.y, ov.panel.size.y])
		await snap("ask_" + r[0])
		Riddles.start(r[0], "renko" if r[0] == "two" else "marisa", 0)
		await wait(0.3)
		ok(G.main.screen_name == "map" and r[4].all(func(x): return G.rule(x)) and G.asc() == r[5], r[0] + " 没有按题目开局")
		if r[4].has("r_nobomb"):
			G.main.goto("battle", {"kind": "battle"})
			await wait(1.0)
			G.main.screen.add_bomb(1.0)
			ok(G.run.bomb == 0.0, "符卡没有收走")
		if r[4].has("r_noheal"):
			G.run.hearts = 1
			G.heal(2)
			ok(G.run.hearts == 1, "还能回心")
			G.main.goto("rest")
			await wait(0.6)
			await snap("rest")
		if r[4].has("r_solo"):
			ok(G.run.max_weapons == 1, "攻符栏位")
		G.run["stats"] = {"hits": 1, "time": 60.0}
		G.main.goto("result", {"win": false})
		await wait(0.3)
		ok(Riddles.done(r[0]).is_empty(), "输了也记")
		G.main.goto("result", {"win": true})
		await wait(0.4)
		ok(Riddles.done(r[0]).size() == 1, "赢了没有记")
		await snap("win_" + r[0])
	ok(Riddles.total() == Riddles.LIST.size() and G.meta.ach.has("riddle5") and G.meta.ach.has("riddle8"), "成就")
	G.main.goto("riddle")
	await wait(0.5)
	await snap("list1")
	G.main.screen._sc.scroll_by(-900.0)
	await wait(0.3)
	await snap("list2")
	print("RIDDLETEST 完成，失败 %d 条" % bad)
	get_tree().quit()
