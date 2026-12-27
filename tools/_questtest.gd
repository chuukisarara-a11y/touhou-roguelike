extends Node
## 开发用：委托（--questtest）。截图 → /tmp/qt_*.png，并检查每一份的计数、领取、过期
var bad := 0
func ok(c: bool, m: String) -> void:
	if not c:
		bad += 1
		print("FAIL ", m)
func snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/qt_%s.png" % n)
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func _ready() -> void:
	G.dev_god = true
	await wait(0.6)
	for ch in Db.CHARS:   # 每章都有两份，不重复，委托人不会是这一章的对手
		for k in 20:
			G.new_run(ch)
			var all := []
			for c in 3:
				ok(G.run.quest_offer.size() == 2, "%s 第 %d 章委托 %s" % [ch, c + 1, G.run.quest_offer])
				for id in G.run.quest_offer:
					ok(not all.has(id), "委托重复 " + id)
					ok(G.chap(c + 1).boss != id and not G.chap(c + 1).elites.has(id), "委托人是对手 " + id)
					all.append(id)
				G.next_chapter()
			ok(G.run.quest_offer.is_empty(), "终章不该有委托")
	for id in Db.QUESTS:   # 每一份：接下、凑够、领取
		G.new_run("reimu")
		Quest.accept(id)
		var t: String = Db.QUESTS[id].type
		var nd: int = G.run.quest.need
		var fake := {"hits": 0, "grazes": 0, "kills": 0, "kind": "boss", "bombs": 0, "caps": 0, "top_combo": 0, "top_sweep": 0, "raid": {"id": "lamp", "good": true}, "ground": {"used": 9}, "cards": {"used": 9}, "ally": true}
		match t:
			"hold": G.run.money = nd; Quest.check()
			"lv": G.run.weapons[0].lv += nd; Quest.check()
			"nodes", "fair": Quest.add(t, nd)
			_:
				fake.merge({"grazes": nd, "kills": nd, "bombs": 0 if t == "nobomb" else nd, "caps": nd, "top_combo": nd, "top_sweep": nd, "kind": "battle" if t in ["fast", "wx"] else "boss"}, true)
				G.battle_t = 30.0
				G.weather = "taifuu"
				for i in (nd if t in ["nohit", "fast", "wx", "ally"] else 1):
					Quest.on_battle(fake)
				G.weather = ""
		ok(G.run.quest.st == "done", "%s 没有完成 %s" % [id, G.run.quest])
		ok(not Quest.claim().is_empty() and not G.run.has("quest"), id + " 没有谢礼")
	G.new_run("reimu")   # 过期、失败
	Quest.accept("reisen")
	Quest.on_battle({"hits": 4, "grazes": 0, "kills": 0, "kind": "battle", "bombs": 0, "caps": 0, "top_combo": 0, "top_sweep": 0, "raid": {"id": "", "good": false}, "ground": {"used": 0}, "cards": {"used": 0}, "ally": null})
	ok(G.run.quest.st == "fail", "被弹超过上限应该失败")
	G.next_chapter()
	ok(not G.run.has("quest") and G.run.quest_offer.size() == 2, "下一章应该换新委托")
	print("QUESTTEST 失败 %d 条" % bad)
	var hs := []   # 两份一起放得下最矮的屏幕（356）
	G.new_run("reimu")
	for id in Db.QUESTS:
		hs.append(Quest._who_h(Db.QUESTS[id].ask) + UI.text_h(Quest._info(id, Quest.need(id)), G.FIELD_W - 24.0, 10) + 40.0)
	hs.sort()
	print("最高的两份合计 ", hs[-1] + hs[-2] + 30.0)
	await wait(4.0)
	# 截图
	G.rng.seed = 12
	G.new_run("reimu")
	G.main.goto("map"); await wait(0.9); await snap("map")
	Quest.open(G.main.screen, func(): pass); await wait(0.6); await snap("offer")
	get_tree().get_first_node_in_group("overlay").close()
	Quest.accept("sanae"); G.run.quest.n = 1
	G.main.goto("map"); await wait(0.9); Quest.open(G.main.screen, func(): pass); await wait(0.6); await snap("on")
	G.main.goto("battle", {"kind": "battle"}); await wait(1.0); G.main.screen.pause(); await wait(0.5); await snap("pause")
	get_tree().paused = false
	G.run.quest.n = 2; G.run.quest.st = "done"
	G.main.goto("map"); await wait(1.0); await snap("claim")
	G.run["fell"] = {"boss": "wakasagi", "name": Db.BOSSES.wakasagi.phases[1].name}
	G.run["stats"] = {"dmg": {"amulet": 10.0}, "hits": 5, "graze": 3, "time": 100.0}
	G.main.goto("result", {"win": false}); await wait(1.0); await snap("lose")
	get_tree().quit()
