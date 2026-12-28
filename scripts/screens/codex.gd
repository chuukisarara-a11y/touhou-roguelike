extends Node2D
## 图鉴与成就：成就 / 符札 / 宝具 / 符卡 / 妖怪 / 战绩 交情 七个分页。只做记录，不影响数值。

const TABS := ["成就", "符札", "宝具", "符卡", "妖怪", "交情", "战绩"]
static var tab := 0
static var prac_char := ""   # 上次练习用的角色
var _res := {}

func setup(arg: Dictionary) -> void:
	if arg.has("practice"):
		_res = arg
		tab = 3

func _ready() -> void:
	var h := G.field_h()
	UI.backdrop(self)
	UI.label(self, "图鉴", 6, 12, Color(1, 0.85, 0.55))
	for i in TABS.size():
		var ti := i
		var b := UI.button(self, "", 24, func():
			tab = ti
			G.main.goto("codex"), 20.0, false, {}, 4.0 + i * 27.5, 27.0)
		UI.label(b, TABS[i], 3, 12, Color(0.95, 0.93, 1.0), 0, 27)   # 七格并排，按钮自带的左右留白放不下两个字
		if i == tab:
			b.modulate = Color(1.3, 1.1, 0.8)
	var sc := UI.Scroll.new(Vector2(0, 52), Vector2(G.FIELD_W, h - 52 - 34))
	add_child(sc)
	match tab:
		0: _ach(sc)
		1: _cards(sc, [["weapon", Db.WEAPONS], ["skill", Db.SKILLS]])
		2: _cards(sc, [["relic", Db.RELICS], ["acard", ACard.LIST]])
		3: _spells(sc)
		4: _mobs(sc)
		5: _bonds(sc)
		6: _hist(sc)
	UI.button(self, "返回", h - 30, func(): G.main.goto("title"), 24.0)
	if not _res.is_empty():
		_practice_result()

func _row(sc: UI.Scroll, y: float, title: String, sub: String, done: bool, hh := 33.0) -> float:   # 返回占了多高：说明折成两行的，这一格会高一点
	var more := maxf(0.0, UI.text_h(sub, G.FIELD_W - 24, 10) - UI.text_h("一", G.FIELD_W - 24, 10))
	hh += more
	var bg := ColorRect.new()
	bg.color = Color(0.22, 0.16, 0.36, 0.95) if done else Color(0.13, 0.11, 0.22, 0.9)
	bg.position = Vector2(6, y)
	bg.size = Vector2(G.FIELD_W - 12, hh - 2)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sc.content.add_child(bg)
	var a := UI.label(sc.content, title, y + 3, 12, Color(1, 0.9, 0.6) if done else Color(0.6, 0.6, 0.72), 12, G.FIELD_W - 24)
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	a.autowrap_mode = TextServer.AUTOWRAP_OFF
	a.clip_text = true
	var b := UI.label(sc.content, sub, y + 16, 10, Color(0.85, 0.85, 1.0) if done else Color(0.5, 0.5, 0.62), 12, G.FIELD_W - 24)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.autowrap_mode = TextServer.AUTOWRAP_OFF
	b.clip_text = more <= 0.0
	return hh

## 手机和版本，写在发给开发者的文字最前面
static func head_line() -> String:
	var win := DisplayServer.window_get_size()
	var hz := DisplayServer.screen_get_refresh_rate()   # 有的机器问不到，返回 -1
	return "东方夜行符 %s　屏幕高 %d　%s %s　%d×%d %d 赫兹%s　%s" % [G.VER, G.field_h(), OS.get_model_name(), OS.get_version(), win.x, win.y,
		roundi(hz) if hz > 1.0 and hz < 1000.0 else 0, "　省电" if G.meta.settings.get("eco", false) else "", RenderingServer.get_video_adapter_name()]

## 发给开发者的一整段：手机和版本、出过的错、最近的战斗
static func play_report() -> String:
	var head := head_line()
	var errs := Blackbox.report()
	if errs != "":
		head += "\n【出错】\n" + errs + "\n【战斗】"
	return head + "\n" + "\n".join(G.meta.get("log", []))

func _hist(sc: UI.Scroll) -> void:
	var hist: Array = G.meta.get("hist", [])
	var l := UI.label(sc.content, "通关 %d 次 / 出发 %d 次　最近 %d 局" % [G.meta.wins, G.meta.runs, hist.size()], 0, 10, Color(0.75, 0.72, 0.95))
	var y := 16.0
	var errs := Blackbox.report()
	if not G.meta.get("log", []).is_empty() or errs != "":   # 每场战斗的详细记录，复制出来方便反馈难度
		var what := "最近 %d 场战斗的详细记录" % G.meta.get("log", []).size()
		if errs != "":
			what = "战斗记录和 %d 条出错记录" % errs.split("\n").size()
		var cb := UI.label(sc.content, "点这里复制" + what, y + 4, 10, Color(0.7, 0.95, 1.0) if errs == "" else Color(1.0, 0.8, 0.55), 6, G.FIELD_W - 12)
		sc.add_tap(Rect2(6, y, G.FIELD_W - 12, 20), func():
			DisplayServer.clipboard_set(play_report())
			UI.put(cb, "已复制，粘贴发给开发者就行"))
		y += 22.0
	if hist.is_empty():
		UI.label(sc.content, "打完一局之后，这里会记下角色、构筑和结果。", y + 10, 12, Color(0.6, 0.6, 0.75), 10)
	for h in hist:
		var nt: int = h.get("night", 0)   # 长夜走到哪
		var win: bool = h.score >= 1000 or nt > 0
		var rush: int = h.get("rush", -1)
		var mode := "长夜" if nt > 0 else "自选" if h.get("custom", false) else "每日" if h.daily else G.asc_name(h.asc)
		var ws := []
		for w in h.weapons:
			if Db.WEAPONS.has(w[0]):
				ws.append("%s%d" % [Db.WEAPONS[w[0]].name, w[1]])
		for s in h.skills:
			if Db.SKILLS.has(s):
				ws.append(Db.SKILLS[s].name)
		var sub := "%s　被弹 %d　用时 %d 分　宝具 %d\n%s" % [str(h.date).substr(5), h.hits, int(h.time) / 60, h.relics, "、".join(ws)]
		var hh := 22.0 + UI.text_h(sub, G.FIELD_W - 24.0, 10)
		var bg := ColorRect.new()
		bg.color = Color(0.30, 0.18, 0.34, 0.95) if win else Color(0.15, 0.13, 0.26, 0.95)
		bg.position = Vector2(6, y)
		bg.size = Vector2(G.FIELD_W - 12, hh)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sc.content.add_child(bg)
		var who: String = Db.CHARS[h.char].short if Db.CHARS.has(h.char) else "？"
		who += G.kit_mark(int(h.get("kit", 0)))
		var a := UI.label(sc.content, "%s　%s　%s" % [who, G.night_text(nt) if nt > 0 else G.daily_text(int(h.score)) if rush < 0 else ("全胜" if win else "打赢 %d 个" % rush), mode if rush < 0 else ("Extra" if h.get("ex", false) else "连战")], y + 3, 12, Color(1, 0.9, 0.6) if win else Color(0.8, 0.8, 0.9), 12, G.FIELD_W - 24)
		a.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var b := UI.label(sc.content, sub, y + 18, 10, Color(0.8, 0.8, 0.95), 12, G.FIELD_W - 24)
		b.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		y += hh + 4.0
	sc.content_h = y

var feat_y := 0.0
func _ach(sc: UI.Scroll) -> void:
	var n := 0
	for id in Db.ACH:
		if G.meta.ach.get(id, false):
			n += 1
	var l := UI.label(sc.content, "达成 %d/%d　击破 %d　收取符卡 %d" % [n, Db.ACH.size(), G.meta.kills, G.meta.caps], 0, 10, Color(0.75, 0.72, 0.95))
	var y := 16.0
	var fm: Dictionary = G.meta.get("feats", {})   # 战评在最下面，点这一行跳过去
	UI.label(sc.content, "战评　拿到过 %d / %d 种 ▼" % [fm.size(), Feats.LIST.size()], y + 2, 12, Color(0.75, 0.95, 0.85))
	sc.add_tap(Rect2(6, y - 2, G.FIELD_W - 12, 22), func(): sc.scroll_by(-feat_y))
	y += 22.0
	for id in Db.ACH:
		var done: bool = G.meta.ach.get(id, false)
		y += _row(sc, y, ("★ " if done else "☆ ") + Db.ACH[id][0], Db.ACH[id][1], done)
	feat_y = y
	UI.label(sc.content, "战评：打赢之后按表现给的称号", y + 6, 12, Color(0.75, 0.95, 0.85))
	y += 26.0
	for id in Feats.LIST:
		var c: int = int(fm.get(id, 0))
		y += _row(sc, y, Feats.LIST[id][0] + ("　×%d" % c if c > 0 else ""), Feats.LIST[id][1], c > 0)
	sc.content_h = y

func _cards(sc: UI.Scroll, groups: Array) -> void:
	var y := 0.0
	for g in groups:
		var kind: String = g[0]
		var ids: Array = g[1].keys()
		var n: int = ids.filter(func(k): return G.meta.codex.get(k, false)).size()
		var tn := "　成对过 %d / %d" % [G.meta.get("twins", {}).size(), Twins.LIST.size()] if kind == "relic" else ""
		UI.label(sc.content, "%s　%d / %d%s" % [{"weapon": "攻符", "skill": "秘符", "relic": "宝具", "acard": "能力卡"}[kind], n, ids.size(), tn], y, 12, Color(0.75, 0.72, 0.95))
		y += 18.0
		for i in ids.size():
			var id: String = ids[i]
			var got: bool = G.meta.codex.get(id, false)
			var cx := 8 + (i % 4) * 47
			var cy := y + (i / 4) * 86
			var c := UI.Card.new(kind, id, Vector2(36, 48))
			c.position = Vector2(cx + 4, cy)
			c.modulate = Color.WHITE if got else Color(0.12, 0.12, 0.16)
			sc.content.add_child(c)
			var nl := UI.label(sc.content, Bag.item_name(kind, id) if got else "？？？", cy + 50, 12, Color(0.92, 0.9, 1.0) if got else Color(0.5, 0.5, 0.6), cx - 1, 46)
			UI.fit(nl, 26.0)
			if got:
				sc.add_tap(Rect2(cx, cy, 46, 78), func(): Bag.detail(self, kind, id))
			elif kind == "relic" and Db.RELICS[id].rar == 3:   # 没拿到的战利品：告诉玩家去找谁
				sc.add_tap(Rect2(cx, cy, 46, 78), func(): G.main.toast("打败 %s 后可以拿到" % Bag.loot_from(id)))
		y += ceilf(ids.size() / 4.0) * 86 + 14   # 最后一排名字有两行时，不碰到下一段的标题
	sc.content_h = y

## 小怪按出没的地方分组；没打倒过的只有影子。名字和介绍在 MobDex
func _mobs(sc: UI.Scroll) -> void:
	var seen: Dictionary = G.meta.get("mobs", {})
	UI.label(sc.content, "打倒过 %d / %d 种　点一下看介绍" % [MobDex.found(), MobDex.total()], 0, 10, Color(0.75, 0.72, 0.95))
	var y := _dex_groups(sc, 18.0, MobDex.GROUPS, func(m): return seen.has(m[0]), 38.0, 5,
		func(m): _mob_detail(m[1], m[2], m[0], "打倒过 %d 只" % int(seen[m[0]])), "还没打倒过。出没的地方：")
	var foes := 0
	var met := 0
	for g in MobDex.FOES:
		for f in g[1]:
			foes += 1
			if MobDex.foe(f)[0]:
				met += 1
	UI.label(sc.content, "拦路的强敌　遇到过 %d / %d 位" % [met, foes], y + 4, 10, Color(0.75, 0.72, 0.95))
	sc.content_h = _dex_groups(sc, y + 22.0, MobDex.FOES, func(f): return MobDex.foe(f)[0], 50.0, 5,
		func(f): _mob_detail(Db.BOSSES[f[0]].name, f[1], f[0], "收取过 %d / %d 张符卡" % MobDex.foe(f).slice(1) + _tally(f)), "还没遇到过。出没的地方：")

## 一组一组的小格子；返回排完后的 y
func _dex_groups(sc: UI.Scroll, y: float, groups: Array, is_got: Callable, hh: float, per: int, on_tap: Callable, unknown: String) -> float:
	for g in groups:
		var ms: Array = g[1]
		var n: int = ms.filter(is_got).size()
		var hl := UI.label(sc.content, g[0], y, 12, Color(1, 0.85, 0.55) if n == ms.size() else Color(0.75, 0.9, 1.0), 10, 130)
		hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var cl := UI.label(sc.content, ("★ " if n == ms.size() else "") + "%d / %d" % [n, ms.size()], y + 1, 10, Color(0.75, 0.72, 0.95), 140, 50)
		cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		y += 17.0
		for i in ms.size():
			var m: Array = ms[i]
			var got: bool = is_got.call(m)
			var cx := 8.0 + (i % per) * 37.4
			var cy := y + (i / per) * hh
			var bg := ColorRect.new()
			bg.color = Color(0.22, 0.16, 0.36, 0.95) if got else Color(0.13, 0.11, 0.22, 0.9)
			bg.position = Vector2(cx, cy)
			bg.size = Vector2(34, hh - 3.0)
			bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
			sc.content.add_child(bg)
			sc.content.add_child(_mob_pic(m[0], Rect2(cx + 2, cy + 2, 30, hh - 7.0), got))
			if got:
				sc.add_tap(Rect2(cx, cy, 36, hh - 1.0), on_tap.bind(m))
			else:
				sc.add_tap(Rect2(cx, cy, 36, hh - 1.0), func(): G.main.toast(unknown + g[0]))
		y += ceilf(ms.size() / float(per)) * hh + 6.0
	return y

## 交情：每位同行者一行，点开看一起走夜路的小事
func _bonds(sc: UI.Scroll) -> void:
	var hl := UI.label(sc.content, "一起走过的夜路　%d / %d 段\n同行走完 %s 程，各多一段" % [Bonds.total(), Bonds.LIST.size() * Bonds.NEED.size(), "、".join(Bonds.NEED.map(func(x): return str(x)))], 0, 10, Color(0.75, 0.72, 0.95))
	var y := hl.size.y + 6.0
	var ids: Array = Bonds.LIST.keys()
	ids.sort_custom(func(a, b): return Bonds.count(a) > Bonds.count(b))   # 走得多的排前面
	for id in ids:
		var n := Bonds.count(id)
		var who: String = id
		_row(sc, y, "　　" + (Allies.LIST[id].name if n > 0 else "？？？"), "　　 走过 %d 程" % n if n > 0 else "　　 还没有同行过", n > 0)
		var pic := TextureRect.new()
		pic.texture = G.tex(Allies.LIST[id].tex)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.position = Vector2(10, y + 2)
		pic.size = Vector2(24, 27)
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pic.modulate = Color.WHITE if n > 0 else Color(0.03, 0.03, 0.06)
		sc.content.add_child(pic)
		var st := UI.label(sc.content, "♥".repeat(Bonds.open_n(id)) + "・".repeat(Bonds.NEED.size() - Bonds.open_n(id)), y + 9, 12, Color(1, 0.6, 0.7), 140, 48)
		st.autowrap_mode = TextServer.AUTOWRAP_OFF
		if n > 0:
			sc.add_tap(Rect2(6, y, G.FIELD_W - 12.0, 31.0), func(): _bond_detail(who))
		else:
			sc.add_tap(Rect2(6, y, G.FIELD_W - 12.0, 31.0), func(): G.main.toast("在地图的「偶遇」里可能会碰到她"))
		y += 33.0
	sc.content_h = y

func _bond_detail(id: String) -> void:
	var d: Dictionary = Allies.LIST[id]
	var k := Bonds.open_n(id)
	var txt := []
	for i in Bonds.NEED.size():
		txt.append(Bonds.LIST[id].s[i] if i < k else "（再走 %d 程）" % (Bonds.NEED[i] - Bonds.count(id)) if i == k else "……")
	var hh := 0.0
	for t in txt:
		hh += UI.text_h(t, G.FIELD_W - 24.0) + 8.0
	var room: bool = 122.0 + hh <= G.field_h() - 12.0   # 太长时只留右上角的 ×
	var ov := UI.Overlay.new(d.name, 84.0 + hh + (32.0 if room else 0.0))
	add_child(ov)
	ov.add_close()
	var p := TextureRect.new()
	p.texture = G.tex(d.tex)
	p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	p.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	p.position = Vector2(G.FIELD_W / 2.0 - 20.0, ov.y)
	p.size = Vector2(40, 40)
	ov.panel.add_child(p)
	ov.y += 46.0
	for i in txt.size():
		ov.add_label(txt[i], Color(0.95, 0.92, 1.0) if i < k else Color(0.6, 0.58, 0.75))
		ov.y += 2.0
	if room:
		ov.add_button("关闭", func(): ov.close(), 26.0)

func _mob_pic(id: String, box: Rect2, got: bool) -> TextureRect:
	var d: Dictionary = Db.ENEMIES[id] if Db.ENEMIES.has(id) else Db.BOSSES[id]
	var tn: String = d.tex
	var anim: bool = d.get("anim", false)
	if tn.begins_with("@"):   # 借用本章杂鱼外观的，图鉴里用第一章那组
		var bd: Dictionary = Db.ENEMIES[Db.CHAPTERS[1].mobs[int(tn.substr(1))]]
		tn = bd.tex
		anim = bd.get("anim", false)
	var p := TextureRect.new()
	p.texture = G.tex(tn + ("_0" if anim else ""))
	p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	p.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	p.position = box.position
	p.size = box.size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.modulate = d.get("tint", Color.WHITE) if got else Color(0.03, 0.03, 0.06)
	return p

## 「重逢」的记录：和这位交过几次手
func _tally(f: Array) -> String:
	var t := Again.tally([f[0]] + f.slice(2))
	return "" if t == "" else "\n" + t

func _mob_detail(nm: String, text: String, id: String, note: String) -> void:
	var ov := UI.Overlay.new(nm, 152.0 + UI.text_h(text, G.FIELD_W - 24.0) + (14.0 if note.contains("\n") else 0.0))
	add_child(ov)
	ov.panel.add_child(_mob_pic(id, Rect2(G.FIELD_W / 2.0 - 27.0, ov.y, 54, 54), true))
	ov.y += 60.0
	ov.add_label(text)
	ov.add_label(note, Color(0.75, 0.72, 0.95))
	ov.add_close()
	ov.add_button("关闭", func(): ov.close(), 26.0)

## 符卡按对手分组：没遇到过的对手只占一行，遇到过的才列出每一张
func _spells(sc: UI.Scroll) -> void:
	var tot := 0
	var got := 0
	var met := []      # [对手, 收取数, 总数, [[阶段, 记录], …]]
	var unmet := []
	for kind in Db.BOSSES:
		var rows := []
		var cap := 0
		var seen := false
		for i in Db.BOSSES[kind].phases.size():
			var ph: Dictionary = Db.BOSSES[kind].phases[i]
			if ph.name == "":
				continue
			var rec: Dictionary = G.meta.spells.get(kind + ":" + ph.name, {})
			seen = seen or not rec.is_empty()
			if rec.get("cap", 0) > 0:
				cap += 1
			rows.append([i, rec])
		if rows.is_empty():
			continue
		tot += rows.size()
		got += cap
		(met if seen else unmet).append([kind, cap, rows.size(), rows])
	UI.label(sc.content, "收取 %d/%d　点符卡可以单独练习" % [got, tot], 0, 10, Color(0.75, 0.72, 0.95))
	var y := 18.0
	for m in met:
		var kind: String = m[0]
		var full: bool = m[1] == m[2]
		var hl := UI.label(sc.content, Db.BOSSES[kind].name, y, 12, Color(1, 0.85, 0.55) if full else Color(0.75, 0.9, 1.0), 10, 130)
		hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var cl := UI.label(sc.content, ("★ " if full else "") + "%d / %d" % [m[1], m[2]], y + 1, 10, Color(0.75, 0.72, 0.95), 140, 50)
		cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		y += 17.0
		for r in m[3]:
			var rec: Dictionary = r[1]
			var pi: int = r[0]
			if rec.is_empty():
				var lw: int = Db.BOSSES[kind].phases[pi].get("lw", 0)
				_row(sc, y, "？？？", "Last Word：异变等级 %d 以上才会放" % lw if lw > 0 else "还没遇到过", false)
			else:
				_row(sc, y, Db.BOSSES[kind].phases[pi].name, "收取 %d / 挑战 %d%s" % [rec.cap, rec.try, ("　练习 %d / %d" % [rec.get("pc", 0), rec.p]) if rec.has("p") else ""], rec.cap > 0)
				sc.add_tap(Rect2(6, y, G.FIELD_W - 12, 31), func(): _practice(kind, pi))
			y += 33.0
		y += 5.0
	if not unmet.is_empty():
		_row(sc, y, "还有 %d 位对手没遇到过" % unmet.size(), "换条路线、换个角色去找找看；有的在 Extra 关", false)
		y += 35.0
	sc.content_h = y

## 选角色，开始练习
func _practice(kind: String, phase: int) -> void:
	var who := []
	for c in Db.CHARS:
		if G.meta.chars.get(c, false):
			who.append(c)
	if not who.has(prac_char):
		prac_char = G.meta.get("last_char", "reimu") if who.has(G.meta.get("last_char", "reimu")) else "reimu"
	var ov := UI.Overlay.new("符卡练习", 192.0)
	add_child(ov)
	ov.add_label("%s\n%s" % [Db.BOSSES[kind].name, Db.BOSSES[kind].phases[phase].name], Color(1, 0.92, 0.7))
	var box := []
	box.append(ov.add_button("角色：" + Db.CHARS[prac_char].name, func():
		prac_char = who[(who.find(prac_char) + 1) % who.size()]
		UI.set_text(box[0], "角色：" + Db.CHARS[prac_char].name)))
	ov.add_button("开始", func(): ov.close(); G.main.start_practice(kind, phase, prac_char), 28.0)
	ov.add_button("返回", func(): ov.close())
	ov.add_label("※ 不影响正在进行的那一局", Color(0.65, 0.65, 0.8))

func _practice_result() -> void:
	var p: Dictionary = _res.practice
	var nm: String = Db.BOSSES[p.boss].phases[p.phase].name
	var key: String = p.boss + ":" + nm
	var rec: Dictionary = G.meta.spells.get(key, {"try": 0, "cap": 0})
	rec["p"] = rec.get("p", 0) + 1
	var ok: bool = _res.won and _res.clean
	if ok:
		rec["pc"] = rec.get("pc", 0) + 1
	G.meta.spells[key] = rec
	G.save_meta()
	Au.sfx("win" if ok else "select")
	var ov := UI.Overlay.new("无伤收取！" if ok else ("击破了，但没能收取" if _res.won else "满身疮痍"), 142.0 if _res.won or Rewind.clip.is_empty() else 170.0)
	add_child(ov)
	ov.add_label(nm, Color(1, 0.92, 0.7))
	ov.add_label("练习成功 %d / %d 次" % [rec.get("pc", 0), rec.p])
	ov.add_button("再来一次", func(): ov.close(); G.main.start_practice(p.boss, p.phase, p.char), 28.0)
	if not _res.won and not Rewind.clip.is_empty():
		ov.add_button("回看倒下时", func(): Rewind.open(self))
	ov.add_button("返回图鉴", func(): ov.close())

func on_back() -> void:
	G.main.goto("title")
