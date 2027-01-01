extends Node
## 开发用：符卡工房（--forgetest [--part=code/ui/play/node]）→ /tmp/forge/*.png。code：符卡码来回转换、弹量估得准不准；ui：界面；play：试躲和结算
var bad := 0
var shots_on := DisplayServer.get_name() != "headless"
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("FORGETEST 失败 ", s)
func snap(n: String) -> void:
	if not shots_on:
		return
	RenderingServer.render_loop_enabled = true
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/forge/%s.png" % n)
	RenderingServer.render_loop_enabled = false
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func _ready() -> void:
	run.call_deferred()

func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/forge")
	RenderingServer.render_loop_enabled = false
	var part := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--part="):
			part = a.trim_prefix("--part=")
	for w in ["cirno", "yuyuko", "remilia"]:
		G.see(w)
	if part in ["", "code"]:
		code()
	if part in ["", "ui"]:
		await ui()
	if part in ["", "play"]:
		await play()
	if part in ["", "node"]:
		await node()
	print("FORGETEST 完成，失败 %d 条" % bad)
	get_tree().quit()

func code() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 5
	for i in 300:
		var c := Forge.random_card(r)
		ok(Forge.dense(c) <= Forge.MAX_DENSE and c.layers.size() >= 1, "随机的太满 %s" % c)
		var s := Forge.encode(c)
		ok(ResourceLoader.exists("res://assets/sprites/%s.png" % Forge.tex(c.who)), "没有立绘 " + c.who)
		ok(Forge.decode(s) == c, "来回转换不一样 " + s)
		ok(Forge.decode("前面有字" + s + "\n后面也有") == c, "带别的字就读不出来 " + s)
		ok(Forge.decode(s.replace(c.name, c.name + "啊")).is_empty(), "改过名字的码应该作废")
	for s in ["", "【夜行符卡】", "【夜行符卡】a#b#c#d", "【夜行符卡】a#reimu#99999999999999#x", "【夜行符卡】a#../x#0000000#0"]:
		ok(Forge.decode(s).is_empty(), "乱码应该读不出 " + s)
	ok(Forge.daily("2026-12-27") == Forge.daily("2026-12-27") and Forge.daily("2026-12-27") != Forge.daily("2026-12-28"), "每日符卡")
	print("FORGETEST 例子 ", Forge.encode(Forge.daily("2026-12-27")))
	for q in Forge.PICS:   # 小画：八行八列，写进符卡码再读出来要一样
		var pp: String = q[1].replace("|", "")
		ok(pp.length() == 64, "小画不是 8×8 " + q[0])
		var pc := {"name": "画", "who": "reimu", "layers": [[Forge.PIC, 0, 8, 2, 2, 2, 0]], "pic": pp}
		ok(Forge.decode(Forge.encode(pc)) == pc, "小画来回转换不一样 " + Forge.encode(pc))
	for i in 200:
		var pr := ""
		for j in 64:
			pr += "." if r.randf() < 0.1 * (i % 11) else str(r.randi() % 8)
		ok(Forge.unpack(Forge.pack(pr)) == (pr if pr.count(".") < 64 else ""), "乱画的转换不一样 " + pr)
	ok(Forge.unpack("zz") == "" and Forge.unpack("9") == "" and Forge.unpack("") == "", "坏的小画应该读不出")
	print("FORGETEST 小画例子 ", Forge.encode({"name": "画", "who": "reimu", "layers": [[Forge.PIC, 0, 8, 2, 2, 2, 0]], "pic": Forge.PICS[1][1].replace("|", "")}))
	# 弹量估算和实际每秒出弹
	for e in Forge.EM.size():
		var out := []
		for lv in [1, 3]:
			var c := {"name": "x", "who": "reimu", "layers": [[e, 0, 0, lv, 2, lv, 0]]}
			var b := Fake.new()
			var st := {}
			for i in 600:
				Forge.step(c, st, i / 60.0, 1.0 / 60.0, b, Vector2(100, 70))
			out.append("估 %d 实 %.0f/秒" % [Forge.dense(c), b.bullets.n / 10.0])
		print("FORGETEST %s %s" % [Forge.EM[e], out])

func ui() -> void:
	G.main.goto("forge"); await wait(3.0); await snap("ui")
	var s = G.main.screen
	for e in Forge.EM.size():
		s.card = {"name": Forge.EM[e], "who": "cirno", "layers": [[e, e % 7, 8 if e % 3 == 0 else e % 8, 2, 2, 2, 0]]}
		s.layer = 0; s._show(); await wait(4.0); await snap("em%d" % e)
	for m in range(1, Forge.MV.size()):
		s.card = {"name": Forge.MV[m], "who": "yuyuko", "layers": [[0, 2, m % 8, 2, 2, 1, m]]}
		s._show(); await wait(3.5); await snap("mv%d" % m)
	s.card = {"name": "画", "who": "cirno", "layers": [[Forge.PIC, 0, 8, 3, 2, 1, 0], [0, 2, 1, 1, 2, 1, 0]], "pic": Forge.PICS[1][1].replace("|", "")}
	s._show(); await wait(4.0); await snap("pic")
	s._paint(); await wait(0.5)
	var pad = get_tree().get_nodes_in_group("overlay")[-1].panel.get_children().filter(func(q): return q.has_method("dab"))[0]
	pad.ink = "0"
	for d in 8:
		pad.dab(Vector2(d * 18.0 + 5.0, d * 18.0 + 5.0))
	await wait(0.1); await snap("paint")
	get_tree().get_nodes_in_group("overlay")[-1].back(); await wait(0.1)
	ok(s.card.pic[9] == "0", "画的没存上")
	s._dice(); ok(s.card.get("pic", "x")[9] == "0", "随便来把画弄丢了")
	s.card = {"name": "x", "who": "reimu", "layers": [[0, 2, 3, 2, 2, 2, 0]]}; s.layer = 0; s._show()
	s.change(0, -1); ok(s.card.layers[0][0] == Forge.EM.size() - 1, "往回翻")
	s._tab(1); ok(s.card.layers.size() == 2 and s.layer == 1, "加一层")
	s._save(); s._save(); ok(G.meta.forge.size() == 1, "存一张")
	s._share(); await wait(0.6); await snap("share")
	for o in get_tree().get_nodes_in_group("overlay"): o.close()
	s._dice(); s._save(); s._mine(); await wait(0.8); await snap("mine")
	for o in get_tree().get_nodes_in_group("overlay"): o.close()
	s._rename(); await wait(0.6); await snap("name")
	G.main.goto("chars", {"tab": 1}); await wait(1.0)
	G.main.screen.get_children().filter(func(c): return c is UI.Scroll)[0].content.position.y = -420.0
	await wait(0.2); await snap("menu")

func play() -> void:
	var c := Forge.daily("2026-12-27")
	G.meta.settings["slowmo"] = false
	G.main.start_forge(c, "youmu", "daily")
	await wait(6.0); await snap("play1"); await wait(6.0); await snap("play2")
	var b = G.main.screen
	ok(b.trial is ForgeTrial and b.boss != null, "没有进试躲")
	b.player_hit(); await wait(16.0); await snap("result")
	ok(G.main.screen_name == "forge", "没有回到工房 " + G.main.screen_name)
	ok(int(G.meta.forge_day.best) >= 1 and int(G.meta.forge_day.days) == 1, "今天的成绩 %s" % G.meta.get("forge_day"))
	ok(G.practice.is_empty(), "练习状态没清")

## 地图上的试炼：考的是自己存的符卡
func node() -> void:
	G.practice = {}
	G.dev_god = true
	G.new_run("reimu")
	var c := Forge.random_card(RandomNumberGenerator.new(), "cirno")
	c.name = "一二三四五六七八九十一二三四五六七八"
	var th := {"name": "太稀的", "who": "cirno", "layers": [[0, 0, 0, 0, 0, 0, 0]]}
	var own := {"name": "自己的", "who": "reimu", "layers": [[0, 0, 0, 4, 2, 3, 0]]}
	var good := {"name": "好的", "who": "cirno", "layers": [[0, 0, 0, 4, 2, 3, 0]]}
	print("FORGETEST 弹量 太稀 %d 自己 %d 好的 %d" % [Forge.dense(th), Forge.dense(own), Forge.dense(good)])
	G.meta["forge"] = [{"code": Forge.encode(th), "best": -1}, {"code": Forge.encode(own), "best": -1}]
	ok(Forge.for_node(G.rng).is_empty(), "太稀的、自己放的也被选上了")
	G.meta.forge.append({"code": Forge.encode(good), "best": -1})
	ok(Forge.for_node(G.rng).get("name", "") == "好的", "好的没被选上")
	G.main.goto("trial", {"forge": c})
	await wait(0.8); await snap("node_ask")
	G.main.screen._choices[1].call()
	await wait(8.0); await snap("node_play")
	ok(G.main.screen.trial.hard and G.main.screen.trial is ForgeTrial, "加难没生效")
	await wait(20.0); await snap("node_result")
	ok(G.main.screen_name == "trial", "没有回到试炼结算 " + G.main.screen_name)
	ok(int(G.run.get("trials", 0)) == 1, "没记次数")
	G.main.screen._choices[-1].call()
	await wait(0.8)
	ok(G.main.screen_name == "reward", "没有抽奖励")

class Fake:
	var bullets := Cnt.new()
	var player := {"position": Vector2(100, 290)}
	var field_h := 356.0
class Cnt:
	var n := 0
	func add(_p, _v, _s := 0, _c := 0, _t := ""):
		n += 1
		return null
