extends Node
## 开发用：「重逢」（--againtest）：每个角色每条路的章末 Boss 都有台词、放得下；输赢次数算得对；截图 → /tmp/again/
var bad := 0
func ok(c: bool, what: String) -> void:
	if not c:
		bad += 1
		print("AGAINTEST 失败 ", what)

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/again")
	await get_tree().create_timer(0.6).timeout
	G.meta["again"] = {}
	var n := 0
	for ch in Db.CHARS:
		for c in [1, 2, 3, 4]:
			for way in [""] + Db.WAYS.get(c, {}).keys():
				for alt in [false, true]:
					G.new_run(ch)
					G.run.chapter = c
					G.run["way"] = way
					G.run["alt_boss"] = alt
					var b: String = G.chap(c).boss
					ok(Again.LINES.has(b), "%s 第%d章 %s 没有台词：%s" % [ch, c, way, b])
					G.meta.again.erase(Again.key(b))
					ok(Again.lines(b, true).is_empty(), "第一次见面不该有 " + b)
					Again.note(b, false)
					ok(Again.mood(b) == 0, "输过一次 " + b)
					for i in 3:
						Again.note(b, true)
					ok(Again.mood(b) == 1, "赢过三次 " + b)
					Again.note(b, true)
					ok(Again.mood(b) == 2, "赢过四次 " + b)
					Again.note(b, false)
					ok(Again.mood(b) == 0, "赢过很多次、上次输了 " + b)
					n += 1
					for el in G.chap(c).elites:
						ok(Again.LINES.has(el) and Again.WON.has(el), "%s 第%d章 %s 的精英没有台词：%s" % [ch, c, way, el])
	for d in [Again.LINES, Again.ONLY]:
		for k in d:
			ok(d[k].size() == 3, "不是三句 " + k)
			for l in d[k]:
				ok(UI.text_h(l, G.FIELD_W - 28.0) <= 62.0, "太长 " + l)
	for ch in Db.CHARS:
		for m in Again.ME[ch]:
			for l in m:
				ok(UI.text_h(l, G.FIELD_W - 28.0) <= 62.0, "太长 " + l)
	G.meta["again"] = {}
	G.bot = false
	G.new_run("reimu")
	for k in ["ag_pal", "ag_back", "ag_all"]:
		G.meta.ach.erase(k)
	for i in 3:
		Again.note("cirno", false)
	ok(not G.meta.ach.has("ag_back"), "还没赢就给了成就")
	Again.note("cirno", true)
	ok(G.meta.ach.has("ag_back") and not G.meta.ach.has("ag_pal"), "不打不相识")
	for i in 9:
		Again.note("cirno", true)
	ok(G.meta.ach.has("ag_pal"), "老相识")
	for k in Again.LINES.keys().slice(1, 40):
		Again.note(k, true)
	ok(G.meta.ach.has("ag_all"), "今晚都见过了")
	G.bot = true
	G.meta["again"] = {}
	for it in [["marisa", "patchouli_b", 2, true, 1], ["youmu", "yuyuko", 2, false, 0], ["reimu", "yukari", 4, true, 5], ["renko", "prismriver", 2, false, 0], ["reimu", "kisume", 2, true, 1]]:
		G.new_run(it[0])
		G.run.chapter = it[2]
		for i in maxi(1, it[4]):
			Again.note(it[1], it[3])
		G.main.goto("talk", {"boss": it[1], "kind": "elite" if it[1] in ["prismriver", "kisume"] else "boss"})
		G.main.screen.lines = Again.lines(it[1], true)   # 不碰运气，直接用这两句
		G.main.screen.idx = -1
		G.main.screen._advance()
		for s in 2:
			await get_tree().create_timer(1.4).timeout
			get_viewport().get_texture().get_image().save_png("/tmp/again/%s_%d.png" % [it[1], s])
			G.main.screen._advance()
	for b in Again.WON:
		ok(UI.text_h(Again.WON[b], G.FIELD_W - 54.0) <= 62.0, "太长 " + b)
	for b in Again.WON:
		G.new_run("reimu")
		G.run["fell"] = {"boss": b, "name": Db.BOSSES[b].phases[0].name}
		G.main.goto("result", {"win": false})
		await get_tree().create_timer(0.35).timeout
		if not b in ["cirno", "yukari", "flandre", "saki_b", "okina_b", "wakasagi", "sange", "aki", "daiyousei"]:   # 其余的只看会不会报错
			continue
		await get_tree().create_timer(1.0).timeout
		get_viewport().get_texture().get_image().save_png("/tmp/again/z_%s.png" % b)
	G.new_run("reimu")
	Again.note("cirno", false)
	Again.note("cirno", true)
	ok(Again.tally(["cirno"]) == "交手 2 次：赢 1，输 1", "图鉴里的次数 " + Again.tally(["cirno"]))
	G.meta.spells["cirno:" + Db.BOSSES.cirno.phases[0].name] = {"try": 3, "cap": 1}
	G.main.goto("codex")
	await get_tree().create_timer(0.6).timeout
	G.main.screen._mob_detail(Db.BOSSES.cirno.name, "介绍文字。", "cirno", "收取过 1 / 5 张符卡" + G.main.screen._tally(["cirno"]))
	await get_tree().create_timer(0.6).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/again/y_dex.png")
	print("AGAINTEST 完成，查了 %d 组，失败 %d" % [n, bad])
	get_tree().quit()
