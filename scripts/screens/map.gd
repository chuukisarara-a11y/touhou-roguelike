extends Node2D
## 地图界面：显示本章节点，点击可到达的节点前进。

const GLYPH := {"battle": "战", "elite": "精", "event": "？", "shop": "店", "rest": "社", "chest": "箱", "trial": "试", "ally": "遇", "fair": "市", "boss": "王"}
const COLOR := {
	"battle": Color(0.55, 0.6, 0.9), "elite": Color(0.95, 0.45, 0.5), "event": Color(0.6, 0.85, 0.6),
	"shop": Color(0.95, 0.8, 0.4), "rest": Color(0.95, 0.6, 0.75), "chest": Color(1.0, 0.7, 0.3), "trial": Color(0.45, 0.85, 1.0), "ally": Color(0.8, 0.65, 1.0), "fair": Color(1.0, 0.6, 0.45), "boss": Color(1.0, 0.3, 0.4),
}
const NAME := {"battle": "战斗", "elite": "精英", "event": "事件", "shop": "商店", "rest": "神社", "chest": "宝箱", "trial": "弹幕试炼", "ally": "偶遇", "fair": "夜市", "boss": "Boss"}

var h := 356.0
const GAP_NEED := 120
const GAP_POS := Vector2(22, 46)
const QUEST_POS := Vector2(20, 36)
const ALLY_POS := Vector2(G.FIELD_W - 18.0, 42)

## 第二章：擦弹够多时，地图上会出现隙间
func gap_open() -> bool:
	return false   # 第二章的碎片改为打赢 2 场精英，隙间节点不再出现
var t := 0.0
var _info: Label
var _bottom := 999.0

func _ready() -> void:
	h = G.field_h()
	UI.backdrop(self)
	UI.status(self)
	_arrive.call_deferred()
	G.tell_combos()
	ACard.trim.call_deferred(self)
	if G.run.money >= 500:
		G.ach("rich")
	if G.run.skills.size() >= 6:
		G.ach("skills6")
	if G.run.weapons.filter(func(w): return w.lv >= 3).size() >= 4:
		G.ach("allmax")
	if G.run.shards >= 3 and not G.rule("c_shard"):
		G.ach("shards3")
	var cl := UI.label(self, (G.chap(G.run.chapter).name.get_slice(" ", 1) + ("　难题" if G.is_custom() and G.run.daily.has("riddle") else "　自选" if G.is_custom() else "　每日")) if G.run.has("daily") else (load("res://scripts/screens/night.gd").num(G.run.night) + "·" + G.chap(G.run.chapter).name.get_slice(" ", 1) if G.run.get("night", 1) > 1 else G.chap(G.run.chapter).name if G.asc() == 0 else G.chap(G.run.chapter).name.get_slice(" ", 1) + "　" + G.asc_name(G.asc())), 3, 12, Color(0.85, 0.8, 1.0), maxf(52.0, UI.life_w() + 1.0), 84.0 - maxf(0.0, UI.life_w() - 51.0))
	cl.size.y = 0
	if UI.fit(cl, 14.0) > 14.0:   # 心和结界太多，放不下就只写地名
		UI.put(cl, G.chap(G.run.chapter).name.get_slice(" ", 1))
		UI.fit(cl, 14.0)
	var ex := ""
	if G.run.chapter <= 3:
		ex = "碎片 %d/3" % G.run.shards
		if not G.run.sh[G.run.chapter - 1]:
			ex += "　" + shard_hint(G.run.chapter)
	var wxs := weathers()
	if not wxs.is_empty() or not auras().is_empty() or not raids().is_empty():   # 天气、妖气、小插曲
		ex += ("　" if ex != "" else "") + "路况"
	if ex != "":
		ex += " ⓘ"
	_info = UI.label(self, ex, h - 18, 12, Color(0.75, 0.68, 0.92), 4, G.FIELD_W - 8)
	_info.autowrap_mode = TextServer.AUTOWRAP_OFF
	UI.fit(_info, 14.0)
	if ex != "":   # 点一下提示，看三片碎片各自的条件
		var tb := Button.new()
		tb.flat = true
		tb.position = Vector2(0, h - 20)
		tb.size = Vector2(G.FIELD_W, 20)
		tb.pressed.connect(_shard_info)
		add_child(tb)
	UI.button(self, Bag.summary(), h - 46, func(): Bag.open(self), 24.0)
	_bottom = h - 46 - 16.0
	if G.meta.dev:
		Dev.map_tools(self, h - 46 - 22)
		_bottom -= 22.0
	var tw := create_tween()   # 章名的字卡放完再弹
	tw.tween_interval(3.0 if G.run.floor == 0 else 0.5)
	tw.tween_callback(_tips)

func _tips() -> void:
	if G.run.has("rush"):
		return
	if G.run.floor == 0:
		G.tip("map")
	elif not G.meta.tips.has("quest"):
		G.tip("quest")
	elif G.run.chapter <= 3:
		G.tip("shard")

## 前面还能遇到的天气（不重复）
func weathers() -> Array:
	var out := []
	for n in G.run.map:
		var w: String = n.get("wx", "")
		if w != "" and n.type == "battle" and n.f >= G.run.floor and not out.has(w):
			out.append(w)
	return out

static func shard_hint(ch: int) -> String:
	match ch:
		1: return "无伤打赢一场精英"
		2: return "打赢两场精英（%d/2）" % mini(G.run.get("elites_ch", 0), 2)
		3: return {"moon": "月海边的纸人在出题", "beast": "电线杆上的纸人在出题"}.get(G.run.get("way", ""), "竹林里的纸人在出题")
	return ""

func _shard_info() -> void:
	var lines := ["前三章各藏着一片「境界碎片」，一局里集齐 3 片，打完第三章后会进入第四章。", ""]
	var conds := ["第一章：被弹 0 次打赢一场精英战（失败了可以等下一场精英）", "第二章：在这一章里打赢 2 场精英（地图上必定有一条经过两个精英的路线）", "第三章：第一个事件里，纸人会问一个关于紫的问题，答对就能拿到"]
	for i in 3:
		lines.append(("★ " if G.run.sh[i] else "☆ ") + conds[i])
	if G.run.chapter > 3:
		lines.clear()
	var wxs := weathers()
	if not wxs.is_empty():   # 天气写在最前面，碎片条件写在后面
		var head := ["这一章的天气（写在战斗节点下面）"]
		for w in wxs:
			head.append("「%s」%s" % [Db.WEATHER[w][0], Db.WEATHER[w][1]])
		lines = head + ([""] if not lines.is_empty() else []) + lines
	var rds := raids()
	if not rds.is_empty():
		var rh := ["小插曲（写在战斗节点下面，没做到也不扣东西）"]
		for a in rds:
			rh.append("「%s」%s。做到了：%s" % [Raid.LIST[a].name, Raid.LIST[a].desc, Raid.LIST[a].win])
		lines = rh + ([""] if not lines.is_empty() else []) + lines
	var aus := auras()
	if not aus.is_empty():
		var ah := ["带着妖气的精英（写在节点下面）"]
		for a in aus:
			var ad: Dictionary = Aura.LIST[a]
			ah.append("「%s」%s。打赢：%s" % [ad.name, ad.desc, ad.win])
		lines = ah + ([""] if not lines.is_empty() else []) + lines
	var gl := Ground.line(G.chap(G.run.chapter).bg)
	if gl != "" and not G.off("ground"):
		lines = [gl, ""] + lines
	var txt := "\n".join(lines)
	var th := UI.text_h(txt, G.FIELD_W - 24.0, 10)
	var box := minf(th + 6.0, G.field_h() - 110.0)   # 太长时正文可以上下拖
	var ov := UI.Overlay.new(("路况与碎片 %d/3" % G.run.shards) if G.run.chapter <= 3 else "路况", box + 74.0)
	add_child(ov)
	var sc := UI.Scroll.new(Vector2(0, ov.y), Vector2(G.FIELD_W, box))
	ov.panel.add_child(sc)
	var l := UI.label(sc.content, txt, 0, 10, Color(0.92, 0.92, 1.0), 12, G.FIELD_W - 24.0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	sc.content_h = th
	ov.y += box + 4.0
	ov.add_button("知道了", func(): ov.close())

## 到地图上：先领完成的委托，再选攻符分支
func _arrive() -> void:
	if G.bot:
		return
	if G.run.has("opened"):   # 第一次玩的人：花样一局一局慢慢开放
		var op: Array = G.run.opened
		G.run.erase("opened")
		G.save_run("map", {})
		var txt := "\n".join(op.map(func(k): return G.LATER_TIP[k]))
		var oov := UI.Overlay.new("今晚多了些新东西", 74.0 + UI.text_h(txt, G.FIELD_W - 24.0, 12))
		add_child(oov)
		oov.add_label(txt).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		oov.add_button("知道了", func(): oov.close())
		oov.tree_exited.connect(func():
			if is_inside_tree():
				_arrive.call_deferred())
		return
	if G.run.has("ally_bye"):   # 走满了：道别
		var by: Dictionary = Allies.LIST[G.run.ally_bye]
		G.run.erase("ally_bye")
		var more: String = "图鉴的「交情」里，多了一段和她走夜路的小事" if G.run.has("ally_story") else ""
		G.run.erase("ally_story")
		G.save_run("map", {})
		var bov := UI.Overlay.new("%s的同行到这里" % by.name, 74.0 + UI.text_h("「%s」" % by.bye, G.FIELD_W - 24.0) + (UI.text_h(more, G.FIELD_W - 24.0) + 6.0 if more != "" else 0.0))
		add_child(bov)
		bov.add_label("「%s」" % by.bye, by.col)
		if more != "":
			bov.add_label(more, Color(0.75, 0.72, 0.95))
		bov.add_button("再见", func(): bov.close(), 26.0)
		bov.tree_exited.connect(func():
			if is_inside_tree():
				_arrive.call_deferred())
		return
	if not G.run.has("quest_offer"):   # 旧存档没有委托
		Quest.roll()
		G.save_run("map", {})
	Quest.check()
	if G.run.get("quest", {}).get("st", "") == "done":
		Quest.show_claim(self, _branch_check)
	else:
		_branch_check()

func _quest_open() -> bool:
	return G.run.has("quest") or not G.run.get("quest_offer", []).is_empty()

## 攻符升到 Lv3：二选一的分支
func _branch_check() -> void:
	if G.bot:
		return
	var w = G.pending_branch()
	if w == null:
		w = G.weapon("familiar")   # 选了「复制」却还没选抄哪张（选到一半退出了）
		if w != null and w.get("br", -1) == 1 and not w.has("copy"):
			_copy_pick(w)
		return
	var d: Dictionary = Db.WEAPONS[w.id]
	var ov := UI.Overlay.new("%s Lv3：选一个方向" % d.name, 200.0)
	ov.must = true
	add_child(ov)
	for k in 2:
		var kk := k
		ov.add_button("%s\n%s" % [d.br[k][0], d.br[k][1]], func():
			w["br"] = kk
			ov.close()
			Au.sfx("select")
			if w.id == "familiar" and kk == 1:
				_copy_pick(w)
			else:
				_branch_check.call_deferred(), 44.0)

## 使魔·复制：选一张要复制的攻符
func _copy_pick(w: Dictionary) -> void:
	var ids: Array = G.run.weapons.map(func(x): return x.id).filter(func(x): return Db.COPYABLE.has(x))
	if ids.is_empty():
		w["copy"] = ""
		G.main.toast("还没有能复制的攻符，先打初始攻击")
		_branch_check.call_deferred()
		return
	var ov := UI.Overlay.new("使魔要复制哪一张攻符？", 60.0 + ids.size() * 30.0)
	ov.must = true
	add_child(ov)
	for id in ids:
		var cid: String = id
		ov.add_button(Db.WEAPONS[cid].name, func():
			w["copy"] = cid
			ov.close()
			_branch_check.call_deferred())

func _menu() -> void:
	var ov := UI.Overlay.new("菜单", 128.0)
	add_child(ov)
	ov.add_button("继续", func(): ov.close(), 28.0)
	ov.add_button("设置", func(): UI.open_settings(ov))
	ov.add_button("保存并退出", func(): G.main.goto("title"))

func on_back() -> void:
	_menu()

func node_pos(n: Dictionary) -> Vector2:
	var top := 34.0
	var bottom := minf(h - 74.0, _bottom)
	var step := (bottom - top) / 7.0
	if n.type == "boss":
		return Vector2(G.FIELD_W / 2, top)
	return Vector2(G.FIELD_W / 2 + (n.c - 1) * 58.0 + n.jx, bottom - n.f * step)

func reachable() -> Array:
	var m: Array = G.run.map
	if G.run.pos == -1:
		var out := []
		for i in m.size():
			if m[i].f == 0:
				out.append(i)
		return out
	return m[G.run.pos].next

## 现在能选的格子里最高的那个（提示条要让开它）
func top_y() -> float:
	var y := INF
	for i in reachable():
		y = minf(y, node_pos(G.run.map[i]).y)
	return y

## 前面还能遇到的妖气（不重复）
func auras() -> Array:
	var out := []
	for n in G.run.map:
		var a: String = n.get("au", "")
		if a != "" and n.type == "elite" and n.f >= G.run.floor and not out.has(a):
			out.append(a)
	return out

## 前面还能遇到的小插曲（不重复）
func raids() -> Array:
	var out := []
	for n in G.run.map:
		var a: String = n.get("rd", "")
		if a != "" and n.type == "battle" and n.f >= G.run.floor and not out.has(a):
			out.append(a)
	return out

func _process(dt: float) -> void:
	t += dt
	queue_redraw()

func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and ev.keycode == KEY_ESCAPE:
		_menu()
		return
	if ev is InputEventScreenTouch and ev.pressed:
		if Rect2(G.FIELD_W - 26, 0, 26, 24).has_point(ev.position):
			_menu()
			return
		if gap_open() and ev.position.distance_to(GAP_POS) < 20.0:
			Au.sfx("phase")
			G.main.goto("event", {"id": "gap", "free": true})
			return
		if _quest_open() and ev.position.distance_to(QUEST_POS + Vector2(0, 5)) < 20.0:
			Au.sfx("click")
			Quest.open(self, _arrive)
			return
		if not Allies.cur().is_empty() and ev.position.distance_to(ALLY_POS + Vector2(0, 5)) < 18.0:
			Au.sfx("click")
			var ad: Dictionary = Allies.LIST[Allies.cur().id]
			var av := UI.Overlay.new("同行：" + ad.name, 92.0 + UI.text_h("%s：%s" % [ad.skill, ad.desc], G.FIELD_W - 24.0))
			add_child(av)
			av.add_label("%s：%s" % [ad.skill, ad.desc])
			av.add_label("还会陪你打 %d 场" % int(Allies.cur().n), Color(0.75, 0.72, 0.95))
			av.add_button("知道了", func(): av.close())
			return
		if G.run.has("gift") and ev.position.distance_to(gift_pos() + Vector2(0, 5)) < 16.0:
			Au.sfx("click")
			var gtx := Mids.gift_text()
			var go := UI.Overlay.new("谢礼", 74.0 + UI.text_h(gtx, G.FIELD_W - 24.0))
			add_child(go)
			go.add_label(gtx)
			go.add_button("知道了", func(): go.close())
			return
		for i in reachable():
			if node_pos(G.run.map[i]).distance_to(ev.position) < 17.0:
				Au.sfx("select")
				G.main.enter_node(i)
				return

## 谢礼画在同行的人左边；没有同行的人就画在她的位置上
func gift_pos() -> Vector2:
	return ALLY_POS + Vector2(-32.0 if not Allies.cur().is_empty() else 0.0, -9.0)

func _draw() -> void:
	draw_rect(Rect2(G.FIELD_W - 19, 3, 16, 14), Color(0, 0, 0, 0.35))
	for i in 3:
		draw_rect(Rect2(G.FIELD_W - 16, 6 + i * 3, 10, 2), Color(1, 1, 1, 0.85))
	if gap_open():
		var et := G.tex("eye_big")
		var k := 1.0 + 0.08 * sin(t * 4.0)
		draw_circle(GAP_POS, 18.0 * k, Color(0.5, 0.2, 0.8, 0.25))
		draw_texture_rect(et, Rect2(GAP_POS - et.get_size() * k / 2.0, et.get_size() * k), false)
		draw_string(G.font, GAP_POS + Vector2(-12, 24), "隙间", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.85, 0.6, 1.0))
	if _quest_open():   # 委托：还没接的时候轻轻晃动
		var q: Dictionary = G.run.get("quest", {})
		var qt := G.tex("n_quest")
		var qp := QUEST_POS + (Vector2(0, sin(t * 4.0) * 1.5) if q.is_empty() else Vector2.ZERO)
		if q.is_empty():
			draw_circle(qp, 13.0 + sin(t * 4.0), Color(1.0, 0.8, 0.4, 0.18))
		draw_texture(qt, (qp - qt.get_size() / 2.0).round())
		var qs := "委托" if q.is_empty() else Quest.progress()
		var qw := G.font10.get_string_size(qs, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		draw_string(G.font10, (QUEST_POS + Vector2(-qw / 2.0, 19)).round(), qs, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.6, 0.6, 0.7) if q.get("st", "") == "fail" else Quest.COL)
	var al := Allies.cur()
	if not al.is_empty():   # 同行的人，和还剩几场
		var at := G.tex(Allies.LIST[al.id].tex)
		var az := at.get_size() * 0.8
		draw_texture_rect(at, Rect2(ALLY_POS + Vector2(0, sin(t * 3.0)) - az / 2.0, az), false)
		var as2 := "%d 场" % int(al.n)
		var aw := G.font10.get_string_size(as2, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		draw_string(G.font10, (ALLY_POS + Vector2(-aw / 2.0, 23)).round(), as2, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Allies.LIST[al.id].col)
	var gf: Dictionary = G.run.get("gift", {})
	if not gf.is_empty():   # 路人的谢礼，和还剩几场
		var gp := gift_pos()
		var gt := G.tex(Db.BOSSES[gf.id].tex)
		var gz := gt.get_size() * 0.5
		draw_texture_rect(gt, Rect2(gp - gz / 2.0, gz), false)
		var gs := "谢礼%d" % int(gf.n)
		var gw := G.font10.get_string_size(gs, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		draw_string(G.font10, (gp + Vector2(-gw / 2.0, 19)).round(), gs, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(1.0, 0.85, 0.55))
	var m: Array = G.run.map
	var reach := reachable()
	for i in m.size():
		var n: Dictionary = m[i]
		for j in n.next:
			var on_path: bool = i == G.run.pos and reach.has(j)
			draw_line(node_pos(n), node_pos(m[j]), Color(1, 1, 1, 0.75) if on_path else Color(0.5, 0.5, 0.7, 0.3), 1.0)
	for i in m.size():
		var n2: Dictionary = m[i]
		var p := node_pos(n2).round()
		var c: Color = COLOR[n2.type]
		var r := 10.0 if n2.type != "boss" else 12.0
		var is_reach := reach.has(i)
		var passed: bool = n2.f < G.run.floor and i != G.run.pos
		if i == G.run.pos:
			draw_circle(p, r + 3, Color(1, 1, 1, 0.9))
		elif is_reach:
			draw_arc(p, r + 3 + sin(t * 5.0), 0, TAU, 24, Color(1, 1, 1, 0.9), 1.0)
		draw_circle(p, r, c.darkened(0.8) if passed else (c.darkened(0.4) if (is_reach or i == G.run.pos) else c.darkened(0.55)))
		draw_arc(p, r, 0, TAU, 24, c if not passed else c.darkened(0.5), 1.0)
		var it := G.tex("n_" + n2.type)
		draw_texture(it, (p - it.get_size() / 2.0).round(), Color.WHITE if not passed else Color(0.55, 0.55, 0.6))
		if n2.get("au", "") != "" and n2.type == "elite" and not passed and i != G.run.pos:   # 妖气
			var ac: Color = Aura.LIST[n2.au].col
			for q in 3:
				var qa := t * 1.6 + q * TAU / 3.0
				draw_circle(p + Vector2.from_angle(qa) * (r + 2.0), 2.0, Color(ac, 0.9))
			_under(p, r, "妖气·" + Aura.LIST[n2.au].name, ac)
		if n2.get("rd", "") != "" and n2.type == "battle" and not passed and i != G.run.pos:
			_under(p, r, Raid.LIST[n2.rd].name, Raid.LIST[n2.rd].col)
		if n2.get("wx", "") != "" and n2.type == "battle" and not passed:   # 天气名写在节点下面
			_under(p, r, Db.WEATHER[n2.wx][0], Color(1.0, 0.45, 0.45) if n2.wx == "hisouten" else Color(0.65, 0.92, 1.0))

## 节点下面的小字
func _under(p: Vector2, r: float, s: String, col: Color) -> void:
	var w := G.font10.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
	var at := (p + Vector2(-w / 2.0, r + 9.0)).round()
	draw_rect(Rect2(at + Vector2(-2, -9), Vector2(w + 4, 11)), Color(0.05, 0.04, 0.12, 0.75))
	draw_string(G.font10, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, col)

func bot_step() -> void:
	Quest.check()
	if G.run.get("quest", {}).get("st", "") == "done":
		_bot_note("委托%s:ok" % G.run.quest.id)
		Quest.claim()
	elif G.run.get("quest", {}).is_empty() and not G.run.quest_offer.is_empty():
		var qid: String = G.run.quest_offer[0]
		Quest.accept(qid)
		_bot_note("委托%s" % qid)
	var pw = G.pending_branch()
	while pw != null:
		pw["br"] = G.rng.randi_range(0, 1)
		pw = G.pending_branch()
	if gap_open():
		G.main.goto("event", {"id": "gap", "free": true})
		return
	var r := reachable()
	var pick: int = r[G.rng.randi_range(0, r.size() - 1)]
	for i in r:
		if G.run.map[i].type == "elite":
			pick = i
	_bot_note("F%d:%s" % [G.run.map[pick].f + 1, G.run.map[pick].type])
	G.main.enter_node(pick)

func _bot_note(s: String) -> void:
	for c in G.main.get_children():
		if c.has_method("note"):
			c.note(s)
