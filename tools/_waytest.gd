extends Node
## 开发用：第二、三章的岔路（--waytest）：每条路都走一遍，检查地图、对手、事件、结局，并截图到 /tmp/way_*.png
var bad := 0

func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("WAYTEST 失败 ", s)

func snap(n: String, w := 1.5) -> void:
	await get_tree().create_timer(w).timeout
	RenderingServer.render_loop_enabled = true
	for i in 4:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/way_%s.png" % n)
	RenderingServer.render_loop_enabled = false   # 等的时候不画，快很多

func _ready() -> void:
	RenderingServer.render_loop_enabled = false
	await get_tree().create_timer(0.4).timeout
	G.meta.wins = maxi(1, G.meta.wins)
	var part := ""   # --only=temple / under / moon / back：只测一章，可以同时开几个
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			part = a.trim_prefix("--only=")
	if part in ["", "moon"]:
		await moon()
	if part in ["", "temple"]:
		await temple()
	if part in ["", "under"]:
		await under()
	if part in ["", "back"]:
		await back()
	print("WAYTEST 完成，失败 %d 条" % bad)
	get_tree().quit()

## 第三章：竹林和月都
func moon() -> void:
	for c in Db.CHARS:
		for way in ["", "moon", "beast"]:
			G.new_run(c)
			G.next_chapter()
			G.run.pos = G.run.map.size() - 1
			G.main.node_done()
			ok(G.main.screen_name == "fork", c + " 打完第二章到岔路口")
			if c == "reimu" and way == "":
				await snap("fork")
			G.main.screen._go(way)
			ok(G.run.chapter == 3 and G.run.way == way, "%s 走上「%s」" % [c, way])
			var d := G.chap(3)
			ok(d.bg == {"": "bamboo", "moon": "moon", "beast": "beast"}[way], "背景 " + d.bg)
			var met := {}
			for i in 40:
				G.roll_alt()
				met[G.chap(3).boss] = true
			ok(met.has("sagume") == (way == "moon") and met.has("junko") == (way == "moon"), "%s 的 Boss %s" % [way, met])
			ok(met.has("yachie") == (way == "beast") and met.has("saki_b") == (way == "beast"), "%s 的 Boss %s" % [way, met])
			var evs := {}
			G.run.sh[2] = false
			for i in 60:
				G.run.seen_ev = G.run.seen_ev if i < 3 else [Moon.CLUE.title, Beast.CLUE.title, Db.CLUE_EVENT.title]
				G.main.goto("event")
				evs[G.main.screen.ev.title] = true
			for e in Db.EVENTS:
				if e.get("way", "") != "":
					ok(way == e.way or not evs.has(e.title), "「%s」里不会有 %s" % [way, e.title])
			for t in Moon.BAMBOO:
				ok(way == "" or not evs.has(t), "月都里不会有 " + t)
			ok(evs.has(Moon.CLUE.title) == (way == "moon") and evs.has(Beast.CLUE.title) == (way == "beast"), "纸人的题 " + way)
			if way == "beast":
				ok(Db.EVENTS.filter(func(e): return e.get("way", "") == "beast" and evs.has(e.title)).size() >= 2, "畜生界的事件 %s" % c)
	for t in Moon.BAMBOO:
		ok(Db.EVENTS.any(func(e): return e.title == t), "事件存在 " + t)
	for c in Db.CHARS:   # 对话放得下
		for b in Moon.TALKS[c]:
			for l in Moon.TALKS[c][b].lines:
				ok(UI.text_h(l[1], G.FIELD_W - 20.0) <= 62.0, "太长 " + l[1])
		ok(Moon.TALKS[c].size() == 6, c + " 的对话齐全")
		for b in Beast.TALKS[c]:
			for l in Beast.TALKS[c][b].lines:
				ok(UI.text_h(l[1], G.FIELD_W - 20.0) <= 62.0, "太长 " + l[1])
		ok(Beast.TALKS[c].size() == 6 and Beast.END.has(c), c + " 畜生界的对话齐全")
	G.new_run("remilia")
	G.next_chapter()
	G.main.go_next.call_deferred()
	G.run["way"] = "moon"
	await get_tree().create_timer(0.2).timeout
	G.main.goto("map")
	await snap("map")
	G.main.goto("event", {"id": "月都的桃林"})
	await snap("event")
	for b in ["sagume", "junko", "doremy"]:
		G.main.goto("talk", {"boss": b, "kind": "elite" if b == "doremy" else "boss"})
		await snap("talk_" + b)
	G.main.goto("result", {"win": true})
	await snap("end", 1.8)
	G.run["way"] = "beast"   # 畜生界
	G.main.goto("map")
	await snap("b_map")
	for e in ["地下的赌桌", "笼子里的人灵", Beast.CLUE.title]:
		G.main.goto("event", {"id": e if e != Beast.CLUE.title else "clue"})
		await snap("b_ev%d" % e.length())
	for b in Beast.TALKS.reimu:
		G.main.goto("talk", {"boss": b, "kind": "boss" if b in ["yachie", "saki_b"] else "elite"})
		await snap("b_" + b, 1.0)
	G.main.goto("result", {"win": true})
	await snap("b_end", 1.8)

## 第一章：出发时的岔路口，原来的路和命莲寺
func temple() -> void:
	for c in Db.CHARS:
		for way in ["", "temple", "yama"]:
			G.main.start_run(c)
			ok(G.main.screen_name == "fork", c + " 出发时有岔路口")
			G.save_run(G.main.screen_name, {"start": true})   # 在岔路口退出再进来，还是选第一章
			if c == "reimu" and way == "":
				await snap("fork_t", 8.0)
			G.main.screen._go(way)
			ok(G.main.screen_name in ["map", "inter"], "选完路到地图：" + G.main.screen_name)
			ok(G.run.chapter == 1 and G.run.way == way and G.run.pos == -1, "%s 第一章走上「%s」" % [c, way])
			ok(G.run.quest_offer.size() == 2, "委托有两个可选 %s" % str(G.run.quest_offer))
			var d := G.chap(1)
			ok((d.bg == "temple") == (way == "temple") and (d.bg == "yama") == (way == "yama"), "第一章背景 " + d.bg)
			var met := {}
			for i in 40:
				G.roll_alt()
				met[G.chap(1).boss] = true
			ok(met.has("shou") == (way == "temple") and met.has("byakuren") == (way == "temple"), "%s 的 Boss %s" % [way, met])
			ok(met.has("kanako") == (way == "yama") and met.has("kasen") == (way == "yama"), "%s 的 Boss %s" % [way, met])
			var evs := {}
			for i in 80:
				G.run.seen_ev = []
				G.main.goto("event")
				evs[G.main.screen.ev.title] = true
			if way == "yama":
				ok(Db.EVENTS.filter(func(e): return e.get("way", "") == "yama" and evs.has(e.title)).size() >= 2, "妖怪之山的事件 %s" % c)
			for e in Db.EVENTS:
				if e.has("way") and e.way != way:
					ok(not evs.has(e.title), "%s 不该有 %s" % [way, e.title])
				if way in ["temple", "yama"] and e.get("ch", []) == [1] and not e.has("way"):
					ok(not evs.has(e.title), "命莲寺里不该有 " + e.title)
			if way == "temple":
				ok(Db.EVENTS.any(func(e): return e.get("way", "") == "temple" and evs.has(e.title)), "命莲寺有自己的事件")
				ok(not evs.has("寻宝的小老鼠"), "娜兹玲不会同时在摆摊")
			G.run.pos = G.run.map.size() - 1
			G.main.node_done()
			ok(G.main.screen_name == "fork", c + " 从「%s」到第二章的岔路口" % way)
			G.main.screen._go("")
			ok(G.run.chapter == 2 and G.chap(2).bg != "temple", "第二章回到原来的路")
		ok(Yama.TALKS[c].size() == 6, c + " 妖怪之山的对话齐全")
		for b in Yama.TALKS[c]:
			for l in Yama.TALKS[c][b].lines:
				ok(UI.text_h(l[1], G.FIELD_W - 20.0) <= 62.0, "太长 " + l[1])
			for ch in Yama.TALKS[c][b].choices:
				ok(UI.text_h(ch.reply, G.FIELD_W - 20.0) <= 62.0, "太长 " + ch.reply)
		ok(Temple.TALKS[c].size() == 6, c + " 命莲寺的对话齐全")
		for b in Temple.TALKS[c]:
			for l in Temple.TALKS[c][b].lines:
				ok(UI.text_h(l[1], G.FIELD_W - 20.0) <= 62.0, "太长 " + l[1])
	var w0: int = G.meta.wins   # 还没通关过：直接出发，没有岔路口
	var d0: bool = G.meta.dev
	G.meta.wins = 0
	G.meta.dev = false
	G.main.start_run("reimu")
	ok(G.main.screen_name == "map", "第一次玩不该有岔路口：" + G.main.screen_name)
	G.meta.wins = w0
	G.meta.dev = d0
	G.new_run("reimu")
	G.main.goto("fork", {"start": true})
	await snap("y_fork", 4.5)
	G.run["way"] = "yama"
	G.main.goto("map")
	await snap("y_map", 4.5)
	for e in Db.EVENTS:
		if e.get("way", "") == "yama" and not e.has("who"):
			G.main.goto("event", {"id": e.title})
			await snap("y_ev%d" % Db.EVENTS.find(e))
	for b in Yama.TALKS.reimu:
		G.main.goto("talk", {"boss": b, "kind": "boss" if b in ["kanako", "kasen"] else "elite"})
		await snap("y_" + b, 1.0)
	G.new_run("remilia")
	G.run["way"] = "temple"
	G.main.goto("map")
	await snap("t_map", 4.5)
	for e in Db.EVENTS:
		if e.get("way", "") == "temple" and not e.has("who"):
			G.main.goto("event", {"id": e.title})
			await snap("t_ev%d" % Db.EVENTS.find(e))
	for b in ["nazrin", "ichirin", "murasa", "shou", "byakuren"]:
		G.main.goto("talk", {"boss": b, "kind": "boss" if b in ["shou", "byakuren"] else "elite"})
		await snap("t_talk_" + b)
	G.main.goto("inter", {"ch": 11})
	await snap("t_inter")

## 第二章：原来的路和旧地狱
func under() -> void:
	for c in Db.CHARS:
		for way in ["", "under", "cave"]:
			G.new_run(c)
			G.run.pos = G.run.map.size() - 1
			G.main.node_done()
			ok(G.main.screen_name == "fork", c + " 打完第一章到岔路口")
			if c == "reimu" and way == "":
				await snap("fork_u", 4.0)
			G.main.screen._go(way)
			ok(G.run.chapter == 2 and G.run.way == way, "%s 第二章走上「%s」" % [c, way])
			ok((G.chap(2).bg == "under") == (way == "under") and (G.chap(2).bg == "cave") == (way == "cave"), "第二章背景 " + G.chap(2).bg)
			var met := {}
			for i in 40:
				G.roll_alt()
				met[G.chap(2).boss] = true
			ok(met.has("yuugi") == (way == "under") and met.has("utsuho") == (way == "under"), "%s 的 Boss %s" % [way, met])
			ok(met.has("momoyo") == (way == "cave") and met.has("megumu_b") == (way == "cave"), "%s 的 Boss %s" % [way, met])
			var evs := {}
			for i in 80:
				G.run.seen_ev = []
				G.main.goto("event")
				evs[G.main.screen.ev.title] = true
			for e in Db.EVENTS:
				if e.has("way") and e.way != way:
					ok(not evs.has(e.title), "%s 不该有 %s" % [way, e.title])
			if way == "cave":
				ok(Db.EVENTS.filter(func(e): return e.get("way", "") == "cave" and evs.has(e.title)).size() >= 2, "虹龙洞的事件 %s" % c)
			if way == "under":
				ok(Db.EVENTS.any(func(e): return e.get("way", "") == "under" and evs.has(e.title)), "旧地狱有自己的事件")
			G.run.pos = G.run.map.size() - 1   # 接着打完第二章，第三章仍有两条路
			G.main.node_done()
			ok(G.main.screen_name == "fork", c + " 从「%s」到第三章的岔路口" % way)
			G.main.screen._go("")
			ok(G.run.chapter == 3 and G.chap(3).bg == "bamboo", "从「%s」到竹林" % way)
		ok(Under.TALKS[c].size() == 6, c + " 旧地狱的对话齐全")
		for b in Under.TALKS[c]:
			for l in Under.TALKS[c][b].lines:
				ok(UI.text_h(l[1], G.FIELD_W - 20.0) <= 62.0, "太长 " + l[1])
	for c in Db.CHARS:
		for b in Cave.TALKS[c]:
			for l in Cave.TALKS[c][b].lines:
				ok(UI.text_h(l[1], G.FIELD_W - 20.0) <= 62.0, "太长 " + l[1])
			for ch in Cave.TALKS[c][b].choices:
				ok(UI.text_h(ch.reply, G.FIELD_W - 20.0) <= 62.0, "太长 " + ch.reply)
		ok(Cave.TALKS[c].size() == 6, c + " 虹龙洞的对话齐全")
		for n in Db.INTER[c]:   # 每段幕间：背景对得上，看完能报出章节名
			G.new_run(c)
			var to: int = load("res://scripts/screens/inter.gd").chapter(n)
			ok(to in [1, 2, 3, 4], "幕间 %d 对应第几章" % n)
			G.main.goto("inter", {"ch": n, "char": c})
			ok(G.main.screen._bg() != "", "幕间 %d 的背景" % n)
			for l in Db.INTER[c][n].lines:
				ok(UI.text_h(l[1], G.FIELD_W - 20.0) <= 62.0, "太长 " + l[1])
	G.new_run("reimu")
	G.next_chapter()
	G.run["way"] = "cave"
	G.main.goto("map")
	await snap("c_map", 4.5)
	for e in Db.EVENTS:
		if e.get("way", "") == "cave" and not e.has("who"):
			G.main.goto("event", {"id": e.title})
			await snap("c_ev%d" % Db.EVENTS.find(e))
	for b in Cave.TALKS.reimu:
		G.main.goto("talk", {"boss": b, "kind": "boss" if b in ["momoyo", "megumu_b"] else "elite"})
		await snap("c_" + b, 1.0)
	G.meta.ach.erase("twoways")   # 一局里两条岔路都走过：成就
	G.new_run("reimu")
	for w in ["under", "moon"]:
		G.run.pos = G.run.map.size() - 1
		G.main.node_done()
		G.main.screen._go(w)
	ok(not G.meta.ach.has("twoways"), "月都还没打完就给了成就")
	G.run.pos = G.run.map.size() - 1
	G.main.node_done()
	ok(G.meta.ach.has("twoways"), "走过旧地狱和月都，没有给成就")
	G.new_run("marisa")
	G.next_chapter()
	G.run["way"] = "under"
	G.main.goto("map")
	await snap("u_map", 4.5)
	for e in Db.EVENTS:
		if e.get("way", "") == "under" and not e.has("char"):
			G.main.goto("event", {"id": e.title})
			await snap("u_ev%d" % Db.EVENTS.find(e))
	for b in ["kisume", "kutaka", "orin", "yuugi", "utsuho"]:
		G.main.goto("talk", {"boss": b, "kind": "boss" if b in ["yuugi", "utsuho"] else "elite"})
		await snap("u_talk_" + b)

## 终章：境界的缝隙和后户之国
func back() -> void:
	G.meta.ach["true_end"] = true
	for c in Db.CHARS:
		for way in ["", "back", "castle"]:
			for from in ["", "moon"]:
				G.new_run(c)
				G.next_chapter()
				G.next_chapter()
				G.run["way"] = from
				G.run["shards"] = 3
				G.run.pos = G.run.map.size() - 1
				G.main.node_done()
				ok(G.main.screen_name == "fork", c + " 打完第三章到岔路口")
				if c == "reimu" and way == "" and from == "":
					await snap("fork_b", 4.5)
				G.main.screen._go(way)
				ok(G.run.chapter == 4 and G.run.way == way, "%s 终章走上「%s」" % [c, way])
				ok((G.chap(4).bg == "backdoor") == (way == "back") and (G.chap(4).bg == "castle") == (way == "castle"), "终章背景 " + G.chap(4).bg)
			var met := {}
			for i in 40:
				G.roll_alt()
				met[G.chap(4).boss] = true
			ok(met.keys().size() == (1 if way == "" else 2) and met.has("yukari") == (way == "") and met.has("seija_b") == (way == "castle"), "%s 的 Boss %s" % [way, met])
			var evs := {}
			for i in 80:
				G.run.seen_ev = []
				G.main.goto("event")
				evs[G.main.screen.ev.title] = true
			for e in Db.EVENTS:
				if e.has("way") and e.way != way:
					ok(not evs.has(e.title), "%s 不该有 %s" % [way, e.title])
			ok(not evs.has("缝隙里的自动贩卖机") or way == "", "后户之国里不该有缝隙的事件")
			for w in ["back", "castle"]:
				ok(Db.EVENTS.any(func(e): return e.get("way", "") == w and evs.has(e.title)) == (way == w), w + " 自己的事件")
			G.run.pos = G.run.map.size() - 1
			G.main.node_done()
			ok(G.main.screen_name == "result" and G.main.screen.true_end, "%s 打完终章到结局" % c)
			if c == "youmu" and way == "castle":
				await snap("c_end", 2.5)
		ok(Back.TALKS[c].size() == 5, c + " 后户之国的对话齐全")
		ok(Castle.TALKS[c].size() == 6 and Castle.END.has(c) and Db.INTER[c].has(18), c + " 辉针城的对话齐全")
		for b in Castle.TALKS[c]:
			for l in Castle.TALKS[c][b].lines:
				ok(UI.text_h(l[1], G.FIELD_W - 20.0) <= 62.0, "太长 " + l[1])
		for b in Back.TALKS[c]:
			for l in Back.TALKS[c][b].lines:
				ok(UI.text_h(l[1], G.FIELD_W - 20.0) <= 62.0, "太长 " + l[1])
	G.meta.ach.erase("fourways")   # 一局里四条岔路都走过：成就
	G.main.start_run("reimu")
	G.main.screen._go("temple")
	for w in ["under", "moon", "back"]:
		G.run["shards"] = 3
		G.run.pos = G.run.map.size() - 1
		G.main.node_done()
		G.main.screen._go(w)
	ok(not G.meta.ach.has("fourways"), "终章还没打完就给了成就")
	G.run.pos = G.run.map.size() - 1
	G.main.node_done()
	ok(G.meta.ach.has("fourways") and G.meta.ach.has("backway"), "四条岔路都走过，没有给成就")
	await snap("b_end", 2.5)
	G.new_run("reimu")   # 碎片不够：不去终章
	G.next_chapter()
	G.next_chapter()
	G.run.pos = G.run.map.size() - 1
	G.main.node_done()
	ok(G.main.screen_name == "result", "碎片不够还去了" + G.main.screen_name)
	G.new_run("remilia")
	for i in 3:
		G.next_chapter()
	G.run["way"] = "back"
	G.main.goto("map")
	await snap("b_map", 4.5)
	for e in Db.EVENTS:
		if e.get("way", "") == "back":
			G.main.goto("event", {"id": e.title})
			await snap("b_ev%d" % Db.EVENTS.find(e))
	for b in ["eternity", "nemuno", "aunn", "maisatono", "okina", "okina_b"]:
		G.main.goto("talk", {"boss": b, "kind": "boss" if b.begins_with("okina") else "elite"})
		await snap("b_talk_" + b)
	ok(G.meta.ach.has("castleway") and G.meta.ach.has("ch4all"), "辉针城的成就")
	G.run["way"] = "castle"
	G.main.goto("map")
	await snap("c_map", 4.5)
	for e in Db.EVENTS:
		if e.get("way", "") == "castle":
			G.main.goto("event", {"id": e.title})
			await snap("c_ev%d" % Db.EVENTS.find(e))
	for b in ["kokoro_b", "tsukumo_b", "raiko_b", "tenshi_b", "shinmyo_b", "seija_b"]:
		G.main.goto("talk", {"boss": b, "kind": "boss" if b in ["shinmyo_b", "seija_b"] else "elite"})
		await snap("c_talk_" + b)
	G.main.goto("inter", {"ch": 18})
	await snap("c_inter")
	G.run["way"] = "back"
	G.main.goto("inter", {"ch": 14})
	await snap("b_inter")
