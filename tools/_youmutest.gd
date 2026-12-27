extends Node
## 开发用：妖梦的半灵、两套符卡、攻符和 14 张专属秘符（--youmutest）→ /tmp/youmu/*.png
var bad := 0
var shots_on := DisplayServer.get_name() != "headless"
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("YOUMUTEST 失败 ", s)
func snap(n: String) -> void:
	if not shots_on:
		return
	RenderingServer.render_loop_enabled = true
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/youmu/%s.png" % n)
	RenderingServer.render_loop_enabled = false
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func _ready() -> void:
	run.call_deferred()

func start(kit: int, ws: Array, sk: Array, boss := "aya"):
	G.new_run("youmu", 0, kit)
	G.run.hearts = 4
	G.run.weapons = ws.map(func(w): return {"id": w, "lv": 1, "cd": 0.0})
	G.run.skills = sk
	G.main.goto("battle", {"kind": "elite", "boss": boss})
	var b = G.main.screen
	await wait(2.2)
	b.state = "play"
	var e = b.enemies.list[0]
	e.hp = 90000.0; e.max_hp = 90000.0; e.pause = 0.0; e.spell_t = 0.0
	b.player.position = Vector2(100, b.field_h - 90.0)
	return b

func hurt(b) -> int:
	return int(90000.0 - b.enemies.list[0].hp)

func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/youmu")
	RenderingServer.render_loop_enabled = false
	G.dev_god = true
	var part := ""   # --part=dmg / skill / ui，分开跑快一些
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--part="):
			part = a.trim_prefix("--part=")
	if part in ["", "dmg"]:
		await damage()
	if part in ["", "skill"]:
		await skills()
	if part in ["", "ui"]:
		await ui()
	print("YOUMUTEST 完成，失败 %d 条" % bad)
	get_tree().quit()

func damage() -> void:
	var b
	for x in [[0, ["kekka"], "kekka"], [1, ["slash_iai"], "iai"]]:
		b = await start(x[0], x[1], [])
		await wait(2.0); await snap(x[2])
		await wait(8.0)
		print("YOUMUTEST %s Lv1 每秒 %.1f" % [x[2], hurt(b) / 10.0])
	for br in 2:
		b = await start(0, ["kekka"], [])
		G.run.weapons[0].lv = 3; G.run.weapons[0]["br"] = br
		await wait(3.0); await snap("kekka_br%d" % br); await wait(7.0)
		print("YOUMUTEST kekka Lv3/%d 每秒 %.1f" % [br, hurt(b) / 10.0])
	for kit in 2:
		for k in [1, 2, 3]:
			b = await start(kit, [], [])
			G.run.bomb = float(k)
			b.use_bomb()
			for i in 4:
				await wait(0.42)
				if k == 3 or i == 1:
					await snap("bomb%d_%d_%d" % [kit, k, i])
			await wait(8.0)
			print("YOUMUTEST 符卡 %d/%d格 伤害 %d" % [kit, k, hurt(b)])
			ok(not b.youmu.clone_on() and b.youmu.cuts.is_empty(), "符卡没有结束")

func skills() -> void:
	var b
	b = await start(0, ["kekka"], ["y_soul"]); await wait(4.0)
	ok(b._dmg.get("soulshot", 0.0) > 0.0, "半灵没有伤害"); await snap("soul")
	b = await start(0, [], ["y_wait"]); b.fams.slash.intent = 0; G.focus_on = true
	await wait(3.0); ok(b.fams.slash.intent >= 6 or b.fams.slash.six > 0, "明镜止水 %d" % b.fams.slash.intent)
	b = await start(0, [], ["y_see"]); b.fams.slash.intent = 0
	for i in 3: b.on_graze(b.player.position)
	ok(b.fams.slash.intent == 3, "心眼 %d" % b.fams.slash.intent)
	b = await start(0, [], ["y_first"]); b.fams.slash.intent = 0; b.youmu.on_wave()
	ok(b.fams.slash.intent == 16, "先手必胜")
	b = await start(0, [], ["y_eter", "y_wind"]); await wait(1.0)
	b.enemies.list[0].pause = 0.0
	for i in 30: b.bullets.add(Vector2(20 + i * 5, 120), Vector2(0, 5), 2, 0)
	G.run.bomb = 0.0; b.fams.slash.intent = b.fams.slash.need() - 1; b.fams.slash._gain(1)
	ok(b.fams.slash.six > 0, "攒满剑意没有触发"); ok(G.run.bomb > 0.1, "业风没有充能")
	ok(b.bullets.list.filter(func(q): return not q.dead).is_empty(), "成佛得脱没有清弹")
	await wait(0.4); await snap("six")
	b = await start(0, ["kekka"], ["y_two", "y_petal"]); await wait(6.0); await snap("two")
	for s in ["y_two", "y_petal"]: ok(b._dmg.get(s, 0.0) > 0.0, s + " 没有伤害")
	b = await start(0, [], ["y_fear"])
	for i in 20: b.bullets.add(b.player.position + Vector2.from_angle(i) * 40.0, Vector2.ZERO, 2, 0)
	await wait(0.1); ok(G.youmu_k > 0.3, "其实怕黑 %.2f" % G.youmu_k)
	b = await start(0, [], ["y_half"]); G.dev_god = false; b.player.invuln = 0.0; b.player_hit()
	ok(G.run.hearts == 4 and b.youmu.half_cd > 20.0, "半生半死"); await wait(0.2); await snap("half")
	b.player.invuln = 0.0; b._apply_hit(); ok(G.run.hearts < 4, "休息时不该再挡"); G.dev_god = true
	b = await start(0, [], ["ya_wind", "ya_more"]); G.run.bomb = 1.0; b.use_bomb(); await wait(1.2); await snap("wind"); await wait(3.0)
	print("YOUMUTEST ya 1格 %d" % hurt(b))
	b = await start(1, [], ["yb_long", "yb_soul"]); G.run.bomb = 1.0; b.use_bomb(); await wait(6.0)
	ok(b.youmu.clone_on(), "幽明的契约"); await wait(4.0); print("YOUMUTEST yb 1格 %d" % hurt(b))

func ui() -> void:
	G.meta.chars["youmu"] = true; G.meta["last_char"] = "youmu"
	G.main.goto("chars"); await wait(1.0); await snap("chars")
	for x in [["yoshika", 1], ["yuyuko", 2]]:
		G.new_run("youmu"); G.run.chapter = x[1]
		G.main.goto("talk", {"boss": x[0], "kind": "boss"}); await wait(2.0); await snap("talk_" + x[0])
	G.new_run("youmu"); G.run.chapter = 4
	G.main.goto("result", {"win": true, "true_end": true}); await wait(3.5); await snap("end")
