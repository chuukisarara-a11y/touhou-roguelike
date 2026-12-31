extends Node2D
## 标题界面：继续游戏 / 新游戏 / 设置 / 立绘鉴赏；点月亮可输入口令（开发者模式）。

var top := 0.0
var _moon := Vector2.ZERO

func _ready() -> void:
	load("res://scripts/screens/chars.gd").tab = 0
	var h := G.field_h()
	UI.backdrop(self)
	top = maxf(0.0, (h - 356.0) * 0.3)
	UI.picture(self, "title_art", top + 62)
	_moon = Vector2(152, top + 62 + 36)
	var pr := UI.picture(self, Outfit.tex("p_", G.meta.get("last_char", "reimu")), top + 62 + 150 - 120 - 2)
	Mood.attach(pr, Outfit.tex("p_", G.meta.get("last_char", "reimu")))   # 会眨眼
	var tw := pr.create_tween().set_loops()
	tw.tween_property(pr, "position:y", pr.position.y - 3.0, 1.4).set_trans(Tween.TRANS_SINE)
	tw.tween_property(pr, "position:y", pr.position.y, 1.4).set_trans(Tween.TRANS_SINE)
	UI.label(self, "东方夜行符", top + 16, 24, Color(1, 0.86, 0.92))
	UI.label(self, "~ Night Parade of Spell Cards ~", top + 44, 12, Color(0.75, 0.72, 0.95))
	var items := []
	if G.has_save():
		items.append(["继续游戏", func(): G.main.continue_run()])
	items.append(["新游戏", _new_game])
	if G.meta.dev:
		items.append(["开发者菜单", func(): Dev.open(self)])
	var y := maxf(top + 216, h - 20 - (items.size() + 2) * 26)
	for it in items:
		UI.button(self, it[0], y, it[1], 23.0)
		y += 26
	_greet(top + 214.0, y - items.size() * 26.0)
	var hw := (G.FIELD_W - 20) / 2.0   # 两列的小按钮
	UI.button(self, "图鉴·成就", y, func(): G.main.goto("codex"), 23.0, false, {}, 8.0, hw)
	UI.button(self, "立绘鉴赏", y, func(): G.main.goto("gallery"), 23.0, false, {}, 12.0 + hw, hw)
	y += 26
	UI.button(self, "游戏说明", y, func(): UI.tutorial(self), 23.0, false, {}, 8.0, hw)
	UI.button(self, "设置", y, func(): UI.open_settings(self), 23.0, false, {}, 12.0 + hw, hw)
	UI.label(self, "东方Project 同人作品", h - 18, 12, Color(0.55, 0.53, 0.7), 4, 124)
	var fresh: bool = News.unread() and int(G.meta.runs) > 0   # 第一次玩的人不用看更新内容
	var nl := UI.label(self, G.VER + (" 新！" if fresh else " ⓘ"), h - 18, 12, Color(1, 0.85, 0.55) if fresh else Color(0.7, 0.68, 0.9), 126, 72)
	nl.autowrap_mode = TextServer.AUTOWRAP_OFF
	var nb := Button.new()   # 点版本号看更新内容
	nb.flat = true
	nb.position = Vector2(122, h - 20)
	nb.size = Vector2(G.FIELD_W - 122, 20)
	nb.pressed.connect(func():
		Au.sfx("click")
		nl.text = G.VER + " ⓘ"
		News.open(self))
	add_child(nb)

## 上次用的角色说一句话（core/greet.gd）；立绘和按钮之间放不下就不说。点她换一句
func _greet(y: float, to: float) -> void:
	if int(G.meta.runs) == 0 or to - y < 17.0:
		return
	var l: Array = Greet.lines(G.meta.get("last_char", "reimu"))
	var i := [0]
	var lb := UI.label(self, l[0], y + (to - y - 14.0) / 2.0, 12, Color(0.92, 0.88, 1.0), 2)
	var b := Button.new()
	b.flat = true
	b.position = Vector2(60, top + 100)
	b.size = Vector2(80, 110)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func():
		i[0] += 1
		UI.put(lb, l[i[0] % l.size()])
		lb.modulate.a = 0.0
		lb.create_tween().tween_property(lb, "modulate:a", 1.0, 0.2)
		Au.sfx("click", -6.0))
	add_child(b)

func _new_game() -> void:
	if G.has_save():
		UI.confirm(self, "已有进行中的存档。\n开始新游戏会覆盖它，确定吗？", func(): G.main.goto("chars"))
	else:
		G.main.goto("chars")

func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch and ev.pressed and ev.position.distance_to(_moon) < 20.0:
		_ask_pass()

## 彩蛋：月亮里藏着一个输入框
func _ask_pass() -> void:
	var ov := UI.Overlay.new("……月亮在看着你", 128.0)
	add_child(ov)
	var le := LineEdit.new()
	le.position = Vector2(12, ov.y)
	le.size = Vector2(G.FIELD_W - 24, 24)
	le.placeholder_text = "说点什么？"
	le.add_theme_font_override("font", G.font)
	le.add_theme_font_size_override("font_size", 12)
	ov.panel.add_child(le)
	ov.y += 30
	var submit := func():
		if le.text.strip_edges().to_lower() == G.DEV_PASS:
			G.meta.dev = not G.meta.dev
			G.save_meta()
			Au.sfx("phase")
			ov.close()
			G.main.goto("title")
		else:
			Au.sfx("click")
			ov.close()
			if le.text.strip_edges() != "":
				_moon_reply()
	le.text_submitted.connect(func(_t): submit.call())
	ov.add_button("确定", submit)
	ov.add_button("算了", func(): ov.close())
	le.grab_focus()

## 输错口令：月亮淡淡地回一句
func _moon_reply() -> void:
	var l := ColorRect.new()   # 半透明底，叠在立绘上也看得清
	l.color = Color(0.05, 0.03, 0.12, 0.75)
	l.size = Vector2(136, 18)
	l.position = Vector2((G.FIELD_W - 136) / 2.0, _moon.y + 26.0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.z_index = 10
	add_child(l)
	UI.label(l, "月亮并不理解你的想法", 3, 12, Color(0.88, 0.88, 1.0), 0, 136)
	l.modulate.a = 0.0
	var tw := l.create_tween()
	tw.tween_property(l, "modulate:a", 1.0, 0.5).from(0.0)
	tw.tween_interval(1.6)
	tw.tween_property(l, "modulate:a", 0.0, 0.8)
	tw.tween_callback(l.queue_free)

func on_back() -> void:
	get_tree().quit()

func bot_step() -> void:
	var ch := "reimu"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--char="):
			ch = a.substr(7)
	for key in ["extra", "extra2", "extra3", "extra4", "extra5", "extra6"]:
		if OS.get_cmdline_user_args().has("--" + key):
			G.main.start_rush(ch, G.kit_arg(), key)
			return
	if OS.get_cmdline_user_args().has("--rush"):
		G.main.start_rush(ch, G.kit_arg())
		return
	var asc_lv := 0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--asc="):
			asc_lv = int(a.substr(6))
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--rules="):   # 测试每日异变的规则：--rules=d_money,d_fast
			G.main.start_run(ch, asc_lv, {"custom": true, "date": "", "char": ch, "asc": asc_lv, "rules": Array(a.substr(8).split(","))})
			return
	G.main.start_run(ch, asc_lv, {}, G.kit_arg())   # --kit：第二套装备
