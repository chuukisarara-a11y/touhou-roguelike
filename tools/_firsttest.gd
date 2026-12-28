extends Node
## 开发用：全新存档第一次打开会看到什么（--firsttest）→ /tmp/first/*.png。教学提示照常弹
var n := 0
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func snap(t: String) -> void:
	RenderingServer.render_loop_enabled = true
	for i in 4:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/first/%02d_%s.png" % [n, t])
	n += 1
	RenderingServer.render_loop_enabled = false
func _ready() -> void:
	run.call_deferred()
func close() -> void:
	for o in get_tree().get_nodes_in_group("overlay"):
		o.close()
	await wait(0.5)

func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/first")
	RenderingServer.render_loop_enabled = false
	for k in G.meta.keys():
		if k != "settings":
			G.meta.erase(k)
	G.meta.settings["left"] = false
	G.meta.merge({"seen": {"reimu": true}, "chars": {"reimu": true}, "dev_char": "reimu", "asc": {}, "ach": {}, "codex": {}, "spells": {}, "kills": 0, "caps": 0, "tut": false, "tips": {}, "dev": false, "runs": 0, "wins": 0})
	G.fresh_rules = true   # 从头就按第一次玩来算，截图才是新人真正看到的
	G.meta["runs"] = 1
	G.main.goto("title")
	await wait(1.0)
	await snap("title")
	G.main.goto("chars")
	await wait(1.0)
	await snap("chars")
	await close()
	await snap("chars2")
	G.new_run("reimu", 0, 0)
	G.main.goto("map")
	for i in 3:
		await wait(1.5)
		await snap("map")
		await close()
	G.dev_god = true
	G.main.goto("battle", {"kind": "battle"})
	for i in 6:
		await wait(4.0)
		await snap("battle")
	G.main.goto("reward", {"kind": "battle", "no_hit": true, "earned": 14, "shard": false, "loot": "", "feats": []})
	for i in 2:
		await wait(1.0)
		await snap("reward")
		await close()
	G.dev_god = false   # 花样一局一局开放：第 1～5 局各关着什么，开局的说明放不放得下
	G.fresh_rules = true
	var want := {1: 10, 2: 6, 3: 2, 4: 0, 5: 0}
	G.meta.runs = 0
	for i in 5:
		G.main.start_run("reimu")
		var closed := G.LATER.keys().filter(func(k): return G.off(k))
		print("FIRST 第 %d 局还关着 %s" % [G.meta.runs, closed])
		if closed.size() != want[int(G.meta.runs)] or closed.has("quest") != G.run.get("quest_offer", []).is_empty():
			print("TEST 失败 第 %d 局开放的东西不对" % G.meta.runs)
		for k in 400:
			var rr := G.roll_relic()
			if G.NEED_SYS.has(rr) and closed.has(G.NEED_SYS[rr]):
				print("TEST 失败 还没开放就出现了 ", rr)
		for c in G.card_pool():
			if c.kind == "skill" and closed.has(G.NEED_SYS.get(c.id, "")):
				print("TEST 失败 还没开放就出现了 ", c.id)
		await wait(2.0)
		await snap("run%d" % G.meta.runs)
		await close()
	G.meta.wins = 1
	G.meta.runs = 1
	print("FIRST 通关过就全开：", G.LATER.keys().filter(func(k): return G.off(k)))
	G.fresh_rules = false
	G.main.goto("title")
	await wait(1.0)
	await snap("title2")
	print("FIRSTTEST 完成")
	get_tree().quit()
