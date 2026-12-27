extends Node
## 开发用：符卡刻印（v0.87）逐种检查、奖励里的那一步、行囊、事件（--engrtest）→ /tmp/engr/*.png
var bad := 0
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("ENGRTEST 失败 ", s)
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func snap(n: String) -> void:
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("/tmp/engr/%s.png" % n)
func _ready() -> void:
	run.call_deferred()

func start(ids: Array, ch := "reimu", bomb := 1.0):
	G.new_run(ch, 0, 0)
	G.run.floor = 3
	G.run.weapons = []
	for id in ids:
		Engrave.add(id)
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
	G.run.bomb = bomb
	await wait(0.1)
	return b

func rain(b, n: int, c := Vector2(100, 150), r := 60.0) -> void:
	for i in n:
		b.bullets.add(c + Vector2.from_angle(TAU * i / n) * r * (0.5 + 0.5 * (i % 3) / 2.0), Vector2(0, 0.5), 0, 1, "eg")

func live(b) -> int:
	return b.bullets.list.filter(func(x): return not x.dead and x.tag == "eg").size()

func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/engr")
	G.dev_god = true
	var b = await start(["echo"])
	rain(b, 10)
	b.use_bomb()
	await wait(0.6)
	rain(b, 30, b.player.position, 50.0)
	await wait(1.05)
	await snap("echo")
	await wait(0.5)
	ok(live(b) == 0, "回声没清弹 %d" % live(b))
	b = await start(["trace"])
	b.use_bomb()
	await wait(0.4)
	var c: Vector2 = b.player.position
	b.player.position += Vector2(0, 60)
	rain(b, 30, c, 20.0)
	await wait(0.2)
	ok(live(b) == 0, "留痕没挡弹")
	await snap("trace")
	await wait(6.0)
	ok(b.engr.traces.is_empty(), "留痕没有消失")
	b = await start(["refund"])
	rain(b, 100, Vector2(100, 150), 80.0)
	await wait(0.05)
	b.use_bomb()
	ok(absf(G.run.bomb - 0.3) < 0.06, "拾弹返还 %.2f" % G.run.bomb)
	b = await start(["thrift"], "reimu", 3.0)
	b.use_bomb()
	ok(absf(G.run.bomb - 2.0) < 0.05, "细水长流用掉了 %.2f" % (3.0 - G.run.bomb))
	ok(b.engr.power(1) > 1.15, "细水长流没加威力")
	b = await start(["full"], "reimu", 3.0)
	ok(b.engr.power(3) > 1.4 and b.engr.power(2) == 1.0, "满溢的威力")
	b.use_bomb()
	ok(b.bullet_slow_t > 3.5, "满溢没减速")
	b = await start(["star"])
	rain(b, 80, Vector2(100, 150), 80.0)
	await wait(0.05)
	b.use_bomb()
	ok(b.shots.list.size() + b.shots._new.size() >= 20, "引星没有星星")
	await wait(0.35)
	await snap("star")
	b = await start(["haste", "brush"])
	var cd0: float = G.nuke_cd()
	var gc0: float = b.graze_charge()
	b.use_bomb()
	ok(G.nuke_cd() < cd0 * 0.9, "余威没加快")
	ok(b.graze_charge() > gc0 * 1.8, "贴身没加充能")
	await wait(0.3)
	await snap("haste")
	b = await start(["guard"], "reimu", 2.0)
	b.use_bomb()
	ok(G.run.shield == 0, "普通战斗不该给护身")
	b.kind = "elite"
	G.run.bomb = 1.0
	b.use_bomb()
	ok(G.run.shield == 1, "护身没给")
	G.run.shield = 0
	G.run.bomb = 1.0
	b.use_bomb()
	ok(G.run.shield == 0, "护身给了两次")
	b = await start(["halt", "burn", "coin"])
	rain(b, 60)
	await wait(0.05)
	b.use_bomb()
	ok(b.enemies.list[0].stun_t > 2.0, "凝时没定住")
	ok(b.enemies.list[0].burn_t > 5.0, "燃符没点着")
	await wait(0.4)
	await snap("burn")
	for ch in Db.CHARS:   # 每个角色带满所有刻印放一次，不出错
		for kit in 3:
			b = await start(Engrave.LIST.keys().filter(func(x): return x != "thrift"), ch, 3.0)
			G.run.kit = kit
			rain(b, 60)
			await wait(0.05)
			b.use_bomb()
			await wait(0.3)
	# 奖励：选完宝具以后刻一笔；全刻满了就直接走
	G.new_run("reimu")
	G.next_chapter()
	G.run.pos = 0
	G.main.goto("reward", {"kind": "boss", "no_hit": false, "earned": 60, "loot": "l_watch", "boss_id": "sakuya"})
	await wait(0.4)
	G.main.screen._choices[0].call()
	await wait(0.4)
	ok(G.main.screen_name == "reward" and G.main.screen._choices.size() == 3, "没有刻印那一步")
	await snap("reward")
	G.main.screen._choices[1].call()
	await wait(0.4)
	ok(G.run.engr.size() == 1, "没刻上")
	for i in 40:
		G.run["engr"] = []
		var r := Engrave.roll()
		ok(r.size() == 3, "抽不出三种")
		Engrave.add("full")
		ok(not Engrave.roll(12).has("thrift"), "满溢和细水长流不该同时有")
	G.run["engr"] = ["echo", "trace", "star"]
	G.main.goto("map")
	await wait(0.3)
	Bag.open(G.main.screen)
	await wait(0.4)
	await snap("bag")
	for i in Db.EVENTS.size():
		if Db.EVENTS[i].title == "捏土的神明":
			G.main.goto("event", {"id": "捏土的神明"})
			await wait(0.8)
			await snap("event")
	print("ENGRTEST 完成，失败 %d 条" % bad)
	get_tree().quit()
