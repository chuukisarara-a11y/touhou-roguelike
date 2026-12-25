extends Node2D
## 文字事件

var ev := {}
var _buttons := []
var _done := false
var _res_y := 150.0
var _talk := []
var _ti := -1
var _line: Label
var _next_btn: Button

var _id := ""
var _free := false   # 不占用地图节点的事件（隙间）：结束后直接回地图

func setup(arg: Dictionary) -> void:
	_id = arg.get("id", "")
	_free = arg.get("free", false)

func _pick() -> Dictionary:
	if _id == "gap":
		return Db.GAP_EVENT
	var run: Dictionary = G.run
	for e in Db.EVENTS:   # 指定标题（开发测试用）
		if _id != "" and e.title == _id:
			return e
	# 第三章：还没拿到碎片时，第一个事件必定是纸人的出题
	if _id == "clue" or (run.chapter == 3 and not run.sh[2] and not run.seen_ev.has("竹林里的纸人")):
		run.seen_ev.append("竹林里的纸人")
		return Db.CLUE_EVENT
	var skip: Array = Db.EVENT_SKIP.get(run.char, [])
	var pool := Db.EVENTS.filter(func(e): return (not e.has("ch") or e.ch.has(run.chapter)) and not run.seen_ev.has(e.title) and not skip.has(e.title))
	pool = pool.filter(func(e): return e.get("who", run.char) == run.char)
	var own: Array = pool.filter(func(e): return e.has("who"))
	if not own.is_empty() and G.rng.randf() < 0.5:   # 有专属事件时，一半概率遇到
		pool = own
	if pool.is_empty():
		pool = Db.EVENTS.filter(func(e): return (not e.has("ch") or e.ch.has(run.chapter)) and not e.has("who"))
	var e: Dictionary = pool[G.rng.randi_range(0, pool.size() - 1)]
	run.seen_ev.append(e.title)
	return e

## 把称呼换成当前角色的
func _me(t: String) -> String:
	if G.run.char == "marisa":
		return t.replace("巫女大人", "魔法使小姐").replace("巫女姐姐", "魔法使姐姐").replace("博丽的巫女", "黑白的魔法使").replace("巫女", "魔法使")
	if G.run.char == "renko":
		return t.replace("巫女大人", "外来人小姐").replace("巫女姐姐", "戴帽子的姐姐").replace("博丽的巫女", "外面来的大学生").replace("巫女", "外来人")
	if G.run.char == "mokou":
		return t.replace("巫女大人", "妹红小姐").replace("巫女姐姐", "大姐姐").replace("博丽的巫女", "竹林的向导").replace("巫女", "竹林的向导")
	if G.run.char == "remilia":
		return t.replace("巫女大人", "大小姐").replace("巫女姐姐", "吸血鬼姐姐").replace("博丽的巫女", "红魔馆的主人").replace("巫女", "吸血鬼")
	return t

func _finish() -> void:
	if _free:
		G.main.goto("map")
	else:
		G.main.node_done()

func _ready() -> void:
	UI.backdrop(self)
	UI.status(self)
	ev = _pick()
	UI.picture(self, ev.art, 22)
	if ev.art == "ev_kappa":
		G.see("nitori")
	elif ev.art == "ev_kourin":
		G.see("rinnosuke")
	UI.label(self, ev.title, 90, 12, Color(0.7, 1.0, 0.75))
	_talk = ev.get("talk", [])
	if G.run.char != "reimu":   # 换成当前角色的台词
		var rep: Array = Db.EVENT_LINES.get(G.run.char, {}).get(ev.title, [])
		var k := 0
		var out := []
		for ln in _talk:
			if ln[0] == "灵梦":
				if k < rep.size():
					out.append([G.cdef().short, rep[k]])
					k += 1
			else:
				out.append([ln[0].replace("灵梦", G.cdef().short), _me(ln[1])])
		_talk = out
	_line = UI.label(self, "", 108, 12, Color(0.92, 0.92, 1.0), 10)
	_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_line.size.y = 60
	_next_btn = UI.button(self, "▼", 172, _next_line, 22.0)
	_next_line()

func _next_line() -> void:
	_ti += 1
	if _ti < _talk.size():
		var who: String = _talk[_ti][0]
		UI.put(_line, _talk[_ti][1] if who == "旁白" else "%s：「%s」" % [who, _talk[_ti][1]])
		UI.fit(_line, 60.0)
		_line.visible_ratio = 0.0
		_line.create_tween().tween_property(_line, "visible_ratio", 1.0, 0.3)
		return
	_next_btn.queue_free()
	_next_btn = null
	UI.put(_line, "要怎么做？")
	UI.fit(_line, 60.0)
	_line.visible_ratio = 1.0
	var y: float = 130.0
	_res_y = y
	for ch in ev.choices:
		var b := UI.button(self, ch.text, y, func(): _choose(ch), 30.0, true)
		if ch.has("cost") and G.run.money < ch.cost:
			UI.set_disabled(b, true)
		_buttons.append(b)
		y += b.size.y + 4

func _choose(ch: Dictionary) -> void:
	if _done:
		return
	_done = true
	if ch.has("cost"):
		G.run.money -= ch.cost
	var ops: Array = ch.ops
	if ch.has("alt") and G.rng.randf() < 0.5:
		ops = ch.alt
	var lines := []
	for op in ops:
		match op[0]:
			"money":
				G.run.money = maxi(0, G.run.money + op[1])
				lines.append("%s %d 钱" % ["获得" if op[1] > 0 else "失去", absi(op[1])])
			"heal":
				G.heal(op[1])
				lines.append("回复了 %d 心" % op[1] if op[1] < 9 else "心回满了")
			"hurt":
				G.run.hearts = maxi(1, G.run.hearts - op[1])
				lines.append("失去了 %d 心" % op[1])
			"bomb":
				G.fill_bomb()
				lines.append("符卡槽充满了")
			"maxhp":
				G.run.max_hearts = maxi(1, G.run.max_hearts + op[1])
				G.cap_hearts()
				lines.append("心的上限 %+d" % op[1])
			"relic":
				var rid := G.roll_relic(op[1], 2)
				if rid == "":
					G.run.money += 40
					lines.append("没有合适的东西，换成了 40 钱")
				else:
					G.add_relic(rid)
					lines.append("获得宝具：" + G.relic_text(rid))
			"mod":
				var mt := G.random_mod()
				if mt == "":
					G.run.money += 30
					lines.append("没有可以改造的符札，换成了 30 钱")
				else:
					lines.append(mt)
			"weapon":
				var cs := G.card_pool().filter(func(x): return x.kind == "new")
				if cs.is_empty():
					G.run.money += 40
					lines.append("符札栏已满，换成了 40 钱")
				else:
					var cw: Dictionary = cs[G.rng.randi_range(0, cs.size() - 1)]
					G.apply_card(cw)
					lines.append("获得新符札：" + Db.WEAPONS[cw.id].name)
			"power":
				G.run.power += 1
				lines.append("伤害永久 +10%")
			"shield":
				G.run.shield += op[1]
				lines.append("获得 %d 层护身结界" % op[1])
			"rebirth":
				G.run["rebirth"] = G.run.get("rebirth", 0) + 1
				lines.append("多了 1 次浴火重生")
			"skill":   # 随机一张角色专属秘符（不出史诗）
				var sp: Array = Db.SKILLS.keys().filter(func(k): return Db.SKILLS[k].get("chars", []).has(G.run.char) and Db.SKILLS[k].rar < 2 and not G.has(k))
				if sp.is_empty() or G.run.skills.size() >= G.run.max_skills:
					G.run.money += 40
					lines.append("秘符栏已满，换成了 40 钱")
				else:
					var sk: String = sp[G.rng.randi_range(0, sp.size() - 1)]
					G.add_skill(sk)
					lines.append("获得秘符：%s（%s）" % [Db.SKILLS[sk].name, Db.SKILLS[sk].desc])
			"rebranch":   # 去掉分支，回到地图时会重新弹出二选一
				var rb: Array = G.run.weapons.filter(func(x): return x.lv >= 3 and x.has("br"))
				if rb.is_empty():
					G.run.money += 30
					lines.append("还没有 Lv3 的符札可以重写，换成了 30 钱")
				else:
					var rw: Dictionary = rb[G.rng.randi_range(0, rb.size() - 1)]
					rw.erase("br")
					rw.erase("copy")
					lines.append("%s 可以重新选择分支了" % Db.WEAPONS[rw.id].name)
			"slot":
				if G.run.max_skills < 8:
					G.run.max_skills += 1
					lines.append("秘符栏位 +1")
				else:
					G.run.money += 60
					lines.append("秘符栏位已经最多，换成了 60 钱")
			"doll":
				G.run.dolls += 1
				lines.append("获得 1 个替身人偶")
			"shard":
				if G.give_shard(G.run.chapter):
					lines.append("获得境界碎片（%d/3）" % G.run.shards)
			"awake":   # 小伞：随机觉醒一张 Lv3 攻符
				var aw: Array = G.run.weapons.filter(func(x): return x.lv >= 3 and not x.get("awake", false))
				if aw.is_empty():
					G.run.money += 120
					lines.append("没有可以觉醒的 Lv3 攻符，钱退回来了")
				else:
					var a1: Dictionary = aw[G.rng.randi_range(0, aw.size() - 1)]
					a1["awake"] = true
					lines.append("%s 觉醒了，伤害 +60%%" % Db.WEAPONS[a1.id].name)
			"reforge":   # 小伞：一张攻符换成别的，等级保留，改造和分支清掉
				var pool := Db.WEAPONS.keys().filter(func(k): return G.weapon(k) == null and Db.WEAPONS[k].get("chars", [G.run.char]).has(G.run.char))
				var rf: Array = G.run.weapons.filter(func(x): return not x.get("awake", false) and not Db.WEAPONS[x.id].has("chars"))
				if pool.is_empty() or rf.is_empty():
					G.run.money += 30
					lines.append("没有可以重造的攻符，换成了 30 钱")
				else:
					var r1: Dictionary = rf[G.rng.randi_range(0, rf.size() - 1)]
					var old: String = Db.WEAPONS[r1.id].name
					var nid: String = pool[G.rng.randi_range(0, pool.size() - 1)]
					var nlv: int = r1.lv
					r1.clear()
					r1.merge({"id": nid, "lv": nlv, "cd": 0.0})
					G.codex(nid)
					lines.append("%s 变成了 %s（Lv%d）" % [old, Db.WEAPONS[nid].name, nlv])
			"trade":   # 正邪：一张秘符换成稀有度高一级的
				var ts: Array = G.run.skills.filter(func(x): return Db.SKILLS[x].rar < 2)
				var got := ""
				if not ts.is_empty():
					var give: String = ts[G.rng.randi_range(0, ts.size() - 1)]
					var up := Db.SKILLS.keys().filter(func(k): return Db.SKILLS[k].rar == Db.SKILLS[give].rar + 1 and not G.has(k) and G.skill_ok(k) and (not Db.SKILLS[k].has("fam") or G.has_fam(Db.SKILLS[k].fam)))
					if not up.is_empty():
						got = up[G.rng.randi_range(0, up.size() - 1)]
						G.remove_skill(give)
						G.add_skill(got)
						lines.append("失去秘符：%s" % Db.SKILLS[give].name)
						lines.append("获得秘符：%s（%s）" % [Db.SKILLS[got].name, Db.SKILLS[got].desc])
				if got == "":
					G.run.money += 40
					lines.append("没有可以交换的秘符，换成了 40 钱")
			"bet":
				G.run["bet"] = true
				lines.append("下一场战斗被弹不超过 1 次，就能获得稀有宝具")
			"upgrade":
				var ups := G.upgradable()
				if ups.is_empty():
					G.run.money += 30
					lines.append("符札已全部满级，换成了 30 钱")
				else:
					var w: Dictionary = ups[G.rng.randi_range(0, ups.size() - 1)]
					w.lv += 1
					lines.append("%s 强化到了 Lv%d" % [Db.WEAPONS[w.id].name, w.lv])
	if lines.is_empty():
		lines.append("什么也没有得到。" if ch.has("alt") else "……")
	if not _free:
		G.save_run("map", {})   # 结果已经定了：中途退出再进来，直接回到地图，不能重抽
	UI.put(_line, _me(ch.get("say", "")))
	UI.fit(_line, 20.0)
	_res_y = maxf(_res_y, _line.position.y + UI.text_h(_line.text, _line.size.x, 10) + 6.0)
	for b in _buttons:
		b.queue_free()
	_buttons.clear()
	var l := UI.label(self, "\n".join(lines), _res_y, 12, Color(1, 0.95, 0.7), 10)
	UI.button(self, "继续", _res_y + 10 + l.size.y, _finish, 26.0)

func bot_step() -> void:
	if _next_btn != null:
		_next_line()
		return
	if _done:
		_finish()
		return
	var ok: Array = ev.choices.filter(func(c): return not c.has("cost") or G.run.money >= c.cost)
	_choose(ok[G.rng.randi_range(0, ok.size() - 1)])
