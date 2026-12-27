extends Node
## 开发用：第二批机制小怪（v0.85）逐种检查规则（--mechtest）
var bad := 0
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("MECHTEST 失败 ", s)
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func _ready() -> void:
	run.call_deferred()

func start(kinds: Array):   # [[种类, x, y]…]，放好以后等到各就各位
	G.new_run("reimu", 0, 0)
	G.run.floor = 3
	G.run.weapons = []
	G.main.goto("battle", {"kind": "battle"})
	var b = G.main.screen
	b.waves = [[]]
	b.wave_i = 0
	b.pending = [{"t": 999.0, "kind": "fairy", "move": {"type": "hover", "tx": 100, "ty": 50, "stay": 9.0}}]
	await wait(1.6)
	b.state = "play"
	b.player.position = Vector2(100, b.field_h - 60.0)
	b.enemies.list.clear()
	for k in kinds:
		var e = b.enemies.spawn(k[0], {"type": "hover", "tx": k[1], "ty": k[2], "stay": 30.0}, 1.0)
		e.pos = Vector2(k[1], k[2])
	await wait(0.2)
	return b

func run() -> void:
	RenderingServer.render_loop_enabled = false
	G.dev_god = true
	var b = await start([["m_heal", 100, 60], ["fairy", 130, 60], ["fairy", 190, 130]])
	var l: Array = b.enemies.list.duplicate()
	l[1].hp = l[1].max_hp * 0.3
	l[2].hp = l[2].max_hp * 0.3
	await wait(2.0)
	ok(l[1].hp > l[1].max_hp * 0.45, "药箱没治好圈里的")
	ok(l[2].hp < l[2].max_hp * 0.31, "药箱治了圈外的")

	b = await start([["m_bell", 100, 60]])
	for i in 60:
		b.bullets.add(Vector2(randf_range(10, 190), randf_range(120, 260)), Vector2(0, 5), 0, 1)
	b.enemies.list[0].hurt(9999.0, b)
	await wait(0.1)
	ok(b.bullets.list.filter(func(x): return not x.dead).size() == 0, "铃没有清弹")

	b = await start([["m_twin", 50, 60], ["m_twin", 150, 60]])
	l = b.enemies.list.duplicate()
	ok(l[0].tm.get("mate") == l[1] and l[1].tm.get("mate") == l[0], "没有牵手")
	l[0].hurt(9999.0, b)
	await wait(1.0)
	ok(b.enemies.list.size() == 1, "倒下以后马上回来了")
	await wait(3.0)
	ok(b.enemies.list.size() == 2, "同伴没有回来 %d" % b.enemies.list.size())
	for e in b.enemies.list.duplicate():
		e.hurt(9999.0, b)
	await wait(4.2)
	ok(b.enemies.list.is_empty(), "两个一起打掉还会回来 %d" % b.enemies.list.size())

	b = await start([["m_curtain", 100, 44]])
	await wait(1.6)
	ok(b.bullets.lasers.size() >= 3, "帘子 %d 道" % b.bullets.lasers.size())

	b = await start([["m_magnet", 100, 80]])
	var s = b.shots.spawn("needle", Vector2(150, 150), Vector2(0, -260), 1.0, {})
	await wait(0.22)
	ok(s.vel.x < -20.0, "磁石没有拉弯子弹 %s" % s.vel)

	b = await start([["m_drum", 100, 50], ["fairy", 60, 60], ["fairy", 140, 60]])
	l = b.enemies.list.duplicate()
	for e in l:
		e.atk_t = 50.0
	await wait(1.8)
	ok(l[1].atk_t < 40.0 and l[2].atk_t < 40.0, "鼓响了没有出手")

	b = await start([["m_fade", 100, 60]])
	var e0 = b.enemies.list[0]
	e0.t = 0.5
	var h0: float = e0.hp
	e0.hurt(1.0, b)
	ok(e0.hp < h0, "看得见的时候打不到")
	e0.t = 2.6
	h0 = e0.hp
	e0.hurt(1.0, b)
	ok(e0.hp == h0, "看不清的时候打到了")

	b = await start([["m_shell", 100, 60]])
	await wait(1.6)
	var n1: int = b.bullets.list.size()
	await wait(1.4)
	ok(n1 >= 1 and b.bullets.list.size() >= 8, "烟花没炸开 %d %d" % [n1, b.bullets.list.size()])
	G.meta.tips.erase("all")   # 第一次见面的提示：每种只说一次
	for d in Db.ENEMIES:
		if d.begins_with("m_"):
			G.meta.tips.erase(d)
			G.meta.get_or_add("mobs", {}).erase(d)
			ok(MobDex.meet(d) and not MobDex.meet(d), "%s 没有介绍" % d)
	ok(MobDex.MEET.size() == MobDex.GROUPS[-1][1].size(), "提示和图鉴对不上")
	if DisplayServer.get_name() != "headless":
		G.main.goto("title")
		await wait(0.6)
		UI.tutorial(G.main.screen, Db.TUTORIAL.map(func(x): return x[0]).find("有本事的小怪"))
		await wait(0.8)
		RenderingServer.render_loop_enabled = true
		for i in 4:
			await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/tmp/mechhelp.png")
	print("MECHTEST 完成，失败 %d 条" % bad)
	get_tree().quit()
