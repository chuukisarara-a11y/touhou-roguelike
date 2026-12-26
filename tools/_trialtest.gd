extends Node
## 弹幕试炼截图：--trialtest [--only=tr_aya] [--char=] [--ch=1]。每种题目：出题、战斗两张、结算 → /tmp/tr_*.png
## --bench=N：不截图，每种题目让机器人打 N 次，看拿几块金银铜（要加 --human 才像真人；三章都打）

func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout

func snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/tr_%s.png" % n)

func _arg(k: String, d: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % k):
			return a.get_slice("=", 1)
	return d

func _ready() -> void:
	await wait(0.5)
	process_mode = PROCESS_MODE_ALWAYS
	G.new_run(_arg("char", "reimu"))
	G.run.chapter = int(_arg("ch", "1"))
	var n := int(_arg("bench", "0"))
	if n > 0:
		await _bench(n)
		return
	for id in Db.TRIALS:
		var only := _arg("only", "")
		if only != "" and only != id:
			continue
		G.main.goto("trial", {"id": id})
		await wait(0.6)
		await snap(id + "_0")
		G.bot = true
		G.main.goto("battle", {"kind": "trial", "trial": id, "hard": false})
		Engine.time_scale = 3.0
		await wait(9.0)
		await snap(id + "_1")
		await wait(8.0)
		await snap(id + "_2")
		Engine.time_scale = 1.0
		G.bot = false
		G.main.goto("trial", {"id": id, "hard": false, "rank": 2, "text": "测试"})
		await wait(0.6)
		await snap(id + "_3")
	await _ui()
	print("TRIALTEST 完成")
	get_tree().quit()

func _bench(n: int) -> void:
	G.bot = true
	Engine.time_scale = 1.0
	for id in Db.TRIALS:
		if not _arg("only", id).split(",").has(id):
			continue
		for ch in [1, 2, 3]:
			for hard in [false, true]:
				var rk := [0, 0, 0]
				var sc := 0.0
				var ht := 0.0
				for i in n:
					G.run.chapter = ch
					G.main.goto("battle", {"kind": "trial", "trial": id, "hard": hard})
					var b = G.main.screen
					while b.state == "play" or b.boss != null:
						await get_tree().process_frame
					rk[b.trial.rank()] += 1
					sc += b.trial.score()
					ht += b.hits
				print("TRIALBENCH %s 第%d章%s 铜%d 银%d 金%d 成绩%.1f/%d 被弹%.1f" % [id, ch, "加难" if hard else "    ", rk[0], rk[1], rk[2], sc / n, _need(id, ch, hard), ht / n])
	get_tree().quit()

func _need(id: String, ch: int, hard: bool) -> int:
	var t := Trial.new()
	t.def = Db.TRIALS[id]
	t.hard = hard
	G.run.chapter = ch
	var v := t.need()
	t.free()
	return v

## 试炼场的界面
func _ui() -> void:
	G.meta["trials"] = {"tr_aya": 3, "tr_aya+": 2, "tr_seija": 1}
	load("res://scripts/screens/chars.gd").tab = 1
	G.main.goto("chars"); await wait(0.6)
	G.main.screen._sc.content.position.y = -120.0
	await wait(0.2); await snap("ui0")
	G.main.screen._pick_trial(); await wait(1.4); await snap("ui1")
	G.main.goto("chars", {"trial": "tr_mystia", "hard": true, "rank": 2, "text": "被弹 0"}); await wait(0.6); await snap("ui2")
	G.main.start_trial("tr_seija", true, "marisa"); await wait(1.0)
	G.main.screen.pause(); await RenderingServer.frame_post_draw; await snap("ui3")
	get_tree().paused = false
	G.new_run("reimu"); G.main.goto("map"); await wait(0.6); await snap("ui4")
