extends Node
## 开发用：战评（--feattest）：每一种都摆出刚好够和刚好不够的样子，再看奖励页、图鉴、结算页
var bad := 0
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("FEATTEST 失败 ", s)
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func snap(n: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	RenderingServer.render_loop_enabled = true
	for i in 4:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/feat_%s.png" % n)
	RenderingServer.render_loop_enabled = false
func _ready() -> void:
	run.call_deferred()

func base(kind: String):
	G.new_run("reimu", 0, 0)
	G.run.pos = 0
	G.main.goto("battle", {"kind": kind, "boss": "aya"} if kind != "battle" else {"kind": kind})
	var b = G.main.screen
	await wait(2.4)
	b.state = "test"
	b.hits = 1; b.grazes = 0; b.bombs = 1; b.top_combo = 0; b.top_sweep = 0; b.kills = 0; b.caps = 0
	b.feat = {"fled": 1}
	G.battle_t = 60.0
	return b

func run() -> void:
	RenderingServer.render_loop_enabled = false
	G.dev_god = true
	G.meta["feats"] = {}
	var m = await base("battle")
	var e = await base("elite")
	ok(Feats.of(e).is_empty(), "什么都没做也有称号 %s" % [Feats.of(e)])
	var named: int = e.boss.phases.filter(func(p): return p.name != "").size()
	var set1 := {
		"allcap": func(b): b.caps = maxi(2, named), "butterfly": func(b): b.hits = 0; b.grazes = 120, "bare": func(b): b.hits = 0; b.bombs = 0,
		"thread": func(b): G.run.hearts = 1; G.run.shield = 0, "combo": func(b): b.top_combo = 100, "bell": func(b): b.feat["bell"] = 80,
		"duel": func(b): b.feat["duel"] = 1, "quick": func(_b): G.battle_t = 24.0, "sweep": func(b): b.top_sweep = 200, "daring": func(b): b.feat["high"] = 8.0,
		"tamer": func(b): b.feat["mech"] = 5, "fireworks": func(b): b.bombs = 3, "long": func(b): G.battle_t = 100.0; b.hits = 0, "graze": func(b): b.grazes = 250,
	}
	for k in set1:
		var b = await base("elite")
		if k == "allcap" and named < 2:
			b.boss.phases = [{"name": "甲"}, {"name": "乙"}]
		set1[k].call(b)
		ok(Feats.check(k, b), "%s 该给没给" % k)
	m = await base("battle")
	m.kills = 20
	ok(not Feats.check("none_left", m), "放跑了也算一个不漏")
	m.feat = {}
	ok(Feats.check("none_left", m), "一个不漏该给没给")
	ok(set1.size() + 1 == Feats.LIST.size(), "有没测到的")
	# 发钱
	var c0: int = G.run.money
	ok(Feats.award([]) == "" and G.run.money == c0, "没有称号也给钱")
	print(Feats.award(["butterfly", "combo"]))
	ok(G.run.money == c0 + 14 and G.meta.feats.butterfly == 1, "钱不对")
	G.main.goto("reward", {"kind": "battle", "no_hit": true, "earned": 14, "shard": false, "loot": "", "feats": ["butterfly", "combo"]})
	await wait(1.5)
	await snap("reward")
	G.meta.feats = {"butterfly": 3, "combo": 1, "quick": 7}
	G.main.goto("codex")
	await wait(0.8)
	await snap("codex_top")
	for sc in G.main.screen.get_children():
		if sc is UI.Scroll:
			sc.taps[0][1].call()
	await wait(0.2)
	await snap("codex")
	G.run["feats"] = {"butterfly": 3, "combo": 1, "quick": 7, "bare": 2, "long": 1}
	G.main.goto("result", {"win": false})
	await wait(1.0)
	await snap("result")
	print("FEATTEST 完成，失败 %d 条" % bad)
	get_tree().quit()
