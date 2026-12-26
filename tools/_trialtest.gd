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
	print("TRIALTEST 完成")
	get_tree().quit()

func _bench(n: int) -> void:
	G.bot = true
	Engine.time_scale = 1.0
	for id in Db.TRIALS:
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
