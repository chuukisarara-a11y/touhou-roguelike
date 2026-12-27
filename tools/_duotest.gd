extends Node
## 开发用：Boss 叫人助阵（--duotest [--only=yukari]）→ /tmp/duo/*.png：每一对都打一遍，看出场、出弹、退场、奖励
var bad := 0
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("DUOTEST 失败 ", s)
func snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/duo/%s.png" % n)
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func _ready() -> void:
	run.call_deferred()

func find(boss: String) -> Array:
	for c in Db.CHARS:
		for ch in [1, 2, 3, 4]:
			for r in G.routes(ch, c):
				if r[1].boss == boss or r[1].get("boss2", "") == boss:
					if c != Duo.PAIRS[boss][0]:
						return [c, ch, r[0]]
	return []

func run() -> void:
	G.dev_god = true
	G.meta.wins = 1
	DirAccess.make_dir_recursive_absolute("/tmp/duo")
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.trim_prefix("--only=")
	for id in Duo.PAIRS:
		if only != "" and not only.split(",").has(id):
			continue
		var f := find(id)
		ok(not f.is_empty(), id + " 碰不到")
		ok(UI.GALLERY.has(Duo.PAIRS[id][0]) and G.tex(Duo.tex(Duo.PAIRS[id][0])) != null, id + " 的帮手没有名字或贴图")
		if f.is_empty():
			continue
		G.new_run(f[0])
		G.run["way"] = f[2]
		for i in f[1] - 1:
			G.next_chapter()
		G.run["way"] = f[2]
		G.run.pos = G.run.map.size() - 1
		G.run.floor = 8
		G.run.weapons = []
		if id in ["yukari", "cirno"]:   # 对话也看一眼
			G.main.goto("talk", {"boss": id, "kind": "boss"})
			await wait(0.4)
			var tk = G.main.screen
			for k in 60:
				if tk._duo_asked:
					break
				if not tk._buttons.is_empty():
					tk._choose(tk.choices[0])
				tk._advance()
				await wait(0.05)
			ok(tk._duo_asked, id + " 没有问要不要助阵")
			await wait(0.8); await snap(id + "_ask")
			tk._pick_duo(true)
			await wait(0.8); await snap(id + "_yes")
			tk._advance(); tk._advance()
			await wait(0.3)
		else:
			G.main.goto("battle", {"kind": "boss", "boss": id, "duo": true})
		await wait(0.4)
		var b = G.main.screen
		ok(b.duo != null and b.duo.who == Duo.PAIRS[id][0], id + " 没有带上助阵")
		b.player.position = Vector2(G.FIELD_W / 2.0, b.field_h - 60.0)
		b.boss.phases[0] = b.boss.phases[0].duplicate()
		b.boss.phases[0].pat = "nope"   # Boss 先不出手，只看帮手的弹
		await wait(5.2)
		ok(b.duo.state == 1, id + " 的帮手没有来")
		if b.duo.state != 1:
			continue
		b.bullets.clear_all()
		b.duo.cd = 0.0
		await wait(1.7)
		ok(b.bullets.list.size() + b.bullets.lasers.size() >= 3, "%s 的帮手没有出弹" % id)
		await snap(id)
		await wait(1.3)
		b.duo.e.hurt(1.0e7, b)
		await wait(0.3)
		ok(b.duo.state == 2 and not b.boss.dead, id + " 的帮手没有退场")
		var m0: int = G.run.money
		var r0: int = G.run.relics.size()
		b.boss.phase_i = b.boss.phases.size() - 1
		b.boss.pause = 0.0
		b.boss.hurt(1.0e7, b)
		for k in 80:
			if G.main.screen_name != "battle":
				break
			await wait(0.1)
		ok(G.main.screen_name == "reward" and G.run.money >= m0 + Duo.MONEY and G.run.relics.size() > r0, "%s 的奖励不对 %s" % [id, G.main.screen_name])
		if id == "yukari":
			await wait(0.6); await snap("reward")
	print("DUOTEST 完成，失败 %d" % bad)
	get_tree().quit()
