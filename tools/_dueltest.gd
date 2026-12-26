extends Node
## 开发用：符卡对决、交情（--dueltest）→ /tmp/duel/*.png
var bad := 0
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("DUELTEST 失败 ", s)
func snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/duel/%s.png" % n)
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func _ready() -> void:
	run.call_deferred()
func fight() -> Node:
	G.new_run("reimu")
	G.main.goto("battle", {"kind": "boss"})
	return G.main.screen
func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/duel")
	G.dev_god = true
	var b = fight()
	while b.boss == null:
		await get_tree().process_frame
	G.run.bomb = 1.0
	G.run.weapons = []
	ok(not b.duel_open(), "没有名字的阶段不能对决")
	b.boss.hurt(b.boss.max_hp * 2.0, b)   # 打到第一张符卡
	while b.boss.phase_name() == "":
		await get_tree().process_frame
		if b.boss.pause <= 0.0:
			b.boss.hurt(b.boss.max_hp * 2.0, b)
	ok(not b.duel_open(), "宣言的时候还打不到她，窗口不该开")
	while b.boss.pause > 0.0:
		await get_tree().process_frame
	await wait(0.5)
	ok(b.duel_open(), "宣言完了应该能对决")
	await snap("open")
	var ek: float = b.boss.ease_k
	b.use_bomb()
	ok(is_equal_approx(b.db_power, b.DUEL_POWER), "对决的威力不对 %s" % b.db_power)
	ok(b.boss.ease_k < ek, "对决后她的出弹没有变慢")
	ok(int(G.run.get("duels", 0)) == 1 and not b.duel_open(), "同一张符卡只能对决一次")
	await wait(0.35); await snap("clash")
	b.boss.spell_t = 0.0
	b.boss.tm.erase("duel")
	b.boss.spell_t = 5.0
	ok(not b.duel_open(), "过了时间不能对决")
	b.boss.hurt(b.boss.max_hp * 2.0, b)
	ok(b.boss.dead or not b.boss.tm.has("duel"), "换符卡后应该重新能对决")
	# 交情
	for id in Allies.LIST:
		ok(Bonds.LIST.has(id) and Bonds.LIST[id].s.size() == Bonds.NEED.size(), "%s 没有交情" % id)
	G.meta["allies"] = {"cirno": 6, "aya": 3, "nue": 1, "yuugi": 2, "mamizou": 7}
	ok(Bonds.open_n("cirno") == 3 and Bonds.open_n("yuugi") == 1 and Bonds.open_n("tewi") == 0, "段数不对")
	load("res://scripts/screens/codex.gd").tab = 5
	G.main.goto("codex"); await wait(1.4); await snap("bonds")
	var longest := ""
	var hh := 0.0
	for id in Bonds.LIST:   # 最长的那位也要放得下
		var h := 0.0
		for t in Bonds.LIST[id].s:
			h += UI.text_h(t, G.FIELD_W - 24.0) + 8.0
		if h > hh:
			hh = h
			longest = id
	ok(92.0 + hh <= 356.0 - 16.0, "%s 的交情太长 %d" % [longest, hh])
	G.meta.allies[longest] = 6
	G.main.screen._bond_detail(longest); await wait(0.6); await snap("bond_long")
	G.main.goto("codex"); await wait(1.0)
	G.main.screen._bond_detail("yuugi"); await wait(0.6); await snap("bond_part")
	G.new_run("reimu")
	Allies.take("aya")
	G.meta.allies["aya"] = 5
	for i in Allies.BATTLES:
		Allies.after_battle()
	ok(G.run.get("ally_story", "") == "aya", "满 6 程时应该提一句")
	G.main.goto("map"); await wait(1.6); await snap("bye")
	G.run.pos = 0
	G.main.goto("ally"); await wait(1.4)
	G.main.screen._take("cirno"); await wait(0.8); await snap("again")
	print("DUELTEST 完成，失败 %d 条" % bad)
	get_tree().quit()
