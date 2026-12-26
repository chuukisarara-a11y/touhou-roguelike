extends Node
## 开发用：精英的妖气（--auratest [--only=tide]）：地图、六种妖气各一张战斗截图、奖励 → /tmp/aura/*.png
var bad := 0
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("AURATEST 失败 ", s)
func snap(n: String) -> void:
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/aura/%s.png" % n)
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func _ready() -> void:
	run.call_deferred()

func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/aura")
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.trim_prefix("--only=")
	# 地图：没通关过不出现，通关过才有
	var wins: int = G.meta.wins
	var dev = G.meta.dev
	G.meta.dev = false
	G.meta.wins = 0
	G.new_run("reimu")
	ok(not G.run.map.any(func(n): return n.has("au")), "没通关就有妖气")
	G.meta.wins = 1
	var total := 0
	var got := 0
	for i in 60:
		G.new_run("reimu")
		for n in G.run.map:
			ok(not n.has("au") or n.type == "elite", "不是精英也有妖气")
			if n.type == "elite":
				total += 1
				got += 1 if n.has("au") else 0
	ok(got > total * 0.25 and got < total * 0.55, "妖气比例 %d/%d" % [got, total])
	G.next_chapter()
	var ks := Aura.LIST.keys()
	var k := 0
	for n in G.run.map:
		if n.type == "elite":
			n["au"] = ks[k % ks.size()]
			k += 1
	G.main.goto("map")
	await wait(3.2)
	await snap("map")
	G.main.screen._shard_info()
	await wait(0.5)
	await snap("info")
	G.dev_god = true
	for id in ks:
		if only != "" and id != only:
			continue
		var idx := -1
		for i in G.run.map.size():
			if G.run.map[i].type == "elite":
				idx = i
		G.run.map[idx]["au"] = id
		G.run.pos = idx
		G.main.goto("battle", {"kind": "elite", "boss": G.chap(2).elites[ks.find(id) % G.chap(2).elites.size()]})
		var b = G.main.screen
		ok(b.aura.id == id, "战斗里没有妖气 " + id)
		await wait(2.0)
		await snap(id + "_0")
		await wait(6.5)
		await snap(id + "_1")
		var before: Dictionary = {"money": G.run.money, "mh": G.run.max_hearts, "p": G.run.power, "r": G.run.relics.size(), "h": G.run.hearts, "lv": G.run.weapons.reduce(func(a, w): return a + w.lv, 0)}
		G.run.hearts = 1
		G.main.battle_done({"kind": "elite", "no_hit": false, "earned": 0})
		await wait(0.8)
		await snap(id + "_2")
		match id:
			"gale": ok(G.run.weapons.reduce(func(a, w): return a + w.lv, 0) > before.lv or G.run.money > before.money, "疾的奖励")
			"stone": ok(G.run.money >= before.money + 70, "坚的奖励")
			"wind": ok(G.run.hearts >= 3, "风的奖励")
			"tide": ok(G.run.max_hearts == before.mh + 1, "潮的奖励")
			"shade": ok(G.run.relics.size() >= before.r + 2, "影的奖励")
			"ember": ok(G.run.power == before.p + 1, "残的奖励")
	G.meta.wins = wins
	G.meta.dev = dev
	print("AURATEST 完成，%d 处失败" % bad)
	get_tree().quit()
