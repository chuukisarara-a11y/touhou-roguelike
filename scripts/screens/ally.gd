extends Node2D
## 「偶遇」：路上碰到三个熟面孔，挑一个同行几场；也可以一个人走。
var _picks := []
var _done := false
var _gift := {}

func _ready() -> void:
	UI.backdrop(self)
	UI.status(self)
	UI.low(self)
	UI.picture(self, "ev_meet", 22)
	UI.label(self, "偶遇", 90, 12, Color(1, 0.85, 0.5))
	var had: Dictionary = Allies.cur()
	UI.label(self, "挑一位同行 %d 场，还有见面礼" % Allies.BATTLES if had.is_empty() else "换人同行的话，%s就先回去了" % Allies.LIST[had.id].name, 106, 12, Color(0.9, 0.9, 1.0), 10)
	var y := 126.0
	_picks = Allies.roll()
	var bot := UI.room() - 34.0
	var sc := UI.Scroll.new(Vector2(0, y), Vector2(G.FIELD_W, bot - y - 4.0))
	add_child(sc)
	var cy := 0.0
	for id in _picks:
		var who: String = id
		var d: Dictionary = Allies.LIST[who]
		var txt := "%s：%s" % [d.skill, d.desc]
		var th := UI.text_h(txt, G.FIELD_W - 58.0, 10)
		var rh := maxf(44.0, 22.0 + th + 4.0)
		var bg := ColorRect.new()
		bg.color = Color(0.15, 0.11, 0.28, 0.95)
		bg.position = Vector2(6, cy)
		bg.size = Vector2(G.FIELD_W - 12.0, rh)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sc.content.add_child(bg)
		var bar := ColorRect.new()
		bar.color = d.col
		bar.position = Vector2(6, cy)
		bar.size = Vector2(2, rh)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sc.content.add_child(bar)
		var p := TextureRect.new()
		p.texture = G.tex(d.tex)
		p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		p.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		p.position = Vector2(10, cy + 3)
		p.size = Vector2(32, rh - 6.0)
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sc.content.add_child(p)
		var tm: String = Allies.team(who, G.run.char)
		var a := UI.label(sc.content, d.name + ("　♪" + tm if tm != "" else ""), cy + 4, 12, Color(1, 0.92, 0.7), 46, G.FIELD_W - 58.0)
		a.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var b := UI.label(sc.content, txt, cy + 20, 10, Color(0.85, 0.85, 1.0), 46, G.FIELD_W - 58.0)
		b.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		sc.add_tap(Rect2(6, cy, G.FIELD_W - 12.0, rh), func(): _take(who))
		cy += rh + 4.0
	sc.content_h = cy
	UI.button(self, "一个人走（回复 %d 心）" % Allies.SOLO, bot, func():
		G.heal(Allies.SOLO)
		Au.sfx("heal")
		G.main.node_done(), 26.0)

func _take(id: String) -> void:
	Allies.take(id)
	_gift = {"kind": "trial", "no_hit": false, "earned": 0, "rush": true, "title": "%s的见面礼" % Allies.LIST[id].name}   # 占了一场战斗的位置，所以也能选一张符札
	G.save_run("reward", _gift)   # 已经说好了，中途退出也不能重选
	Au.sfx("win", -4.0)
	var d: Dictionary = Allies.LIST[id]
	var say := "「%s」" % Allies.join_line(id)
	var ov := UI.Overlay.new(d.name, 128.0 + UI.text_h(say, G.FIELD_W - 24.0))
	add_child(ov)
	var p := TextureRect.new()
	p.texture = G.tex(d.tex)
	p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	p.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	p.position = Vector2(G.FIELD_W / 2.0 - 27.0, ov.y)
	p.size = Vector2(54, 54)
	ov.panel.add_child(p)
	ov.y += 60.0
	ov.add_label(say, d.col)
	ov.add_button("一起走", _go, 28.0)
	ov.tree_exiting.connect(func(): _go.call_deferred())   # 用返回键关掉也一样往前走

func _go() -> void:
	if _done or not is_inside_tree():
		return
	_done = true
	G.main.goto("reward", _gift)

func bot_step() -> void:
	if _picks.is_empty():
		G.main.node_done()
		return
	var id: String = _picks[G.rng.randi_range(0, _picks.size() - 1)]
	Allies.take(id)
	G.main.goto("reward", {"kind": "trial", "no_hit": false, "earned": 0, "rush": true})
