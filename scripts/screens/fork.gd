extends Node2D
## 岔路口：打完第一、二章，选下一章走哪条路（run.way）。两边的难度一样，遇到的人和事件不同。
var _went := false

func _ready() -> void:
	UI.backdrop(self)
	UI.status(self)
	var nx: int = G.run.chapter + 1
	UI.picture(self, "ev_fork2" if nx == 2 else "ev_fork", 22)
	UI.label(self, "岔路口", 90, 12, Color(1, 0.85, 0.5))
	UI.label(self, "月亮还是没有动。往哪边走？", 106, 12, Color(0.9, 0.9, 1.0), 10)
	var y := 128.0
	var hh := (G.field_h() - y - 8.0) / 2.0
	for r in G.routes(nx, G.run.char):
		_card(r[0], r[1], y, minf(hh - 4.0, 124.0))
		y += minf(hh, 128.0)

func _card(way: String, d: Dictionary, y: float, h: float) -> void:
	var col := Color(0.55, 0.9, 0.65) if way == "" else Color(1.0, 0.62, 0.5) if way == "under" else Color(0.85, 0.8, 1.0)
	UI.button(self, "", y, func(): _go(way), h)
	var bar := ColorRect.new()
	bar.color = col
	bar.position = Vector2(8, y)
	bar.size = Vector2(2, h)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bar)
	var f: Array = Under.FORK[way] if G.run.chapter == 1 else Moon.FORK[way]
	UI.label(self, f[0] if f[0] != "" else d.name.get_slice(" ", 1), y + 6, 12, col, 14, G.FIELD_W - 28.0)
	var t := UI.label(self, f[1], y + 23, 10, Color(0.88, 0.88, 1.0), 16, G.FIELD_W - 32.0)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var ids: Array = d.elites + [d.boss, d.boss2]   # 可能遇到的人：见过的露脸，没见过的是剪影
	var w := (G.FIELD_W - 28.0) / ids.size()
	var ph := minf(34.0, h - 27.0 - t.size.y - 4.0)
	var strip := ColorRect.new()   # 衬一条亮一点的底，剪影才看得清
	strip.color = Color(0.34, 0.31, 0.5, 0.75)
	strip.position = Vector2(14, y + h - ph - 5.0)
	strip.size = Vector2(G.FIELD_W - 28.0, ph + 2.0)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(strip)
	for i in ids.size():
		var p := TextureRect.new()
		p.texture = G.tex(Db.BOSSES[ids[i]].tex)
		p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		p.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		p.position = Vector2(14.0 + i * w, y + h - ph - 4.0)
		p.size = Vector2(w, ph)
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if not G.meta.seen.has(Db.BOSSES[ids[i]].tex.trim_prefix("c_")):
			p.modulate = Color(0, 0, 0, 0.8)
		add_child(p)

func _go(way: String) -> void:
	if _went:
		return
	_went = true
	G.run["way"] = way
	Au.sfx("win", -6.0)
	G.main.go_next()

func bot_step() -> void:
	var ws: Array = G.routes(G.run.chapter + 1, G.run.char).map(func(r): return r[0])
	var way: String = ws[G.rng.randi_range(0, ws.size() - 1)]
	for a in OS.get_cmdline_user_args():   # 测试：--way=moon / --way=under / --way=bamboo（都走原来的路）
		if a.begins_with("--way="):
			way = a.trim_prefix("--way=") if ws.has(a.trim_prefix("--way=")) else ""
	_go(way)
