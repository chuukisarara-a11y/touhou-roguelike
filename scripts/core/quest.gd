class_name Quest
## 委托：前三章每章在地图左上角有两份委托，最多接一份，在这一章结束前完成。
## run.quest_offer 是这一章可以接的，run.quest 是接下的 {id, n 进度, need, st: on / done / fail}。

const COL := Color(1.0, 0.85, 0.5)

## 进入新的一章：上一章没完成的作废，换两份新的
static func roll() -> void:
	var run: Dictionary = G.run
	if run.get("quest", {}).get("st", "") != "done":   # 刚完成、还没领谢礼的留着
		run.erase("quest")
	run["quest_offer"] = []
	if run.chapter > 3 or G.off("quest"):
		return
	var ch: Dictionary = G.chap(run.chapter)
	var here: Array = [ch.boss, ch.get("boss2", "")] + ch.elites + [run.char]
	var wx: bool = run.map.any(func(n): return n.get("wx", "") != "" and n.type == "battle")
	var rd: bool = run.map.filter(func(n): return n.get("rd", "") != "" and n.type == "battle").size() >= 2   # 至少有两处，免得走的路上一处也碰不到
	var fr: bool = run.map.any(func(n): return n.type == "fair")
	var seen: Array = run.get("quest_seen", [])
	var pool := Db.QUESTS.keys().filter(func(id):
		var q: Dictionary = Db.QUESTS[id]
		return id != run.char and not G.off({"card": "acard"}.get(q.type, q.type)) and not here.has(id) and not seen.has(id) and not q.get("skip", []).has(run.char) and (q.type != "wx" or wx) and (q.type != "raid" or rd) and (q.type != "fair" or fr) and (q.type != "card" or not run.has("rush")))
	for i in 2:
		if pool.is_empty():
			break
		var id: String = pool[G.rng.randi_range(0, pool.size() - 1)]
		pool.erase(id)
		run.quest_offer.append(id)
		seen.append(id)
	run["quest_seen"] = seen

static func need(id: String) -> int:
	var v = Db.QUESTS[id].need
	return v[clampi(G.run.chapter, 1, 3) - 1] if v is Array else v

## 条件的文字
static func cond(id: String, n: int) -> String:
	return Db.QUEST_COND[Db.QUESTS[id].type] % n

static func accept(id: String) -> void:
	G.run["quest"] = {"id": id, "n": 0, "need": need(id), "st": "on"}
	G.run.quest_offer = []
	if Db.QUESTS[id].type == "lv":
		G.run.quest["base"] = _levels()
	G.see(id)
	check()

static func _levels() -> int:
	var s := 0
	for w in G.run.weapons:
		s += w.lv
	return s

static func _on(type: String) -> bool:
	var q: Dictionary = G.run.get("quest", {})
	return q.get("st", "") == "on" and Db.QUESTS[q.id].type == type

static func add(type: String, n: int) -> void:
	if n > 0 and _on(type):
		_put(G.run.quest.n + n)

## 取最大值的条件（连击、持有的钱……）
static func top(type: String, n: int) -> void:
	if _on(type):
		_put(maxi(n, G.run.quest.n))

static func _put(n: int) -> void:
	var q: Dictionary = G.run.quest
	q.n = n
	if n >= q.need:
		_done()

static func _done() -> void:
	G.run.quest.st = "done"
	if not G.bot:
		G.main.toast("委托完成：回地图领谢礼")

## 地图上检查跟身上东西有关的条件
static func check() -> void:
	top("hold", G.run.money)
	if _on("lv"):
		top("lv", _levels() - G.run.quest.base)

## 一场战斗打赢了
static func on_battle(b) -> void:
	add("nohit", 1 if b.hits == 0 else 0)
	add("graze", b.grazes)
	add("kill", b.kills)
	add("nobomb", 1 if b.kind != "battle" and b.bombs == 0 else 0)
	add("fast", 1 if b.kind == "battle" and G.battle_t <= 50.0 else 0)
	add("cap", b.caps)
	add("bomb", b.bombs)
	add("wx", 1 if b.kind == "battle" and G.weather != "" else 0)
	add("raid", 1 if b.raid.id != "" and b.raid.good else 0)
	add("ground", b.ground.used)
	add("card", b.cards.used)
	add("ally", 1 if b.ally != null else 0)
	top("combo", b.top_combo)
	top("sweep", b.top_sweep)
	if _on("hits"):   # 这一份反过来：被弹不能超过上限，撑到打赢 Boss
		var q: Dictionary = G.run.quest
		q.n += b.hits
		if q.n > q.need:
			q.st = "fail"
		elif b.kind == "boss":
			_done()

static func progress() -> String:
	var q: Dictionary = G.run.get("quest", {})
	if q.is_empty():
		return ""
	match q.st:
		"done": return "完成"
		"fail": return "失败"
	return "%d/%d" % [mini(q.n, q.need), q.need]

## 领谢礼，返回说明
static func claim() -> Array:
	var id: String = G.run.quest.id
	G.run.erase("quest")
	var lines := Ops.apply(Db.QUESTS[id].ops)
	if not G.bot:
		G.meta["quests"] = G.meta.get("quests", 0) + 1
		G.ach("quest1")
		if G.meta.quests >= 10:
			G.ach("quest10")
		G.save_meta()
		G.save_run("map", {})
	return lines

## 谢礼的文字（接委托之前看）
static func reward_text(id: String) -> String:
	var out := []
	for op in Db.QUESTS[id].ops:
		match op[0]:
			"money": out.append("%d 钱" % op[1])
			"heal": out.append("回 %d 心" % op[1])
			"bomb": out.append("符卡槽充满")
			"relic": out.append("稀有宝具" if op[1] >= 1 else "宝具")
			"mod": out.append("一个符札改造")
			"upgrade": out.append("强化一张符札")
			"maxhp": out.append("心的上限 +%d" % op[1])
			"shield": out.append("%d 层护身结界" % op[1])
	return "、".join(out)

# ---------------------------------------------------------------- 界面
## 委托的人：小头像 + 名字 + 一句话。返回占用的高度
static func _who(parent: Node, y: float, id: String, text: String) -> float:
	var tr := TextureRect.new()
	tr.texture = G.tex("p_" + id)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.position = Vector2(10, y)
	tr.size = Vector2(36, 46)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(tr)
	var a := UI.label(parent, UI.GALLERY[id][0], y, 12, COL, 50, G.FIELD_W - 62)
	var b := UI.label(parent, text, y + 16, 10, Color(0.92, 0.92, 1.0), 50, G.FIELD_W - 62)
	for l in [a, b]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	return maxf(48.0, 16.0 + b.size.y + 4.0)

static func _who_h(text: String) -> float:
	return maxf(48.0, 16.0 + UI.text_h(text, G.FIELD_W - 62, 10) + 4.0)

static func _info(id: String, n: int) -> String:
	return "%s\n谢礼：%s" % [cond(id, n), reward_text(id)]

## 点地图左上角的卷轴
static func open(parent: Node, closed: Callable) -> void:
	var run: Dictionary = G.run
	var q: Dictionary = run.get("quest", {})
	var w := G.FIELD_W - 24.0
	if not q.is_empty():
		var txt := _info(q.id, q.need) + "\n进度：" + progress() + ("" if q.st == "fail" else "　（到这一章结束为止）")
		var ov := UI.Overlay.new("委托", 30.0 + _who_h(Db.QUESTS[q.id].ask) + UI.text_h(txt, w, 10) + 44.0)
		parent.add_child(ov)
		ov.y += _who(ov.panel, ov.y, q.id, Db.QUESTS[q.id].ask)
		var l := UI.label(ov.panel, txt, ov.y, 10, Color(0.8, 0.95, 1.0), 12, w)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		ov.y += l.size.y + 6.0
		ov.add_button("知道了", func(): ov.close())
		return
	var hh := 30.0
	for id in run.quest_offer:
		hh += _who_h(Db.QUESTS[id].ask) + UI.text_h(_info(id, need(id)), w, 10) + 40.0
	var ov2 := UI.Overlay.new("委托（这一章只能接一份）", hh)
	parent.add_child(ov2)
	ov2.add_close()
	for id in run.quest_offer:
		var qid: String = id
		ov2.y += _who(ov2.panel, ov2.y, qid, Db.QUESTS[qid].ask)
		var l2 := UI.label(ov2.panel, _info(qid, need(qid)), ov2.y, 10, Color(0.8, 0.95, 1.0), 12, w)
		l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		ov2.y += l2.size.y + 4.0
		ov2.add_button("接下", func():
			accept(qid)
			G.save_run("map", {})
			ov2.close()
			closed.call())
		ov2.y += 6.0

## 领谢礼的界面，关掉之后调用 closed
static func show_claim(parent: Node, closed: Callable) -> void:
	var id: String = G.run.quest.id
	var txt := "\n".join(claim())
	var ov := UI.Overlay.new("委托完成", 30.0 + _who_h(Db.QUESTS[id].ok) + UI.text_h(txt, G.FIELD_W - 24.0) + 48.0)
	parent.add_child(ov)
	Au.sfx("win", -3.0)
	ov.y += _who(ov.panel, ov.y, id, Db.QUESTS[id].ok)
	ov.add_label(txt, Color(1, 0.95, 0.7))
	ov.add_button("收下", func(): ov.close())
	ov.tree_exited.connect(func():
		if is_instance_valid(parent) and parent.is_inside_tree() and not parent.is_queued_for_deletion():
			closed.call_deferred())
