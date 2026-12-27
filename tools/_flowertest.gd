extends Node
## 开发用：花系的规则检查并截图（--flowertest）→ /tmp/flower/*.png
var bad := 0
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("FLOWERTEST 失败 ", s)
func snap(n: String) -> void:
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("/tmp/flower/%s.png" % n)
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
	DirAccess.make_dir_recursive_absolute("/tmp/flower")
	G.dev_god = true
	var b = await start([], [])
	var es := dummies(b)
	ok(es.size() == 3, "靶子不够")
	var fl = b.fams.flower
	var c := Vector2(100, 200)
	fl.plant("wild", c, 1.0)
	for i in 15:
		b.on_graze(b.player.position)
	ok(fl.plants.size() == 1 and fl.plants[0].eat == 15.0, "擦弹没养花 %s" % [fl.plants])
	fl.tick(0.01, true)
	ok(fl.plants[0].eat == 15.0, "没养满就开了")
	foe(b, c + Vector2(0, 20))
	foe(b, c + Vector2(0, 45))
	b.on_graze(b.player.position)
	fl.tick(0.01, true)
	ok(fl.plants[0].eat == 0.0, "养满没盛开")
	ok(b.bullets.list.filter(func(x): return not x.dead).size() == 1, "盛开清弹范围不对")
	ok(b.shots._new.filter(func(s): return s.kind == "petalshot").size() == 7, "花瓣数不对")
	for i in 9:
		fl.plant("wild", Vector2(20 + i * 18, 260), 1.0)
	ok(fl.plants.size() == 5, "花的上限 %d" % fl.plants.size())
	G.run.skills = ["fl_root"]
	for i in 9:
		fl.plant("wild", Vector2(20 + i * 18, 280), 1.0)
	ok(fl.plants.size() == 7, "宿根的上限 %d" % fl.plants.size())
	G.run.skills = ["fl_wind", "fl_honey", "fl_epic"]
	b.shots._new.clear()
	b.bullets.list.clear()
	foe(b, c + Vector2(0, 45))
	var bm: float = G.run.bomb
	fl.bloom({"kind": "wild", "pos": c, "eat": 0.0, "mul": 1.0, "br": -1})
	ok(b.shots._new.size() == 15, "花映冢+花吹雪的花瓣 %d" % b.shots._new.size())
	ok(G.run.bomb > bm or bm >= 1.0, "花蜜没充能")
	G.run.skills = ["fl_walk"]
	fl.plants.clear()
	fl.plant("wild", b.player.position, 1.0)
	fl.tick(1.0, true)
	ok(fl.plants[0].eat >= 6.9, "浇水 %f" % fl.plants[0].eat)
	# 三张攻符都种得出花、打得出伤害
	for w in ["flower", "flower_bell", "flower_petal"]:
		for br in 2:
			b = await start([w], [], 3, br)
			dummies(b)
			b._dmg.clear()
			await wait(3.2)
			ok(b._dmg.get(w, 0.0) > 0.0, "%s %d 没伤害" % [w, br])
			ok(w == "flower_petal" or not b.fams.flower.plants.is_empty(), "%s %d 没种出花" % [w, br])
			if br == 0 and w == "flower":
				b._dmg.clear()
				var p0: Dictionary = b.fams.flower.plants[0]
				p0.pos.x = es_x(b)
				b.fams.flower.feed(99.0)
				await wait(0.12)
			await snap("%s_%d" % [w, br])
	b = await start(["flower", "flower_bell", "flower_petal"], ["fl_root", "fl_wind", "fl_epic"], 3, 1)
	await wait(6.0)
	b.fams.flower.feed(99.0)
	await wait(0.2)
	await snap("all")
	for x in [["firework", "fire", "burn"], ["frostflower", "ice", "slow"]]:
		b = await start([x[1], "flower_petal"], [], 2)
		dummies(b)
		ok(G.pair(x[0]), x[0] + " 没凑齐")
		b.shots._new.clear()
		b.fams.flower.bloom({"kind": "wild", "pos": Vector2(100, 200), "eat": 0.0, "mul": 1.0, "br": -1})
		ok(b.shots._new.any(func(s): return s.get(x[2]) > 0.0), x[0] + " 没生效")
	b = await start(["moon", "flower_petal"], [], 2)
	es = dummies(b)
	b.fams.flower.plant("wild", Vector2(100, 260), 1.0)
	var s = b.shots.spawn("moon", es[0].pos, Vector2(0, -10), 1.0, {"crit": true, "src": "moon"})
	b.shots._on_hit(s, es[0], b)
	ok(b.fams.flower.plants[0].eat >= 1.0, "夜樱没养花")
	G.new_run("reimu")
	G.run.weapons = [{"id": "flower", "lv": 3, "br": 0, "cd": 0.0}, {"id": "flower_bell", "lv": 2, "cd": 0.0}, {"id": "fire", "lv": 1, "cd": 0.0}]
	G.run.skills = ["fl_walk", "fl_honey", "fl_root", "fl_wind", "fl_epic"]
	G.main.goto("map")
	await wait(0.5)
	Bag.open(G.main.screen)
	await wait(1.6)
	await snap("z_bag")
	var pg: int = Db.TUTORIAL.map(func(x): return x[0]).find("搭配")
	G.main.goto("title")
	await wait(0.5)
	UI.tutorial(G.main.screen, pg, Callable(), true)
	await wait(1.6)
	await snap("z_help")
	print("FLOWERTEST 完 失败 %d" % bad)
	get_tree().quit()

func es_x(b) -> float:
	for e in b.enemies.list:
		if not e.dead:
			return e.pos.x
	return 100.0
