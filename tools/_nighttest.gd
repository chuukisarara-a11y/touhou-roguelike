extends Node
## 开发用：长夜（无尽玩法）：结算入口、入夜帖、七种祝福、存档、死后结算（--nighttest）→ /tmp/night/*.png
var bad := 0

func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("NIGHTTEST 失败 ", s)

func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout

func snap(n: String) -> void:
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("/tmp/night/%s.png" % n)

func _ready() -> void:
	run.call_deferred()

## 号外：换上像样的数据，看排版
func paper(n: String, win: bool) -> void:
	G.run["stats"] = {"dmg": {"amulet": 5200.0, "bomb": 1800.0, "ally": 900.0, "ice": 2400.0}, "hits": 0 if win else 17, "graze": 1203, "time": 1312.0}
	G.run.battles = 21; G.run.kills = 388; G.run.money = 412 if win else 8
	G.run.relics = ["gohei", "tea", "peach"] if win else []
	Allies.take("aunn")
	if not win:
		G.run["fell"] = {"boss": "yuyuko", "name": Db.BOSSES.yuyuko.phases[1].name}
	G.main.goto("result", {"win": win, "true_end": win})
	await wait(1.2); await snap("paper_%s_btn" % n)
	Gazette.open(G.main.screen, win, win, "" if win else G.main.screen._by(""), G.main.screen._src_name)
	await wait(0.6); await snap("paper_" + n)
	for o in get_tree().get_nodes_in_group("overlay"):
		o.queue_free()
	G.run.erase("ally"); G.run.erase("fell")
	await wait(0.2)

func fresh(ch := "reimu") -> void:
	G.new_run(ch)
	while G.run.chapter < 4:
		G.next_chapter()
	G.run.shards = 3
	G.run.sh = [true, true, true]

func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/night")
	G.meta.wins = 1
	G.meta.ach["true_end"] = true
	G.meta["night"] = {}
	var N = load("res://scripts/screens/night.gd")
	fresh()
	ok(G.depth() == 3.0, "第一夜终章的深度不对")
	G.main.goto("result", {"win": true, "true_end": true})
	await wait(1.4); await snap("result_win")
	await paper("win", true)
	var wins: int = G.meta.wins
	G.main.next_night()
	await wait(1.4); await snap("pick")
	ok(G.main.screen_name == "night" and G.has_save(), "没有进入长夜，或者没存档")
	var cards: Array = G.main.screen._cards.duplicate(true)
	G.main.continue_run()
	await wait(1.2)
	ok(G.main.screen_name == "night" and str(G.main.screen._cards) == str(cards), "读档后入夜帖变了")
	G.main.screen._go(G.main.screen._cards[0])
	await wait(1.4); await snap("fork")
	ok(G.main.screen_name == "fork" and G.main.screen._next() == 1, "入夜后没有到第一章的岔路")
	ok(G.run.night == 2 and G.rule(cards[0][1]), "代价没有生效 " + str(cards[0]))
	G.main.screen._go("temple")
	await wait(1.0); await snap("card")
	await wait(1.6)
	if G.main.screen_name == "inter":
		G.main.goto("map")
	await wait(1.4); await snap("map")
	ok(G.run.chapter == 1 and G.run.way == "temple" and is_equal_approx(G.depth(), 3.62), "第二夜第一章的状态不对 %s %s %s" % [G.run.chapter, G.run.way, G.depth()])
	ok(G.meta.night.get("reimu", 0) == 21, "没有记下最好成绩 " + str(G.meta.night))
	ok(is_equal_approx(G.ease_ch("mob"), G.EASE_NIGHT.mob * 1.12), "第二夜的密度不对 %s" % G.ease_ch("mob"))
	Bag.open(G.main.screen); await wait(0.6); await snap("bag")
	for o in get_tree().get_nodes_in_group("overlay"):
		o.queue_free()
	G.main.goto("result", {"win": false})
	await wait(1.4); await snap("result_lose")
	ok(G.meta.wins == wins, "长夜里倒下不该改通关次数")
	ok(G.meta.hist[0].night == 21, "战绩没有记长夜")
	fresh("renko"); await paper("lose", false)
	fresh("mokou"); G.run["night"] = 3; await paper("night", false)
	for c in Db.CHARS:   # 哪个角色、赢没赢都写得出来
		fresh(c)
		for w in [true, false]:
			var g := Gazette.compose(w, w, "", func(k): return k)
			ok(g[0] != "" and not g[0].contains("%") and g[1].size() >= 2 and g[1].all(func(x): return not x.contains("%")), "号外写坏了 " + str(g))
	# 每种祝福
	for g in N.BOON:
		fresh("marisa")
		G.run.hearts = 1
		var b := {"slot": G.run.max_skills, "relic": G.run.relics.size(), "heart": G.run.max_hearts, "power": G.run.power, "loot": G.run.relics.size(), "arms": G.run.max_weapons, "money": G.run.money}
		N.begin(g, "c_dark")
		var a := {"slot": G.run.max_skills - 1, "relic": G.run.relics.size() - 3, "heart": G.run.max_hearts - 2, "power": G.run.power - 5, "loot": G.run.relics.size() - 2, "arms": G.run.max_weapons - 1, "money": G.run.money - 400}
		ok(a[g] == b[g], "祝福 %s 没有生效 %s → %s" % [g, b[g], a[g]])
		ok(G.run.hearts >= mini(3, G.run.max_hearts), "入夜没有回心 %d/%d" % [G.run.hearts, G.run.max_hearts])
		ok(g != "arms" or G.run.weapons.all(func(w): return w.lv >= 3), "攻符没有全部升满")
	# 一直走下去：代价不重复，发完了也不出错
	fresh("mokou")
	for i in 14:
		var cs: Array = N.deal()
		ok(cs.size() == 3 and cs[0][0] != cs[1][0], "入夜帖发得不对 " + str(cs))
		N.begin(cs[i % 3][0], cs[i % 3][1])
		G.next_chapter()
		ok(G.run.chapter == 1, "第 %d 夜没有回到第一章" % G.run.night)
		while G.run.chapter < 4:
			G.next_chapter()
	ok(G.run.max_hearts <= G.NIGHT_HEARTS, "长夜里心超过上限 %d" % G.run.max_hearts)
	ok(G.hit_cost() == G.run.night - 2 + 1, "十四夜之后被弹扣的心不对 %d" % G.hit_cost())
	var rs: Array = G.run.night_rules
	for r in rs:
		ok(rs.count(r) == 1, "代价重复：" + r)
	ok(rs.size() == N.CURSE.size(), "十四夜之后代价应该全在身上：%d" % rs.size())
	G.main.next_night(); await wait(1.4); await snap("late")
	load("res://scripts/screens/chars.gd").tab = 1
	G.main.goto("chars"); await wait(1.4)
	G.main.screen._sc.content.position.y = -120.0; await wait(0.3); await snap("menu")
	print("NIGHTTEST 完成，失败 %d 条" % bad)
	get_tree().quit()
