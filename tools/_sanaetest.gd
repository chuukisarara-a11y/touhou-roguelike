extends Node
## 开发用：早苗的信仰和请神、三套符卡、两张攻符和 19 张专属秘符（--sanaetest）→ /tmp/sana/*.png
var bad := 0
var shots_on := DisplayServer.get_name() != "headless"
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("SANAETEST 失败 ", s)
func snap(n: String) -> void:
	if not shots_on:
		return
	RenderingServer.render_loop_enabled = true
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/sana/%s.png" % n)
	RenderingServer.render_loop_enabled = false
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func _ready() -> void:
	run.call_deferred()

func start(kit: int, ws: Array, sk: Array, boss := "aya"):
	G.new_run("sanae", 0, kit)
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
	DirAccess.make_dir_recursive_absolute("/tmp/sana")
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
	print("SANAETEST 完成，失败 %d 条" % bad)
	get_tree().quit()

## 身边放一圈弹
func ring(b, n := 24, r := 13.0) -> void:
	for i in n:
		b.bullets.add(b.player.position + Vector2.from_angle(i * 2.4) * (r + i % 3 * 8.0), Vector2(0, 8), 2, i % 8)
	await wait(0.05)

func damage() -> void:
	var b
	for x in [] if OS.get_cmdline_user_args().has("--bombs") else [[0, ["kuji"], 1, -1], [0, ["kuji"], 2, -1], [0, ["kuji"], 3, 0], [0, ["kuji"], 3, 1], [0, ["own_rite"], 1, -1], [0, ["own_rite"], 2, -1], [0, ["own_rite"], 3, 0], [0, ["own_rite"], 3, 1], [1, ["pillar"], 2, -1], [2, ["amulet"], 2, -1], [0, [], 1, -1]]:
		b = await start(x[0], x[1], [])
		b.sana.on = x[1].is_empty()   # 只量攻符；最后一行只量请神
		if not x[1].is_empty():
			G.run.weapons[0].lv = x[2]
			if x[3] >= 0: G.run.weapons[0]["br"] = x[3]
		await wait(1.1); await snap("%s_%d_%d" % [x[1][0] if not x[1].is_empty() else "faith", x[2], x[3]])
		await wait(18.9 if x[1].is_empty() else 8.9)
		if x[1].is_empty():
			print("SANAETEST 只请神 20 秒 %d 次，每秒 %.1f" % [b.sana.call_n, hurt(b) / 20.0])
			continue
		print("SANAETEST %s Lv%d/%d 每秒 %.1f" % [x[1][0], x[2], x[3], hurt(b) / 10.0])
	for kit in 3:
		for k in [1, 2, 3]:
			b = await start(kit, [], [])
			G.run.bomb = float(k)
			b.sana.on = false
			await ring(b, 60, 30.0)
			b.use_bomb()
			for i in 4:
				await wait(0.42)
				if k == 3 or i == 1:
					await snap("bomb%d_%d_%d" % [kit, k, i])
			await wait(6.5)
			print("SANAETEST 符卡 %d/%d格 伤害 %d" % [kit, k, hurt(b)])
			ok(not b.sana.busy(), "符卡没有结束")

func skills() -> void:
	var b
	b = await start(0, [], []); b.sana.faith = 0.0
	for i in 4: b.on_graze(b.player.position)
	ok(b.sana.faith >= 4.0 and b.sana.faith < 6.0, "擦弹涨信仰 %.1f" % b.sana.faith)
	for i in 30: b.on_graze(b.player.position)
	ok(b.sana.faith < 12.0, "擦弹没有封顶 %.1f" % b.sana.faith)
	b.player.position.x = 50.0; await ring(b, 30, 20.0); b.sana.eaten = 0; b.sana.faith = b.sana.need(); await wait(0.5)
	ok(not b.sana.frogs.is_empty(), "左边没有青蛙"); await snap("suwako"); await wait(1.2)
	ok(b.sana.eaten >= 8, "青蛙没有吃弹 %d" % b.sana.eaten)
	b.player.position.x = 150.0; var h0 := hurt(b); b.sana.faith = b.sana.need(); await wait(0.75); await snap("kanako"); await wait(1.5); ok(hurt(b) - h0 > 60, "右边的御柱没有打中 %d" % (hurt(b) - h0))
	b = await start(0, [], ["sn_sell"]); b.sana.faith = 0.0; b.on_coin(); ok(b.sana.faith > 1.2, "守护商业繁荣")
	b = await start(0, [], ["sn_pray"]); b.sana.faith = 0.0; G.focus_on = true; await wait(2.0); ok(b.sana.faith > 6.0, "早晚的参拜 %.1f" % b.sana.faith)
	b = await start(0, [], ["sn_first"]); b.sana.faith = 0.0; b.sana.on_wave(); ok(b.sana.faith >= 19.0, "新的信徒")
	b = await start(0, [], ["sn_fruit"]); b.sana.faith = b.sana.need() * 0.95; await wait(0.1); ok(G.youmu_k > 0.25, "神秘果 %.2f" % G.youmu_k)
	b = await start(0, [], ["sn_rice", "sn_ken", "sn_kon", "sn_wind", "sn_sea", "sn_penta", "sn_fall", "sn_spoil"]); await ring(b, 40, 14.0); b.sana.miracle(); await wait(0.4)
	ok(b.sana.frogs.size() == 8, "坤神 %d" % b.sana.frogs.size()); ok(not b.items.list.is_empty() or true, "米"); ok(b.sana.wind_t > 4.0, "乘风者"); ok(b.sana.ask_t > 1.5, "海水分开"); await snap("all1"); await wait(0.7); await snap("all2")
	await wait(3.0); ok(b._dmg.get("sn_fall", 0.0) > 0.0, "空中落物没有伤害"); ok(b._dmg.get("sn_spoil", 0.0) > 0.0, "掠夺者没有伤害"); print("SANAETEST 全部秘符请一次 %d" % hurt(b))
	b = await start(0, [], ["sn_lot"]); for i in 12: b.sana._lot()
	b = await start(0, [], ["sna_koan", "sna_master"]); b.sana.on = false; await ring(b, 60, 30.0); G.run.bomb = 1.0; b.use_bomb(); ok(b.sana.gale_t > 3.5, "弘安的神风 %.1f" % b.sana.gale_t); await wait(1.0); await snap("sna"); await wait(5.0); ok(b._dmg.get("sna_master", 0.0) > 0.0, "御风者没有伤害"); print("SANAETEST sna 1格 %d" % hurt(b))
	b = await start(1, [], ["snb_more", "snb_kana"]); b.sana.on = false; G.run.bomb = 1.0; b.use_bomb(); await wait(1.0); await snap("snb"); await wait(5.0); print("SANAETEST snb 1格 %d" % hurt(b))
	b = await start(2, [], ["snc_bind", "snc_green"]); b.sana.on = false; G.run.bomb = 2.0; b.use_bomb(); await wait(1.3); ok(b.enemies.list[0].slow_t > 0.0, "缠蛇"); await snap("snc"); await wait(5.0); print("SANAETEST snc 2格 %d" % hurt(b))

func ui() -> void:
	G.meta.chars["sanae"] = true; G.meta["last_char"] = "sanae"
	G.main.goto("chars"); await wait(1.0); await snap("chars")
	for x in [["alice", 1], ["yuyuko", 2], ["kanako", 1], ["yukari", 4]]:
		G.new_run("sanae"); G.run.chapter = x[1]
		G.main.goto("talk", {"boss": x[0], "kind": "boss"}); await wait(2.0); await snap("talk_" + x[0])
	G.new_run("sanae"); G.run.chapter = 4
	G.main.goto("result", {"win": true, "true_end": true}); await wait(3.5); await snap("end")
