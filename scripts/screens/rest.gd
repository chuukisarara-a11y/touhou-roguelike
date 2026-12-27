extends Node2D
## 神社：回 2 心、强化一张符札、拜托今晚的主人（三选一，每座神社一次）；另外可以遗忘秘符、求签。做完再手动离开。

func _key() -> int:
	return Host.key()

func _used() -> bool:
	return G.run.get("rest_used", -1) == _key()

func _ready() -> void:
	G.tip.call_deferred("rest")
	UI.backdrop(self)
	UI.status(self)
	UI.picture(self, "ev_restbg", 22)
	var who := Host.who()
	var hd: Dictionary = Host.LIST[who]
	var pt := UI.picture(self, hd.tex, 0)   # 主人站在鸟居下，自机在左边
	pt.position = Vector2(roundf(100.0 - pt.texture.get_width() / 2.0), 83.0 - pt.texture.get_height())
	var me := UI.picture(self, Outfit.tex("c_", G.run.char), 0)
	me.position = Vector2(roundf(68.0 - me.texture.get_width() / 2.0), 84.0 - me.texture.get_height())
	UI.label(self, hd.place, 90, 12, Color(1, 0.7, 0.8))
	var say := "%s：「%s」" % [nick(who), Host.hello(who)]
	if _used():
		say = "已经休整过了。还可以整理秘符、求签。"
	var l := UI.label(self, say, 106, 12, Color(0.92, 0.92, 1.0), 8)
	var y := 106.0 + l.size.y + 6.0
	var heal := (1 if G.asc() >= 4 else 2) + (1 if G.has("k_potato") else 0)
	var b := UI.button(self, "休息（回复 %d 心）" % heal, y, func():
		G.heal(heal)
		if G.has("k_potato"):   # 烤红薯：补一次重生
			G.run["rebirth"] = maxi(G.run.get("rebirth", 0), mini(2, G.run.get("rebirth", 0) + 1))
		G.run["rest_used"] = _key()
		Au.sfx("heal")
		G.main.goto("rest"), 28.0)
	var need_reb: bool = G.has("k_potato") and G.run.get("rebirth", 0) < 2
	if G.rule("d_norest") or G.rule("r_noheal"):
		UI.set_text(b, "休息（%s）" % ("整局不能回心" if G.rule("r_noheal") else "今晚神社关门"))
	UI.set_disabled(b, G.rule("d_norest") or G.rule("r_noheal") or _used() or (G.run.hearts >= G.run.max_hearts and not need_reb))
	y += b.size.y + 4.0
	var b2 := UI.button(self, "祈愿（强化一张符札）", y, _pick_upgrade, 28.0)
	UI.set_disabled(b2, _used() or G.upgradable().is_empty())
	y += b2.size.y + 4.0
	var no := Host.why_not(who)
	var note: String = no if no != "" else "%d 钱" % hd.cost if hd.cost > 0 else ""
	var b5 := UI.button(self, "%s%s\n%s" % [hd.do, "（%s）" % note if note != "" else "", hd.desc], y, func(): _ask(who), 28.0)
	UI.set_disabled(b5, _used() or no != "")
	if G.off("host"):
		b5.queue_free()
		y += 2.0
	else:
		y += b5.size.y + 6.0
	var b3 := UI.button(self, "遗忘秘符", y, _pick_forget, 24.0, false, {}, 8.0, 88.0)
	UI.set_disabled(b3, G.run.skills.is_empty())
	var price := _omikuji_price()
	var b4 := UI.button(self, "求签 %d 钱" % price, y, _omikuji, 24.0, false, {}, 104.0, 88.0)
	UI.set_disabled(b4, G.run.money < price)
	UI.button(self, "离开", y + 27.0, func(): G.main.node_done(), 24.0)

## 她的称呼：名字太长就只写名
static func nick(id: String) -> String:
	return {"aunn": "阿吽", "hina": "雏", "sanae": "早苗", "kanako": "神奈子", "suwako": "诹访子", "minoriko": "穰子", "shizuha": "静叶", "shou": "星", "byakuren": "圣白莲", "keiki": "袿姬", "okina": "隐岐奈", "narumi": "成美"}[id]

func _ask(who: String) -> void:
	if _used():
		return
	var lines := Host.ask(who)
	G.run["rest_used"] = _key()
	G.save_run("rest", {})   # 已经拿到手了，退出重进也不能再来
	Au.sfx("power")
	var txt := "\n".join(lines)
	var bye := "%s：「%s」" % [nick(who), Host.LIST[who].bye]
	var ov := UI.Overlay.new(Host.LIST[who].do, 76.0 + UI.text_h(txt, G.FIELD_W - 24.0) + UI.text_h(bye, G.FIELD_W - 24.0))
	add_child(ov)
	ov.add_label(txt, Color(1, 0.9, 0.55))
	ov.add_label(bye)
	ov.add_button("谢谢", func():
		ov.close()
		G.main.goto("rest"), 24.0)

## 求签：每座神社从 50 钱起，每求一次翻倍；全是好签，不占用休息
func _omikuji_price() -> int:
	var om: Array = G.run.get("omikuji", [-1, 0])
	return 50 * int(pow(2, om[1])) if int(om[0]) == _key() else 50

func draw_lot() -> Array:   # [签, 签文, 效果, 图标]
	var om: Array = G.run.get("omikuji", [-1, 0])
	G.run.money -= _omikuji_price()
	G.run["omikuji"] = [_key(), (int(om[1]) if int(om[0]) == _key() else 0) + 1]
	var r := G.rng.randf()
	if r < 0.15:
		var rid := G.roll_relic()
		if rid != "":
			G.add_relic(rid)
			return ["大吉", "失物会回来，等的人也会来。", "获得宝具「%s」：%s" % [Db.RELICS[rid].name, Db.RELICS[rid].desc], ["relic", rid]]
	if r < 0.5:
		G.run.shield += 2
		return ["中吉", "远行无碍，夜路有灯。", "护身结界：抵挡接下来 2 次被弹", ["util", "盾"]]
	if r < 0.75 and G.run.hearts < G.run.max_hearts:
		G.heal(1)
		return ["小吉", "喝口热茶，歇一歇再走。", "回复 1 心", ["util", "心"]]
	if G.run.bomb < G.bomb_max():
		G.fill_bomb()
		return ["吉", "该出手时，不要犹豫。", "符卡槽充满", ["util", "符"]]
	G.run.shield += 1
	return ["末吉", "小心脚下，也小心头顶。", "护身结界：抵挡接下来 1 次被弹", ["util", "盾"]]

func _omikuji() -> void:
	if G.run.money < _omikuji_price():
		return
	var lot := draw_lot()
	G.save_run("rest", {})   # 签已经抽了，中途退出也不能重抽
	Au.sfx("coin")
	var ov := UI.Overlay.new("", 100.0 + 24.0 + UI.text_h(lot[2], G.FIELD_W - 24.0) + 72.0)
	add_child(ov)
	var c := UI.Card.new(lot[3][0], lot[3][1], Vector2(66, 88))
	c.position = Vector2((G.FIELD_W - 66) / 2.0, 8)
	ov.panel.add_child(c)
	ov.y = 100
	UI.label(ov.panel, "御神签 · " + lot[0], ov.y, 12, Color(1, 0.8, 0.5))
	ov.y += 18
	ov.add_label("「%s」" % lot[1], Color(1, 0.75, 0.85))
	ov.add_label(lot[2])
	ov.add_button("收下", func():
		ov.close()
		G.main.goto("rest"), 24.0)

func _pick_upgrade() -> void:
	var ups := G.upgradable()
	var ov := UI.Overlay.new("强化哪一张？", 40.0 + ups.size() * 40.0 + 30.0)
	add_child(ov)
	for w in ups:
		var c := {"kind": "up", "id": w.id}
		ov.add_button(G.card_text(c), func():
			G.apply_card(c)
			G.run["rest_used"] = _key()
			Au.sfx("select")
			ov.close()
			G.main.goto("rest"), 34.0)
	ov.add_button("算了", func(): ov.close())

func _pick_forget() -> void:
	var ov := UI.Overlay.new("遗忘哪一张秘符？", 44.0 + G.run.skills.size() * 28.0 + 30.0)
	add_child(ov)
	for sid in G.run.skills:
		var id: String = sid
		ov.add_button("%s　%s" % [Db.SKILLS[id].name, Db.SKILLS[id].desc], func():
			G.remove_skill(id)
			G.ach("forget")
			ov.close()
			G.main.goto("rest"))
	ov.add_button("算了", func(): ov.close())

func bot_step() -> void:
	if not _used():
		var who := Host.who()
		if G.run.hearts >= G.run.max_hearts - 1 and G.rng.randf() < 0.4 and not G.off("host") and Host.why_not(who) == "":
			Host.ask(who)
		elif G.run.hearts < G.run.max_hearts and not G.rule("d_norest") and not G.rule("r_noheal"):
			G.heal(2)
		elif not G.upgradable().is_empty():
			G.upgradable()[0].lv += 1
	while G.run.money >= _omikuji_price() and G.run.money >= 100:
		draw_lot()
	G.main.node_done()
