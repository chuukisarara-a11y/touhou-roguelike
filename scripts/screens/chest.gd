extends Node2D
## 宝箱节点：三个箱子里选一个。木箱每次都有，另外两个从 BOXES 里抽（v0.102，以前固定是上锁的和贴封条的）。

const LOCK := 30
## 编号: [名字, 说明]
const BOXES := {
	"lock": ["上锁的箱子（%d 钱）" % LOCK, "从三件宝具里挑一件"],
	"seal": ["贴着封条的箱子", "一件史诗宝具，但是心的上限 -1"],
	"bite": ["长着牙的箱子", "两件宝具，但是会被咬掉 1 心"],
	"wet": ["塞满卡片的箱子", "两张能力卡，再加 30 钱"],
	"heavy": ["沉甸甸的箱子", "110 钱，没有宝具"],
	"swap": ["写着「以旧换新」的箱子", "放进一件宝具，换一件更稀有的"],
	"dark": ["看不见底的箱子", "六成是稀有以上的宝具，四成是毛玉"],
}
const STUCK := ["charm", "q_lunch", "cardbook", "cardtag", "peach", "greed"]
var boxes := []
var _choices := []
var _nodes := []

func _ready() -> void:
	UI.backdrop(self)
	UI.status(self)
	UI.picture(self, "ev_chestbg", 22)
	_nodes.append(UI.label(self, "从隙间里漏出来的箱子", 90, 12, Color(1, 0.85, 0.5)))
	_nodes.append(UI.label(self, "三个箱子挨在一起。打开一个，另外两个就会掉回隙间里去。", 106, 12, Color(0.9, 0.9, 1.0), 10))
	var y := 142.0
	y = _opt("木箱\n随机一件普通或稀有的宝具", y, true, func(): _open([_roll(0, 1)], ""))
	var ids := BOXES.keys()
	while boxes.size() < 2:
		boxes.append(ids.pop_at(G.rng.randi_range(0, ids.size() - 1)))
	for a in OS.get_cmdline_user_args():   # 测试：--box=dark,swap
		if a.begins_with("--box="):
			boxes = Array(a.trim_prefix("--box=").split(","))
	var bi := 0
	for id in ["wood"] + boxes:
		var bp := UI.picture(self, "bx_" + id, 51)
		bp.position.x = 22.0 + bi * 58.0
		bi += 1
	for id in boxes:
		var bid: String = id
		y = _opt("%s\n%s" % BOXES[bid], y, can(bid), func(): take(bid))
	_opt("不打开，直接离开", y, true, func(): G.main.node_done())

func can(id: String) -> bool:
	match id:
		"lock": return G.run.money >= LOCK
		"seal": return G.run.max_hearts >= 3 and G.roll_relic(2, 2) != ""
		"bite": return G.run.hearts >= 2 and G.roll_relic(0, 1) != ""
		"swap": return not _old().is_empty()
		"dark": return G.roll_relic(1, 2) != ""
	return true

## 能拿去换的宝具：还有更高一级的可以换才算；拿到手就生效的不能换，不然等于白拿
func _old() -> Array:
	return G.run.relics.filter(func(r): return Db.RELICS[r].rar < 2 and not Db.RELICS[r].has("chars") and not STUCK.has(r) and G.roll_relic(Db.RELICS[r].rar + 1, Db.RELICS[r].rar + 1) != "")

func take(id: String) -> void:
	_mark(id)
	match id:
		"lock":
			G.run.money -= LOCK
			var ids := []
			for i in 3:
				ids.append(_roll(0, 2, ids))
			_open(ids, "")
		"seal":
			G.run.max_hearts -= 1
			G.ach("seal")
			G.run.hearts = mini(G.run.hearts, G.run.max_hearts)
			_open([_roll(2, 2)], "封条碎了，胸口一阵发凉。")
		"bite":
			G.run.hearts = maxi(1, G.run.hearts - 1)
			Au.sfx("phit")
			var a := _roll(0, 1)
			_both([a, _roll(0, 1, [a])], "被咬了一口（失去 1 心）。它松开嘴，吐出了两样东西。")
		"wet":
			_text(Ops.apply([["acard", 2], ["money", 30]]), "一打开，卡片就飞了出来。")
		"heavy":
			_text(Ops.apply([["money", 110]]), "全是零钱。数了好一会儿。")
		"swap":
			_swap()
		"dark":
			if G.rng.randf() < 0.6:
				_open([_roll(1, 2)], "摸到了！凉凉的，有棱有角。")
			else:
				_text(["什么都没有拿到"], "软软的，暖暖的，还会叫。……是毛玉。它看起来很满意。")

func _mark(id: String) -> void:
	if G.bot:
		return
	var m: Array = G.meta.get_or_add("boxes", [])
	if not m.has(id):
		m.append(id)
		G.save_meta()
	if m.size() >= BOXES.size():
		G.ach("box_all")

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
		y += UI.label(self, note, y, 12, Color(1, 0.65, 0.7), 10).size.y + 5.0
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

func _wipe() -> void:
	for n in _nodes:
		n.queue_free()
	_nodes.clear()
	_choices.clear()

## 没有宝具可拿的结果：一句话，加上拿到了什么
func _text(lines: Array, note: String) -> void:
	_wipe()
	G.save_run("map", {})
	Au.sfx("coin")
	var l := UI.label(self, note, 92, 12, Color(0.92, 0.92, 1.0), 10)
	var r := UI.label(self, "\n".join(lines), 98.0 + l.size.y, 12, Color(1, 0.9, 0.55), 10)
	_choices.append(func(): G.main.node_done())
	UI.button(self, "继续", 108.0 + l.size.y + r.size.y, _choices[0], 28.0)

## 两件都拿走
func _both(ids: Array, note: String) -> void:
	ids = ids.filter(func(x): return x != "")
	_wipe()
	var l := UI.label(self, note, 90, 12, Color(1, 0.65, 0.7), 10)
	var y := 96.0 + l.size.y
	for id in ids:
		G.add_relic(id)
		y += UI.card_row(self, y, ["relic", id], G.relic_text(id)) + 4.0
	G.save_run("map", {})
	_choices.append(func(): G.main.node_done())
	UI.button(self, "收下", y + 4.0, _choices[0], 28.0)

## 以旧换新：自己挑一件放进去
func _swap() -> void:
	_wipe()
	var old := _old()
	_nodes.append(UI.label(self, "放哪一件进去？", 90, 12, Color(1, 0.85, 0.5)))
	var sc := UI.Scroll.new(Vector2(0, 108), Vector2(G.FIELD_W, G.field_h() - 114.0))
	add_child(sc)
	_nodes.append(sc)
	var cy := 0.0
	for id in old:
		var rid: String = id
		var cb := func():
			var up := _roll(Db.RELICS[rid].rar + 1, Db.RELICS[rid].rar + 1)
			G.run.relics.erase(rid)
			_open([up], "「%s」掉了进去，换上来的是这个。" % Db.RELICS[rid].name)
		var rh := UI.card_row(sc.content, cy, ["relic", rid], G.relic_text(rid))
		sc.add_tap(Rect2(6, cy, G.FIELD_W - 12.0, rh), cb)
		_choices.append(cb)
		cy += rh + 4.0
	sc.content_h = cy

func bot_step() -> void:
	if not _choices.is_empty():
		_choices[G.rng.randi_range(0, _choices.size() - 1)].call()
