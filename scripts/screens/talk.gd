extends Node2D
## Boss 战前对话：左右立绘 + 对话框，点击推进，最后有一个带小奖励的选项。

var boss_id := ""
var kind := "boss"
var lines := []
var choices := []
var idx := -1
var _left: Sprite2D
var _right: Sprite2D
var _name: Label
var _text: Label
var _hint: Label
var _buttons := []
var _chosen := false
var _ally := ""
var _reply := ""
var _lf: Mood        # 左右两张立绘的脸
var _rf: Mood
var _duo := ""        # 可以叫来助阵的人
var _duo_on := false
var _duo_asked := false
var h := 356.0

func setup(arg: Dictionary) -> void:
	boss_id = arg.boss
	kind = arg.get("kind", "boss")
	var by: Dictionary = Db.TALKS_BY.get(G.run.char, {})
	var d: Dictionary = Castle.TALKS.get(G.run.char, {}).get(boss_id, {}) if Castle.TALKS.reimu.has(boss_id) else Yama.TALKS.get(G.run.char, {}).get(boss_id, {}) if Yama.TALKS.reimu.has(boss_id) else Cave.TALKS.get(G.run.char, {}).get(boss_id, {}) if Cave.TALKS.reimu.has(boss_id) else Beast.TALKS.get(G.run.char, {}).get(boss_id, {}) if Beast.TALKS.reimu.has(boss_id) else Back.TALKS.get(G.run.char, {}).get(boss_id, {}) if Back.TALKS.reimu.has(boss_id) else Temple.TALKS.get(G.run.char, {}).get(boss_id, {}) if Temple.TALKS.reimu.has(boss_id) else Under.TALKS.get(G.run.char, {}).get(boss_id, {}) if Under.TALKS.reimu.has(boss_id) else Moon.TALKS.get(G.run.char, {}).get(boss_id, {}) if Moon.TALKS.reimu.has(boss_id) else by.get(boss_id, Db.TALKS.get(boss_id, {"lines": [], "choices": []}))
	if G.is_extra():
		d = {"extra": Db.EXTRA_TALKS, "extra2": Db.EXTRA2_TALKS, "extra3": Db.EXTRA3_TALKS, "extra4": Db.EXTRA4_TALKS, "extra5": Db.EXTRA5_TALKS, "extra6": Mirage.TALKS}[G.rush_key()][G.run.char]
	lines = d.lines.duplicate()
	choices = d.choices
	if G.is_extra():
		return
	if get_script().resource_path.ends_with("talk.gd") and not G.run.has("rush"):   # 以前打过：换成记得上次结果的两句
		var ag := Again.lines(boss_id)
		if not ag.is_empty():
			lines = ag
	var al: Dictionary = Allies.cur()   # 同行者认识对手的话，插两句嘴
	if not al.is_empty():
		_ally = al.id
		lines.append_array(Allies.CHAT.get(_ally, {}).get(boss_id, []))
	# 特定构筑遇到特定 Boss：多说几句
	for x in Db.TALK_EXTRA:
		if x.char == G.run.char and x.boss == boss_id and (G.weapon(x.need) != null or G.has(x.need)):
			lines.append_array(x.lines)
	lines.append_array(Outfit.lines(G.run.char, boss_id))   # 特别的衣服
	var mf := G.main_family()   # 构筑彩蛋对话
	if (G.run.char == "mokou" and mf == "fire") or (boss_id == "flandre" and G.run.char != "remilia"):   # 芙兰的几句都是对姐姐说的
		mf = ""
	if mf != "" and Db.TALK_FAM.has(mf) and Db.TALK_FAM[mf].has(boss_id):
		lines.append_array(Db.TALK_FAM[mf][boss_id])

## 下面几个给幕间（inter.gd）改写
func _me() -> String:
	return G.run.char

func _right_id() -> String:
	return Db.BOSSES[boss_id].tex.trim_prefix("c_")

func _right_name() -> String:
	var b := boss_id.trim_suffix("_ex")
	return Db.BOSSES[b if Db.BOSSES.has(b) else boss_id].name

func _bg() -> String:
	return G.chap(G.run.chapter).bg

func _finish() -> void:
	G.main.goto("battle", {"kind": kind, "boss": boss_id, "duo": _duo_on})

func _ready() -> void:
	h = G.field_h()
	G.see(_right_id())
	var bg := UI.backdrop(self)
	bg.mode = _bg()
	var py := h - 96 - 118
	_left = UI.picture(self, Outfit.tex("p_", _me()), py)
	_left.position.x = -6
	_left.flip_h = true
	_lf = Mood.attach(_left, Outfit.tex("p_", _me()))
	_right = UI.picture(self, "p_" + _right_id(), py)
	_right.position.x = G.FIELD_W - 90
	_rf = Mood.attach(_right, "p_" + _right_id())
	var box := ColorRect.new()
	box.color = Color(0.07, 0.05, 0.16, 0.92)
	box.position = Vector2(4, h - 100)
	box.size = Vector2(G.FIELD_W - 8, 96)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(box)
	var line := ColorRect.new()
	line.color = Color(0.62, 0.55, 0.85)
	line.position = Vector2(4, h - 100)
	line.size = Vector2(G.FIELD_W - 8, 1)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(line)
	_name = UI.label(self, "", h - 96, 12, Color(1, 0.85, 0.5), 10)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_text = UI.label(self, "", h - 80, 12, Color(0.95, 0.95, 1.0), 10)
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_text.size.y = 60
	_hint = UI.label(self, "▼ 点击继续", h - 18, 12, Color(0.7, 0.7, 0.9, 0.7), 10)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	if kind == "boss" and get_script().resource_path.ends_with("talk.gd"):
		_duo = Duo.offer(boss_id)
	_advance()

## 一句里有两三个人说话（「舞：「…」里乃：「…」」）：换人就换行，名字不会从中间断开
static func split_names(text: String) -> String:
	if _names == null:
		_names = RegEx.create_from_string("」(?=[^，。！？：「」]{1,4}：「)")
	var s := _names.sub(text, "」\n", true)
	return s if UI.text_h(s, G.FIELD_W - 20.0, 10) <= 62.0 else text   # 换行以后放不下就算了

static var _names: RegEx = null

## mood：不写就按字句猜
func _say(who: String, text: String, mood = null) -> void:
	var is_me := who == "reimu" or who == "me" or who == "ally"   # 同行者站在自己这边
	_name.text = Allies.LIST[_ally].name if who == "ally" else Db.CHARS[_me()].name if is_me else _right_name()
	if is_me:
		var ln: String = "p_" + _ally if who == "ally" else Outfit.tex("p_", _me())
		_left.texture = G.tex(ln)
		_lf.wear(ln)
	(_lf if is_me else _rf).show_mood(Mood.of(text, _ally if who == "ally" else _me() if is_me else _duo if _duo_on else _right_id()) if mood == null else str(mood))
	UI.put(_text, split_names(text))
	UI.fit(_text, 62.0)
	_text.visible_ratio = 0.0
	_text.create_tween().tween_property(_text, "visible_ratio", 1.0, minf(0.6, text.length() * 0.025))
	_left.create_tween().tween_property(_left, "modulate", Color.WHITE if is_me else Color(0.45, 0.45, 0.55), 0.15)
	_right.create_tween().tween_property(_right, "modulate", Color(0.45, 0.45, 0.55) if is_me else Color.WHITE, 0.15)
	var sp := _left if is_me else _right
	var y0 := h - 96 - 118
	var tw := sp.create_tween()
	tw.tween_property(sp, "position:y", y0 - 4.0, 0.08)
	tw.tween_property(sp, "position:y", y0, 0.12)

func _process(_dt: float) -> void:
	var run := _text != null and _text.visible_ratio < 1.0
	_lf.speaking = run and _left.modulate.r > 0.7
	_rf.speaking = run and _right.modulate.r > 0.7

func _advance() -> void:
	if _chosen:
		if not _buttons.is_empty():
			return
		if _duo != "" and not _duo_asked:
			_ask_duo()
			return
		_finish()
		return
	if not _buttons.is_empty():
		return
	if _text.visible_ratio < 1.0 and idx >= 0:
		_text.visible_ratio = 1.0
		return
	idx += 1
	if idx < lines.size():
		_say(lines[idx][0], lines[idx][1], lines[idx][2] if lines[idx].size() > 2 else null)
		Au.sfx("click", -6.0)
	elif choices.is_empty():
		_chosen = true
		_advance()
	else:
		_show_choices()

## 通关过以后：开打前问要不要叫上熟人，答应了更难，奖励也更多
func _ask_duo() -> void:
	_duo_asked = true
	_say("boss", Duo.PAIRS[boss_id][4])
	_hint.visible = false
	var y := h - 96.0 - 118.0 + 14.0   # 摆在头顶上方，不挡脸
	for c in [["一个一个来", false], ["一起上吧\n多一个人放弹；打赢多一件宝具和 %d 钱" % Duo.MONEY, true]]:
		var on: bool = c[1]
		var b := UI.button(self, c[0], 0, func(): _pick_duo(on), 26.0)
		y -= b.size.y + 4
		b.position.y = y
		_solid(b)
		_buttons.append(b)

## 选项后面是背景和头饰：底色做实，描一圈边，字才看得清
func _solid(b: Button) -> void:
	for st in ["normal", "hover", "pressed"]:
		var x := StyleBoxFlat.new()
		x.bg_color = Color(0.24, 0.18, 0.42, 0.97) if st == "pressed" else Color(0.12, 0.09, 0.25, 0.95)
		x.border_color = Color(0.62, 0.55, 0.85, 0.9)
		x.set_border_width_all(1)
		x.set_corner_radius_all(3)
		b.add_theme_stylebox_override(st, x)

func _pick_duo(on: bool) -> void:
	for b in _buttons:
		b.queue_free()
	_buttons.clear()
	Au.sfx("select")
	_duo_on = on
	if not on:
		_finish()
		return
	_right.texture = G.tex("p_" + _duo)
	_rf.wear("p_" + _duo)
	_say("boss", Duo.PAIRS[boss_id][5])
	_name.text = UI.GALLERY[_duo][0]
	_hint.visible = true
	_hint.text = "▼ 开战"

func _show_choices() -> void:
	_hint.visible = false
	var y := h - 96.0 - 118.0 + 14.0
	for i in range(choices.size() - 1, -1, -1):
		var ch: Dictionary = choices[i]
		var b := UI.button(self, ch.text, 0, func(): _choose(ch), 26.0)
		y -= b.size.y + 4
		b.position.y = y
		_solid(b)
		_buttons.append(b)

func _choose(ch: Dictionary) -> void:
	for b in _buttons:
		b.queue_free()
	_buttons.clear()
	_chosen = true
	var note := ""
	match ch.op:
		"bomb":
			G.fill_bomb()
			note = "（符卡槽充满了）"
		"heal":
			G.heal(1)
			note = "（回复了 1 心）"
		"money":
			G.run.money += ch.n
			note = "（获得 %d 钱）" % ch.n
	_say("boss", ch.reply + "\n" + note)
	_hint.visible = true
	_hint.text = "▼ 开战"
	Au.sfx("select")

func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch and ev.pressed:
		_advance()
	elif ev.is_action_pressed("bomb"):
		_advance()

func bot_step() -> void:
	if not _buttons.is_empty() and _duo_asked:
		_pick_duo(G.rng.randf() < 0.5 and not OS.get_cmdline_user_args().has("--noduo") or OS.get_cmdline_user_args().has("--duo"))
	elif not _buttons.is_empty():
		_choose(choices[G.rng.randi_range(0, choices.size() - 1)])
	else:
		_text.visible_ratio = 1.0
		_advance()
