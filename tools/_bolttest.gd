extends Node
## 开发用：雷系的规则检查并截图（--bolttest）→ /tmp/bolt/*.png
var bad := 0
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("BOLTTEST 失败 ", s)
func snap(n: String) -> void:
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("/tmp/bolt/%s.png" % n)
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func _ready() -> void:
	run.call_deferred()

## 开一场战斗，场上只留三个不动的靶子
func start(ws: Array, ss: Array, lv := 3, br := 0):
	G.new_run("reimu")
	G.next_chapter()
	G.run.weapons = ws.map(func(x): return {"id": x, "lv": lv, "br": br, "cd": 0.0})
	G.run.skills = ss
	G.main.goto("battle", {"kind": "battle"})
	var b = G.main.screen
	await wait(1.0)
	for i in 30:   # 等到至少三个敌人进场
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
		out[i].elec = 0
		out[i].pos = Vector2(70 + i * 30, 90)
	return out

func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/bolt")
	G.dev_god = true
	var b = await start([], [])
	var es := dummies(b)
	ok(es.size() == 3, "靶子不够 %d" % es.size())
	var bo = b.fams.bolt
	bo.charge(es[0], 5)
	ok(es[0].elec == 5 and es[0].hp == 9000.0, "5 层不该放电")
	bo.charge(es[0], 1)
	ok(es[0].elec == 0 and es[0].hp < 9000.0 and es[1].hp < 9000.0, "6 层没放电")
	ok(es[1].elec == 0, "没有静电感应却传了静电")
	G.run.skills = ["bo_spread", "bo_rod"]
	b.bullets.add(es[0].pos + Vector2(0, 20), Vector2(0, 1), 0, 0)
	b.bullets.list.append_array(b.bullets._new)
	b.bullets._new.clear()
	bo.charge(es[0], 6)
	ok(es[1].elec == 2, "静电感应 %d" % es[1].elec)
	ok(not b.bullets.list.any(func(x): return not x.dead), "避雷针没消弹")
	es[1].elec = 5
	bo.charge(es[0], 6)
	ok(es[1].elec == 5, "感应不该当场连锁 %d" % es[1].elec)
	G.run.skills = ["bo_epic"]
	es[2].pos = Vector2(es[0].pos.x, 220)
	var h: float = es[2].hp
	bo.charge(es[0], 4)
	ok(es[2].hp < h, "天雷没打穿整列")
	G.run.skills = ["bo_cloud"]
	h = es[2].hp + es[1].hp + es[0].hp
	bo.graze_cd = 0.0
	b.on_graze(b.player.position)
	ok(es[2].hp + es[1].hp + es[0].hp < h, "羽衣摩擦没出电光")
	es = dummies(b)
	ok(bo.chain(b.player.position, 10.0, 2, 1.0), "雷没打出去")
	ok(es.all(func(e): return e.hp < 9000.0), "雷没跳满三个")
	# 搭配
	for id in Db.PAIRS:
		var d: Dictionary = Db.PAIRS[id]
		var ks: Array = d.get("fam", d.get("tag"))
		var ws := []
		for k in ks:
			for w in Db.WEAPONS:
				if (Db.WEAPONS[w].fam if d.has("fam") else Db.WEAPONS[w].tag) == k and not ws.has(w) and not Db.WEAPONS[w].has("chars"):
					ws.append(w)
					break
		b = await start([ws[0]], [], 2)
		ok(not G.pair(id), id + " 只有一半就算凑齐了")
		ok(G.pair_hint(ws[1]).contains(d.name), id + " 没提示：" + G.pair_hint(ws[1]))
		b = await start(ws, [], 2)
		ok(G.pair(id), id + " 没凑齐")
		await wait(0.6)
	b = await start(["pillar", "bolt"], [], 2)
	es = dummies(b)
	b.fams.walls.append({"rect": Rect2(20, 100, 10, 60), "kind": "pillar", "life": 3.0, "max": 3.0, "mult": 1.0, "dps": 0.0})
	b._dmg.erase("p_rod")
	bo = b.fams.bolt
	bo.charge(es[0], 6)
	ok(b._dmg.has("p_rod"), "引雷没打出来")
	es[1].slow_t = 1.0
	es[1].elec = 0
	bo.charge(es[1], 1)
	ok(es[1].elec == 1, "没带冰却超导了")
	b = await start(["slash", "knife"], [], 2)
	dummies(b)
	b.fams.slash._gain(b.fams.slash.need())   # 要几点剑意以现在的数字为准
	await wait(1.4)
	ok(b._dmg.has("p_knife"), "没撒出飞刀")
	b = await start(["familiar", "amulet"], [], 2)
	dummies(b)
	await wait(1.6)
	ok(b._dmg.has("p_card"), "使魔没射符札")
	G.main.goto("map")
	await wait(0.5)
	Bag.open(G.main.screen)
	await wait(1.6)
	await snap("a_bag")
	var pg: int = Db.TUTORIAL.map(func(x): return x[0]).find("搭配")
	G.main.goto("title")
	await wait(0.5)
	UI.tutorial(G.main.screen, pg, Callable(), true)
	await wait(1.6)
	await snap("a_help")
	G.new_run("reimu")   # 选牌时的提示
	G.run.pos = 0
	G.run.weapons = [{"id": "pillar", "lv": 1, "cd": 0.0}, {"id": "ice", "lv": 1, "cd": 0.0}, {"id": "moon", "lv": 1, "cd": 0.0}]
	for i in 40:
		G.main.goto("reward", {"kind": "battle", "no_hit": false, "earned": 14, "shard": false, "loot": ""})
		await wait(0.05)
		if G.main.screen.find_children("*", "Label", true, false).any(func(l): return l.text.contains("搭配「")):
			break
	await wait(1.6)
	await snap("a_reward")
	for x in [["bolt", 0], ["bolt", 1], ["bolt_drum", 0], ["bolt_drum", 1], ["bolt_arrow", 0], ["bolt_arrow", 1]]:
		b = await start([x[0]], ["bo_epic", "bo_spread", "bo_rod"], 3, x[1])
		await wait(1.2)
		await snap("%s_%d" % x)
	print("BOLTTEST 完成 失败 %d" % bad)
	get_tree().quit()
