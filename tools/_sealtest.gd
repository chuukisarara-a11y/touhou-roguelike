extends Node
## 开发用：v0.63 的机制秘符逐张检查效果并截图（--sealtest）→ /tmp/seal/*.png
var bad := 0
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("SEALTEST 失败 ", s)
func snap(n: String) -> void:
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("/tmp/seal/%s.png" % n)
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func _ready() -> void:
	run.call_deferred()

func start(ws: Array, ss: Array, ch := "reimu"):
	G.new_run(ch)
	G.next_chapter()
	G.run.weapons = ws.map(func(x): return {"id": x, "lv": 3, "br": 0, "cd": 0.0})
	G.run.skills = ss
	G.main.goto("battle", {"kind": "battle"})
	return G.main.screen

func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/seal")
	G.dev_god = true
	# 镭射烧弹
	var b = start(["laser"], ["ls_burn"], "marisa")
	await wait(1.0)
	b.fams.heat = 3.0
	for i in 6:
		b.bullets.add(b.player.position + Vector2(0, -60.0 - i * 18.0), Vector2(0, 1), 0, 0)
	await wait(0.1)
	var n0: int = b.bullets.list.size()
	for i in 12:
		b.fams.heat = 3.0
		await wait(0.1)
	ok(b.bullets.list.filter(func(x): return absf(x.pos.x - b.player.position.x) < 4.0).size() < 3, "光热烧却没烧掉弹 %d" % n0)
	# 星座
	b = start(["star"], ["st_const"], "marisa")
	await wait(1.6)
	var c: Vector2 = Vector2(100, 120)
	b.bullets.add(c, Vector2(0, 1), 1, 0)
	await wait(0.1)
	b.sealfx.star_n = 0
	b.sealfx.stars = [c + Vector2(-50, 40), c + Vector2(50, 40)]
	for i in 5:
		b.sealfx.on_star(c + Vector2(0, -50))
	ok(b.sealfx.tri.size() >= 1, "星座没连起来")
	ok(not b.bullets.list.any(func(x): return not x.dead and x.pos.distance_to(c) < 3.0), "星座里的弹没消")
	await snap("st_const")
	# 废线列车
	b = start(["rift"], ["rf_train"], "renko")
	await wait(2.0)
	b.fams.hole = {"pos": Vector2(120, 160), "t": 0.05, "absorbed": 4}
	await wait(0.55)
	ok(b.sealfx.trains.size() == 1, "列车没开")
	await snap("rf_train")
	await wait(1.2)
	ok(b.sealfx.trains.is_empty(), "列车没开走")
	# 时间倒流
	b = start(["knife"], ["kn_back"])
	await wait(0.6)
	ok(b.shots.list.any(func(s): return s.kind == "knife" and s.back), "飞刀不会折返")
	# 冰凌
	b = start(["ice"], ["ic_spike"])
	await wait(1.4)
	for i in 7:
		b.sealfx.on_freeze()
	ok(b.sealfx.ice == 5, "冰凌上限")
	await wait(0.1)
	await snap("ic_spike")
	b.bullets.add(b.player.position + Vector2(0, -14), Vector2(0, 5), 0, 0)
	var least := 5
	for i in 25:   # 挡掉一颗之后，冰系攻符可能马上又补回来，所以一路看最少的时候
		await wait(0.02)
		least = mini(least, b.sealfx.ice)
	ok(least == 4, "冰凌没挡弹 %d" % least)
	# 余火
	b = start(["fire"], ["fr_ember"], "mokou")
	await wait(2.2)
	b.sealfx.ember(Vector2(70, 180)); b.sealfx.ember(Vector2(130, 220))
	b.bullets.add(Vector2(70, 180), Vector2(0, 1), 0, 0)
	await wait(0.4)
	ok(not b.bullets.list.any(func(x): return not x.dead and x.pos.distance_to(Vector2(70, 180)) < 4.0), "余火没烧掉弹")
	await snap("fr_ember")
	# 红雾
	b = start(["bat"], ["bt_mist"], "remilia")
	await wait(1.0)
	b.fams.bat_frenzy = 5.0
	var bl = b.bullets.add(Vector2(20, 100), Vector2(0, 40), 0, 0)
	await wait(0.2)
	var y0: float = bl.pos.y
	await wait(1.0)
	ok((bl.pos.y - y0) < bl.vel.y * 0.85, "红雾没减速")
	# 节拍、寸步不让、行云流水、渐入佳境
	b = start(["amulet"], ["n_beat", "n_push", "n_clean", "n_chain", "n_point"])
	await wait(0.5)
	b.sealfx.beat_t = 0.05
	await wait(0.3)
	ok(G.beat_on, "没打拍子")
	await snap("n_beat")
	G.push_k = 0.0; G.clean_t = 0.0
	var m0 := G.dmg_mult()
	G.push_k = 1.0
	ok(G.dmg_mult() > m0 + 0.35, "寸步不让")
	G.push_k = 0.0; G.clean_t = 65.0
	ok(G.dmg_mult() > m0 + 0.3, "行云流水")
	var bm0 := G.bomb_dmg()
	G.run.bomb = 1.0
	b.use_bomb()
	ok(G.bomb_dmg() > bm0 * 1.25, "渐入佳境")
	b.sealfx.on_point(); b.sealfx.on_point()
	ok(b.shots._new.any(func(s): return s.src == "n_point"), "灵点飞弹")
	b._apply_hit()
	ok(G.clean_t == 0.0, "被弹后行云流水没清零")
	# 破财消灾
	b = start(["amulet"], ["n_coin"])
	await wait(0.5)
	G.dev_god = false
	G.run.money = 120
	var h0: int = G.run.hearts
	b.player.invuln = 0.0
	b.player_hit()
	ok(G.run.money == 70 and G.run.hearts == h0 and b.hits == 0, "破财消灾 %d %d" % [G.run.money, G.run.hearts])
	b.player.invuln = 0.0
	b.player_hit()
	b.db_t = 0.0
	ok(G.run.money == 70, "破财消灾一场用了两次")
	G.dev_god = true
	await wait(0.3)
	await snap("n_coin")
	print("SEALTEST 完成，%d 处失败" % bad)
	get_tree().quit()
