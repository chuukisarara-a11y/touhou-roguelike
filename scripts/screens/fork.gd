extends Node2D
## 岔路口：出发时（arg.start）和打完第一、二章，选这一章 / 下一章走哪条路（run.way）。两边的难度一样，遇到的人和事件不同。
var _went := false
var _start := false   # 出发时选第一章的路

func setup(arg: Dictionary) -> void:
	_start = arg.get("start", false)

func _next() -> int:
	return 1 if _start or G.run.chapter >= 4 else G.run.chapter + 1

func _ready() -> void:
	UI.backdrop(self)
	UI.status(self)
	var nx := _next()
	UI.picture(self, ["", "ev_fork0", "ev_fork2", "ev_fork", "ev_fork3"][nx], 22)
	UI.label(self, "岔路口", 90, 12, Color(1, 0.85, 0.5))
	var rs := G.routes(nx, G.run.char)
	if rs.size() < 3:
		UI.label(self, "出发吧。先去哪边？" if _start else "月亮还是没有动。往哪边走？", 106, 12, Color(0.9, 0.9, 1.0), 10)
	var y := 128.0
	if rs.size() > 2:   # 三条路：少写一点，卡片才放得下
		y = 107.0
	var hh := (G.field_h() - y - 6.0) / rs.size()
	for r in rs:
		_card(r[0], r[1], y, minf(hh - 4.0, 124.0))
		y += minf(hh, 128.0)

func _card(way: String, d: Dictionary, y: float, h: float) -> void:
	var col := Color(0.55, 0.9, 0.65) if way == "" else Color(1.0, 0.62, 0.5) if way == "under" else Color(1.0, 0.75, 0.85) if way == "temple" else Color(1.0, 0.82, 0.45) if way == "back" else Color(1.0, 0.5, 0.55) if way == "beast" else Color(1.0, 0.88, 0.5) if way == "cave" else Color(1.0, 0.68, 0.4) if way == "yama" else Color(1.0, 0.72, 0.78) if way == "castle" else Color(0.85, 0.8, 1.0)
	UI.button(self, "", y, func(): _go(way), h)
	var bar := ColorRect.new()
	bar.color = col
	bar.position = Vector2(8, y)
	bar.size = Vector2(2, h)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bar)
	var f: Array = [{}, Temple.FORK.merged({"yama": Yama.FORK}), Under.FORK.merged({"cave": Cave.FORK}), Moon.FORK.merged({"beast": Beast.FORK}), Back.FORK.merged({"castle": Castle.FORK})][_next()][way]
	var tl := UI.label(self, f[0] if f[0] != "" else d.name.get_slice(" ", 1), y + 6, 12, col, 14, G.FIELD_W - 28.0)
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT   # 居中的话，次数到三位数会压到标题
	if Ground.LIST.has(d.bg):   # 这个地方的机关：贴一个小图，放得下时再写名字
		var gi := TextureRect.new()
		gi.texture = G.tex(Ground.LIST[d.bg].tex)
		gi.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		gi.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		gi.position = Vector2(18.0 + tl.text.length() * 12.0, y + 4)
		gi.size = Vector2(20, 18)
		gi.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(gi)
	var done: int = G.meta.get("ways", {}).get("%d%s" % [_next(), way], 0)
	var dl := UI.label(self, "打穿 %d 次" % done if done > 0 else "还没走过" if way != "" else "", y + 7, 10, Color(0.75, 0.75, 0.88), 14, G.FIELD_W - 30.0)
	dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var full: String = f[1] + ("地利：%s。" % Ground.LIST[d.bg].name if Ground.LIST.has(d.bg) else "")
	var t := UI.label(self, full if h > 90.0 else f[1].get_slice("。", 0) + "。", y + 23, 10, Color(0.88, 0.88, 1.0), 16, G.FIELD_W - 32.0)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var ids: Array = d.elites + [d.boss]
	if d.has("boss2") and Db.BOSSES[d.boss2].tex != Db.BOSSES[d.boss].tex:
		ids.append(d.boss2)
	   # 可能遇到的人：见过的露脸，没见过的是剪影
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
		p.texture = G.tex(Db.BOSSES[ids[i]].tex + ("_0" if Db.BOSSES[ids[i]].get("anim", false) else ""))   # 琪露诺和大妖精是动画帧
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
	if _start:
		G.main.begin()
	else:
		G.main.go_next()

func bot_step() -> void:
	var ws: Array = G.routes(_next(), G.run.char).map(func(r): return r[0])
	var way: String = ws[G.rng.randi_range(0, ws.size() - 1)]
	for a in OS.get_cmdline_user_args():   # 测试：--way=temple / --way=under / --way=moon / --way=bamboo（都走原来的路）
		if a.begins_with("--way="):
			way = a.trim_prefix("--way=") if ws.has(a.trim_prefix("--way=")) else ""
	_go(way)
