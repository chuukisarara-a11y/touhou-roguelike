extends Node
## 开发用：v0.70「路上学来的」秘符逐张检查效果并截图（--wayfxtest）→ /tmp/wfx/*.png
var bad := 0
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("WAYFXTEST 失败 ", s)
func snap(n: String) -> void:
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("/tmp/wfx/%s.png" % n)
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
	DirAccess.make_dir_recursive_absolute("/tmp/wfx")
	G.dev_god = true
	# 后户
	var b = start(["amulet"], ["w_door"])
	await wait(1.8)
	b.wayfx.door_cd = 0.0
	var got := false
	var peak := 0
	for i in 60:
		await wait(0.05)
		if not b.wayfx.doors.is_empty():
			got = true
			peak = maxi(peak, b.wayfx.doors[0].n)
			if b.wayfx.doors[0].n == 3:
				await snap("w_door")
	ok(got and peak == 6, "后户 %d" % peak)
	ok(b._dmg.get("w_door", 0.0) > 0.0, "后户没打到")
	# 沉锚
	b = start(["amulet"], ["w_anchor"])
	await wait(1.6)
	var mine := []   # 只看自己放的这几颗
	for i in 6:
		mine.append(b.bullets.add(b.player.position + Vector2(0, -90.0 - i * 20.0), Vector2(0, 1), 0, 0))
	await wait(0.1)
	b.wayfx.on_combo(19)
	ok(b.wayfx.anchors.is_empty(), "19 连击就落锚")
	b.wayfx.on_combo(20)
	ok(b.wayfx.anchors.size() == 1, "没落锚")
	await wait(0.6)
	await snap("w_anchor")
	await wait(1.4)
	ok(b.wayfx.anchors.is_empty(), "锚没落完")
	ok(mine.all(func(x): return x == null or x.dead or not b.bullets.list.has(x)), "锚没压掉弹")
	# 阿吽
	b = start(["amulet"], ["w_breath"])
	await wait(0.5)
	b.wayfx.breath = 1.0
	await wait(0.1)
	ok(absf(G.way_k - 0.3) < 0.01 and G.way_graze == 1.0, "阿")
	await snap("w_breath")
	b.wayfx.breath = 5.0
	await wait(0.1)
	ok(G.way_k < 0.01 and G.way_graze == 2.0, "吽")
	# 梵钟
	b = start(["amulet"], ["w_gong"])
	await wait(1.8)
	b.wayfx.hits = 107
	b.wayfx.hit_at = 0.0
	b.wayfx.on_dealt()
	ok(b.wayfx.gong > 0.0 and b.bullet_slow_t > 0.5, "钟没响")
	ok(b.wayfx.hits < 20, "钟声自己算进命中了")
	await wait(0.25)
	await snap("w_gong")
	# 飞碟
	b = start(["amulet"], ["w_ufo"])
	await wait(0.8)
	for i in 6:
		b.on_power()
	ok(not b.wayfx.ufo.is_empty(), "飞碟没来")
	for i in 14:
		b.bullets.add(Vector2(20 + i * 12, b.field_h * 0.52 + (i % 3 - 1) * 20.0), Vector2(0, 0.5), 0, 0)
	await wait(2.2)
	await snap("w_ufo")
	ok(b.wayfx.ufo.is_empty() or b.wayfx.ufo.got > 2, "飞碟没吸弹")
	await wait(4.0)
	ok(b.wayfx.ufo.is_empty(), "飞碟没走")
	# 四季
	b = start(["amulet"], ["w_season"])
	await wait(0.6)
	for i in 4:
		b.wayfx.t = i * 5.0 + 0.2
		var bm: float = G.run.bomb
		var bl = b.bullets.add(Vector2(20, 60), Vector2(0, 40), 0, 0)
		await wait(0.5)
		if i == 0:
			ok(G.run.bomb > bm, "春没充能")
		ok((G.way_k > 0.2) == (i == 1), "夏的伤害")
		if i == 3:
			ok(bl.pos.y - 60.0 < bl.vel.y * 0.52 * 0.93, "冬没减速 %.1f" % (bl.pos.y - 60.0))
		await snap("w_season%d" % i)
	# 回声
	b = start(["amulet"], ["w_echo"])
	await wait(1.6)
	G.run.bomb = 1.0
	b.use_bomb()
	ok(b.wayfx.echo_t > 2.0, "没有回声")
	await wait(2.8)
	ok(b.wayfx.echo_t <= 0.0, "回声没响")
	await snap("w_echo")
	# 地藏
	b = start(["amulet"], ["w_jizo"])
	await wait(0.6)
	Input.action_press("slow")
	await wait(1.8)
	Input.action_release("slow")
	ok(not b.wayfx.jizo.is_empty(), "地藏没立起来")
	await snap("w_jizo")
	if not b.wayfx.jizo.is_empty():
		var at: Vector2 = b.wayfx.jizo.at
		for i in 8:
			b.bullets.add(at + Vector2(0, -30), Vector2(0, 90), 0, 0)
		await wait(0.8)
		ok(b.wayfx.jizo.is_empty(), "挡满了地藏还在")
	# 骰子
	b = start(["amulet"], ["w_dice"])
	await wait(0.6)
	ok(b.wayfx.dice >= 1 and b.wayfx.dice <= 6, "没掷骰子")
	ok(absf(G.way_k - 0.05 * b.wayfx.dice) < 0.001, "骰子加成")
	b.wayfx.dice = 5; b.wayfx.dice_t = 2.0
	await wait(0.1)
	await snap("w_dice")
	# 猫车
	b = start(["amulet"], ["w_cart"])
	await wait(1.4)
	for i in 10:
		b.wayfx.on_kill(Vector2(100, 100))
	ok(b.shots._new.filter(func(s): return s.src == "w_cart").size() == 8, "猫车没推出来")
	await wait(0.4)
	await snap("w_cart")
	# v0.70 的宝具
	G.dev_god = false
	b = start(["amulet"], [])
	await wait(0.6)
	var base := G.dmg_mult()
	for q in [["leaf_mark", func(): G.run.seen_ev = ["a", "b", "c"], 0.12], ["sprout", func(): G.run["sprout_n"] = 20, 0.4], ["mokugyo", func(): G.run["mokugyo_n"] = 4, 0.16], ["spork", func(): G.run["spork_n"] = 9, 0.4], ["rainbow_band", func(): G.run["band_n"] = 2, 0.1], ["plates", func(): G.plate_t = 3.0, 0.5], ["crown12", func(): G.run.weapons[0].lv = 3, 0.09]]:
		if q[0] == "crown12":
			G.run.weapons[0].lv = 1
		G.add_relic(q[0])
		var m1 := G.dmg_mult()
		q[1].call()
		ok(absf((G.dmg_mult() - m1) / G.cdef().dmg - q[2]) < 0.01, q[0])
	ok(G.dmg_mult() > base, "宝具加成")
	G.add_relic("hairpin")
	for i in 60:
		b.bullets.add(Vector2(10 + i * 3, 40), Vector2(0, 1), 0, 0)
	await wait(0.1)
	ok(G.dense >= 3, "凤蝶的发夹 %d" % G.dense)
	G.add_relic("cleaver_k")
	var fake := {"is_boss": false, "hp": 10.0, "max_hp": 10.0, "pos": b.player.position}
	ok(absf(G.target_mult(fake) - 1.5) < 0.01, "菜刀贴身")
	fake.pos = b.player.position + Vector2(0, -230)
	ok(absf(G.target_mult(fake) - 1.0) < 0.01, "菜刀远处")
	G.add_relic("knob")
	var c0 := G.nuke_cd()
	G.run.bomb = 1.0
	b.use_bomb()
	ok(absf(G.nuke_cd() - c0 * 0.7) < 0.01, "门把手")
	G.add_relic("fuda_leaf")
	var saved := 0
	var h0: int = G.run.hearts
	for i in 200:
		b.state = "play"
		b.player.invuln = 0.0
		if b.wayfx.leaf():
			saved += 1
	ok(saved > 20 and saved < 65 and G.run.hearts == h0, "树叶 %d/200" % saved)
	G.add_relic("dango")
	G.run.hearts = 1
	G.next_chapter()
	ok(G.run.hearts == 3, "团子")
	G.add_relic("hand_drum")
	G.run.bomb = 0.0
	b.wayfx.on_wave()
	ok(G.run.bomb > 0.1, "小鼓")
	G.dev_god = true
	# 换一场之后加成要清零
	b = start(["amulet"], [])
	ok(G.way_k == 0.0 and G.way_graze == 1.0, "加成带到了下一场")
	print("WAYFXTEST 完成，%d 处失败" % bad)
	get_tree().quit()
