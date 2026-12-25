extends Node2D
## 宝箱节点：三个箱子里选一个。
## 木箱（随机一件）/ 上锁的箱子（花钱，三选一）/ 贴着封条的箱子（史诗宝具，心的上限 -1）

const LOCK := 30
var _choices := []
var _nodes := []

func _ready() -> void:
	UI.backdrop(self)
	UI.status(self)
	UI.picture(self, "ev_chest", 22)
	_nodes.append(UI.label(self, "从隙间里漏出来的箱子", 90, 12, Color(1, 0.85, 0.5)))
	_nodes.append(UI.label(self, "三个箱子挨在一起。打开一个，另外两个就会掉回隙间里去。", 106, 12, Color(0.9, 0.9, 1.0), 10))
	var y := 142.0
	y = _opt("木箱\n随机一件普通或稀有的宝具", y, true, func(): _open([_roll(0, 1)], ""))
	y = _opt("上锁的箱子（%d 钱）\n从三件宝具里挑一件" % LOCK, y, G.run.money >= LOCK, func():
		G.run.money -= LOCK
		var ids := []
		for i in 3:
			ids.append(_roll(0, 2, ids))
		_open(ids, ""))
	y = _opt("贴着封条的箱子\n一件史诗宝具，但是心的上限 -1", y, G.run.max_hearts >= 3 and G.roll_relic(2, 2) != "", func():
		G.run.max_hearts -= 1
		G.ach("seal")
		G.run.hearts = mini(G.run.hearts, G.run.max_hearts)
		_open([_roll(2, 2)], "封条碎了，胸口一阵发凉。"))
	_opt("不打开，直接离开", y, true, func(): G.main.node_done())

func _opt(txt: String, y: float, ok: bool, cb: Callable) -> float:
	var b := UI.button(self, txt, y, cb, 30.0)
	UI.set_disabled(b, not ok)
	_nodes.append(b)
	if ok:
		_choices.append(cb)
	return y + b.size.y + 5.0

func _roll(lo: int, hi: int, ex := []) -> String:
	var id := G.roll_relic(lo, hi, ex)
	return id if id != "" else G.roll_relic(0, 2, ex)

func _open(ids: Array, note: String) -> void:
	ids = ids.filter(func(x): return x != "")
	for n in _nodes:
		n.queue_free()
	_nodes.clear()
	_choices.clear()
	Au.sfx("win", -4.0)
	if ids.is_empty():   # 宝具全拿过了：换成钱
		G.run.money += 60
		UI.label(self, "箱子里只有 60 钱。", 100, 12)
		_choices.append(func(): G.main.node_done())
		UI.button(self, "继续", 126, _choices[0])
		return
	var one := ids.size() == 1
	UI.label(self, "打开了箱子！" if one else "挑一件带走", 90, 12, Color(1, 0.85, 0.5))
	var y := 108.0
	if note != "":
		UI.label(self, note, y, 12, Color(1, 0.65, 0.7), 10)
		y += 20.0
	if one:
		G.add_relic(ids[0])
		G.save_run("map", {})   # 已经拿到手了，中途退出也不能重抽
		y += UI.card_row(self, y, ["relic", ids[0]], G.relic_text(ids[0])) + 8.0
		_choices.append(func(): G.main.node_done())
		UI.button(self, "收下", y, _choices[0], 28.0)
		return
	var sc := UI.Scroll.new(Vector2(0, y), Vector2(G.FIELD_W, G.field_h() - y - 6.0))
	add_child(sc)
	var cy := 0.0
	for id in ids:
		var rid: String = id
		var cb := func():
			G.add_relic(rid)
			G.main.node_done()
		var rh := UI.card_row(sc.content, cy, ["relic", rid], G.relic_text(rid))
		sc.add_tap(Rect2(6, cy, G.FIELD_W - 12.0, rh), cb)
		_choices.append(cb)
		cy += rh + 4.0
	sc.content_h = cy

func bot_step() -> void:
	if not _choices.is_empty():
		_choices[G.rng.randi_range(0, _choices.size() - 1)].call()
