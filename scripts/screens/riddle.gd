extends Node2D
## 难题：一张张题目，点开看出题人说什么、有哪些规则，换好角色就出发。

var _ch := "reimu"
var _sc: UI.Scroll

func setup(_arg: Dictionary) -> void:
	_ch = G.meta.get("last_char", "reimu")
	if not G.meta.chars.get(_ch, false):
		_ch = "reimu"

func _ready() -> void:
	var h := G.field_h()
	UI.backdrop(self)
	UI.label(self, "难题", 5, 12, Color(1, 0.85, 0.55))
	UI.label(self, "别人出的题，通关就算解开。解开 %d / %d" % [Riddles.total(), Riddles.LIST.size()], 21, 10, Color(0.88, 0.88, 1.0))
	_sc = UI.Scroll.new(Vector2(0, 38), Vector2(G.FIELD_W, h - 38 - 34))
	add_child(_sc)
	UI.button(self, "返回", h - 30, on_back, 24.0)
	var y := 0.0
	for r in Riddles.LIST:
		var id: String = r[0]
		var open := Riddles.open(id)
		var ok := Riddles.done(id)
		var bg := ColorRect.new()
		bg.color = Color(0.36, 0.26, 0.14, 0.95) if not ok.is_empty() else Color(0.2, 0.15, 0.34, 0.95) if open else Color(0.12, 0.11, 0.2, 0.95)
		bg.position = Vector2(6, y)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_sc.content.add_child(bg)
		var f := UI.picture(_sc.content, r[1], y + 4)   # 出题人
		var k := minf(1.0, 30.0 / f.texture.get_width())
		f.scale = Vector2(k, k)
		f.position.x = 24.0 - f.texture.get_width() * k / 2.0
		f.modulate = Color.WHITE if open else Color(0, 0, 0, 0.8)
		var w := G.FIELD_W - 56.0
		var t := UI.label(_sc.content, r[3] if open else "？？？", y + 5, 12, Color(1, 0.9, 0.65) if open else Color(0.6, 0.6, 0.75), 44, w)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var txt: String = Riddles.need(id)
		if open:
			txt = "%s出的题\n%s" % [r[2], "、".join(r[4].map(func(x): return Db.rule_def(x)[0]))]
			if not ok.is_empty():
				txt += "\n解开：" + "、".join(ok.map(func(c): return Db.CHARS[c].short))
		var l := UI.label(_sc.content, txt, y + 21, 10, Color(0.88, 0.88, 0.98) if open else Color(0.55, 0.55, 0.7), 44, w)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var hh := maxf(40.0, 27.0 + l.size.y)
		bg.size = Vector2(G.FIELD_W - 12, hh)
		if open:
			_sc.add_tap(Rect2(6, y, G.FIELD_W - 12, hh), _ask.bind(id))
		y += hh + 4.0
	_sc.content_h = y

func _ask(id: String) -> void:
	var r := Riddles.get_def(id)
	var rules := "\n".join(r[4].map(func(x): return "· %s：%s" % Db.rule_def(x)))
	if r[5] > 0:
		rules += "\n· 难度：" + G.asc_name(r[5])
	var w := G.FIELD_W - 24.0
	var said := "%s：「%s」" % [r[2], r[6] if Riddles.done(id).is_empty() else r[7]]   # 解开以后换成答完的那句
	var ov := UI.Overlay.new(r[3], 34.0 + UI.text_h(said, w, 12) + UI.text_h(rules, w, 10) + 14.0 + 28.0 * 3 + 8.0)
	add_child(ov)
	UI.label(ov.panel, said, ov.y, 12, Color(0.95, 0.92, 1.0), 12, w).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	ov.y += UI.text_h(said, w, 12) + 6.0
	UI.label(ov.panel, rules, ov.y, 10, Color(1.0, 0.85, 0.6), 12, w).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	ov.y += UI.text_h(rules, w, 10) + 8.0
	var bx := []
	var name_of := func(): return "角色：%s%s ▶" % [Db.CHARS[_ch].short, G.kit_mark(G.kit_pick(_ch))]
	bx.append(ov.add_button(name_of.call(), func():
		var ids := Db.CHARS.keys().filter(func(c): return G.meta.chars.get(c, false))
		_ch = ids[(ids.find(_ch) + 1) % ids.size()]
		UI.set_text(bx[0], name_of.call()), 24.0))
	ov.add_button("接下这道题", func(): Riddles.start(id, _ch, G.kit_pick(_ch)), 24.0)
	ov.add_button("再想想", func(): ov.close(), 24.0)

func on_back() -> void:
	G.main.goto("chars")
