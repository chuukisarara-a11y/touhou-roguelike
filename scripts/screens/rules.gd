extends Node2D
## 自选规则：自己挑角色、难度和任意几条规则开一局。规则有加有减，合计成「挑战值」，记每个角色通关过的最高值。

var _sc: UI.Scroll
var _top: Label
var _pick := {}   # {"char", "asc", "rules"}

func setup(_arg: Dictionary) -> void:
	var m: Dictionary = G.meta.get("custom", {})
	var ch: String = m.get("char", G.meta.get("last_char", "reimu"))
	if not G.meta.chars.get(ch, false):
		ch = "reimu"
	_pick = {"char": ch, "asc": int(m.get("asc", 0)), "rules": Array(m.get("rules", [])).filter(func(r): return Db.rule_def(r).size() > 0)}
	_fix_asc()

func _fix_asc() -> void:
	_pick.asc = clampi(_pick.asc, -1, G.meta.asc.get(_pick.char, 0))

func _kit() -> int:
	return G.meta.get("kit_pick", {}).get(_pick.char, 0) if G.kit_open(_pick.char) else 0

func _ready() -> void:
	var h := G.field_h()
	UI.backdrop(self)
	UI.label(self, "自选规则", 5, 12, Color(1, 0.85, 0.55))
	_top = UI.label(self, "", 22, 10, Color(0.9, 0.9, 1.0))
	UI.button(self, "%s%s ▶" % [Db.CHARS[_pick.char].short, "·乙" if _kit() == 1 else ""], 37, _next_char, 22.0, false, {}, 6, 93)
	UI.button(self, "难度 %s ▶" % ("普通" if _pick.asc == 0 else G.asc_name(_pick.asc)), 37, _next_asc, 22.0, false, {}, 101, 93)
	_sc = UI.Scroll.new(Vector2(0, 64), Vector2(G.FIELD_W, h - 64 - 34))
	add_child(_sc)
	UI.button(self, "返回", h - 30, on_back, 24.0, false, {}, 6, 60)
	UI.button(self, "出发", h - 30, _go, 24.0, false, {}, 70, 124)
	_list()

func _list() -> void:
	for c in _sc.content.get_children():
		_sc.content.remove_child(c)
		c.queue_free()
	_sc.taps.clear()
	var y := 0.0
	for sec in [["占便宜（挑战值减少）", func(p): return p < 0], ["换个玩法", func(p): return p == 0], ["自找麻烦（挑战值增加）", func(p): return p > 0]]:
		var t := UI.label(_sc.content, sec[0], y + 2, 10, Color(0.75, 0.72, 0.95), 10)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		y += 16.0
		for r in Db.RULE_PT:
			if not sec[1].call(Db.RULE_PT[r]):
				continue
			var id: String = r
			var d := Db.rule_def(id)
			var on: bool = _pick.rules.has(id)
			var pt: int = Db.RULE_PT[id]
			var bg := ColorRect.new()
			bg.color = (Color(0.14, 0.34, 0.26) if pt < 0 else Color(0.42, 0.18, 0.24) if pt > 0 else Color(0.2, 0.26, 0.46)) if on else Color(0.13, 0.11, 0.24)
			bg.position = Vector2(6, y)
			bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_sc.content.add_child(bg)
			var a := UI.label(_sc.content, ("● " if on else "○ ") + d[0], y + 4, 12, Color(1, 0.92, 0.7) if on else Color(0.72, 0.72, 0.85), 12, 140)
			a.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			if pt != 0:
				var pl := UI.label(_sc.content, "%+d" % pt, y + 4, 12, Color(0.6, 1.0, 0.75) if pt < 0 else Color(1, 0.6, 0.6), G.FIELD_W - 44, 32)
				pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			var b := UI.label(_sc.content, d[1], y + 20, 10, Color(0.88, 0.88, 0.98) if on else Color(0.6, 0.6, 0.72), 12, G.FIELD_W - 24)
			b.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			var hh := 24.0 + b.size.y
			bg.size = Vector2(G.FIELD_W - 12, hh)
			_sc.add_tap(Rect2(6, y, G.FIELD_W - 12, hh), func(): _toggle(id))
			y += hh + 3.0
		y += 4.0
	_sc.content_h = y
	var best: int = G.meta.get("custom", {}).get("best", {}).get(_pick.char, -99)
	UI.put(_top, "挑战值 %d　%s通关过的最高：%s" % [G.rule_value(_pick.rules, _pick.asc), Db.CHARS[_pick.char].short, str(best) if best > -99 else "—"])

func _toggle(id: String) -> void:
	Au.sfx("click")
	if _pick.rules.has(id):
		_pick.rules.erase(id)
	else:
		for p in Db.RULE_NOT:   # 互相矛盾的规则只能选一条
			if p.has(id):
				for o in p:
					_pick.rules.erase(o)
		_pick.rules.append(id)
	_save()
	_list()

func _save() -> void:
	var m: Dictionary = G.meta.get_or_add("custom", {})
	m.merge(_pick.duplicate(true), true)
	G.save_meta()

func _next_char() -> void:
	var ids := Db.CHARS.keys().filter(func(c): return G.meta.chars.get(c, false))
	_pick.char = ids[(ids.find(_pick.char) + 1) % ids.size()]
	_fix_asc()
	_again()

func _next_asc() -> void:
	_pick.asc = _pick.asc + 1 if _pick.asc < G.meta.asc.get(_pick.char, 0) else -1
	_again()

func _again() -> void:
	_save()
	var at := _sc.content.position.y
	G.main.goto("rules")
	G.main.screen._sc.content.position.y = at

func _go() -> void:
	if _pick.rules.is_empty():
		G.main.toast("先选至少一条规则")
		return
	_save()
	G.main.start_run(_pick.char, _pick.asc, {"custom": true, "date": "", "char": _pick.char, "asc": _pick.asc, "kit": _kit(), "rules": _pick.rules.duplicate()})

func on_back() -> void:
	G.main.goto("chars")
