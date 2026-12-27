extends Node
## 开发用：查有没有「写了却永远遇不到」的东西（--reachtest）。
## 每个角色 × 每套装备 × 每章每条路，把事件、攻符、秘符、宝具的候选都抽一遍，抽不到的列出来。
const N := 160
var bad := 0

func _ready() -> void:
	G.dev_god = true
	_run.call_deferred()

func _run() -> void:
	var ev := {}
	var wp := {}
	var sk := {}
	var rl := {}
	var few := []
	for ch in Db.CHARS:
		for kit in 3:
			for c in Db.CHAPTERS:
				for r in G.routes(c, ch):
					G.new_run(ch, 0)
					G.run["kit"] = kit
					G.run.chapter = c
					G.run["way"] = r[0]
					G.run.sh = [true, true, true, true]
					if kit == 0:
						var here := {}
						var s = load("res://scripts/screens/event.gd").new()
						for i in N:
							G.run.seen_ev = []
							here[s._pick().title] = true
						s.free()
						ev.merge(here)
						if here.size() < 12:
							few.append("%s 第%d章 %s 只有 %d 种事件" % [ch, c, r[0], here.size()])
			for id in Db.WEAPONS:   # 带着每一张攻符时，能出哪些秘符、宝具
				if not Db.WEAPONS[id].get("chars", [ch]).has(ch):
					continue
				G.new_run(ch, 0)
				G.run["kit"] = kit
				G.run.weapons = [{"id": id, "lv": 1, "cd": 0.0}]
				G.run.skills = []
				for k in G.card_pool():
					if k.kind == "new":
						wp[k.id] = true
					elif k.kind == "skill":
						sk[k.id] = true
			for i in 700:
				rl[G.roll_relic(0 if i % 3 == 0 else 1 if i % 3 == 1 else 2)] = true
	_miss("事件", Db.EVENTS.map(func(e): return e.title), ev)
	_miss("攻符", Db.WEAPONS.keys(), wp)
	_miss("秘符", Db.SKILLS.keys(), sk)
	for id in Db.RELICS:   # 使魔宝具要先有使魔；章末 Boss 的宝具由她们给
		if Db.RELICS[id].has("need"):
			rl[id] = true
	_mark(Db.LOOT, rl)
	# 小怪：每条路、每个 Extra 关写到的都算
	var mb := {}
	for ch in Db.CHARS:
		for c in Db.CHAPTERS:
			for r in G.routes(c, ch):
				_mark(r[1], mb)
	for f in [Db.EXTRA, Db.EXTRA2, Db.EXTRA3, Db.EXTRA4, Db.EXTRA5, Mirage.STAGE]:
		_mark(f, mb)
	for k in ["duo", "r_thief", "a_doll", "a_head", "a_mirror", "a_flan", "a_ufo_r", "a_ufo_b", "a_ufo_g", "familiar", "kaguya_ex"]:   # 别人召来的、助阵的、来偷钱的；妹红的 Extra 换成认真的辉夜
		mb[k] = true
	for k in Db.BOSSES:
		if Db.BOSSES[k].has("mid"):   # 路过的人
			mb[k] = true
	_miss("小怪", Db.ENEMIES.keys(), mb)
	_miss("Boss", Db.BOSSES.keys(), mb)
	_miss("宝具", Db.RELICS.keys(), rl)
	for f in few:
		print("REACH ", f)
	print("REACHTEST 完成，遇不到 %d 样" % bad)
	get_tree().quit()

## 把一堆数据里出现过的字都记下来
func _mark(d, out: Dictionary) -> void:
	if d is Dictionary:
		for k in d:
			_mark(k, out)
			_mark(d[k], out)
	elif d is Array:
		for x in d:
			_mark(x, out)
	elif d is String:
		out[d] = true

func _miss(what: String, all: Array, got: Dictionary) -> void:
	var m := all.filter(func(x): return not got.has(x))
	bad += m.size()
	print("REACH %s %d 样，遇不到：%s" % [what, all.size(), m])
