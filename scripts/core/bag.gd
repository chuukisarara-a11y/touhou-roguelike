class_name Bag
## 行囊：攻符、秘符、宝具的一览；点卡片看大图和完整说明。地图和暂停菜单都能打开。

static func summary() -> String:
	return "行囊　攻符%d·秘符%d·宝具%d" % [G.run.weapons.size(), G.run.skills.size(), G.run.relics.size()]   # 宝具到两位数也要放得下一行

static func open(parent: Node) -> void:
	var h := G.field_h()
	var ov := UI.Overlay.new("行囊", h - 16.0)
	parent.add_child(ov)
	var sc := UI.Scroll.new(Vector2(0, 28), Vector2(G.FIELD_W, h - 16.0 - 28 - 32))
	ov.panel.add_child(sc)
	var y := 0.0
	var run: Dictionary = G.run
	y = _section(sc, ov, "攻符　%d / %d" % [run.weapons.size(), run.max_weapons], run.weapons.map(func(w): return ["weapon", w.id]), y)
	y = _section(sc, ov, "秘符　%d / %d" % [run.skills.size(), run.max_skills], run.skills.map(func(s): return ["skill", s]), y)
	if not ACard.held().is_empty():
		y = _section(sc, ov, "能力卡　%d / %d（用一次就没）" % [ACard.held().size(), ACard.cap()], ACard.held().map(func(c): return ["acard", c]), y)
	if G.borrowed() != "":
		var bw: Array = Borrow.LIST[G.borrowed()]
		var bt := UI.label(sc.content, "借来的符卡", y, 12, Color(1, 0.85, 0.55), 10)
		bt.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var bs := "%s：%s" % bw
		var bl := UI.label(sc.content, bs, y + 16, 12, Color(0.8, 0.85, 1.0), 10)
		bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		y += 16.0 + UI.text_h(bs, G.FIELD_W - 20.0, 12) + 6.0
	var en: Array = G.run.get("engr", []).map(func(k): return "「%s」%s" % [Engrave.LIST[k][0], Engrave.LIST[k][1]])
	if not en.is_empty():
		var e1 := UI.label(sc.content, "符卡上的刻印", y, 12, Color(1, 0.85, 0.55), 10)
		e1.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var e2 := UI.label(sc.content, "\n".join(en), y + 16, 12, Color(0.8, 0.85, 1.0), 10)
		e2.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		y += 16.0 + UI.text_h("\n".join(en), G.FIELD_W - 20.0, 12) + 6.0
	var gt := Mids.gift_text()
	if gt != "":
		var g1 := UI.label(sc.content, "路人的谢礼", y, 12, Color(1, 0.85, 0.55), 10)
		g1.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var g2 := UI.label(sc.content, gt, y + 16, 12, Color(0.8, 0.85, 1.0), 10)
		g2.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		y += 16.0 + UI.text_h(gt, G.FIELD_W - 20.0, 12) + 6.0
	var rs := []   # 系列共鸣
	for f in Db.FAMS:
		var n := G.fam_n(f)
		if n < 2 or not G.has_fam(f):
			continue
		var lv := G.reso(f)
		var next: String = "" if lv == 2 else "%d 张 +%d%%" % [G.RESO_NEED[lv], int(G.RESO_DMG[lv + 1] * 100)]
		rs.append("%s系 %d 张 %s" % [Db.FAMS[f], n, "满 " + next if lv == 0 else "+%d%%%s" % [int(G.RESO_DMG[lv] * 100), "" if next == "" else "（%s）" % next]])
	if not rs.is_empty():
		var t := UI.label(sc.content, "共鸣（同系列攻符的伤害）", y, 12, Color(1, 0.85, 0.55), 10)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var rl := UI.label(sc.content, "\n".join(rs), y + 16, 12, Color(0.8, 0.85, 1.0), 10)
		rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		y += 16.0 + UI.text_h("\n".join(rs), G.FIELD_W - 20.0, 12) + 6.0
	var ps := G.pairs_on().map(func(p): return "「%s」%s" % [Db.PAIRS[p].name, Db.PAIRS[p].desc])
	if not ps.is_empty():
		var pt := UI.label(sc.content, "搭配（两种攻符一起带的效果）", y, 12, Color(1, 0.85, 0.55), 10)
		pt.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var pl := UI.label(sc.content, "\n".join(ps), y + 16, 12, Color(0.8, 0.85, 1.0), 10)
		pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		y += 16.0 + UI.text_h("\n".join(ps), G.FIELD_W - 20.0, 12) + 6.0
	y = _section(sc, ov, "宝具　%d" % run.relics.size(), run.relics.map(func(r): return ["relic", r]), y)
	var tw := Twins.on().map(func(k): return "「%s」%s" % [Twins.LIST[k][0], Twins.desc(k)])
	if not tw.is_empty():
		var tt := UI.label(sc.content, "成对的宝具", y, 12, Color(1, 0.85, 0.55), 10)
		tt.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var tl := UI.label(sc.content, "\n".join(tw), y + 16, 12, Color(0.8, 0.85, 1.0), 10)
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		y += 16.0 + UI.text_h("\n".join(tw), G.FIELD_W - 20.0, 12) + 6.0
	var ex := []
	if run.has("daily"):
		for r in run.daily.rules:
			ex.append(("规则·" if G.is_custom() else "每日异变·") + "%s：%s" % Db.rule_def(r))
	for r in run.get("night_rules", []):
		ex.append("长夜·%s：%s" % Db.rule_def(r))
	if run.power > 0:
		ex.append("灵力结晶 ×%d（伤害 +%d%%）" % [run.power, run.power * 10])
	if run.dolls > 0:
		ex.append("替身人偶 ×%d" % run.dolls)
	if run.shield > 0:
		ex.append("护身结界 ×%d" % run.shield)
	if not ex.is_empty():
		var l := UI.label(sc.content, "\n".join(ex), y + 2, 12, Color(0.8, 0.85, 1.0), 10)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		y += l.size.y + 8
	sc.content_h = y
	ov.add_close()
	UI.button(ov.panel, "关闭", h - 16.0 - 30, func(): ov.close(), 26.0)

static func _section(sc: UI.Scroll, ov: UI.Overlay, title: String, items: Array, y: float) -> float:
	var l := UI.label(sc.content, title, y, 12, Color(1, 0.85, 0.55), 10)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	y += 16
	if items.is_empty():
		var e := UI.label(sc.content, "（还没有）", y, 12, Color(0.55, 0.55, 0.7), 10)
		e.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		return y + 20
	for i in items.size():
		var kind: String = items[i][0]
		var id: String = items[i][1]
		var cx := 6 + (i % 4) * 47
		var cy := y + (i / 4) * 86
		var c := UI.Card.new(kind, id, Vector2(36, 48))
		c.position = Vector2(cx + 4, cy)
		sc.content.add_child(c)
		var nl := UI.label(sc.content, item_name(kind, id), cy + 50, 12, Color(0.92, 0.9, 1.0), cx - 1, 46)
		UI.fit(nl, 14.0)
		sc.add_tap(Rect2(cx, cy, 46, 78), func(): detail(ov, kind, id))
	return y + ceilf(items.size() / 4.0) * 86 + 2

static func item_name(kind: String, id: String) -> String:
	if kind == "weapon":
		return Db.WEAPONS[id].name
	if kind == "acard":
		return ACard.LIST[id].name
	return (Db.SKILLS[id] if kind == "skill" else Db.RELICS[id]).name

## 这件战利品是哪位 Boss 的
static func loot_from(id: String) -> String:
	return Db.BOSSES[Db.LOOT.find_key(id)].name

## 详情：大卡面 + 完整说明
static func detail(parent: Node, kind: String, id: String) -> void:
	var lines := []
	var head := ""
	if kind == "weapon":
		var d: Dictionary = Db.WEAPONS[id]
		var w = G.weapon(id)
		var lv: int = w.lv if w != null else 0
		head = "攻符 · %s系 · %s" % [Db.FAMS.get(d.get("fam", ""), "其他"), d.tag]
		for i in 2:
			lines.append("%s Lv%d　%s" % ["◆" if i < lv else "◇", i + 1, d.desc[i]])
		if d.has("br"):   # Lv3：二选一的分支
			var bsel: int = w.get("br", -1) if (w != null and lv >= 3) else -1
			for k in 2:
				lines.append("%s Lv3·%s　%s" % ["◆" if bsel == k else "◇", d.br[k][0], d.br[k][1]])
		else:
			lines.append("%s Lv3　%s" % ["◆" if lv >= 3 else "◇", d.desc[2]])
		if d.has("chars"):
			lines.append("（只有%s遇得到）" % Db.CHARS[d.chars[0]].short)
		if w != null:
			for m in w.get("mods", []):
				lines.append("改造〔%s〕%s" % [Db.MODS[m].name, Db.MODS[m].desc])
			if w.get("awake", false):
				lines.append("已觉醒：伤害 +60%")
	elif kind == "acard":
		var ad: Dictionary = ACard.LIST[id]
		head = "能力卡 · %s · 印着%s" % [Db.RAR[ad.rar], ad.who]
		lines.append(ad.desc)
		lines.append("（用一次就没。不算放符卡，收取不会断）")
	else:
		var d2: Dictionary = Db.SKILLS[id] if kind == "skill" else Db.RELICS[id]
		head = "%s · %s%s" % ["秘符" if kind == "skill" else "宝具", Db.RAR[d2.rar], ("　" + d2.arch + ("系" if d2.has("fam") else "流")) if d2.has("arch") else ""]
		lines.append(d2.desc)
		if d2.has("chars"):
			lines.append("（只有%s遇得到）" % Db.CHARS[d2.chars[0]].short)
		if d2.rar == 3:
			lines.append("（%s 留下的东西）" % loot_from(id))
		if kind == "relic" and Twins.of(id) != "":
			var tk := Twins.of(id)
			lines.append("%s 和「%s」成对「%s」：%s" % ["◆" if Twins.active(tk) else "◇", Db.RELICS[Twins.mate(id)].name, Twins.LIST[tk][0], Twins.desc(tk)])
	var text := "\n".join(lines)
	var th := UI.text_h(text, G.FIELD_W - 24.0)
	var small: bool = 182.0 + th > G.field_h()   # 说明太长时缩小卡面，免得超出屏幕
	var ch := 44.0 if small else 88.0
	var ov := UI.Overlay.new("", ch + 54.0 + th + 40.0)
	parent.add_child(ov)
	var c := UI.Card.new(kind, id, Vector2(ch * 0.75, ch))
	c.position = Vector2((G.FIELD_W - ch * 0.75) / 2.0, 8)
	ov.panel.add_child(c)
	ov.y = ch + 12.0
	UI.label(ov.panel, item_name(kind, id), ov.y, 12, Color(1, 0.85, 0.55))
	ov.y += 16
	UI.label(ov.panel, head, ov.y, 12, Color(0.7, 0.75, 0.95))
	ov.y += 18
	var l := ov.add_label(text)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	ov.add_close()
	ov.add_button("关闭", func(): ov.close(), 26.0)
