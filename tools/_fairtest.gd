extends Node
## 开发用：夜市的三个摊子（--fairtest）：用真的触摸事件各玩一遍 → /tmp/fair/*.png；最后统计普通人大概能拿多少
var bad := 0
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("FAIRTEST 失败 ", s)
func snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/fair/%s.png" % n)
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func _ready() -> void:
	run.call_deferred()

func touch(p: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.position = p
	e.pressed = down
	G.main.screen._unhandled_input(e)
func drag(p: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.position = p
	G.main.screen._unhandled_input(e)

func open():
	G.main.goto("fair")
	await wait(0.4)
	return G.main.screen

func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/fair")
	G.new_run("reimu")
	G.run.pos = 0
	G.run.hearts = 2
	var f = await open()
	await snap("ask")
	f._intro("fish"); await wait(0.4); await snap("intro")
	f = await open()
	# 翻牌：全翻对
	f.start("cards")
	await wait(1.0); await snap("cards0"); await wait(2.6)
	var m0: int = G.run.money
	for k in 6:
		var ix := range(12).filter(func(i): return f.cards[i][0] == k)
		for i in ix:
			touch(f.card_rect(i).get_center(), true)
			await wait(0.15)
		if k == 2:
			await snap("cards1")
	ok(f.won.size() == 6, "翻牌只对了 %d" % f.won.size())
	await wait(1.6); await snap("cards2")
	ok(G.run.money >= m0 + 45 and G.run.hearts == 3 and G.meta.ach.get("fair_cards", false), "翻牌的奖励不对")
	# 翻牌：连错三次
	f = await open()
	f.start("cards"); await wait(3.2)
	for n in 3:
		touch(f.card_rect(0).get_center(), true)
		var j: int = range(1, 12).filter(func(i): return f.cards[i][0] != f.cards[0][0])[n]
		touch(f.card_rect(j).get_center(), true)
		await wait(1.1)
	ok(f.over >= 0.0 and f.won.is_empty(), "翻错三次没有结束")
	await wait(1.4); await snap("cards3")
	# 捞金鱼、打靶：各玩几遍，看普通手法能拿多少
	for r in 4:
		f = await open()
		f.start("fish"); await wait(0.5)
		var tm := 0.0
		while f.game != "" and f.over < 0.0:
			var al: Array = f.fish.filter(func(x): return x.got < 0.0)
			al.sort_custom(func(a, c): return a.p.distance_to(f.net) < c.p.distance_to(f.net))
			var goal: Vector2 = al[0].p + Vector2(randf_range(-6, 6), 26.0 + randf_range(-6, 6))
			if not f.wet:
				if al[0].p.distance_to(f.net) < 90.0 or randf() < 0.2:
					touch(goal, true)
			else:
				var cur: Vector2 = f.net + Vector2(0, 26)
				drag(cur.move_toward(goal, 9.0))   # 手指每 0.1 秒最多挪 9 格
				if randf() < 0.05:
					touch(cur, false)
			await wait(0.1)
			tm += 0.1
			if r == 0 and absf(tm - 4.0) < 0.05:
				await snap("fish1")
		print("FAIRTEST 捞鱼 %d 条，用了 %.0f 秒，网剩 %.2f：%s" % [f.caught, tm, f.hp, f.ops()])
		await wait(1.5)
		if r == 0:
			await snap("fish2")
	for r in 4:
		f = await open()
		f.start("gun"); await wait(0.6)
		if r == 0:
			await snap("gun0")
		while f.game != "" and f.over < 0.0:
			var ts: Array = f.tg.filter(func(o): return o.hit < 0.0)
			var o: Dictionary = ts[randi() % ts.size()]
			var fly: float = (G.field_h() - 62.0 - f.row_y(o.row)) / 330.0 + randf_range(-0.12, 0.12)
			var x: float = f.tg_pos(o).x + [30.0, -42.0, 58.0][o.row] * fly
			if x > 10.0 and x < G.FIELD_W - 10.0:
				touch(Vector2(x, 200), true)
				await wait(0.25)
				if r == 0 and f.left == 3:
					await snap("gun1")
			await wait(0.5)
		print("FAIRTEST 打靶中 %d 发：%s" % [f.hits, f.ops()])
		await wait(1.5)
		if r == 0:
			await snap("gun2")
	for r in 5:   # 叠团子：手有快慢，差几十毫秒
		f = await open()
		f.start("tower"); await wait(0.5)
		if r == 0:
			await snap("tower0")
		var aim := randf_range(-7.0, 7.0)
		while f.game != "" and f.over < 0.0:
			var n: int = f.tower.size()
			var under: float = 100.0 if n == 0 else f.layer_pos(n - 1).x
			if f.ball.is_empty() and absf(f.swing_x() - under - aim) < 3.0:
				touch(Vector2(100, 200), true)
				aim = randf_range(-9.0, 9.0) * (1.0 if randf() < 0.8 else 1.8)
				if r == 0 and n == 6:
					await snap("tower1")
			await get_tree().process_frame
		print("FAIRTEST 叠团子 %d 层，掉 %d，%.0f 秒：%s" % [f.tower.size(), f.drops, f.t, f.ops()])
		await wait(1.5)
		if r == 0:
			await snap("tower2")
	for r in 5:   # 烤八目鳗：看到金色以后 0.1～0.5 秒才点到
		f = await open()
		f.start("grill"); await wait(0.6)
		var next := 0.0
		while f.game != "" and f.over < 0.0:
			if f.t > next:
				for i in 4:
					var e: Dictionary = f.eels[i]
					if e.gone < 0.0 and e.k > 0.72 + randf_range(-0.08, 0.08):
						touch(Vector2(f.eel_x(i), f.grill_y()), true)
						next = f.t + randf_range(0.25, 0.5)
						break
			await wait(0.05)
			if r == 0 and f.good == 4 and f.spoil == 0:
				await snap("grill1")
		print("FAIRTEST 烤好 %d 串，坏 %d，%.0f 秒：%s" % [f.good, f.spoil, f.t, f.ops()])
		await wait(1.5)
		if r == 0:
			await snap("grill2")
	# 地图上出现得够不够多
	var n := 0
	for i in 200:
		G.rng.seed = i
		n += 1 if MapGen.generate(1 + i % 4).any(func(x): return x.type == "fair") else 0
	print("FAIRTEST 200 张地图里 %d 张有夜市" % n)
	ok(n > 40, "夜市太少")
	ok(G.meta.fair.size() == 5 and G.meta.ach.get("fair5", false), "没有记下玩过的摊子")
	print("FAIRTEST 完成，失败 %d" % bad)
	get_tree().quit()
