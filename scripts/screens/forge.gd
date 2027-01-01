extends Node2D
## 「符卡工房」：左边是边改边放的预览，右边七个选项，点左半边往回翻、点右半边往后翻。做法和符卡码在 battle/forge.gd。

const PV := 0.5   # 预览缩小多少

var card := {}
var res := {}          # 从试躲回来：{"hits", "grazes", "from"}
var layer := 0
var stage: Stage
var _name: Label
var _dense: Label
var _bar: ColorRect
var _rows := []
var _pen: Button      # 用到「画一幅」时才出来
var _tabs := []
var _rng := RandomNumberGenerator.new()

func setup(arg: Dictionary) -> void:
	_rng.randomize()
	res = arg if arg.has("hits") else {}
	var last := Forge.decode(G.meta.get("forge_last", ""))
	card = last if not last.is_empty() else Forge.fresh()
	if arg.has("card") and arg.get("from", "edit") == "edit":
		card = arg.card

func _ready() -> void:
	var h := G.field_h()
	UI.backdrop(self)
	UI.button(self, "", 3, _rename, 22.0, false, {}, 4, G.FIELD_W - 8)
	_name = UI.label(self, "", 8, 12, Color(1, 0.86, 0.6), 6)
	_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage = Stage.new()
	stage.position = Vector2(4, 28)
	stage.size = Vector2(G.FIELD_W, h) * PV
	stage.card = card
	add_child(stage)
	_pen = UI.button(self, "改图", 28.0 + h * PV - 22.0, _paint, 20.0, false, {}, 58, 44)
	var x := 108.0
	for i in Forge.MAX_LAYERS:
		var k: int = i
		_tabs.append(UI.button(self, "", 28, func(): _tab(k), 22.0, false, {}, x + i * 30.0, 28))
	for i in Forge.ROWS.size():
		var k: int = i
		var y := 53.0 + i * 22.0
		var bg := ColorRect.new()
		bg.color = Color(0.17, 0.14, 0.32, 0.95)
		bg.position = Vector2(x, y)
		bg.size = Vector2(88, 20)
		add_child(bg)
		bg.gui_input.connect(func(ev):
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				Au.sfx("click")
				change(k, 1 if ev.position.x > 44.0 else -1))
		var a := UI.label(self, "◀", y + 5, 10, Color(0.65, 0.6, 0.9), x + 2, 10)
		var c := UI.label(self, "▶", y + 5, 10, Color(0.65, 0.6, 0.9), x + 76, 10)
		var l := UI.label(self, "", y + 4, 12, Color.WHITE, x + 10, 68)
		for q in [a, c, l]:
			q.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_rows.append(l)
	var y2 := 28.0 + h * PV + 4.0
	var bb := ColorRect.new()
	bb.color = Color(0.16, 0.14, 0.28)
	bb.position = Vector2(4, y2)
	bb.size = Vector2(100, 4)
	add_child(bb)
	_bar = ColorRect.new()
	_bar.position = bb.position
	_bar.size = Vector2(0, 4)
	add_child(_bar)
	_dense = UI.label(self, "", 209, 10, Color(0.85, 0.85, 1.0), 108, 88)
	y2 = maxf(y2 + 9.0, 224.0)
	var w3 := 62.0
	UI.button(self, "随便来", y2, _dice, 24.0, false, {}, 4, w3)
	UI.button(self, "谁来放", y2, _caster, 24.0, false, {}, 69, w3)
	UI.button(self, "我的符卡", y2, _mine, 24.0, false, {}, 134, w3)
	y2 += 27.0
	UI.button(self, "存起来", y2, _save, 24.0, false, {}, 4, w3)
	UI.button(self, "发给朋友", y2, _share, 24.0, false, {}, 69, w3)
	UI.button(self, "收一张", y2, _paste, 24.0, false, {}, 134, w3)
	y2 += 27.0
	UI.button(self, "试着躲一次（24 秒，只躲不打）", y2, _try, 24.0, false, {}, 4, G.FIELD_W - 8)
	UI.button(self, "返回", h - 28.0, on_back, 23.0, false, {}, 4, G.FIELD_W - 8)
	_show()
	if not res.is_empty():
		_result()

func on_back() -> void:
	_keep()
	G.main.goto("chars", {"tab": 1})

func _keep() -> void:
	G.meta["forge_last"] = Forge.encode(card)
	G.save_meta()

# ---------------------------------------------------------------- 改
func _show() -> void:
	UI.put(_name, card.name)
	layer = clampi(layer, 0, card.layers.size() - 1)
	for i in _tabs.size():
		UI.set_text(_tabs[i], "＋" if i == card.layers.size() else str(i + 1) if i < card.layers.size() else "")
		_tabs[i].visible = i <= card.layers.size()
		_tabs[i].modulate = Color(1.0, 0.9, 0.55) if i == layer else Color(0.8, 0.8, 1.0)
	for i in _rows.size():
		var v: int = card.layers[layer][i]
		var s: String = (Forge.ROWS[i][0] + "·" if i in [3, 4, 5] else "") + Forge.ROWS[i][1][v]
		if card.layers[layer][0] == Forge.PIC:   # 画一幅：没有「颗数」，改成大小；七色就是照画上的颜色
			s = "大小·" + Forge.PIC_SIZE[v] if i == 3 else "原来的色" if i == 2 and v == 8 else s
		UI.put(_rows[i], s)
		_rows[i].add_theme_color_override("font_color", BulletLayer.COLORS[v].lerp(Color.WHITE, 0.25) if i == 2 and v < 8 else Color(0.96, 0.94, 1.0))
	_pen.visible = card.layers.any(func(l): return l[0] == Forge.PIC)
	var d := Forge.dense(card)
	_bar.size.x = minf(100.0, d)
	_bar.color = Color(1, 0.4, 0.45) if d > Forge.MAX_DENSE else Color(1, 0.8, 0.4) if d > 65 else Color(0.5, 0.95, 0.7)
	UI.put(_dense, "弹量 %d　%s" % [d, "太满了" if d > Forge.MAX_DENSE else "很凶" if d > 65 else "正好" if d > 35 else "清淡"])
	stage.restart(card)

func change(row: int, dir: int) -> void:
	var l: Array = card.layers[layer]
	l[row] = posmod(l[row] + dir, Forge.ROWS[row][1].size())
	if row == 0 and l[0] == Forge.PIC:
		l[2] = 8
	_show()

## 画板：8×8 格，点或拖着涂
func _paint() -> void:
	var ov := UI.Overlay.new("画一幅小画", 262.0)
	add_child(ov)
	var pad := Pad.new()
	pad.position = Vector2(28, ov.y)
	pad.pic = Forge.pic(card)
	ov.panel.add_child(pad)
	ov.y += 150.0
	var inks := Inks.new()
	inks.position = Vector2(10, ov.y)
	inks.pad = pad
	ov.panel.add_child(inks)
	ov.y += 26.0
	var n := [0]
	UI.button(ov.panel, "换个样子", ov.y, func():
		n[0] = (n[0] + 1) % Forge.PICS.size()
		pad.pic = Forge.PICS[n[0]][1].replace("|", "")
		pad.queue_redraw(), 24.0, false, {}, 8, 90)
	UI.button(ov.panel, "全部擦掉", ov.y, func():
		pad.pic = ".".repeat(64)
		pad.queue_redraw(), 24.0, false, {}, 102, 90)
	ov.y += 28.0
	var done := func():
		if pad.pic.count(".") < 64:
			card["pic"] = pad.pic
			for l in card.layers:   # 画了颜色就照画上的来
				if l[0] == Forge.PIC:
					l[2] = 8
		_show()
	ov.on_back = done
	ov.add_button("画好了", func():
		ov.close()
		done.call())

func _tab(i: int) -> void:
	if i == card.layers.size():   # 加一层
		card.layers.append([(card.layers[-1][0] + 2) % Forge.EM.size(), (card.layers[-1][1] + 1) % Forge.SH.size(), (card.layers[-1][2] + 1) % 8, 1, 2, 1, 0])
		layer = i
	elif i == layer and card.layers.size() > 1:   # 再点一次当前这层：拿掉
		UI.confirm(self, "拿掉第 %d 层吗？" % (i + 1), func():
			card.layers.remove_at(i)
			_show())
		return
	else:
		layer = i
	_show()

func _dice() -> void:
	var old: String = card.get("pic", "")
	card = Forge.random_card(_rng, card.who)
	if old != "" and not card.has("pic"):   # 画过的小画留着，换回「画一幅」还在
		card["pic"] = old
	layer = 0
	_show()

func _caster() -> void:
	var ws := Forge.casters()
	card.who = ws[(ws.find(card.who) + 1) % ws.size()]
	G.main.toast(Forge.who_name(card.who))
	_show()

func _rename() -> void:
	var ov := UI.Overlay.new("起个名字", 176.0)
	add_child(ov)
	var le := LineEdit.new()
	le.position = Vector2(12, ov.y)
	le.custom_minimum_size = Vector2(G.FIELD_W - 24, 26)
	le.size = le.custom_minimum_size
	le.max_length = 18
	le.text = card.name
	ov.panel.add_child(le)
	ov.y += 34.0
	ov.add_button("换一个", func(): le.text = Forge.random_name(_rng), 26.0)
	ov.add_button("就叫这个", func():
		var n := le.text.replace("#", "").replace("【", "").replace("】", "").replace("\n", "").strip_edges()
		if n != "":
			card.name = n
		ov.close()
		_show(), 26.0)
	ov.add_button("算了", func(): ov.close(), 26.0)

# ---------------------------------------------------------------- 存、发、收
func _list() -> Array:
	return G.meta.get_or_add("forge", [])

func _find(code: String) -> int:
	for i in _list().size():
		if _list()[i].code == code:
			return i
	return -1

func _save() -> void:
	var code := Forge.encode(card)
	if _find(code) >= 0:
		G.main.toast("这张已经存过了")
		return
	if _list().size() >= Forge.KEEP:
		G.main.toast("最多存 %d 张，先去「我的符卡」里删一张" % Forge.KEEP)
		return
	_list().push_front({"code": code, "best": -1})
	_keep()
	G.main.toast("存好了：" + card.name)
	G.ach("forge1")

func _share() -> void:
	DisplayServer.clipboard_set(Forge.encode(card))
	_keep()
	var ov := UI.Overlay.new("已复制符卡码", 182.0)
	add_child(ov)
	ov.add_label("把剪贴板里的这一行发给朋友，对方在符卡工房点「收一张」就能收到：")
	ov.add_label(Forge.encode(card), Color(0.75, 0.95, 1.0))
	ov.add_button("知道了", func(): ov.close())

func _paste() -> void:
	var c := Forge.decode(DisplayServer.clipboard_get())
	if c.is_empty():
		G.main.toast("剪贴板里没有符卡码")
		return
	card = c
	layer = 0
	_show()
	G.main.toast("收到了：" + card.name)

func _mine() -> void:
	var ov := UI.Overlay.new("我的符卡　%d / %d" % [_list().size(), Forge.KEEP], G.field_h() - 40.0)
	add_child(ov)
	ov.add_close()
	if _list().is_empty():
		ov.add_label("还没有存过。拼好一张之后点「存起来」。")
		return
	var sc := UI.Scroll.new(Vector2(0, ov.y), Vector2(G.FIELD_W, G.field_h() - 48.0 - ov.y))
	ov.panel.add_child(sc)
	var y := 0.0
	for it in _list():
		var c := Forge.decode(it.code)
		if c.is_empty():
			continue
		var bg := ColorRect.new()
		bg.color = Color(0.2, 0.17, 0.36, 0.95)
		bg.position = Vector2(8, y)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sc.content.add_child(bg)
		var im := Sprite2D.new()
		im.texture = G.tex(Forge.tex(c.who))
		im.scale = Vector2.ONE * 28.0 / im.texture.get_height()
		im.position = Vector2(22, y + 18)
		sc.content.add_child(im)
		var a := UI.label(sc.content, c.name, y + 4, 10, Color(1, 0.88, 0.65), 38, 130)
		var b := UI.label(sc.content, "还没试过" if it.best < 0 else "无伤躲过" if it.best == 0 else "最好：被弹 %d 次" % it.best, y + 6 + a.size.y, 10, Color(0.85, 0.85, 1.0), 38, 130)
		var hh := maxf(36.0, a.size.y + b.size.y + 10.0)
		bg.size = Vector2(G.FIELD_W - 16, hh)
		for q in [a, b]:
			q.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		UI.label(sc.content, "删", y + 11, 12, Color(1, 0.6, 0.65), G.FIELD_W - 32, 20)
		sc.add_tap(Rect2(G.FIELD_W - 36, y, 28, hh), func(): UI.confirm(ov, "删掉「%s」吗？" % c.name, func():
			_list().erase(it)
			G.save_meta()
			ov.close()
			_mine()))
		sc.add_tap(Rect2(8, y, G.FIELD_W - 46, hh), func():
			card = c
			layer = 0
			ov.close()
			_show())
		y += hh + 3.0
	sc.content_h = y

# ---------------------------------------------------------------- 试躲
func _try() -> void:
	if Forge.dense(card) > Forge.MAX_DENSE:
		G.main.toast("太满了，没有地方躲。把弹量降到 %d 以下" % Forge.MAX_DENSE)
		return
	_keep()
	G.main.start_forge(card, G.meta.get("last_char", "reimu"))

func _result() -> void:
	var daily: bool = res.get("from", "") == "daily"
	var n: int = res.hits
	var c: Dictionary = res.card
	var note := ""
	if daily:
		var d: Dictionary = G.meta.get_or_add("forge_day", {"date": "", "best": -1, "days": 0})
		if d.date != G.today():
			d.date = G.today()
			d.best = -1
			d.days = int(d.days) + 1
		if d.best < 0 or n < d.best:
			d.best = n
			note = "今天的最好成绩！"
	else:
		var i := _find(Forge.encode(c))
		if i >= 0 and (_list()[i].best < 0 or n < _list()[i].best):
			_list()[i].best = n
			note = "这张的最好成绩！"
	G.save_meta()
	if n == 0:
		G.ach("forge0")
	var ov := UI.Overlay.new(c.name, 190.0)
	add_child(ov)
	ov.add_label("%s的符卡，%s\n擦弹 %d 次%s" % [Forge.who_name(c.who), "一下都没碰到！" if n == 0 else "被弹 %d 次" % n, res.grazes, "\n" + note if note != "" else ""], Color(1, 0.95, 0.75) if n == 0 else Color(0.9, 0.9, 1.0))
	ov.add_button("再来一次", func(): G.main.start_forge(c, G.meta.get("last_char", "reimu"), res.from))
	if daily:
		ov.add_button("拿来改改看", func():
			card = c.duplicate(true)
			layer = 0
			ov.close()
			_show())
	ov.add_button("回去" if daily else "继续改", func():
		ov.close()
		if daily:
			on_back())

# ---------------------------------------------------------------- 画板
class Pad extends Control:
	const C := 18.0
	var pic := ""
	var ink := "3"     # "." 是橡皮
	func _init() -> void:
		size = Vector2(C * 8, C * 8)
	func _gui_input(ev: InputEvent) -> void:
		if (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT) or (ev is InputEventMouseMotion and ev.button_mask & MOUSE_BUTTON_MASK_LEFT):
			if ev is InputEventMouseMotion:   # 划得快时一次跳好几格：中间的也涂上
				for i in 8:
					dab(ev.position - ev.relative * (i / 8.0))
			dab(ev.position)
			accept_event()
	func dab(p: Vector2) -> void:
		var x := int(floorf(p.x / C))
		var y := int(floorf(p.y / C))
		if x < 0 or x > 7 or y < 0 or y > 7 or pic[y * 8 + x] == ink:
			return
		pic[y * 8 + x] = ink
		queue_redraw()
	func _draw() -> void:
		for i in 64:
			var r := Rect2(i % 8 * C, i / 8 * C, C - 1.0, C - 1.0)
			draw_rect(r, Color(0.05, 0.03, 0.13))
			if pic[i] != ".":
				draw_circle(r.get_center(), 7.5, BulletLayer.COLORS[int(pic[i])])
				draw_circle(r.get_center(), 4.5, Color(1, 1, 1, 0.9))

## 八种颜色和橡皮
class Inks extends Control:
	const C := 20.0
	var pad: Pad
	func _init() -> void:
		size = Vector2(C * 9, 22)
	func _gui_input(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			var i := clampi(int(ev.position.x / C), 0, 8)
			pad.ink = "." if i == 8 else str(i)
			Au.sfx("click")
			queue_redraw()
	func _draw() -> void:
		for i in 9:
			var c := Vector2(C * (i + 0.5), 11)
			if pad.ink == ("." if i == 8 else str(i)):
				draw_rect(Rect2(C * i + 1.0, 1, C - 2.0, 20), Color(1, 0.9, 0.6), false, 1.0)
			if i < 8:
				draw_circle(c, 7.0, BulletLayer.COLORS[i])
			else:   # 橡皮：打叉的空格
				draw_rect(Rect2(c - Vector2(6, 6), Vector2(12, 12)), Color(0.6, 0.58, 0.8), false, 1.0)
				draw_line(c - Vector2(4, 4), c + Vector2(4, 4), Color(1, 0.6, 0.65), 1.5)
				draw_line(c + Vector2(4, -4), c + Vector2(-4, 4), Color(1, 0.6, 0.65), 1.5)

# ---------------------------------------------------------------- 预览
## 半张大小的小舞台：没有自机、不会被弹，过 14 秒从头放
class Stage extends Control:
	var card := {}
	var bullets: BulletLayer
	var player := {"position": Vector2(100, 280), "invuln": 0.0}
	var field_h := 356.0
	var state := "demo"
	var weather := {"wind": 0.0}
	var fx = null
	var _root := Node2D.new()
	var _who := Sprite2D.new()
	var _st := {}
	var _t := -0.5

	func _init() -> void:
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _ready() -> void:
		field_h = G.field_h()
		var bg := ColorRect.new()
		bg.color = Color(0.03, 0.02, 0.1)
		bg.size = size
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bg)
		_root.scale = Vector2(PV, PV)
		add_child(_root)
		_who.position = Vector2(100, 70)
		_root.add_child(_who)
		bullets = BulletLayer.new()
		bullets.mute = true
		_root.add_child(bullets)
		restart(card)

	func restart(c: Dictionary) -> void:
		card = c
		_st = {}
		_t = -0.3
		if bullets != null:
			bullets.clear_all()
			bullets.vanish.clear()
			_who.texture = G.tex(Forge.tex(c.who))

	func graze_radius() -> float:
		return 0.0

	func _process(dt: float) -> void:
		dt = minf(dt, 0.05)
		_t += dt
		player.position = Vector2(100.0 + 60.0 * sin(_t * 0.7), field_h - 70.0)
		if _t > 0.0:
			Forge.step(card, _st, _t, dt, self, _who.position)
		if _t > 14.0:
			restart(card)
		bullets.tick(dt, self)
		queue_redraw()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.55, 0.5, 0.85), false, 1.0)
