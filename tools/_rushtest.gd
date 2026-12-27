extends Node
## 开发用：符卡连战的界面截图、存读档（--rushtest）→ /tmp/ru_*.png
func snap(n: String) -> void:
	await get_tree().create_timer(0.7).timeout
	if DisplayServer.get_name() != "headless":
		get_viewport().get_texture().get_image().save_png("/tmp/ru_%s.png" % n)
func ok(c: bool, s: String) -> void:
	print("RUSHTEST %s %s" % ["通过" if c else "失败", s])
func _ready() -> void:
	run.call_deferred()
## Extra 关：三场的顺序、对话、存读档、成绩
func _extra() -> void:
	G.meta.ach["true_end"] = true
	load("res://scripts/screens/chars.gd").tab = 1
	G.main.goto("chars")
	G.main.screen._sc.content.position.y = -120.0
	await snap("ex_chars")
	G.main.screen._ask_rush("extra2")
	await snap("ex_ask")
	for ch in Db.CHARS:
		G.new_extra(ch, 0)
		var last: String = G.run.rush.list[2].id
		ok(last == ("kaguya_ex" if ch == "mokou" else "mokou_ex"), "%s 的最后对手 %s" % [ch, last])
		for i in 3:
			G.run.rush.i = i
			G.run.rush.todo = []
			G.main.goto("rush")
			if ch in ["reimu", "mokou"]:
				await snap("ex_%s%d" % [ch, i])
			G.main.rush_fight()
			await get_tree().create_timer(0.1).timeout
			ok(G.main.screen_name == ("talk" if i == 2 else "battle"), "%s 第 %d 场进入 %s" % [ch, i + 1, G.main.screen_name])
			if i == 2:
				await snap("ex_talk_" + ch)
				var id: String = G.main.screen.boss_id
				G.run = {}
				ok(G.load_run() and G.is_extra() and G.resume.screen == "talk" and G.resume.arg.boss == id, "对话时读档")
		G.run["stats"] = {"hits": 2, "graze": 200, "time": 421.0, "dmg": {"star": 5000.0}}
		G.main.battle_done({"kind": "boss", "no_hit": false, "earned": 60})
		await snap("ex_win_" + ch)
		ok(G.main.screen_name == "result" and G.meta.extra[ch].i == 3 and G.meta.ach.has("extra") and G.meta.ach.has("extra0"), "通关记录")
	# 地狱：条件、对手、三个身体的画面、对话
	G.meta.ach.erase("boss_junko")
	G.meta.ach.erase("boss_sagume")
	var dev: bool = G.meta.get("dev", false)
	G.meta["dev"] = false
	ok(not G.extra_open("extra2"), "没走过月都，地狱不开")
	G.ach("boss_junko")
	ok(G.extra_open("extra2"), "打败纯狐后开放")
	G.meta["dev"] = dev
	for ch in Db.CHARS:
		G.new_extra(ch, 0, "extra2")
		G.run.rush.i = 2
		G.run.rush.todo = []
		G.main.goto("rush")
		if ch == "reimu":
			await snap("ex2_rush")
		G.main.rush_fight()
		await snap("ex2_talk_" + ch)
		ok(G.main.screen_name == "talk" and G.main.screen.boss_id == "hecatia_ex" and G.main.screen.lines == Db.EXTRA2_TALKS[ch].lines, "地狱的对话 " + ch)
		for l in Db.EXTRA2_TALKS[ch].lines:
			ok(UI.text_h(l[1], G.FIELD_W - 28.0) <= 62.0, "对话放得下 " + l[1])
		G.run["stats"] = {"hits": 2, "graze": 200, "time": 421.0, "dmg": {"star": 5000.0}}
		G.main.battle_done({"kind": "boss", "no_hit": false, "earned": 60})
		await snap("ex2_win_" + ch)
		ok(G.main.screen_name == "result" and G.meta.extra2[ch].i == 3 and G.meta.ach.has("extra2") and G.meta.ach.has("extra20"), "地狱通关记录")
	# 夜空：条件、对手、对话
	for k in ["boss_shou", "boss_byakuren"]:
		G.meta.ach.erase(k)
	G.meta["dev"] = false
	ok(not G.extra_open("extra3"), "没走过命莲寺，夜空不开")
	G.ach("boss_shou")
	ok(G.extra_open("extra3"), "打败寅丸星后开放")
	G.meta["dev"] = dev
	for ch in Db.CHARS:
		G.new_extra(ch, 0, "extra3")
		G.run.rush.i = 2
		G.run.rush.todo = []
		G.main.goto("rush")
		if ch == "reimu":
			await snap("ex3_rush")
		G.main.rush_fight()
		await snap("ex3_talk_" + ch)
		ok(G.main.screen_name == "talk" and G.main.screen.boss_id == "nue_ex" and G.main.screen.lines == Db.EXTRA3_TALKS[ch].lines, "夜空的对话 " + ch)
		for l in Db.EXTRA3_TALKS[ch].lines:
			ok(UI.text_h(l[1], G.FIELD_W - 28.0) <= 62.0, "对话放得下 " + l[1])
		G.run["stats"] = {"hits": 2, "graze": 200, "time": 421.0, "dmg": {"star": 5000.0}}
		G.main.battle_done({"kind": "boss", "no_hit": false, "earned": 60})
		await snap("ex3_win_" + ch)
		ok(G.main.screen_name == "result" and G.meta.extra3[ch].i == 3 and G.meta.ach.has("extra3") and G.meta.ach.has("extra30"), "夜空通关记录")
	# 仙界：条件、对手、对话
	for k in ["boss_yuugi", "boss_utsuho"]:
		G.meta.ach.erase(k)
	G.meta["dev"] = false
	ok(not G.extra_open("extra4"), "没走过旧地狱，仙界不开")
	G.ach("boss_yuugi")
	ok(G.extra_open("extra4"), "打败勇仪后开放")
	G.meta["dev"] = dev
	for ch in Db.CHARS:
		G.new_extra(ch, 0, "extra4")
		G.run.rush.i = 2
		G.run.rush.todo = []
		G.main.goto("rush")
		if ch == "reimu":
			await snap("ex4_rush")
		G.main.rush_fight()
		await snap("ex4_talk_" + ch)
		ok(G.main.screen_name == "talk" and G.main.screen.boss_id == "miko_ex" and G.main.screen.lines == Db.EXTRA4_TALKS[ch].lines, "仙界的对话 " + ch)
		for l in Db.EXTRA4_TALKS[ch].lines:
			ok(UI.text_h(l[1], G.FIELD_W - 28.0) <= 62.0, "对话放得下 " + l[1])
		G.run["stats"] = {"hits": 2, "graze": 200, "time": 421.0, "dmg": {"star": 5000.0}}
		G.main.battle_done({"kind": "boss", "no_hit": false, "earned": 60})
		await snap("ex4_win_" + ch)
		ok(G.main.screen_name == "result" and G.meta.extra4[ch].i == 3 and G.meta.ach.has("extra4") and G.meta.ach.has("extra40"), "仙界通关记录")
	# 灵长园：条件、对手、对话
	for k in ["boss_okina", "boss_okina_b"]:
		G.meta.ach.erase(k)
	G.meta["dev"] = false
	ok(not G.extra_open("extra5"), "没走过后户之国，灵长园不开")
	G.ach("boss_okina")
	ok(G.extra_open("extra5"), "打败隐岐奈后开放")
	G.meta["dev"] = dev
	for ch in Db.CHARS:
		G.new_extra(ch, 0, "extra5")
		G.run.rush.i = 2
		G.run.rush.todo = []
		G.main.goto("rush")
		if ch == "reimu":
			await snap("ex5_rush")
		G.main.rush_fight()
		await snap("ex5_talk_" + ch)
		ok(G.main.screen_name == "talk" and G.main.screen.boss_id == "keiki_ex" and G.main.screen.lines == Db.EXTRA5_TALKS[ch].lines, "灵长园的对话 " + ch)
		for l in Db.EXTRA5_TALKS[ch].lines:
			ok(UI.text_h(l[1], G.FIELD_W - 28.0) <= 62.0, "对话放得下 " + l[1])
		G.run["stats"] = {"hits": 2, "graze": 200, "time": 421.0, "dmg": {"star": 5000.0}}
		G.main.battle_done({"kind": "boss", "no_hit": false, "earned": 60})
		await snap("ex5_win_" + ch)
		ok(G.main.screen_name == "result" and G.meta.extra5[ch].i == 3 and G.meta.ach.has("extra5") and G.meta.ach.has("extra50"), "灵长园通关记录")
	# 虚构都市：条件、对手、对话
	for k in ["boss_shinmyo_b", "boss_seija_b"]:
		G.meta.ach.erase(k)
	G.meta["dev"] = false
	ok(not G.extra_open("extra6"), "没走过辉针城，虚构都市不开")
	G.ach("boss_seija_b")
	ok(G.extra_open("extra6"), "打败正邪后开放")
	G.meta["dev"] = dev
	for ch in Db.CHARS:
		G.new_extra(ch, 0, "extra6")
		G.run.rush.i = 2
		G.run.rush.todo = []
		G.main.goto("rush")
		if ch == "reimu":
			await snap("ex6_rush")
		G.main.rush_fight()
		await snap("ex6_talk_" + ch)
		ok(G.main.screen_name == "talk" and G.main.screen.boss_id == "beiko_ex" and G.main.screen.lines == Mirage.TALKS[ch].lines, "虚构都市的对话 " + ch)
		for l in Mirage.TALKS[ch].lines:
			ok(UI.text_h(l[1], G.FIELD_W - 28.0) <= 62.0, "对话放得下 " + l[1])
		G.run["stats"] = {"hits": 2, "graze": 200, "time": 421.0, "dmg": {"star": 5000.0}}
		G.main.battle_done({"kind": "boss", "no_hit": false, "earned": 60})
		await snap("ex6_win_" + ch)
		ok(G.main.screen_name == "result" and G.meta.extra6[ch].i == 3 and G.meta.ach.has("extra6") and G.meta.ach.has("extra60"), "虚构都市通关记录")
	G.new_extra("reimu", 0)
	G.run["stats"] = {"hits": 4, "graze": 20, "time": 21.0, "dmg": {"star": 5000.0}}
	G.main.game_over()
	await snap("ex_lose")
	ok(G.meta.extra.reimu.i == 3, "输了不会盖掉更好的成绩")

func run() -> void:
	G.meta.wins = maxi(G.meta.wins, 1)
	for c in Db.CHARS:
		G.meta.chars[c] = true
	load("res://scripts/screens/chars.gd").tab = 1
	G.main.goto("chars")
	await snap("chars")
	G.main.screen._ask_rush()
	await snap("ask")
	for ch in Db.CHARS:
		for k in 30:
			G.new_rush(ch, 0)
			var tx: Array = G.run.rush.list.map(func(x): return Db.BOSSES[x.id].tex)
			var uniq := {}
			for x in tx: uniq[x] = true
			if tx.size() != 7 or uniq.size() != 7 or tx.has("c_" + ch) or not tx[6] in ["c_yukari", "c_okina", "c_shinmyo", "c_seija"]:
				ok(false, "对手列表 " + str(tx))
	G.main.start_rush("renko")
	await snap("reward")
	for i in 3:
		G.main.screen.bot_step()
		await get_tree().create_timer(0.2).timeout
	ok(G.main.screen_name == "rush", "抽完开局奖励进入准备界面")
	G.run.rush.i = 3
	G.main.goto("rush")
	await snap("rush")
	var lst: String = str(G.run.rush.list)
	G.run = {}
	ok(G.load_run() and G.resume.screen == "rush" and str(G.run.rush.list) == lst and G.run.rush.i == 3, "读档")
	G.main.goto(G.resume.screen, G.resume.arg)
	G.main.rush_fight()
	await snap("fight")
	G.run["stats"] = {"hits": 4, "graze": 200, "time": 721.0, "dmg": {"star": 5000.0}}
	G.main.battle_done({"kind": "boss", "no_hit": false, "earned": 60})
	await snap("bossreward")
	ok(G.run.rush.i == 4 and G.run.rush.todo.size() == 4, "打赢后进度 +1")
	G.main.game_over()
	await snap("lose")
	G.new_rush("reimu", 0)
	G.run["stats"] = {"hits": 4, "graze": 200, "time": 721.0, "dmg": {"star": 5000.0}}
	G.run.rush.i = 6
	var w0: int = G.meta.wins
	G.main.battle_done({"kind": "boss", "no_hit": false, "earned": 60})
	await snap("win")
	ok(G.main.screen_name == "result" and G.meta.wins == w0 and G.meta.rush.reimu.i == 7, "全胜记录，不算普通通关")
	await _extra()
	G.main.goto("codex")
	print("RUSHTEST 完成")
	get_tree().quit()
