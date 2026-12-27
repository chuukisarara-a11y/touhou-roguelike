extends Node
## 开发用：能力卡（v0.92）逐张检查、按钮手势、奖励、商店、行囊、带多了要丢（--acardtest）→ /tmp/acard/*.png
var bad := 0
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("ACARDTEST 失败 ", s)
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func snap(n: String) -> void:
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("/tmp/acard/%s.png" % n)
func _ready() -> void:
	run.call_deferred()

func start(ids: Array):
	G.new_run("reimu", 0, 0)
	G.run.floor = 3
	G.run.weapons = []
	G.run["cards"] = ids.duplicate()
	G.main.goto("battle", {"kind": "battle"})
	var b = G.main.screen
	b.waves = [[]]
	b.wave_i = 0
	b.pending = [{"t": 999.0, "kind": "fairy", "move": {"type": "hover", "tx": 100, "ty": 50, "stay": 9.0}}]
	await wait(1.6)
	b.state = "play"
	b.player.position = Vector2(100, b.field_h - 90.0)
	b.enemies.list.clear()
	var e = b.enemies.spawn("bigfairy", {"type": "hover", "tx": 100, "ty": 60, "stay": 60.0}, 900.0)
	e.pos = Vector2(100, 60)
	e.vel = Vector2.ZERO
	await wait(0.1)
	return b

func rain(b, n: int, c := Vector2(100, 150), r := 60.0) -> void:
	for i in n:
		b.bullets.add(c + Vector2.from_angle(TAU * i / n) * r * (0.5 + 0.5 * (i % 3) / 2.0), Vector2(0, 0.5), i % 3, i % 8, "ac")
	await wait(0.05)

func live(b) -> int:
	return b.bullets.list.filter(func(x): return not x.dead and x.tag == "ac").size()

func touch(pos: Vector2, down: bool, idx := 0) -> void:
	var ev := InputEventScreenTouch.new()
	ev.index = idx
	ev.pressed = down
	ev.position = pos
	G.main.screen._input(ev)

func drag(pos: Vector2, rel: Vector2, idx := 0) -> void:
	var ev := InputEventScreenDrag.new()
	ev.index = idx
	ev.position = pos
	ev.relative = rel
	G.main.screen._input(ev)

func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/acard")
	G.dev_god = true
	G.meta.wins = maxi(1, G.meta.wins)   # 新存档的头两场不掉卡
	for id in ACard.LIST:
		if G.tex(id) == null:
			ok(false, "没有图标 " + id)
	var dmg := {}
	var only := ""   # --only=ac_ice,ac_frog：只看这几张
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.trim_prefix("--only=")
	for id in ACard.LIST:
		if only != "" and not id in only.split(","):
			continue
		var b = await start([id])
		var fang: bool = id == "ac_fang"
		if fang:
			b.player.position = Vector2(100, 120)
		var e = b.enemies.list[0]
		var hp0: float = e.hp
		G.run.hearts = 2
		G.run.bomb = 1.0
		G.run.money = 80
		var money: int = G.run.money
		await rain(b, 60, b.player.position + Vector2(0, -50), 60.0)
		if id != "ac_mallet":
			await rain(b, 40, Vector2(100, 110), 40.0)
		var n0 := live(b)
		ok(b.cards.use(0), "用不出来 " + id)
		ok(ACard.held().is_empty() or id == "ac_blank", "用完还在 " + id)
		await wait(0.25 if fang or id == "ac_drum" or id == "ac_mallet" else 0.45)
		await snap(id)
		await wait(1.6)
		if id in ["ac_sun", "ac_moon", "ac_lily", "ac_stone"]:
			await snap(id + "_2")
			await wait(3.6)
		dmg[id] = int(hp0 - e.hp)
		match id:
			"ac_ice", "ac_frog", "ac_doll": ok(dmg[id] > 60 and live(b) < n0 + int(id == "ac_doll"), "%s 伤害 %d 弹 %d→%d" % [id, dmg[id], n0, live(b)])
			"ac_geta":
				ok(b.player.geta and b.bullets.list.all(func(x): return x.dead or x.pos.distance_to(b.player.position) > 24.0), "木屐没吹开")
				ok(b.player.hit_r() < b.player.HIT_RADIUS * 0.6, "判定没变小")
			"ac_turtle": ok(e.stun_t > 0.5, "恐吓 %.1f" % e.stun_t)
			"ac_blank":
				ok(ACard.held().size() == 2 and not ACard.held().has("ac_blank"), "空白卡 %s" % [ACard.held()])
			"ac_ufo":
				ok(live(b) < n0, "飞碟没收弹")
				await wait(12.6)
				ok(b.cards.its.is_empty() and G.run.money > money, "飞碟没走 / 没给钱")
			"ac_centi":
				ok(G.centi > 0.01, "蜈蚣没涨")
				b.cards.on_hit()
				ok(G.centi < 0.01, "被弹没清零")
			"ac_usagi":
				var luck := 0
				for i in 400:
					luck += int(b.cards.guard())
				ok(luck > 110 and luck < 210, "兔脚 %d/400" % luck)
			"ac_coin":
				G.run.money = 80
				ok(b.cards.guard() and G.run.money == 50 and b.cards.guard() and G.run.money == 5 and not b.cards.guard(), "付钱 %d" % G.run.money)
			"ac_drum": ok(live(b) < n0 and e.hp < hp0, "大鼓")
			"ac_mallet": ok(G.run.money > money and live(b) < n0 / 2, "万宝槌 %d→%d 钱%d" % [n0, live(b), G.run.money - money])
			"ac_vial": ok(G.run.bomb >= 1.99, "标本瓶")
			"ac_rice": ok(G.rice and b.cards.why_not(id) != "", "麦饭")
			"ac_halo": ok(live(b) < n0 * 0.4, "威光 %d→%d" % [n0, live(b)])
			"ac_moon", "ac_sun", "ac_fang", "ac_lily": ok(dmg[id] > 100, "%s 伤害 %d" % [id, dmg[id]])
			"ac_tail": ok(G.run.hearts == 4, "不死鸟之尾")
			"ac_hat": ok(b.player.invuln > 3.0, "小石子帽子")
			"ac_stone":
				await rain(b, 20, b.cards.its[0].p, 8.0) if not b.cards.its.is_empty() else null
				await wait(0.1)
				ok(not b.cards.its.is_empty(), "要石太早消失")
				await wait(4.0)
				ok(b.cards.its.is_empty(), "要石没有消失")
			"ac_psy":
				ok(dmg[id] > 10, "念力没有弹回去 %d" % dmg[id])
			"ac_med":
				G.dev_god = false
				b.player.invuln = 0.0
				b.player_hit()
				ok(G.run.hearts == 2 and b.cards.guard_n == 1, "药没有挡住")
				b.player.invuln = 0.0
				b.player_hit()
				ok(b.cards.guard_n == 0 and G.run.hearts == 2, "药第二次")
				G.dev_god = true
			"ac_ghost":
				await rain(b, 20, b.player.position, 40.0)
				var n1 := live(b)
				for i in 5:
					b.on_graze(b.player.position)
				ok(live(b) <= n1 - 4, "亡灵没变蝴蝶")
				await wait(0.3)
				await snap("ac_ghost_2")
			"ac_gap":
				b.player.position.x = 8.0
				b.player.touch_delta = Vector2(-6, 0)
				await wait(0.05)
				ok(b.player.position.x > 150.0, "没有穿过去 %.0f" % b.player.position.x)
				await snap("ac_gap_2")
	print("ACARDTEST 伤害（第一章，敌人在正上方） ", dmg)
	if only != "":
		print("ACARDTEST 完成，失败 %d 条" % bad)
		get_tree().quit()
		return
	# 相关的秘符
	var cb = await start(["ac_vial", "ac_drum"])
	G.run.skills = ["c_combo", "c_again"]
	G.run.bomb = 0.0
	var d0 := G.dmg_mult()
	cb.cards.use(0)
	ok(absf(G.dmg_mult() - d0 - 0.35 * 1.15) < 0.01, "卡组连击 %.2f→%.2f" % [d0, G.dmg_mult()])
	var again := 0
	for i in 200:
		G.run["cards"] = ["ac_drum"]
		cb.cards.back.clear()
		cb.cards._cd = 0.0
		cb.cards.use(0)
		again += ACard.held().size()
	ok(again > 50 and again < 110, "再版 %d/200" % again)
	ok(cb.cards.use(0) == false or ACard.held().size() <= 1, "再版只回来一次")
	# 手势
	var b = await start(["ac_vial", "ac_drum"])
	G.run.bomb = 0.0
	G.touch_mode = true
	var c0: Vector2 = b.hud.card_rects[0].get_center()
	touch(c0, true)
	drag(c0 + Vector2(20, -20), Vector2(20, -20))
	drag(c0 + Vector2(30, -30), Vector2(10, -10))
	touch(c0 + Vector2(30, -30), false)
	ok(ACard.held().size() == 2, "拖动误用了卡")
	touch(Vector2(100, 200), true, 0)
	touch(c0, true, 1)
	touch(c0, false, 1)
	ok(ACard.held() == ["ac_drum"] and G.run.bomb >= 0.99, "第二根手指点不动卡")
	ok(b.move_finger == 0, "移动的手指丢了")
	touch(Vector2(100, 200), false, 0)
	await snap("hud")
	G.meta.settings["left"] = true
	b.hud.layout()
	await wait(0.1)
	await snap("hud_left")
	G.meta.settings["left"] = false
	G.touch_mode = false
	# 和别的按钮、系列计量摆在一起（两种惯用手）
	for lf in [false, true]:
		G.meta.settings["left"] = lf
		G.new_run("reimu", 0, 0)
		G.run.chapter = 2
		G.run.relics = ["cardbook"]
		G.run.weapons = [{"id": "needle", "lv": 3, "cd": 0.0}, {"id": "yinyang", "lv": 2, "cd": 0.0}, {"id": "shanghai", "lv": 2, "cd": 0.0}, {"id": "star", "lv": 2, "cd": 0.0}].filter(func(w): return Db.WEAPONS.has(w.id))
		G.run["cards"] = ["ac_sun", "ac_lily", "ac_mallet"]
		G.main.goto("battle", {"kind": "boss", "boss": "momoyo"})
		await wait(6.0)
		await snap("boss_left" if lf else "boss")
		G.main.screen.cards.use(1)
		await wait(2.0)
		G.main.screen.cards.use(0)
		await wait(2.2)
		await snap("boss_left_2" if lf else "boss_2")
	G.meta.settings["left"] = false
	# 界面
	G.new_run("reimu", 0, 0)
	G.run["cards"] = ["ac_sun", "ac_hat", "ac_moon"]
	ok(ACard.cap() == 2, "上限")
	G.main.goto("map")
	await wait(0.8)
	await snap("trim")
	var ovs := get_tree().get_nodes_in_group("overlay")
	ok(ovs.size() == 1, "带多了没有问")
	var btns: Array = ovs[0].panel.get_children().filter(func(x): return x is Button)
	var m0: int = G.run.money
	if not btns.is_empty():
		btns[1].pressed.emit()
	await wait(0.2)
	ok(ACard.held() == ["ac_sun", "ac_moon"] and G.run.money == m0 + ACard.SELL, "丢卡 %s" % [ACard.held()])
	Bag.open(G.main.screen)
	await wait(0.2)
	await snap("bag")
	Bag.detail(G.main.screen, "acard", "ac_sun")
	await wait(0.2)
	await snap("detail")
	G.run["cards"] = []
	G.run.money = 500
	G.main.goto("shop")
	await wait(0.4)
	G.main.screen.tab = 2
	G.main.screen._show()
	await wait(0.1)
	await snap("shop")
	var its: Array = G.main.screen.items.filter(func(x): return x.card[0] == "acard")
	ok(its.size() == 2 and its[0].card[1] != its[1].card[1], "商店的卡")
	G.main.screen._buy(its[0])
	G.main.screen._buy(its[1])
	ok(ACard.held().size() == 2, "买卡")
	G.run.relics = []
	G.add_relic("cardbook")
	ok(ACard.cap() == 3 and ACard.held().size() == 3, "卡册")
	var hits := 0
	for i in 400:
		if ACard.drop({"kind": "battle"}) != "":
			hits += 1
	ok(hits > 100 and hits < 180, "掉率 %d/400" % hits)
	G.run["cards"] = []
	for sd in 40:
		G.rng.seed = sd
		G.main.goto("reward", {"kind": "elite", "no_hit": false, "hits": 1, "earned": 20})
		await wait(0.05)
		if not ACard.held().is_empty():
			break
	await wait(0.3)
	await snap("reward")
	for t in ["三张一包的卡", "没有寄件人的信封", "堇子的十连"]:
		var ev: Array = Db.EVENTS.filter(func(x): return x.title == t)
		ok(ev.size() == 1, "事件 " + t)
	G.run["cards"] = ["ac_sun"]
	ok(Ops.apply([["acsell", 40]])[0].contains("40") and ACard.held().is_empty(), "卖卡")
	Ops.apply([["acard", 3]])
	ok(ACard.held().size() == 3, "事件给卡")
	G.meta.codex["ac_sun"] = true
	load("res://scripts/screens/codex.gd").tab = 2
	G.main.goto("codex")
	await wait(0.3)
	G.main.screen.get_children().filter(func(x): return x is UI.Scroll)[0].scroll_by(-99999.0)
	await wait(0.2)
	await snap("codex")
	print("ACARDTEST 完成，失败 %d 条" % bad)
	get_tree().quit()
