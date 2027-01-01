extends Node
## 开发用（--backtest）：在每个会弹出选择的地方按手机返回键，看会不会漏掉选择、占到便宜或者卡住
var bad := 0
func _ready() -> void:
	run.call_deferred()
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/bk_%s.png" % n)
func ovs() -> Array:
	return get_tree().get_nodes_in_group("overlay").filter(func(o): return not o.is_queued_for_deletion())
func back() -> void:
	G.main.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await wait(0.3)
func ok(c: bool, what: String) -> void:
	if not c:
		bad += 1
		print("BACKTEST 失败 ", what)
func fresh() -> void:
	G.new_run("reimu")
	G.meta.tips["all"] = true
	G.run.floor = 3
	G.run.erase("quest")
	G.run.erase("opened")
func run() -> void:
	G.bot = false
	G.dev_god = true
	# Lv3 的方向：返回键关不掉
	fresh()
	G.run.weapons[0].lv = 3
	G.main.goto("map")
	await wait(1.5)
	ok(ovs().size() == 1, "Lv3 没有弹出选择")
	await back()
	ok(ovs().size() == 1 and not G.run.weapons[0].has("br"), "Lv3 的选择被返回键关掉了")
	# 使魔复制：选到一半退出，回来还要再问
	fresh()
	G.run.weapons.append({"id": "familiar", "lv": 3, "cd": 0.0, "br": 1})
	G.main.goto("map")
	await wait(1.5)
	ok(ovs().size() == 1, "使魔没有问复制哪张")
	await back()
	ok(ovs().size() == 1, "使魔的复制被返回键关掉了")
	# 能力卡带多了：一定要挑一张
	fresh()
	G.run.cards = ACard.LIST.keys().slice(0, ACard.cap() + 1)
	G.main.goto("map")
	await wait(1.5)
	await back()
	ok(ovs().size() == 1, "能力卡带多了也能关掉")
	# 神社：拜托完按返回键，不能再歇一次
	for who in Host.LIST:
		fresh()
		G.run.money = 500
		G.run.hearts = 1
		G.main.goto("rest")
		await wait(0.4)
		if Host.why_not(who) != "":
			continue
		G.main.screen._ask(who)
		await wait(0.2)
		if ovs().is_empty():
			continue
		await back()
		await wait(0.5)
		ok(ovs().is_empty(), "神社的谢礼关不掉 " + who)
		var again: Array = G.main.screen.find_children("*", "Button", true, false).filter(func(b): return not b.disabled and b.find_children("*", "Label", true, false).any(func(l): return l.text.begins_with("休息（回复") or l.text.begins_with("祈愿")))
		ok(again.is_empty(), "神社按返回键能再歇一次 " + who)
	# 每个界面连按几下返回键：不报错、不留下暂停
	for s in ["map", "shop", "rest", "event", "chest", "fair", "codex", "chars", "gallery", "rules", "forge", "riddle", "photos"]:
		fresh()
		G.main.goto(s)
		await wait(0.5)
		if s == "map":
			await back()
			ok(ovs().size() == 1, "地图按返回键没有菜单")
			await back()
			ok(ovs().is_empty(), "地图的菜单关不掉")
		else:
			await back()
			if G.main.screen_name != "title":   # 标题再按就退出游戏了
				await back()
		ok(not get_tree().paused, s + " 按完返回键还停着")
	# 连点两下：第二下不会落到刚打开的地图上；过一会儿再点就能进
	fresh()
	G.run.floor = 0
	G.run.pos = -1
	for late in [false, true]:
		G.main.goto("map")
		await wait(0.6 if late else 0.05)
		var m = G.main.screen
		var at: Vector2 = m.node_pos(G.run.map[m.reachable()[0]])
		for down in [true, false]:
			var ev := InputEventScreenTouch.new()
			ev.pressed = down
			ev.position = get_viewport().get_final_transform() * at
			Input.parse_input_event(ev)
			await wait(0.05)
		ok((G.main.screen_name != "map") == late, "连点两下误进了房间" if not late else "地图上点房间没反应")
	# 战斗：按着能力卡时暂停，回来手指要清掉
	fresh()
	G.main.goto("battle", {"kind": "battle"})
	await wait(3.0)
	var b = G.main.screen
	b.card_finger = 0
	b.btn_finger = 1
	b.move_finger = 2
	await back()
	ok(get_tree().paused and b.card_finger == -1 and b.btn_finger == -1 and b.move_finger == -1, "暂停时手指没清掉")
	Bag.open(ovs()[0])   # 暂停里再开一层：返回键只关上面那层
	await back()
	ok(get_tree().paused and ovs().size() == 1, "暂停里开行囊，按返回键直接继续打了")
	await back()
	ok(get_tree().paused and ovs().is_empty(), "继续以后应该先停着等手指")
	await wait(0.4); await snap("ready_up")
	var t0: float = G.battle_t
	var was_p: Vector2 = b.player.position
	var ev := InputEventScreenTouch.new()
	ev.index = 0; ev.pressed = true
	ev.position = get_viewport().get_final_transform() * Vector2(60, 250)
	Input.parse_input_event(ev)
	await wait(0.1)
	ok(not get_tree().paused and b.move_finger == 0, "手指按下来没有继续 %s %s" % [get_tree().paused, b.move_finger])
	ok(b.player.position.distance_to(was_p) < 30.0 and G.battle_t >= t0, "按下来时人物跳走了")
	await wait(0.3)
	ok(b.find_children("*", "Control", true, false).filter(func(q): return q.has_method("_input") and q.get("battle") == b).is_empty(), "提示没收掉")
	for on in [false, true]:   # 双指放符
		G.meta.settings["tap2"] = on
		G.run.bomb = 2.0
		ev = InputEventScreenTouch.new()
		ev.index = 1; ev.pressed = true
		ev.position = get_viewport().get_final_transform() * Vector2(150, 120)
		Input.parse_input_event(ev)
		await wait(0.15)
		ok((G.run.bomb < 1.9) == on, "双指放符 %s 符卡槽 %s" % [on, G.run.bomb])
	G.meta.settings["tap2"] = false
	var so := UI.open_settings(G.main.screen)
	await wait(0.4); await snap("settings"); so.close()
	b.move_finger = -1
	# 结算画面「再来一局」：每种玩法都照刚才那局重新开始
	for mode in ["easy", "daily", "riddle", "rush", "extra3", "plain"]:
		G.meta.wins = 0 if mode == "easy" else 3
		G.meta.runs = 5
		match mode:
			"easy": G.new_run("sanae", 0, 1)
			"daily": G.new_daily(G.daily_info(G.today()))
			"riddle": Riddles.start(Riddles.LIST[0][0], "marisa", 0)
			"rush": G.main.start_rush("youmu", 1)
			"extra3": G.main.start_rush("reimu", 0, "extra3")
			"plain": G.new_run("mokou", 3, 2)
		await wait(0.4)
		var was := [G.run.char, G.run.kit, G.asc(), G.run.get("daily", {}).get("rules", []), G.run.get("rush", {}).get("key", ""), G.run.has("rush")]
		G.run.kills = 99
		G.main.goto("result", {"win": false})
		await wait(0.6)
		await snap("again_" + mode)
		G.main.screen._again()
		await wait(0.6)
		if mode == "easy":
			ok(ovs().size() == 1, "没赢过的人没有问要不要换轻松")
			await snap("again_ask")
			G.main.again(-1)
			was[2] = -1
			await wait(0.6)
		ok(G.main.screen_name != "result" and G.run.kills == 0 and was == [G.run.char, G.run.kit, G.asc(), G.run.get("daily", {}).get("rules", []), G.run.get("rush", {}).get("key", ""), G.run.has("rush")], "再来一局不对：" + mode)
	print("BACKTEST 完成，失败 %d 条" % bad)
	get_tree().quit()
