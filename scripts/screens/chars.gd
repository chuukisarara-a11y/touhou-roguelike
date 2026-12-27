extends Node2D
## 角色选择：每个角色的立绘、特点和开场白；没解锁的显示解锁条件。

var _sc: UI.Scroll
var _back := {}   # 从试炼场回来时的成绩
static var tab := 0   # 0 角色，1 其他玩法（每日异变、符卡连战、Extra 关）

func setup(arg: Dictionary) -> void:
	_back = arg
	if arg.has("inter") or arg.has("tab"):
		tab = 1
	if arg.has("trial"):
		tab = 1
		G.trial_note(arg.trial, arg.hard, arg.rank)   # 这时已经退出练习状态，成就才算数

func _ready() -> void:
	var h := G.field_h()
	UI.backdrop(self)
	for i in 2:
		var ti: int = i
		var tb := UI.button(self, ["选择角色", "其他玩法"][i], 4, func():
			tab = ti
			G.main.goto("chars"), 22.0, false, {}, 6 + i * 95, 93)
		tb.self_modulate = Color(2.2, 1.6, 2.2) if tab == i else Color.WHITE
		tb.modulate = Color.WHITE if tab == i else Color(0.65, 0.65, 0.75)
	var sc := UI.Scroll.new(Vector2(0, 32), Vector2(G.FIELD_W, h - 32 - 34))
	add_child(sc)
	_sc = sc
	UI.button(self, "返回", h - 30, func(): G.main.goto("title"), 24.0)
	if tab == 1:
		var yy := _head(sc, 0.0, "开一局")
		for f in [_daily, _riddle, _custom, _rush, _extras, _night]:
			yy = f.call(sc, yy)
		yy = _head(sc, yy, "小游戏")
		for f in [_trials, _photos, _forge]:
			yy = f.call(sc, yy)
		yy = _head(sc, yy, "回头看看")
		for f in [_inters, _ends]:
			yy = f.call(sc, yy)
		sc.content_h = yy
		if _back.has("inter"):
			_pick_inter.call_deferred()
		if _back.has("trial"):
			_trial_done.call_deferred()
		return
	var y := 0.0
	var ids := Db.CHARS.keys()   # 上次用的角色排在最前面
	var last: String = G.meta.get("last_char", "reimu")
	if ids.has(last):
		ids.erase(last)
		ids.push_front(last)
	for id in ids:
		var cid: String = id
		var d: Dictionary = Db.CHARS[id]
		var open: bool = G.meta.chars.get(id, false)
		var bg := ColorRect.new()
		bg.color = Color(0.16, 0.12, 0.30, 0.95)
		bg.position = Vector2(6, y)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sc.content.add_child(bg)
		var tr := TextureRect.new()
		tr.texture = G.tex(Outfit.tex("p_", id))
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.position = Vector2(8, y + 4)
		tr.size = Vector2(60, 76)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tr.modulate = Color.WHITE if open else Color(0, 0, 0, 0.85)
		sc.content.add_child(tr)
		var nl := UI.label(sc.content, d.name if open else "？？？", y + 6, 12, Color(1, 0.9, 0.7), 72, 118)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var yy := y + 84.0
		if open:
			var tl := UI.label(sc.content, d.title, y + 22, 10, Color(0.75, 0.72, 0.95), 72, 118)
			tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			var tx := UI.label(sc.content, [d, d.kit, d.kit3][_kit(cid)].traits, y + 36, 10, Color(0.9, 0.9, 1.0), 72, 118)
			tx.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			yy = maxf(yy, y + 36 + tx.size.y + 4)
			var il := UI.label(sc.content, d.intro, yy, 10, Color(0.7, 0.7, 0.85), 12, G.FIELD_W - 24)
			il.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			yy += il.size.y + 4
			var kr := Rect2(6, yy - 2, 124, 20)   # 第二套装备
			var ko := G.kit_open(cid)
			var kl := UI.label(sc.content, "装备%s ▶ 更换" % ["甲", "乙", "丙"][_kit(cid)] if ko else "通关一次解锁第二套装备", yy + 4, 10, Color(0.7, 0.95, 1.0) if ko else Color(0.55, 0.55, 0.7), 12, 124)
			kl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			if ko:
				sc.add_tap(kr, func(): _swap_kit(cid))
			var go := ColorRect.new()
			go.color = Color(0.5, 0.25, 0.4)
			go.position = Vector2(G.FIELD_W - 62, yy)
			go.size = Vector2(52, 20)
			go.mouse_filter = Control.MOUSE_FILTER_IGNORE
			sc.content.add_child(go)
			UI.label(sc.content, "出发", yy + 4, 12, Color.WHITE, G.FIELD_W - 62, 52)
			yy += 26
			yy += 22
			var ol := UI.label(sc.content, "衣服：%s ▶ 更换" % Outfit.LIST[id][Outfit.on(id)][0], yy - 2, 10, Color(1, 0.82, 0.6), 12, 180)
			ol.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			sc.add_tap(Rect2(6, yy - 4, G.FIELD_W - 12, 20), func(): _wardrobe(cid))
			var al := UI.label(sc.content, ("难度：%s ▶ 更换" % ("轻松" if _asc(cid) < 0 else "普通" if _asc(cid) == 0 else "异变等级 %d" % _asc(cid))), yy - 22, 10, Color(1, 0.6, 0.6), 12, 120)
			al.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			sc.add_tap(Rect2(6, yy - 26, 124, 24), func(): _pick_asc(cid))
			sc.add_tap(Rect2(G.FIELD_W - 66, yy - 50, 60, 48), func(): _go(cid))
			sc.add_tap(Rect2(6, y, G.FIELD_W - 12, yy - y - 50), func(): _go(cid))
			yy += 18
		else:
			var ul := UI.label(sc.content, "解锁条件：\n" + d.unlock, y + 30, 10, Color(0.7, 0.7, 0.85), 72, 118)
			ul.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			yy = maxf(yy, y + 34.0 + ul.size.y)
		bg.size = Vector2(G.FIELD_W - 12, yy - y)
		y = yy + 6
	sc.content_h = y
	var n := Outfit.total()   # 衣柜里多了新衣服，说一声
	if n > int(G.meta.get("outfit_n", 0)) and not G.bot:
		G.main.toast("新衣服 %d 套，在角色下面换" % (n - int(G.meta.get("outfit_n", 0))))
		G.meta["outfit_n"] = n
		if n >= 18:
			G.ach("dress_all")
		G.save_meta()

## 衣柜：四套衣服，只换样子
func _wardrobe(cid: String) -> void:
	var ov := UI.Overlay.new(Db.CHARS[cid].short + "的衣柜", 336.0)
	add_child(ov)
	for i in 4:
		var k: int = i
		var open := Outfit.open(cid, k)
		var p := Vector2(9 + (i % 2) * 93, ov.y + (i / 2) * 105)
		var bg := ColorRect.new()
		bg.color = Color(0.5, 0.25, 0.4) if k == Outfit.on(cid) else Color(0.2, 0.17, 0.36)
		bg.position = p
		bg.size = Vector2(89, 101)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ov.panel.add_child(bg)
		var tr := TextureRect.new()
		tr.texture = G.tex(Outfit.tex("p_", cid, k))
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.position = p + Vector2(4, 2)
		tr.size = Vector2(64, 80)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tr.modulate = Color.WHITE if open else Color(0, 0, 0, 0.8)
		ov.panel.add_child(tr)
		var sm := TextureRect.new()   # 局内的小人
		sm.texture = G.tex(Outfit.tex("c_", cid, k))
		sm.position = p + Vector2(62, 44)
		sm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sm.modulate = tr.modulate
		ov.panel.add_child(sm)
		UI.label(ov.panel, Outfit.LIST[cid][k][0] if open else "？？？", p.y + 84, 12, Color(1, 0.95, 0.85) if open else Color(0.6, 0.6, 0.75), p.x, 89)
		var b := Button.new()
		b.flat = true
		b.position = p
		b.size = bg.size
		b.pressed.connect(func():
			if not open:
				G.main.toast(Outfit.NEED[k])
				return
			Outfit.wear(cid, k)
			ov.close()
			var at := _sc.content.position.y
			G.main.goto("chars")
			G.main.screen._sc.content.position.y = at)
		ov.panel.add_child(b)
	ov.y += 212
	var next := range(1, 4).filter(func(i): return not Outfit.open(cid, i))
	ov.add_label("「%s」%s" % Outfit.LIST[cid][Outfit.on(cid)] if next.is_empty() else "下一套：" + Outfit.NEED[next[0]])
	ov.add_button("关闭", func(): ov.close())

## 每日异变：通关一次后开放
func _daily(sc: UI.Scroll, y := 0.0) -> float:
	var open: bool = G.meta.wins > 0 or G.meta.dev
	var info: Dictionary = G.daily_info(G.today())
	var bg := ColorRect.new()
	bg.color = Color(0.30, 0.13, 0.22, 0.95)
	bg.position = Vector2(6, y)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sc.content.add_child(bg)
	var a := UI.label(sc.content, "每日异变　%s" % info.date.substr(5), y + 5, 12, Color(1, 0.85, 0.5), 12, G.FIELD_W - 24)
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var txt := "通关一次后开放：每天一张固定的地图，加上一好一坏两条规则。"
	if open:
		var rec: Dictionary = G.meta.get("daily", {})
		var best: int = int(rec.get("best", 0)) if rec.get("date", "") == info.date else 0
		var g: Array = Db.DAILY_GOOD[info.rules[0]]
		var d: Array = Db.DAILY_BAD[info.rules[1]]
		txt = "角色：%s\n○ %s：%s\n× %s：%s\n今天最好：%s　解决过 %d 天" % [Db.CHARS[info.char].name, g[0], g[1], d[0], d[1], G.daily_text(best), int(rec.get("days", 0))]
	var l := UI.label(sc.content, txt, y + 23, 10, Color(0.95, 0.88, 0.95), 12, G.FIELD_W - 24)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var hh := 23.0 + l.size.y + 6.0
	bg.size = Vector2(G.FIELD_W - 12, hh)
	if open:
		sc.add_tap(Rect2(6, y, G.FIELD_W - 12, hh), func(): _ask_daily(info))
	return y + hh + 6.0

## 分组的小标题
func _head(sc: UI.Scroll, y: float, text: String) -> float:
	var l := UI.label(sc.content, text, y + 2, 10, Color(0.75, 0.72, 0.95), 10, G.FIELD_W - 20)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	return y + 16.0

const EXTRAS := ["extra", "extra2", "extra3", "extra4", "extra5", "extra6"]

## 六个 Extra 关收在一张卡里，点开再挑
func _extras(sc: UI.Scroll, y: float) -> float:
	var n: int = EXTRAS.filter(func(k): return G.extra_open(k)).size()
	var won: int = EXTRAS.filter(func(k): return Db.CHARS.keys().any(func(c): return int(G.meta.get(k, {}).get(c, {}).get("i", 0)) >= 3)).size()
	var bg := ColorRect.new()
	bg.color = Color(0.36, 0.14, 0.12, 0.95)
	bg.position = Vector2(6, y)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sc.content.add_child(bg)
	var a := UI.label(sc.content, "Extra 关", y + 5, 12, Color(1, 0.75, 0.5), 12, G.FIELD_W - 24)
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var l := UI.label(sc.content, "异变结束以后，还有人没睡。一共六处，每处连打三场，最后的对手有很多张符卡。\n开放 %d / 6　打赢过 %d 处" % [n, won], y + 23, 10, Color(1, 0.9, 0.85), 12, G.FIELD_W - 24)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var hh := 23.0 + l.size.y + 6.0
	bg.size = Vector2(G.FIELD_W - 12, hh)
	sc.add_tap(Rect2(6, y, G.FIELD_W - 12, hh), _pick_extra)
	return y + hh + 6.0

func _pick_extra() -> void:
	var ov := UI.Overlay.new("Extra 关", G.field_h() - 30.0)
	add_child(ov)
	var sc := UI.Scroll.new(Vector2(0, ov.y), Vector2(G.FIELD_W, G.field_h() - 30.0 - ov.y - 34.0))
	ov.panel.add_child(sc)
	var y := 0.0
	for k in EXTRAS:
		y = _extra(sc, y, k)
	sc.content_h = y
	ov.y += sc.size.y + 4.0
	ov.add_button("返回", func(): ov.close(), 24.0)

## 难题：通关一次后开放
func _riddle(sc: UI.Scroll, y: float) -> float:
	var open: bool = G.meta.wins > 0 or G.meta.dev
	var bg := ColorRect.new()
	bg.color = Color(0.32, 0.22, 0.1, 0.95)
	bg.position = Vector2(6, y)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sc.content.add_child(bg)
	var a := UI.label(sc.content, "难题", y + 5, 12, Color(1.0, 0.85, 0.5), 12, G.FIELD_W - 24)
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var l := UI.label(sc.content, "八个人各出一道题，辉夜另有五道。每道是一局带着古怪规则的夜晚，通关就算解开。\n解开 %d / %d" % [Riddles.total(), Riddles.LIST.size()] if open else "通关一次后开放：别人出题，你来通关。", y + 23, 10, Color(1.0, 0.94, 0.85), 12, G.FIELD_W - 24)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var hh := 23.0 + l.size.y + 6.0
	bg.size = Vector2(G.FIELD_W - 12, hh)
	if open:
		sc.add_tap(Rect2(6, y, G.FIELD_W - 12, hh), func(): G.main.goto("riddle"))
	return y + hh + 6.0

## 自选规则：通关一次后开放
func _custom(sc: UI.Scroll, y: float) -> float:
	var open: bool = G.meta.wins > 0 or G.meta.dev
	var bg := ColorRect.new()
	bg.color = Color(0.14, 0.28, 0.22, 0.95)
	bg.position = Vector2(6, y)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sc.content.add_child(bg)
	var a := UI.label(sc.content, "自选规则", y + 5, 12, Color(0.7, 1.0, 0.8), 12, G.FIELD_W - 24)
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var l := UI.label(sc.content, "从 %d 条规则里随便挑，占便宜的、加难的都有。记每个角色通关过的最高挑战值。" % Db.RULE_PT.size() if open else "通关一次后开放：自己挑规则开一局。", y + 23, 10, Color(0.88, 1.0, 0.92), 12, G.FIELD_W - 24)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var hh := 23.0 + l.size.y + 6.0
	bg.size = Vector2(G.FIELD_W - 12, hh)
	if open:
		sc.add_tap(Rect2(6, y, G.FIELD_W - 12, hh), func(): G.main.goto("rules"))
	return y + hh + 6.0

## 符卡连战：通关一次后开放
## 长夜：这里只说明和记成绩，入口在打赢终章的结算画面
func _night(sc: UI.Scroll, y: float) -> float:
	var bg := ColorRect.new()
	bg.color = Color(0.16, 0.14, 0.36, 0.95)
	bg.position = Vector2(6, y)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sc.content.add_child(bg)
	var a := UI.label(sc.content, "长夜", y + 5, 12, Color(0.8, 0.8, 1.0), 12, G.FIELD_W - 24)
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var best: Dictionary = G.meta.get("night", {})
	var txt := "打赢终章之后，在结算画面选「走进长夜」：带着整副牌再走一遍，一夜比一夜难，看能走多远。"
	if not best.is_empty():
		txt += "\n最远：" + "　".join(Db.CHARS.keys().filter(func(k): return best.has(k)).map(func(k): return "%s %s" % [Db.CHARS[k].short, G.night_text(int(best[k]))]))
	var l := UI.label(sc.content, txt, y + 23, 10, Color(0.88, 0.9, 1.0), 12, G.FIELD_W - 24)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	bg.size = Vector2(G.FIELD_W - 12, 29.0 + l.size.y)
	return y + bg.size.y + 6.0

func _rush(sc: UI.Scroll, y: float) -> float:
	var open: bool = G.meta.wins > 0 or G.meta.dev
	var bg := ColorRect.new()
	bg.color = Color(0.13, 0.20, 0.34, 0.95)
	bg.position = Vector2(6, y)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sc.content.add_child(bg)
	var a := UI.label(sc.content, "符卡连战", y + 5, 12, Color(0.7, 0.9, 1.0), 12, G.FIELD_W - 24)
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var l := UI.label(sc.content, "不走地图，从各条路线上抽 7 个对手连着打。每赢一场选宝具、抽两次奖励、逛一次商店，回 2 心。" if open else "通关一次后开放：从各条路线上抽 7 个对手连着打。", y + 23, 10, Color(0.88, 0.92, 1.0), 12, G.FIELD_W - 24)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var hh := 23.0 + l.size.y + 6.0
	bg.size = Vector2(G.FIELD_W - 12, hh)
	if open:
		sc.add_tap(Rect2(6, y, G.FIELD_W - 12, hh), _ask_rush)
	return y + hh + 6.0

## Extra 关：打败终章的 Boss 后开放
func _extra(sc: UI.Scroll, y: float, key: String) -> float:
	var open: bool = G.extra_open(key)
	var hell := key == "extra2"
	var bg := ColorRect.new()
	bg.color = Color(0.22, 0.2, 0.42, 0.95) if key == "extra6" else Color(0.3, 0.2, 0.12, 0.95) if key == "extra5" else Color(0.1, 0.24, 0.3, 0.95) if key == "extra4" else Color(0.16, 0.12, 0.36, 0.95) if key == "extra3" else Color(0.34, 0.1, 0.24, 0.95) if hell else Color(0.36, 0.14, 0.12, 0.95)
	bg.position = Vector2(6, y)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sc.content.add_child(bg)
	var a := UI.label(sc.content, {"extra2": "Extra 关·地狱", "extra3": "Extra 关·夜空", "extra4": "Extra 关·仙界", "extra5": "Extra 关·灵长园", "extra6": "Extra 关·虚构都市"}.get(key, "Extra 关"), y + 5, 12, Color(1, 0.75, 0.5), 12, G.FIELD_W - 24)
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var hint := "皮丝的主人想见见把她弄哭的人。也是连打三场，主人有三个身体、八张符卡。" if open else "走「寂静月都」打赢过第三章，并且击败过终章的 Boss 后开放。"
	if key == "extra3":
		hint = "京城的夜空里，每个人看见的怪东西都不一样。先过狸猫的变化，再揭开鵺的真面目。她一共有十张符卡。" if open else "走「命莲寺」打赢过第一章，并且击败过终章的 Boss 后开放。"
	elif key == "extra6":
		hint = "海上多出一座没有人住的城，城里有人一整晚都在讲「真相」。先过浅间的鹿和蛇，再听贝子把十条真相讲完。" if open else "走「辉针城」打赢过终章，并且达成过真结局后开放。"
	elif key == "extra5":
		hint = "畜生界的古坟里，有人一整夜都在捏东西。先闯过磨弓的埴轮兵团，再见捏出它们的神。方、圆、线，一共十张符卡。" if open else "走「后户之国」打赢过终章，并且达成过真结局后开放。"
	elif key == "extra4":
		hint = "神灵都挤到仙界门口去了，说有人在听它们许愿。先过布都的盘子和屠自古的雷，再见神子。她也有十张符卡。" if open else "走「旧地狱」打赢过第二章，并且击败过终章的 Boss 后开放。"
	var l := UI.label(sc.content, hint if key != "extra" else "异变结束后的竹林深处，有人在玩火。开局抽五次奖励、逛一次商店，连打三场，最后的对手有很多张符卡。" if open else "击败终章的 Boss 后开放。", y + 23, 10, Color(1, 0.9, 0.85), 12, G.FIELD_W - 24)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var hh := 23.0 + l.size.y + 6.0
	bg.size = Vector2(G.FIELD_W - 12, hh)
	if open:
		sc.add_tap(Rect2(6, y, G.FIELD_W - 12, hh), func(): _ask_rush(key))
	return y + hh + 6.0

## 试炼场：每种弹幕试炼随便玩，记最好的牌子
func _trials(sc: UI.Scroll, y: float) -> float:
	var bg := ColorRect.new()
	bg.color = Color(0.1, 0.26, 0.36, 0.95)
	bg.position = Vector2(6, y)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sc.content.add_child(bg)
	var a := UI.label(sc.content, "试炼场", y + 5, 12, Color(0.6, 0.92, 1.0), 12, G.FIELD_W - 24)
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var n: int = Db.TRIALS.keys().filter(func(k): return maxi(_medal(k), _medal(k + "+")) >= 3).size()
	var l := UI.label(sc.content, "只躲不打的小游戏，每次 %d 秒。地图上也会遇到。\n金牌 %d / %d" % [int(Trial.TIME), n, Db.TRIALS.size()], y + 23, 10, Color(0.88, 0.95, 1), 12, G.FIELD_W - 24)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var hh := 23.0 + l.size.y + 6.0
	bg.size = Vector2(G.FIELD_W - 12, hh)
	sc.add_tap(Rect2(6, y, G.FIELD_W - 12, hh), _pick_trial)
	return y + hh + 6.0

## 符卡工房：自己拼符卡；今天的符卡大家都一样
func _forge(sc: UI.Scroll, y: float) -> float:
	var day := Forge.daily(G.today())
	var rec: Dictionary = G.meta.get("forge_day", {})
	for i in 2:
		var bg := ColorRect.new()
		bg.color = Color(0.36, 0.16, 0.36, 0.95) if i == 0 else Color(0.28, 0.13, 0.3, 0.95)
		bg.position = Vector2(6, y)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sc.content.add_child(bg)
		var a := UI.label(sc.content, "符卡工房" if i == 0 else "今天的符卡", y + 5, 12, Color(1.0, 0.75, 0.95), 12, G.FIELD_W - 24)
		a.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var best := "还没试过" if rec.get("date", "") != G.today() else "无伤躲过" if rec.best == 0 else "最好：被弹 %d 次" % rec.best
		var l := UI.label(sc.content, "自己拼一张符卡：怎么放、什么弹、怎么飞，最多叠三层。起个名字，发给朋友躲。" if i == 0 else "%s（%s）\n每天换一张，所有人都一样。%s" % [day.name, Forge.who_name(day.who), best], y + 23, 10, Color(1.0, 0.9, 1.0), 12, G.FIELD_W - 24)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var hh := 23.0 + l.size.y + 6.0
		bg.size = Vector2(G.FIELD_W - 12, hh)
		sc.add_tap(Rect2(6, y, G.FIELD_W - 12, hh), (func(): G.main.goto("forge")) if i == 0 else (func(): G.main.start_forge(day, G.meta.get("last_char", "reimu"), "daily")))
		y += hh + 6.0
	return y

## 文花帖：用射命丸文给符卡拍照
func _photos(sc: UI.Scroll, y: float) -> float:
	var bg := ColorRect.new()
	bg.color = Color(0.36, 0.24, 0.14, 0.95)
	bg.position = Vector2(6, y)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sc.content.add_child(bg)
	var a := UI.label(sc.content, "文花帖", y + 5, 12, Color(1.0, 0.86, 0.55), 12, G.FIELD_W - 24)
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var l := UI.label(sc.content, "用射命丸文给对手的符卡拍照，照片会贴进相册。\n拍到 %d / %d 张" % [Photos.total(), Photos.PAGES.size() * 5], y + 23, 10, Color(1, 0.95, 0.88), 12, G.FIELD_W - 24)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var hh := 23.0 + l.size.y + 6.0
	bg.size = Vector2(G.FIELD_W - 12, hh)
	sc.add_tap(Rect2(6, y, G.FIELD_W - 12, hh), func(): G.main.goto("photos"))
	return y + hh + 6.0

## 结局收集：看过的结局可以再看，没看过的写着怎么走
func _ends(sc: UI.Scroll, y: float) -> float:
	var bg := ColorRect.new()
	bg.color = Color(0.36, 0.24, 0.2, 0.95)
	bg.position = Vector2(6, y)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sc.content.add_child(bg)
	var a := UI.label(sc.content, "结局收集", y + 5, 12, Color(1.0, 0.86, 0.65), 12, G.FIELD_W - 24)
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var l := UI.label(sc.content, "每条路、每个人的结局都不一样，看过的可以在这里再看。\n看过 %d / %d" % [Endings.total(), Db.CHARS.size() * Endings.LIST.size()], y + 23, 10, Color(1, 0.94, 0.88), 12, G.FIELD_W - 24)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var hh := 23.0 + l.size.y + 6.0
	bg.size = Vector2(G.FIELD_W - 12, hh)
	sc.add_tap(Rect2(6, y, G.FIELD_W - 12, hh), _pick_end)
	return y + hh + 6.0

func _pick_end() -> void:
	var ov := UI.Overlay.new("结局收集", G.field_h() - 40.0)
	add_child(ov)
	var sc := UI.Scroll.new(Vector2(0, ov.y), Vector2(G.FIELD_W, G.field_h() - 40.0 - ov.y - 36.0))
	ov.panel.add_child(sc)
	var y := 0.0
	for c in Db.CHARS:
		var cid: String = c
		var open: bool = G.meta.chars.get(cid, false)
		var t := UI.label(sc.content, "%s　%d / %d" % [Db.CHARS[cid].name, Endings.count(cid), Endings.LIST.size()] if open else "？？？", y, 12, Color(1, 0.85, 0.55), 12, G.FIELD_W - 24)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		y += 18.0
		for e in Endings.LIST if open else []:
			var it: Array = e
			var got := Endings.seen(cid, it[0])
			var hh: float = 24.0 if got else 26.0 + UI.text_h(it[2], G.FIELD_W - 24.0, 10)
			var bg := ColorRect.new()
			bg.color = Color(0.34, 0.25, 0.3, 0.9) if got else Color(0.17, 0.15, 0.28, 0.9)
			bg.position = Vector2(6, y)
			bg.size = Vector2(G.FIELD_W - 12, hh)
			bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
			sc.content.add_child(bg)
			var w := UI.label(sc.content, it[1] if got else "？？？", y + 5, 12, Color(1, 0.94, 0.86) if got else Color(0.6, 0.58, 0.75), 12, G.FIELD_W - 24)
			w.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			if got:
				sc.add_tap(Rect2(6, y, G.FIELD_W - 12, hh), _show_end.bind(cid, it))
			else:
				var hl := UI.label(sc.content, it[2], y + 22, 10, Color(0.62, 0.6, 0.78), 12, G.FIELD_W - 24)
				hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			y += hh + 3.0
		y += 4.0
	sc.content_h = y
	ov.y += sc.size.y + 4.0
	ov.add_button("返回", func(): ov.close(), 26.0)

func _show_end(c: String, it: Array) -> void:
	var msg := Endings.text(c, it[0])
	var ov := UI.Overlay.new("", 70.0 + 62.0 + UI.text_h(msg, G.FIELD_W - 24.0))
	add_child(ov)
	UI.picture(ov.panel, Endings.pic(c, it[0]), ov.y)
	ov.y += 70.0
	UI.label(ov.panel, "%s · %s" % [Db.CHARS[c].short, it[1]], ov.y, 12, Color(1, 0.85, 0.55))
	ov.y += 20.0
	ov.add_label(msg)
	ov.add_button("合上", func(): ov.close(), 26.0)

## 幕间回顾：看过的幕间对话可以再看
func _inters(sc: UI.Scroll, y: float) -> float:
	var bg := ColorRect.new()
	bg.color = Color(0.28, 0.2, 0.36, 0.95)
	bg.position = Vector2(6, y)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sc.content.add_child(bg)
	var a := UI.label(sc.content, "幕间回顾", y + 5, 12, Color(0.95, 0.8, 1.0), 12, G.FIELD_W - 24)
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var tot := 0
	for c in Db.INTER:
		tot += Db.INTER[c].size()
	var l := UI.label(sc.content, "进入下一章之前的小对话，看过的可以在这里再看。\n看过 %d / %d" % [G.meta.get("inter", {}).size(), tot], y + 23, 10, Color(0.95, 0.9, 1), 12, G.FIELD_W - 24)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var hh := 23.0 + l.size.y + 6.0
	bg.size = Vector2(G.FIELD_W - 12, hh)
	sc.add_tap(Rect2(6, y, G.FIELD_W - 12, hh), _pick_inter)
	return y + hh + 6.0

func _pick_inter() -> void:
	var ov := UI.Overlay.new("幕间回顾", G.field_h() - 40.0)
	add_child(ov)
	var sc := UI.Scroll.new(Vector2(0, ov.y), Vector2(G.FIELD_W, G.field_h() - 40.0 - ov.y - 36.0))
	ov.panel.add_child(sc)
	var y := 0.0
	var seen: Dictionary = G.meta.get("inter", {})
	for c in Db.INTER:
		var cid: String = c
		var t := UI.label(sc.content, Db.CHARS[cid].name if G.meta.chars.get(cid, false) else "？？？", y, 12, Color(1, 0.85, 0.55), 12, G.FIELD_W - 24)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		y += 18.0
		for n in Db.INTER[cid]:
			var ch: int = n
			var got: bool = seen.get("%s%d" % [cid, ch], false)
			var bg := ColorRect.new()
			bg.color = Color(0.2, 0.18, 0.34, 0.9)
			bg.position = Vector2(6, y)
			bg.size = Vector2(G.FIELD_W - 12, 24)
			bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
			sc.content.add_child(bg)
			var w := UI.label(sc.content, ("去%s之前　%s" % ["命莲寺" if ch == 11 else "旧地狱" if ch == 12 else "月都" if ch == 13 else "后户之国" if ch == 14 else "畜生界" if ch == 15 else "虹龙洞" if ch == 16 else "妖怪之山" if ch == 17 else "辉针城" if ch == 18 else ["第二章", "第三章", "终章"][ch - 2], Db.INTER[cid][ch].name]) if got else "还没看过", y + 5, 12, Color(0.95, 0.95, 1.0) if got else Color(0.5, 0.5, 0.62), 12, G.FIELD_W - 24)
			w.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			if got:
				sc.add_tap(Rect2(6, y, G.FIELD_W - 12, 24), func(): G.main.goto("inter", {"ch": ch, "char": cid}))
			y += 27.0
		y += 4.0
	sc.content_h = y
	ov.y += sc.size.y + 4.0
	ov.add_button("返回", func(): ov.close(), 26.0)

static func _medal(k: String) -> int:
	return G.meta.get("trials", {}).get(k, 0)

func _pick_trial() -> void:
	var ov := UI.Overlay.new("试炼场", G.field_h() - 40.0)
	add_child(ov)
	var sc := UI.Scroll.new(Vector2(0, ov.y), Vector2(G.FIELD_W, G.field_h() - 40.0 - ov.y - 36.0))
	ov.panel.add_child(sc)
	var y := 0.0
	for k in Db.TRIALS:
		var id: String = k
		var d: Dictionary = Db.TRIALS[id]
		var bg := ColorRect.new()
		bg.color = Color(0.2, 0.18, 0.34, 0.9)
		bg.position = Vector2(6, y)
		bg.size = Vector2(G.FIELD_W - 12, 44)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sc.content.add_child(bg)
		var t := UI.label(sc.content, "%s　%s" % [d.name, d.short], y + 4, 12, Color(0.95, 0.95, 1.0), 12, G.FIELD_W - 24)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var g := UI.label(sc.content, {"dodge": "不要被弹", "graze": "尽量擦弹", "collect": "接住%s" % d.get("item", ""), "zone": "待在光圈里"}[d.goal], y + 25, 10, Color(0.75, 0.75, 0.9), 12, 70)
		g.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		for i in 2:
			var hard := i == 1
			var m := _medal(id + ("+" if hard else ""))
			var mt := UI.label(sc.content, ("加难" if hard else "普通") + "\n" + ["—", "铜牌", "银牌", "金牌"][m], y + 5, 12, Color(0.6, 0.6, 0.75) if m == 0 else load("res://scripts/screens/trial.gd").MCOL[m - 1], 108 + i * 42, 40)
			mt.size.y = 36
			sc.add_tap(Rect2(106 + i * 42, y, 42, 44), func(): G.main.start_trial(id, hard, G.meta.get("last_char", "reimu")))
		y += 48.0
	sc.content_h = y
	ov.y += sc.size.y + 4.0
	ov.add_button("返回", func(): ov.close(), 26.0)

## 从试炼场打完回来：报成绩，可以马上再来一次
func _trial_done() -> void:
	var d: Dictionary = Db.TRIALS[_back.trial]
	var txt := "%s　%s\n%s：「%s」" % [["铜牌", "银牌", "金牌"][_back.rank], _back.text, d.short, [d.bad, d.ok, d.win][_back.rank]]
	var ov := UI.Overlay.new("试炼「%s」%s" % [d.name, "　加难" if _back.hard else ""], 128.0 + UI.text_h(txt, G.FIELD_W - 24.0))
	add_child(ov)
	ov.add_label(txt)
	ov.add_button("再来一次", func(): G.main.start_trial(_back.trial, _back.hard, G.meta.get("last_char", "reimu")), 26.0)
	ov.add_button("换一种", func():
		ov.close()
		_pick_trial(), 26.0)
	ov.add_button("返回", func(): ov.close(), 26.0)

func _ask_rush(extra := "") -> void:
	var ids := Db.CHARS.keys().filter(func(c): return G.meta.chars.get(c, false))
	var ov := UI.Overlay.new({"extra": "用谁去竹林？", "extra2": "用谁去地狱？", "extra3": "用谁飞上夜空？", "extra4": "用谁去仙界？", "extra5": "用谁去灵长园？", "extra6": "用谁去看海市蜃楼？"}.get(extra, "用谁去连战？"), 58.0 + ids.size() * 32.0 + 30.0)
	add_child(ov)
	ov.add_label("使用当前选择的装备。")
	for id in ids:
		var cid: String = id
		ov.add_button("%s%s　%s" % [Db.CHARS[cid].short, G.kit_mark(_kit(cid)), G.rush_text(cid, extra if extra != "" else "rush")], func(): G.main.start_rush(cid, _kit(cid), extra), 26.0)
	ov.add_button("算了", func(): ov.close())

func _ask_daily(info: Dictionary) -> void:
	var ov := UI.Overlay.new("每日异变", 120.0)
	add_child(ov)
	ov.add_label("用%s出发吗？\n一天可以挑战很多次，只记最好的一次。" % Db.CHARS[info.char].name)
	ov.add_button("出发", func(): G.main.start_daily(), 26.0)
	ov.add_button("算了", func(): ov.close())

func _asc(cid: String) -> int:
	return mini(G.meta.get("asc_pick", {}).get(cid, 0), G.meta.asc.get(cid, 0))   # 记住上次选的等级

## 选了哪套装备（0 甲 1 乙），记住上次的选择
func _kit(cid: String) -> int:
	return G.kit_pick(cid)

func _swap_kit(cid: String) -> void:
	if not G.meta.has("kit_pick"):
		G.meta["kit_pick"] = {}
	var next := (_kit(cid) + 1) % G.kits(cid)
	if next == 0 and G.kits(cid) == 2:
		G.main.toast("用第二套装备通关，解锁第三套")
	G.meta.kit_pick[cid] = next
	G.save_meta()
	var at := _sc.content.position.y
	G.main.goto("chars")
	G.main.screen._sc.content.position.y = at   # 留在原来的滚动位置

## 出发；第一次玩先看一页操作说明，其余的边玩边提示
func _go(cid: String) -> void:
	if not G.meta.tut:
		G.meta.tut = true
		G.save_meta()
		UI.tutorial(self, 0, func(): G.main.start_run(cid, _asc(cid), {}, _kit(cid)), true)
	else:
		G.main.start_run(cid, _asc(cid), {}, _kit(cid))

func _pick_asc(cid: String) -> void:
	var top_asc: int = G.meta.asc.get(cid, 0)
	var ov := UI.Overlay.new("难度", G.field_h() - 40.0)
	add_child(ov)
	ov.add_close()
	var sc := UI.Scroll.new(Vector2(0, ov.y), Vector2(G.FIELD_W, G.field_h() - 40.0 - ov.y - 8))
	ov.panel.add_child(sc)
	var y := 0.0
	for i in range(-1, top_asc + 1):
		var lv := i
		var txt := "轻松　心 +2，敌弹更慢更少" if i < 0 else "普通　没有额外词条" if i == 0 else "等级 %d　%s" % [i, Db.ASC[i - 1]]
		var bg := ColorRect.new()
		bg.color = Color(0.5, 0.25, 0.4) if i == _asc(cid) else Color(0.2, 0.16, 0.34)
		bg.position = Vector2(8, y)
		bg.size = Vector2(G.FIELD_W - 16, 22)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sc.content.add_child(bg)
		var l := UI.label(sc.content, txt, y + 5, 10, Color.WHITE, 12, G.FIELD_W - 24)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		sc.add_tap(Rect2(8, y, G.FIELD_W - 16, 22), func():
			if not G.meta.has("asc_pick"):
				G.meta["asc_pick"] = {}
			G.meta.asc_pick[cid] = lv
			G.save_meta()
			ov.close()
			G.main.goto("chars"))
		y += 25.0
	var note := UI.label(sc.content, "用「轻松」通关不会解锁异变等级，其他都一样。\n\n用普通难度通关，会解锁等级 1；再通关等级 1，会解锁等级 2，以此类推。高等级包含前面所有的词条。敌人变快变硬的那几条，第一章只算四成，后面几章越来越足。\n\n等级 3 起，第三章和终章的 Boss 会多放一张 Last Word；等级 6 起第二章也有，等级 9 起第一章也有。", y + 2, 10, Color(0.7, 0.7, 0.85), 12, G.FIELD_W - 24)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	sc.content_h = y + note.size.y + 6

func on_back() -> void:
	G.main.goto("title")
