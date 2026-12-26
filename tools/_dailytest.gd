extends Node
## 开发用：每日异变（--dailytest）。检查 60 天的内容、每条规则是否生效、同一天地图是否相同，并截图选人页、地图、结算。
func ok(c: bool, m: String) -> void:
	if not c:
		print("DAILY 失败：", m)
func snap(n: String) -> void:
	get_viewport().get_texture().get_image().save_png("/tmp/daily_%s.png" % n)
func _ready() -> void:
	G.bot = true
	var keep: Dictionary = G.meta.duplicate(true)
	G.meta.wins = 1
	for c in Db.CHARS:
		G.meta.chars[c] = true
	var cnt := {}
	for i in 60:
		var info: Dictionary = G.daily_info(Time.get_date_string_from_unix_time(1798000000 + i * 86400))
		cnt[info.char] = cnt.get(info.char, 0) + 1
		for r in info.rules:
			cnt[r] = cnt.get(r, 0) + 1
		G.new_daily(info)
		var m1 := JSON.stringify(G.run.map)
		var h: int = G.run.max_hearts
		ok(h == Db.CHARS[info.char].hearts - (1 if G.rule("d_frail") else 0) + (1 if G.has("charm") else 0) or G.has("greed") or G.has("razor") or G.has("k_hourai"), "心 %d" % h)
		ok(not G.rule("d_epic") or G.run.skills.size() == 1, "史诗秘符")
		ok(not G.rule("d_relic") or G.run.relics.size() == 2, "宝具")
		ok(not G.rule("d_arms") or G.run.weapons.size() == 2, "攻符")
		G.next_chapter()
		var m2 := JSON.stringify(G.run.map)
		G.new_daily(info)
		ok(JSON.stringify(G.run.map) == m1, "第一章地图不同")
		G.next_chapter()
		ok(JSON.stringify(G.run.map) == m2, "第二章地图不同")
	print("DAILY 分布 ", cnt)
	load("res://scripts/screens/chars.gd").tab = 1
	G.main.goto("chars")
	await get_tree().create_timer(0.8).timeout
	snap("chars")
	G.main.start_daily()
	await get_tree().create_timer(3.5).timeout
	snap("map")
	Bag.open(G.main.screen)
	await get_tree().create_timer(0.6).timeout
	snap("bag")
	G.run["stats"] = {"dmg": {"amulet": 5.0}, "hits": 1, "graze": 2, "time": 100.0}
	for w in ["star", "moon"]: G.run.weapons.append({"id": w, "lv": 3, "cd": 0.0})
	for s in ["counter", "echo_dmg", "am_seal", "mn_tide", "reflect"]: if Db.SKILLS.has(s): G.add_skill(s)
	for i in 6: G.add_relic(G.roll_relic())
	G.main.goto("result", {"win": true, "true_end": false})
	await get_tree().create_timer(0.8).timeout
	snap("result")
	for te in Db.CHARS:   # 各角色的真结局
		G.run.char = te
		G.main.goto("result", {"win": true, "true_end": true})
		await get_tree().create_timer(0.7).timeout
		snap("end_" + te)
	G.main.goto("result", {"win": false})
	await get_tree().create_timer(0.7).timeout
	snap("lose")
	G.bot = false
	for x in [[false, false], [true, true], [true, false]]:   # 战绩
		G.main.goto("result", {"win": x[0], "true_end": x[1]})
		await get_tree().create_timer(0.5).timeout
	G.bot = true
	ok(G.meta.hist.size() >= 3 and G.meta.hist.size() <= 30, "战绩条数")
	load("res://scripts/screens/codex.gd").tab = 4
	G.main.goto("codex")
	await get_tree().create_timer(0.7).timeout
	snap("hist")
	G.meta = keep
	G.save_meta()
	print("DAILY 完成")
	get_tree().quit()
