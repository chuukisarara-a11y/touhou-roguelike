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
	G.main.screen._ask_rush(true)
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
			if tx.size() != 7 or uniq.size() != 7 or tx.has("c_" + ch) or not tx[6] in ["c_yukari", "c_okina"]:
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
