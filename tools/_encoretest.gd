extends Node
## 开发用：「再来一张」（--encoretest）。成功、失败、超时三种结果，中途退出的存档 → /tmp/encore/*.png
var bad := 0
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("ENCORETEST 失败 ", s)
func snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/encore/%s.png" % n)
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func _ready() -> void:
	run.call_deferred()

## 走到加演的战斗里，等她能被打到
func start(boss := "cirno") -> Node:
	G.new_run("reimu")
	G.run.pos = 0
	G.run.hearts = 3
	G.main.goto("reward", {"kind": "boss", "earned": 30, "no_hit": false, "hits": 2, "boss_id": boss, "loot": Db.LOOT[boss]})
	await wait(0.8)
	ok(G.run.hearts == G.run.max_hearts, "打赢 Boss 应该回满")
	if boss == "cirno":
		await snap("offer")
	G.main.screen._ask_encore()
	await wait(0.4)
	if boss == "cirno":
		await snap("ask")
	G.main.screen._go_encore()
	await wait(0.5)
	var b = G.main.screen
	while b.boss == null or b.boss.pause > 0.0:
		await get_tree().process_frame
	ok(b.boss.phases.size() == 1 and b.boss.phase_name() != "", "加演应该只有一张符卡")
	return b

func back() -> void:
	while G.main.screen_name != "reward":
		await get_tree().process_frame
	await wait(0.5)

func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/encore")
	var b = await start()
	var sv: Dictionary = G.load_run_data() if G.has_method("load_run_data") else {}
	G.run.bomb = 2.0
	b.use_bomb()
	ok(G.run.bomb >= 2.0, "加演里不能放符卡")
	ok(not b.duel_open(), "加演里没有对决")
	b.player.invuln = 99.0
	await wait(2.5); await snap("play")
	b.boss.hurt(999999.0, b)
	await wait(0.4); await snap("won")
	await back()
	ok(G.main.screen.info.encore == "win", "打完应该算成功")
	await snap("two")
	var m0: int = G.run.money
	var n0: int = G.run.relics.size()
	ok(G.main.screen._choices.size() == 4, "成功后应该有四样")
	G.main.screen._choices[0].call(); await wait(0.4); await snap("second")
	ok(G.main.screen_name == "reward" and G.main.screen._choices.size() == 3, "选完一样还能再选一样")
	G.main.screen._choices[2].call(); await wait(0.6)
	ok(G.main.screen_name == "reward" and G.main.screen._choices.size() == 3, "没有刻印那一步")
	G.main.screen._choices[0].call(); await wait(0.6)
	ok(G.run.relics.size() == n0 + 1 and G.borrowed() == "freeze", "两样没有都拿到")
	ok(G.main.screen_name != "reward" and G.run.money == m0, "没有往下走，或者多给了钱")
	b = await start("shou")
	var h0: int = G.run.hearts
	b.player.invuln = 0.0
	b.player_hit()
	ok(b.state == "won" and not b.encore_ok and G.run.hearts == h0, "碰到应该结束、不扣心")
	await wait(0.4); await snap("hit")
	await back(); await snap("fail")
	ok(G.main.screen.info.encore == "fail" and G.main.screen._choices.size() == 3, "失败后应该剩三样 %d" % G.main.screen._choices.size())
	b = await start("junko")
	b.player.invuln = 99.0
	b.boss.spell_t = b.boss.time_limit() - 0.1
	await wait(0.5)
	ok(b.encore_ok and b.state == "won", "撑到时间应该算成功")
	await back()
	b = await start("sakuya")   # 演到一半退出
	G.main.goto("title"); await wait(0.5)
	G.main.continue_run(); await wait(1.0)
	ok(G.main.screen_name == "reward" and G.main.screen.info.get("encore", "") == "fail", "中途退出应该算没演成，现在在 %s" % G.main.screen_name)
	for id in Db.LOOT:   # 每位章末 Boss 的每张都开得起来
		G.new_run("reimu")
		G.run.pos = 0
		var ph: Array = Db.BOSSES[id].phases
		for i in ph.size():
			if ph[i].name == "":
				continue
			G.main.goto("battle", {"kind": "boss", "boss": id, "encore": i, "back": {"kind": "boss"}})
			await wait(0.25)
			ok(G.main.screen.encore == i, "%s 第 %d 张开不起来" % [id, i])
	print("ENCORETEST 完成，失败 %d 条" % bad)
	get_tree().quit()
