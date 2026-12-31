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
	if _id != "" and not Follow.by_title(_id).is_empty():
		return Follow.by_title(_id)
	# 第三章：还没拿到碎片时，第一个事件必定是纸人的出题
	var way3: String = run.get("way", "") if run.chapter == 3 else ""
	var clue: Dictionary = Moon.CLUE if way3 == "moon" else Beast.CLUE if way3 == "beast" else Db.CLUE_EVENT
	if _id == "clue" or (run.chapter == 3 and not run.sh[2] and not run.seen_ev.has(clue.title)):
		run.seen_ev.append(clue.title)
		return clue
	var fo := Follow.pick()   # 有后续的事件
	if not fo.is_empty():
		run.seen_ev.append(fo.title)
		return fo
	var skip: Array = Db.EVENT_SKIP.get(run.char, []) + (Moon.BAMBOO if way3 in ["moon", "beast"] else [])
	var way: String = run.get("way", "") if Db.WAYS.get(int(run.chapter), {}).has(run.get("way", "")) else ""
	if way in ["under", "cave"]:   # 只在第二章出现的，说的都是原来那条路上的事
		skip = skip + Db.EVENTS.filter(func(e): return e.get("ch", []) == [2] and not e.has("way")).map(func(e): return e.title)
	elif way == "temple":   # 同上；娜兹玲在这条路上是对手，不来摆摊
		skip = skip + ["寻宝的小老鼠"] + Db.EVENTS.filter(func(e): return e.get("ch", []) == [1] and not e.has("way")).map(func(e): return e.title)
	elif way == "yama":   # 同上；山上没有湖边的妖精
		skip = skip + Db.EVENTS.filter(func(e): return e.get("ch", []) == [1] and not e.has("way")).map(func(e): return e.title)
	elif way == "castle":   # 同上
		skip = skip + Db.EVENTS.filter(func(e): return e.get("ch", []) == [4] and not e.has("way")).map(func(e): return e.title)
	elif way == "back":   # 同上；童子的排练、走廊和字条本来就是这边的事，留着
		skip = skip + Db.EVENTS.filter(func(e): return e.get("ch", []) == [4] and not e.has("way") and not e.title in ["没有尽头的走廊", "两位童子的排练", "另一个自己的字条"]).map(func(e): return e.title)
	var here := func(e): return (not e.has("ch") or e.ch.has(run.chapter)) and (not e.has("way") or e.way == way)
	var pool := Db.EVENTS.filter(func(e): return here.call(e) and not run.seen_ev.has(e.title) and not skip.has(e.title))
	pool = pool.filter(func(e): return e.get("who", run.char) == run.char)
	if G.off("acard"):   # 能力卡还没开放，送卡的事件先不来
		pool = pool.filter(func(e): return not str(e).contains("acard"))
	var own: Array = pool.filter(func(e): return e.has("who"))
	if not own.is_empty() and G.rng.randf() < 0.5:   # 有专属事件时，一半概率遇到
		pool = own
	if pool.is_empty():
		pool = Db.EVENTS.filter(func(e): return here.call(e) and not e.has("who") and not skip.has(e.title))
	var e: Dictionary = pool[G.rng.randi_range(0, pool.size() - 1)]
	run.seen_ev.append(e.title)
	return e

## 把称呼换成当前角色的
func _me(t: String) -> String:
	if G.run.char == "marisa":
		return t.replace("巫女大人", "魔法使小姐").replace("巫女姐姐", "魔法使姐姐").replace("博丽的巫女", "黑白的魔法使").replace("巫女", "魔法使")
	if G.run.char == "youmu":
		return t.replace("巫女大人", "庭师小姐").replace("巫女姐姐", "拿刀的姐姐").replace("博丽的巫女", "白玉楼的庭师").replace("巫女", "庭师")
	if G.run.char == "sanae":
		return t.replace("巫女大人", "风祝大人").replace("巫女姐姐", "风祝姐姐").replace("博丽的巫女", "守矢的风祝").replace("巫女", "风祝")
	if G.run.char == "sakuya":
		return t.replace("巫女大人", "女仆小姐").replace("巫女姐姐", "女仆姐姐").replace("博丽的巫女", "红魔馆的女仆长").replace("巫女", "女仆")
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
	UI.low(self)
	ev = _pick()
	UI.picture(self, ev.art, 22)
	if ev.has("pt"):   # 背景上再站一个人
		var pt := Sprite2D.new()
		pt.texture = G.tex(ev.pt)
		var k := 58.0 / pt.texture.get_height()
		pt.scale = Vector2(k, k)
		pt.position = Vector2(G.FIELD_W - 44.0, 22 + 64 - 29)
		add_child(pt)
	if ev.art == "ev_kappa":
		G.see("nitori")
	elif ev.art == "ev_kourin":
		G.see("rinnosuke")
	UI.label(self, ev.title, 90, 12, Color(0.7, 1.0, 0.75))
	_talk = ev.get("talk", [])
	if ev.has("line") or ev.has("after"):
		_talk = Follow.talk_of(ev)
	elif G.run.char != "reimu":   # 换成当前角色的台词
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
		_next_btn.position.y = maxf(172.0, _line.position.y + UI.fit(_line, 60.0) + 6.0)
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
	for ch in choices():
		var b := UI.button(self, ch.text, y, func(): _choose(ch), 30.0, true)
		if ch.has("cost") and G.run.money < ch.cost:
			UI.set_disabled(b, true)
		_buttons.append(b)
		y += b.size.y + 4

## 能选的选项（有的只在前几章才有意义）
func choices() -> Array:
	return ev.choices.filter(func(c): return int(G.run.chapter) <= int(c.get("max_ch", 9)))

func _choose(ch: Dictionary) -> void:
	if _done:
		return
	_done = true
	if ch.has("cost"):
		G.run.money -= ch.cost
	var ops: Array = ch.ops
	if ch.has("alt") and G.rng.randf() < 0.5:
		ops = ch.alt
	var lines := Ops.apply(ops)
	if lines.is_empty() and ch.has("cost"):
		lines.append("付了 %d 钱" % ch.cost)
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
	UI.fit(l, G.field_h() - _res_y - 42.0)   # 三张能力卡的说明很长：放不下就换小字，「继续」不能掉出屏幕
	UI.button(self, "继续", _res_y + 10 + UI.text_h(l.get_meta("raw", l.text), l.size.x, l.get_theme_font_size("font_size")), _finish, 26.0)

func bot_step() -> void:
	if _next_btn != null:
		_next_line()
		return
	if _done:
		_finish()
		return
	var ok: Array = choices().filter(func(c): return not c.has("cost") or G.run.money >= c.cost)
	_choose(ok[G.rng.randi_range(0, ok.size() - 1)])
