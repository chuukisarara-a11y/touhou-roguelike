extends Node
## 开发用：自选规则的界面截图（/tmp/rules_*.png），并检查互斥、挑战值、每条规则开局的效果（--ruletest）
var bad := 0
func ok(c: bool, m: String) -> void:
	if not c:
		bad += 1
		print("RULETEST 失败 ", m)
func snap(n: String) -> void:
	await get_tree().create_timer(1.5).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/rules_%s.png" % n)
func _ready() -> void:
	await get_tree().create_timer(0.6).timeout
	G.meta.wins = 1
	for c in Db.CHARS:
		G.meta.chars[c] = true
	G.meta.asc["reimu"] = 4
	G.meta.erase("custom")
	for r in Db.RULE_PT:
		ok(Db.rule_def(r).size() == 2, "没有说明 " + r)
	for r in Db.DAILY_GOOD.keys() + Db.DAILY_BAD.keys() + Db.RULES_MORE.keys():
		ok(Db.RULE_PT.has(r), "没有挑战值 " + r)
	load("res://scripts/screens/chars.gd").tab = 1
	G.main.goto("chars")
	await snap("menu")
	G.main.goto("rules")
	var s = G.main.screen
	for r in ["d_arms", "c_hp", "c_dark", "d_fast", "c_glass"]:
		s._toggle(r)
	ok(not s._pick.rules.has("c_hp") and s._pick.rules.size() == 4 and G.rule_value(s._pick.rules, 4) == 9, "互斥和挑战值 " + str(s._pick))
	await snap("list")
	s._sc.content.position.y = -(s._sc.content_h - s._sc.size.y)
	await snap("list2")
	for r in Db.RULE_PT:   # 逐条开局
		for c in Db.CHARS:
			G.main.start_run(c, 0, {"custom": true, "date": "", "char": c, "asc": 0, "kit": 0, "rules": [r]})
			ok(G.rule(r) and G.is_custom(), "开局 " + r)
			var base: int = Db.CHARS[c].hearts
			match r:
				"c_hp": ok(G.run.max_hearts == base + 2, r)
				"c_glass": ok(G.run.max_hearts == 1 and G.dmg_mult() >= 1.79 * minf(1.0, G.cdef().dmg), r)   # 妖梦的基础伤害是 0.95
				"c_skill": ok(G.run.skills.size() == 3, r + str(G.run.skills))
				"c_loot": ok(G.run.relics.size() == 1, r)
				"c_shard": ok(G.run.shards == 3 and not G.give_shard(1), r)
				"c_duo": ok(G.run.max_weapons == 2, r)
				"c_sky": ok(G.run.map.all(func(n): return n.type != "battle" or n.get("wx", "") != ""), r)
		await get_tree().process_frame
	G.main.start_run("reimu", 0, {"custom": true, "date": "", "char": "reimu", "asc": 0, "kit": 0, "rules": ["c_dark", "c_elite", "c_double", "d_fast", "d_rate"]})
	await snap("map")
	G.save_run("map", {})
	var keep := str(G.run.daily)
	G.run = {}
	ok(G.load_run() and G.is_custom() and str(G.run.daily) == keep, "读档 " + str(G.run.get("daily")))
	G.main.goto("battle", {"kind": "battle"})
	await get_tree().create_timer(5.0).timeout
	await snap("dark")
	var h0: int = G.run.hearts
	G.main.screen.player.invuln = 0.0
	G.main.screen._apply_hit()
	ok(G.run.hearts == h0 - 2, "被弹扣 2 颗")
	var asc0: int = G.meta.asc["reimu"]
	var wins: int = G.meta.wins
	G.main.goto("result", {"win": true, "true_end": false})
	ok(G.meta.asc["reimu"] == asc0 and G.meta.wins == wins and G.meta.custom.best.reimu == 11 and G.meta.ach.has("rule8"), "通关记录 " + str(G.meta.custom))
	await snap("result")
	print("RULETEST 完成，失败 %d 条" % bad)
	get_tree().quit()
