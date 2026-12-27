extends Node
## 开发用：咲夜的怀表和时停、三套符卡、两张攻符和 19 张专属秘符（--sakutest）→ /tmp/saku/*.png
var bad := 0
var shots_on := DisplayServer.get_name() != "headless"
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("SAKUTEST 失败 ", s)
func snap(n: String) -> void:
	if not shots_on:
		return
	RenderingServer.render_loop_enabled = true
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/saku/%s.png" % n)
	RenderingServer.render_loop_enabled = false
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func _ready() -> void:
	run.call_deferred()

func start(kit: int, ws: Array, sk: Array, boss := "aya"):
	G.new_run("sakuya", 0, kit)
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
	DirAccess.make_dir_recursive_absolute("/tmp/saku")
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
	print("SAKUTEST 完成，失败 %d 条" % bad)
	get_tree().quit()

## 停住时间的那几秒里，身边放一圈弹
func ring(b, n := 24, r := 13.0) -> void:
	for i in n:
		b.bullets.add(b.player.position + Vector2.from_angle(i * 2.4) * (r + i % 3 * 3.0), Vector2(0, 20), 2, i % 8)
	await wait(0.05)

func damage() -> void:
	var b
	for x in [] if OS.get_cmdline_user_args().has("--bombs") else [[0, ["misdir"], 1, -1], [0, ["misdir"], 2, -1], [0, ["misdir"], 3, 0], [0, ["misdir"], 3, 1], [0, ["own_square"], 1, -1], [0, ["own_square"], 2, -1], [0, ["own_square"], 3, 0], [0, ["own_square"], 3, 1], [1, ["knife_phantom"], 1, -1], [2, ["knife"], 2, -1]]:
		b = await start(x[0], x[1], [])
		G.run.weapons[0].lv = x[2]
		if x[3] >= 0: G.run.weapons[0]["br"] = x[3]
		await wait(2.0); await snap("%s_%d_%d" % [x[1][0], x[2], x[3]])
		await wait(8.0)
		print("SAKUTEST %s Lv%d/%d 每秒 %.1f" % [x[1][0], x[2], x[3], hurt(b) / 10.0])
	for kit in 3:
		for k in [1, 2, 3]:
			b = await start(kit, [], [])
			G.run.bomb = float(k)
			b.saku.clock = -200.0   # 别让怀表自己走满，和符卡的时停混在一起
			b.use_bomb()
			for i in 4:
				await wait(0.42)
				if k == 3 or i == 1:
					await snap("bomb%d_%d_%d" % [kit, k, i])
			await wait(6.0)
			print("SAKUTEST 符卡 %d/%d格 伤害 %d" % [kit, k, hurt(b)])
			ok(not b.saku.stopped() and b.saku.sculpt_t <= 0.0 and b.saku.bounce.is_empty() and b.saku.rings.is_empty(), "符卡没有结束")

func skills() -> void:
	var b
	b = await start(0, [], []); b.saku.clock = 0.0
	for i in 4: b.on_graze(b.player.position)
	var c0: float = b.saku.clock
	ok(c0 >= 4.0 and c0 < 6.0, "擦弹走表 %.1f" % c0)
	await ring(b); b.saku.clock = b.saku.need(); var n0: int = b.bullets.list.size(); var hp: float = b.enemies.list[0].hp; var ep: Vector2 = b.enemies.list[0].pos
	await wait(0.3); ok(b.saku.stopped(), "走满没有停住"); ok(b.saku.picked > 8, "没有收走敌弹 %d" % b.saku.picked)
	ok(b.enemies.list[0].pos.distance_to(ep) < 1.5, "敌人还在动"); await snap("stop")
	G.dev_god = false; b.player.invuln = 0.0; var h0: int = G.run.hearts; b.player_hit(); ok(G.run.hearts == h0, "停住时还会受伤"); G.dev_god = true
	await wait(1.5); ok(not b.saku.stopped(), "没有恢复"); await snap("resume"); await wait(1.5)
	ok(hurt(b) > 100, "还回去的刀没有伤害 %d" % hurt(b)); print("SAKUTEST 时停还击 %d（收走后 %d 发）" % [hurt(b), n0])
	b = await start(0, [], ["s_tick"]); b.saku.clock = 0.0; b.on_graze(b.player.position); ok(b.saku.clock >= 2.0, "对表")
	b = await start(0, [], ["s_wait"]); b.saku.clock = 0.0; G.focus_on = true; await wait(2.0); ok(b.saku.clock > 5.0, "泡茶的三分钟 %.1f" % b.saku.clock)
	b = await start(0, [], ["s_first"]); b.saku.clock = 0.0; b.saku.on_wave(); ok(b.saku.clock > 20.0, "提前到岗")
	b = await start(0, [], ["s_perfect"]); b.saku.clock = b.saku.need(); await wait(0.1); ok(G.youmu_k > 0.25, "完美潇洒 %.2f" % G.youmu_k)
	b = await start(0, [], ["s_dust", "s_tea", "s_long", "s_two", "s_dolls", "s_pick", "s_fast", "s_slow"]); G.run.bomb = 0.0
	await ring(b, 40, 40.0); b.saku.stop(2.3); ok(b.saku.picked >= 30, "扫除 %d" % b.saku.picked); ok(G.run.bomb >= 0.14, "茶歇")
	await wait(1.0); await snap("stop_all"); await wait(1.5); ok(b.saku.fast_t > 0.0, "假想时轴"); ok(b.bullet_slow_t > 0.0, "收缩的世界"); await snap("dolls")
	ok(not b.items.list.is_empty(), "顺手收拾"); await wait(1.5); ok(b._dmg.get("s_dolls", 0.0) > 0.0, "提线玩偶没有伤害")
	b = await start(0, [], ["s_guard"]); G.dev_god = false; b.player.invuln = 0.0; b.saku.clock = b.saku.need() * 0.6; b.player_hit()
	ok(G.run.hearts == 4 and b.saku.stopped(), "差一秒"); await wait(1.2); b.player.invuln = 0.0; b.saku.clock = 0.0; b._apply_hit(); ok(G.run.hearts < 4, "没走过一半不该挡"); G.dev_god = true
	b = await start(0, ["misdir"], ["sa_more", "sa_hold"]); G.run.bomb = 1.0; b.use_bomb(); await wait(1.0); await snap("hold"); await wait(5.0); print("SAKUTEST sa 1格 %d" % hurt(b))
	b = await start(1, [], ["sb_far", "sb_tick"]); b.saku.clock = 0.0; await ring(b, 30, 70.0); G.run.bomb = 1.0; b.use_bomb(); await wait(0.6); await ring(b, 30, 50.0); await wait(4.0); print("SAKUTEST sb 1格 %d 表 %.0f" % [hurt(b), b.saku.clock])
	b = await start(2, [], ["sc_split", "sc_more"]); G.run.bomb = 1.0; b.use_bomb(); await wait(1.0); await snap("split"); await wait(5.0); print("SAKUTEST sc 1格 %d" % hurt(b))

func ui() -> void:
	G.meta.chars["sakuya"] = true; G.meta["last_char"] = "sakuya"
	G.main.goto("chars"); await wait(1.0); await snap("chars")
	for x in [["keine", 1], ["sanae", 2], ["yukari", 4]]:
		G.new_run("sakuya"); G.run.chapter = x[1]
		G.main.goto("talk", {"boss": x[0], "kind": "boss"}); await wait(2.0); await snap("talk_" + x[0])
	G.new_run("sakuya"); G.run.chapter = 4
	G.main.goto("result", {"win": true, "true_end": true}); await wait(3.5); await snap("end")
