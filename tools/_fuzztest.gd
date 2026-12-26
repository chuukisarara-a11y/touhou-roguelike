extends Node
## 开发用：乱配构筑找脚本错误（--fuzztest --n=局数 --seed=起始种子，配 --headless --fixed-fps 30）。
## 每局随机：角色、四把攻符（等级、方向、改造、觉醒）、十张秘符、十件宝具、同行者、天气、章节和路线、对手，打 12 秒：
## 强制擦弹、放符卡、挨打。每局先打印配置，紧跟在后面的 SCRIPT ERROR 就是它的。
var n := 40
var sd := 1
var t := 0.0
var did := 0
var snap := false
var r := RandomNumberGenerator.new()

func _ready() -> void:
	G.bot = true
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--n="):
			n = int(a.trim_prefix("--n="))
		elif a.begins_with("--seed="):
			sd = int(a.trim_prefix("--seed="))
	snap = OS.get_cmdline_user_args().has("--snap")
	DirAccess.make_dir_recursive_absolute("/tmp/fuzz")
	_next()

func note(_s: String) -> void:   # 战斗结束时会来报告成绩，这里用不着
	pass

func add_dmg(_d: Dictionary) -> void:
	pass

func _pick(arr: Array, k: int) -> Array:
	var p := arr.duplicate()
	var out := []
	while out.size() < k and not p.is_empty():
		out.append(p.pop_at(r.randi_range(0, p.size() - 1)))
	return out

func _next() -> void:
	if n <= 0:
		print("FUZZTEST 完成")
		get_tree().quit()
		return
	n -= 1
	r.seed = sd
	seed(sd)
	G.rng.seed = sd
	var ch: String = _pick(Db.CHARS.keys(), 1)[0]
	G.new_run(ch, 0, sd % 2)
	var chap := r.randi_range(1, 4)
	while G.run.chapter < chap:
		var ways: Array = [""] + Db.WAYS.get(int(G.run.chapter) + 1, {}).keys()
		G.run["way"] = _pick(ways, 1)[0]
		G.next_chapter()
	var mine := func(d: Dictionary): return ch in d.get("chars", [ch])
	G.run.weapons = []
	for id in _pick(Db.WEAPONS.keys().filter(func(x): return mine.call(Db.WEAPONS[x])), 4):
		var lv := r.randi_range(1, 3)
		var w := {"id": id, "lv": lv, "cd": 0.0}
		if lv == 3:
			w["br"] = r.randi_range(0, 1)
			w["awake"] = r.randf() < 0.4
		w["mods"] = _pick(Db.MODS.keys().filter(func(m): return not id in Db.MOD_SKIP.get(m, []) and (id in Db.SHOT_WEAPONS or not Db.MODS[m].shot)), 2)
		G.run.weapons.append(w)
	G.run.max_skills = 12
	for id in _pick(Db.SKILLS.keys().filter(func(x): return mine.call(Db.SKILLS[x])), 10):
		G.add_skill(id)
	for id in _pick(Db.RELICS.keys(), 10):
		G.add_relic(id)
	if r.randf() < 0.5:
		Allies.take(_pick(Allies.LIST.keys(), 1)[0])
	if r.randf() < 0.6:
		G.run["borrow"] = _pick(Borrow.LIST.keys(), 1)[0]
	G.run.pos = r.randi_range(0, G.run.map.size() - 2)
	G.run.bomb = 3.0
	G.run.hearts = G.run.max_hearts
	var c := G.chap(chap)
	var kind: String = ["battle", "elite", "boss"][r.randi_range(0, 2)]
	var foe: String = "" if kind == "battle" else _pick(c.elites, 1)[0] if kind == "elite" else c.boss
	print("FUZZ %d %s 章%d%s %s %s | %s | %s | %s | %s" % [sd, ch, chap, G.run.get("way", ""), kind, foe, G.run.weapons.map(func(w): return "%s%d%s%s" % [w.id, w.lv, w.mods, "觉" if w.get("awake", false) else ""]), G.run.skills, G.run.relics, G.run.get("ally", {}).get("id", "") + " 借" + G.borrowed()])
	sd += 1
	t = 0.0
	did = 0
	G.main.goto("battle", {"kind": kind} if foe == "" else {"kind": kind, "boss": foe})

func _process(dt: float) -> void:
	t += dt
	if snap:   # 放符卡后不久拍一张：--snap（要有画面）→ /tmp/fuzz/种子.png
		RenderingServer.render_loop_enabled = t > 3.45 and t < 3.65
		if t >= 3.6 and t - dt < 3.6:
			get_viewport().get_texture().get_image().save_png("/tmp/fuzz/%d.png" % (sd - 1))
	var b = G.main.screen
	if G.main.screen_name != "battle" or b == null or not ("_dmg" in b):   # 打完了、打输了，都换下一局
		if t > 1.0:
			_next()
		return
	if int(t / 1.5) > did:
		did = int(t / 1.5)
		for i in 12:
			b.on_graze(b.player.position)
		if did in [2, 6]:
			b.use_bomb()
		if did in [4, 5]:
			b.player.invuln = 0.0
			b.player_hit()
		if did == 7:   # 清场，看击破时的连带效果
			for e in b.enemies.list.duplicate():
				if not e.dead:
					e.hurt(e.max_hp * 2.0, b)
	if t > 12.0:
		_next()
