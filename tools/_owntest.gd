extends Node
## 开发用：各角色第二张专属攻符和 12 张专属秘符（--owntest [--part=weapon/skill/ui]）→ /tmp/own/*.png
const W := {"reimu": "own_ward", "marisa": "own_potion", "remilia": "own_scarlet", "mokou": "own_ring", "renko": "own_scope", "youmu": "own_parry", "sakuya": "own_square", "sanae": "own_rite"}
var bad := 0
var shots_on := DisplayServer.get_name() != "headless"
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("OWNTEST 失败 ", s)
func snap(n: String) -> void:
	if not shots_on:
		return
	RenderingServer.render_loop_enabled = true
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/own/%s.png" % n)
	RenderingServer.render_loop_enabled = false
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func _ready() -> void:
	run.call_deferred()

func start(ch: String, ws: Array, sk: Array):
	G.new_run(ch, 0, 0)
	G.run.hearts = G.run.max_hearts
	G.run.weapons = ws
	G.run.skills = sk
	G.main.goto("battle", {"kind": "elite", "boss": "aya"})
	var b = G.main.screen
	await wait(2.2)
	b.state = "play"
	var e = b.enemies.list[0]
	e.hp = 90000.0; e.max_hp = 90000.0; e.pause = 0.0; e.spell_t = 0.0
	b.player.position = Vector2(100, b.field_h - 90.0)
	b.bullets.list.clear()
	return b

var rained := 0
func rain(b, n: int) -> void:   # 头顶一片慢弹
	for i in n:
		b.bullets.add(b.player.position + Vector2(randf_range(-24, 24), randf_range(-70, -30)), Vector2(0, 14), 0, 1, "own_t")
		rained += 1

func live(b) -> int:
	return b.bullets.list.filter(func(x): return not x.dead).size()

func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/own")
	RenderingServer.render_loop_enabled = false
	G.dev_god = true
	var part := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--part="):
			part = a.trim_prefix("--part=")
	if part in ["", "weapon"] or part.begins_with("own_"):
		await weapons(part)
	if part in ["", "skill"]:
		await skills()
	if part in ["", "ui"]:
		await ui()
	print("OWNTEST 完成，失败 %d 条" % bad)
	get_tree().quit()

func weapons(only: String) -> void:
	for ch in W:
		if only.begins_with("own_") and W[ch] != only:
			continue
		for v in [[1, -1], [2, -1], [3, 0], [3, 1]]:
			var b = await start(ch, [{"id": W[ch], "lv": v[0], "cd": 0.0, "br": v[1]}], [])
			rained = 0
			rain(b, 14)
			for i in 6:
				await wait(0.5)
				if i == 1 or (i == 3 and v[1] == 1):
					await snap("%s_%d%d_%d" % [W[ch], v[0], v[1], i])
				if i % 2 == 1:
					rain(b, 8)
			var e = b.enemies.list[0]
			ok(e.hp < 90000.0, "%s L%d br%d 没有伤害" % [W[ch], v[0], v[1]])
			if ch in ["reimu", "mokou", "youmu"]:
				var gone: int = rained - b.bullets.list.filter(func(x): return not x.dead and x.tag == "own_t").size()
				ok(gone >= 3, "%s 只挡掉 %d 发敌弹" % [W[ch], gone])

func skills() -> void:
	var b = await start("reimu", [], ["b_hunt", "b_rise"])
	var m0: float = G.dmg_mult()
	G.run["hunt_n"] = 5
	ok(absf(G.dmg_mult() - m0 - 0.2) < 0.03, "退治的心得 %f" % (G.dmg_mult() - m0))
	rain(b, 20)
	var hp: float = b.enemies.list[0].hp
	b.player.position.y += 30
	await wait(0.4)
	b.enemies.list[0].pos = b.player.position + Vector2(0, -80)
	for i in 6:
		b.player.position.y -= 7
		await get_tree().process_frame
	await wait(0.05)
	await snap("b_rise")
	var left: int = b.bullets.list.filter(func(x): return not x.dead and x.tag == "own_t").size()   # 只数撒下去的那 20 颗，对手刚放的不算
	ok(left < 8, "天霸风神脚没清弹 %d" % left)
	ok(b.enemies.list[0].hp < hp, "天霸风神脚没伤害")

	b = await start("marisa", [{"id": "own_potion", "lv": 1, "cd": 99.0}], ["m_broom", "m_book"])
	m0 = G.dmg_mult()
	G.run.weapons.append({"id": "needle", "lv": 1, "cd": 99.0})
	ok(absf(G.dmg_mult() - m0 - 0.08) < 0.02, "魔导书 %f" % (G.dmg_mult() - m0))
	G.run.weapons.clear()
	b.shots.list.clear()
	var seen := 0
	for i in 40:
		b.player.speed_s = 200.0
		b.player.position.x += 4.0 if (i / 10) % 2 == 0 else -4.0
		await get_tree().process_frame
		seen = maxi(seen, b.shots.list.size())
	ok(seen >= 3, "扫帚回旋没有星星 %d" % seen)
	await snap("m_broom")

	b = await start("remilia", [], ["r_calm", "r_mist"])
	m0 = G.dmg_mult()
	G.run.hearts -= 1
	ok(absf(m0 - G.dmg_mult() - 0.2) < 0.03, "王者的从容 %f" % (m0 - G.dmg_mult()))
	b.own.on_bomb()
	b.bullets.list.clear()
	b.bullets.add(Vector2(20, 60), Vector2(0, 60), 0, 1)
	await wait(0.6)
	var y0: float = b.bullets.list[0].pos.y
	await wait(1.0)
	var v0: float = b.bullets.list[0].pos.y - y0
	ok(v0 > 30.0 and v0 < 50.0, "红雾 1 秒走了 %f" % v0)
	await snap("r_mist")

	b = await start("mokou", [], ["k_ash", "k_smoke"])
	var c0: float = G.nuke_cd()
	G.run.hearts = G.run.max_hearts - 2
	ok(absf(G.nuke_cd() / c0 - 0.9) < 0.01, "灰里的火 %f" % (G.nuke_cd() / c0))
	hp = b.enemies.list[0].hp
	b.enemies.list[0].pos.x = b.player.position.x
	rain(b, 10)
	b.own.on_hit()
	await wait(0.5)
	await snap("k_smoke")
	ok(b.enemies.list[0].hp < hp, "不死之烟没伤害")

	b = await start("renko", [{"id": "needle", "lv": 1, "cd": 99.0}], ["h_class", "h_note"])
	b.own.on_wave()
	await wait(0.1)
	ok(G.own_k > 0.3, "趁教授没来没生效")
	b.own.class_t = 0.0
	await wait(0.1)
	ok(G.own_k == 0.0, "趁教授没来没结束")
	for i in 4:
		b.own.on_capture()
	ok(G.run.weapons[0].lv == 2, "秘封笔记没强化")

	b = await start("youmu", [{"id": "slash", "lv": 1, "cd": 99.0}], ["y_prune", "y_swift"])
	var it: int = b.items.list.size()
	for i in 30:
		b.own.on_cut()
	ok(b.items.list.size() > it, "修剪枝叶没掉东西")
	b.own.on_six()
	ok(b.own.swift_t > 4.0, "余势没生效")

func ui() -> void:
	G.new_run("reimu", 0, 0)
	for ch in W:
		G.run.char = ch
		ok(Db.WEAPONS[W[ch]].chars == [ch], "%s 的专属角色不对" % W[ch])
	var all := []
	for id in Db.SKILLS:
		if id in ["b_hunt", "b_rise", "m_broom", "m_book", "r_calm", "r_mist", "k_ash", "k_smoke", "h_class", "h_note", "y_prune", "y_swift"]:
			all.append(id)
	for ch in W:   # 专属宝具：每人两件，只有本人摇得到
		var mine: Array = Db.RELICS.keys().filter(func(k): return Db.RELICS[k].get("chars", []) == [ch])
		ok(mine.size() == 2, "%s 的专属宝具 %d 件" % [ch, mine.size()])
		G.new_run(ch, 0, 0)
		var got := {}
		for i in 1500:
			got[G.roll_relic()] = true
		for k in Db.RELICS:
			if Db.RELICS[k].has("chars"):
				ok(got.has(k) == mine.has(k), "%s 摇宝具 %s" % [ch, k])
	var chk := func(id: String, f: Callable, lo: float, hi: float, msg: String):
		G.run.relics = []
		var x: float = f.call()
		G.run.relics = [id]
		var r: float = f.call() / x
		ok(r > lo and r < hi, "%s %f" % [msg, r])
	G.run.money = 0
	G.battle_t = 20.0
	G.focus_on = true
	chk.call("q_box", G.dmg_mult, 1.15, 1.35, "赛钱箱")
	chk.call("q_late", G.dmg_mult, 1.1, 1.3, "手表")
	chk.call("q_disc", G.nuke_cd, 0.8, 0.84, "唱片")
	chk.call("q_grim", G.bomb_dmg, 1.39, 1.41, "魔导书")
	chk.call("q_tea", G.bomb_dmg, 1.14, 1.16, "热茶")
	chk.call("q_saya", func(): return G.reso_mult("slash"), 1.24, 1.26, "剑鞘")
	chk.call("q_hat", func(): return float(G.bomb_max()), 1.4, 1.6, "帽子")
	G.run.relics = []
	var mh: int = G.run.max_hearts
	G.add_relic("q_lunch")
	ok(G.run.max_hearts == mh + 1, "便当盒没加心")
	ok(all.size() == 12, "秘符少了 %d" % all.size())
	for x in [["weapon", "own_parry", "youmu"], ["weapon", "own_potion", "marisa"], ["skill", "h_note", "renko"], ["relic", "q_smoke", "mokou"]]:   # 详情页
		G.new_run(x[2], 0, 0)
		G.main.goto("rest")
		await wait(0.6)
		Bag.detail(G.main.screen, x[0], x[1])
		await wait(0.6)
		await snap("detail_" + x[1])
	for ch in W:   # 奖励页：重抽到出现自己的攻符为止
		G.new_run(ch, 0, 0)
		G.run.pos = 0
		var nm: String = Db.WEAPONS[W[ch]].name
		for i in 60:
			G.main.goto("reward", {"kind": "battle", "no_hit": false, "earned": 14, "shard": false, "loot": ""})
			await wait(0.05)
			if G.main.screen.find_children("*", "Label", true, false).any(func(l): return l.text.contains(nm)):
				break
		await wait(1.2)
		await snap("reward_" + ch)
