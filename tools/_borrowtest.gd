extends Node
## 开发用：十二种借来的符卡（--borrowtest [--only=freeze]）。量每种 1/2/3 格对单个 Boss 的伤害，和角色自己的比 → /tmp/borrow/*.png
var bad := 0
var shots_on := DisplayServer.get_name() != "headless"
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("BORROWTEST 失败 ", s)
func snap(n: String) -> void:
	if not shots_on:
		return
	RenderingServer.render_loop_enabled = true
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/borrow/%s.png" % n)
	RenderingServer.render_loop_enabled = false
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func _ready() -> void:
	run.call_deferred()

## 放一次 k 格，返回对 Boss 的伤害
func fire(id: String, k: int, tag: String) -> float:
	G.run.hearts = 5
	G.main.goto("battle", {"kind": "elite", "boss": "aya"})
	var b = G.main.screen
	await wait(2.2)
	b.state = "play"
	var e = b.enemies.list[0]
	e.hp = 90000.0; e.max_hp = 90000.0; e.pause = 0.0; e.spell_t = 0.0
	G.run.weapons = []
	b.player.position = Vector2(100, b.field_h - 60.0)
	G.run.bomb = float(k)
	b._dmg.clear()
	b.use_bomb()
	ok(b.bombs == 1, "%s %d 格没有放出来" % [id, k])
	for i in 4:
		await wait([0.35, 0.45, 0.6, 0.8][i])
		if k == 2:
			await snap("%s_%d" % [tag if tag != "own" else "%s%d" % [id, G.run.kit], i])
	await wait(5.2)
	ok(not b.borrow.active() and not b.bomb_c.active(), "%s %d 格 7 秒后还没结束" % [id, k])
	var d: float = 90000.0 - e.hp
	return d

func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/borrow")
	G.dev_god = true
	RenderingServer.render_loop_enabled = false
	var only := ""
	var who := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.trim_prefix("--only=")
		if a.begins_with("--char="):
			who = a.trim_prefix("--char=")
	if only in ["", "own"] and not OS.get_cmdline_user_args().has("--fast"):
		for ch in Db.CHARS:
			if who != "" and who != ch:
				continue
			for kit in [2] if who != "" else [0, 1, 2]:
				var r := []
				for k in [1, 2, 3]:
					G.new_run(ch, 0, kit)
					r.append(int(await fire(ch, k, "own")))
				ok(r[0] > 0 and r[2] > r[0], "%s/%d 伤害不对 %s" % [ch, kit, r])
				print("BORROWTEST 自己的 %s/%d %s" % [ch, kit, r])
	for id in Borrow.LIST:
		if only != "" and not only.split(",").has(id):
			continue
		var r := []
		for k in [1, 2, 3]:
			G.new_run("reimu")
			G.run["borrow"] = id
			r.append(int(await fire(id, k, id)))
		ok(r[0] > 0 and r[2] > r[0], "%s 伤害不对 %s" % [id, r])
		print("BORROWTEST %s %s" % [id, r])
	for bid in Db.LOOT:
		ok(Borrow.OF.has(bid), "%s 没有可借的符卡" % bid)
	for bid in Borrow.OF:
		ok(Db.LOOT.has(bid) and Borrow.LIST.has(Borrow.OF[bid]), "%s 不是章末 Boss" % bid)
	G.new_run("marisa")
	G.run.skills = ["m_final"]
	G.run.pos = 0
	G.main.goto("reward", {"kind": "boss", "earned": 30, "no_hit": false, "boss_id": "cirno", "loot": "l_ice"}); await wait(1.4); await snap("ui")
	ok(G.main.screen._choices.size() == 4, "奖励里应该有四项")
	G.main.screen._choices[3].call(); await wait(1.4)
	ok(G.borrowed() == "freeze" and G.main.screen_name != "reward", "没有借到")
	ok(not G.skill_ok("m_spark_plus"), "借了以后不该再出现改自己符卡的秘符")
	G.main.goto("map"); await wait(1.0)
	Bag.open(G.main.screen); await wait(0.8); await snap("bag")
	print("BORROWTEST 完成，失败 %d 条" % bad)
	get_tree().quit()
