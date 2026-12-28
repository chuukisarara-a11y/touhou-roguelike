extends Node
## 开发用：埴轮系的规则检查并截图（--claytest）→ /tmp/clay/*.png
var bad := 0
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("CLAYTEST 失败 ", s)
func snap(n: String) -> void:
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("/tmp/clay/%s.png" % n)
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func _ready() -> void:
	run.call_deferred()

func start(ws: Array, ss: Array, lv := 3, br := 0):
	G.new_run("reimu")
	G.next_chapter()
	G.run.weapons = ws.map(func(x): return {"id": x, "lv": lv, "br": br, "cd": 0.0})
	G.run.skills = ss
	G.main.goto("battle", {"kind": "battle"})
	var b = G.main.screen
	await wait(1.0)
	for i in 30:
		if b.enemies.list.filter(func(e): return not e.dead).size() >= 3:
			break
		await wait(0.2)
	return b

func dummies(b) -> Array:
	b.bullets.list.clear()
	var out := []
	for e in b.enemies.list:
		if out.size() < 3 and not e.dead:
			out.append(e)
		else:
			e.dead = true
	for i in out.size():
		out[i].hp = 9000.0
		out[i].max_hp = 9000.0
		out[i].pos = Vector2(70 + i * 30, 90)
	return out

func foe(b, p: Vector2) -> void:
	b.bullets.add(p, Vector2(0, 1), 0, 0)
	b.bullets.list.append_array(b.bullets._new)
	b.bullets._new.clear()

func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/clay")
	G.dev_god = true
	var b = await start(["clay"], [], 1, -1)
	var es := dummies(b)
	ok(es.size() == 3, "靶子不够")
	var cl = b.fams.clay
	b.bullets.list.clear()
	ok(cl.figs.clay.size() == 2 and cl.alive().size() == 2, "Lv1 应该有 2 尊")
	var f: Dictionary = cl.figs.clay[0]
	foe(b, f.pos)
	cl.tick(0.001, true)
	ok(f.hp == 1 and b.bullets.list.all(func(x): return x.dead), "没挡住第一发")
	foe(b, f.pos)
	b.shots._new.clear()
	cl.tick(0.001, true)
	ok(f.wait > 4.9, "挡满没碎")
	ok(b.shots._new.filter(func(s): return s.kind == "clayshot").size() == 7, "碎片数不对")
	cl.tick(5.1, false)
	ok(f.wait <= 0.0 and f.hp == 2, "没有重新捏好")
	for i in 6:   # 靶子会走动，最多等 3 秒
		await wait(0.5)
		if es.any(func(e): return e.hp < 9000.0):
			break
	ok(es.any(func(e): return e.hp < 9000.0), "剑气没打到人")
	# 分支和秘符
	G.run.weapons = [{"id": "clay", "lv": 3, "br": 1, "cd": 0.0}, {"id": "clay_bow", "lv": 3, "br": 0, "cd": 0.0}]
	G.run.skills = ["cl_fast", "cl_bury", "cl_epic", "cl_kiln", "cl_loyal"]
	cl.figs.clay.clear()
	cl.figs.clay_bow.clear()
	cl.tick(0.001, true)
	ok(cl.figs.clay.size() == 4 and cl.figs.clay_bow.size() == 3, "无尽兵团人数不对 %d %d" % [cl.figs.clay.size(), cl.figs.clay_bow.size()])
	ok(cl.figs.clay[0].hp == 4, "圆筒埴轮挡弹数不对")
	ok(absf(cl.remold("clay") - 2.25) < 0.01, "重新捏的时间不对 %s" % cl.remold("clay"))
	G.run.bomb = 0.5
	b.shots._new.clear()
	cl._break(cl.figs.clay[0], "clay")
	ok(G.run.bomb > 0.52, "陪葬品没充能")
	ok(b.shots._new.filter(func(s): return s.kind == "clayarrow").size() == 9, "同仇敌忾没放箭")
	G.run.bomb = 1.0
	b.shots._new.clear()
	b.use_bomb()
	ok(cl.alive().size() == 7, "窑变没有全部捏好")
	ok(b.shots._new.filter(func(s): return s.kind == "clayshot").size() >= 60, "窑变没碎")
	cl.safe = 100.0
	ok(absf(cl.loyal() - 1.5) < 0.01, "忠心没到顶")
	b.hits += 1
	cl.tick(0.001, true)
	ok(cl.loyal() == 1.0, "被打中没有重新算")
	await wait(0.6)
	await snap("bomb")
	# 骑兵
	for br in 2:
		b = await start(["clay_horse"], [], 3, br)
		es = dummies(b)
		cl = b.fams.clay
		cl.horses.clear()
		b.player.position = Vector2(100, 280)
		cl.charge(1.0, br)
		ok(cl.horses.size() == (3 if br == 0 else 1), "骑兵数不对")
		foe(b, Vector2(100, 200))
		await wait(0.55)
		await snap("horse%d" % br)
		for i in 12:
			for e in es:
				e.pos = Vector2(100, 90)
			await wait(0.08)
		ok(es[1].hp < 9000.0, "骑兵没撞到人")
		if br == 1:
			ok(cl.horses.any(func(h): return h.dir > 0.0), "没有回马")
	# 搭配
	b = await start(["clay", "fire", "yinyang"], [], 2, -1)
	dummies(b)
	cl = b.fams.clay
	b.fams.yy_cnt = 3
	b.shots._new.clear()
	cl._break(cl.figs.clay[0], "clay")
	ok(b.fams.yy_cnt >= 5, "勾玉没加计数")
	ok(b.shots._new.filter(func(s): return s.kind == "clayshot" and s.burn > 0.0).size() == 7, "窑火没点燃")
	for who in ["keiki", "mayumi"]:   # 同行者
		G.new_run("reimu")
		G.next_chapter()
		Allies.take(who)
		G.main.goto("battle", {"kind": "elite"})
		await wait(6.0)
		await snap(who)
	b = await start(["clay", "clay_bow", "clay_horse"], ["cl_epic"], 3, 0)
	await wait(3.0)
	await snap("all")
	print("CLAYTEST 完成，失败 %d 条" % bad)
	get_tree().quit()
