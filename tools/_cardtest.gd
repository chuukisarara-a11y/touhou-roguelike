extends Node
## 开发用：逐张测试全部秘符与宝具（--cardtest，配 --headless --fixed-fps 30）。
## 每张都用对应角色 + 对应系列的攻符打 9 秒：中途放符卡、挨一下打、强制擦弹，看有没有脚本错误，并和不带时比较伤害。
## 输出：CARDTEST 名称 伤害比 符卡格 心。比值约 1 不代表没用（很多是防御 / 条件触发类）。
var DUR := 9.0   # --dur=40：打久一点，看要攒次数的那些卡
var jobs := []
var cur := {}
var t := 0.0
var base := {}
var did := {}
var warm := false   # 第一场（刚启动）时间不准，跑一次丢掉

func _ready() -> void:
	G.bot = true
	var fams := {}
	for w in Db.WEAPONS:
		var f: String = Db.WEAPONS[w].get("fam", "")
		if f != "" and not Db.WEAPONS[w].has("chars"):
			if not fams.has(f): fams[f] = []
			fams[f].append(w)
	for id in Db.SKILLS.keys() + Db.RELICS.keys():
		var d: Dictionary = Db.SKILLS.get(id, Db.RELICS.get(id, {}))
		var ch: String = d.get("chars", ["reimu"])[0]
		var kit: int = d.get("kit", 0)
		var ws := [[Db.CHARS[ch], Db.CHARS[ch].kit, Db.CHARS[ch].kit3][kit].start]
		for w in fams.get(d.get("fam", ""), []):
			if not ws.has(w) and ws.size() < 4: ws.append(w)
		jobs.append({"id": id, "ch": ch, "ws": ws, "kit": kit})
	for a in OS.get_cmdline_user_args():   # --part=0/3：分几份并行
		if a.begins_with("--dur="):
			DUR = float(a.trim_prefix("--dur="))
		if a.begins_with("--only="):   # --only=w_door,dango：只测这几张
			jobs = jobs.filter(func(j): return j.id in a.trim_prefix("--only=").split(","))
		if a.begins_with("--part="):
			var p := a.trim_prefix("--part=").split("/")
			var keep := []
			for i in jobs.size():
				if i % int(p[1]) == int(p[0]): keep.append(jobs[i])
			jobs = keep
	_next()

func _start(j: Dictionary, with_card: bool) -> void:
	cur = {"j": j, "with": with_card}
	did = {}
	seed(7)
	G.new_run(j.ch, 0, j.kit)
	G.next_chapter()
	G.run.weapons = []
	for w in j.ws: G.run.weapons.append({"id": w, "lv": 2, "cd": 0.0})
	G.run.bomb = 0.0   # 先不给符卡，免得机器人自己提前放掉
	if with_card:
		if Db.SKILLS.has(j.id): G.add_skill(j.id)
		else: G.add_relic(j.id)
	t = 0.0
	G.main.goto("battle", {"kind": "boss", "boss": "sakuya"})

func _next() -> void:
	if jobs.is_empty():
		print("CARDTEST 完成")
		get_tree().quit()
		return
	var j: Dictionary = jobs.pop_front()
	var key := str([j.ch, j.ws, j.kit])
	if base.has(key): _start(j, true)
	else:
		jobs.push_front(j)
		_start(j, false)

func _process(dt: float) -> void:
	t += dt
	var b = G.main.screen
	if b == null or not ("_dmg" in b): return
	if t > 4.0 and not did.has("graze"):
		did["graze"] = true
		for i in 25: b.on_graze(b.player.position)
	if t > 5.0 and not did.has("bomb"):
		did["bomb"] = true
		G.run.bomb = 2.0
		b.use_bomb()
	if t > 7.8 and not did.has("hit"):
		did["hit"] = true
		b.player.invuln = 0.0
		b.player_hit()
	if t > DUR:
		var tot := 0.0
		for k in b._dmg: tot += b._dmg[k]
		var key := str([cur.j.ch, cur.j.ws, cur.j.kit])
		if not warm: warm = true
		elif not cur.with: base[key] = tot
		else:
			var d: Dictionary = Db.SKILLS.get(cur.j.id, Db.RELICS.get(cur.j.id, {}))
			print("CARDTEST %-12s %-8s ×%.2f 符卡%.2f 心%d/%d 总%d 基准%d %s" % [cur.j.id, d.name, tot / maxf(base[key], 1.0), G.run.bomb, G.run.hearts, G.run.max_hearts, tot, base[key], str(b._dmg.keys())])
		_next()
