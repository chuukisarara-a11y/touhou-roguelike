extends Node2D
## 神社：回 2 心或强化一张符札（二选一，每座神社一次）；另外可以遗忘秘符。做完再手动离开。

func _key() -> int:
	return G.run.chapter * 100 + G.run.pos

func _used() -> bool:
	return G.run.get("rest_used", -1) == _key()

func _ready() -> void:
	G.tip.call_deferred("rest")
	UI.backdrop(self)
	UI.status(self)
	UI.picture(self, "ev_rest", 22)
	UI.label(self, "博丽神社的分社", 90, 12, Color(1, 0.7, 0.8))
	UI.label(self, "已经休整过了。还可以整理秘符。" if _used() else "鸟居下很安静，可以稍作休整。", 108, 12, Color(0.9, 0.9, 1.0), 10)
	var heal := (1 if G.asc() >= 6 else 2) + (1 if G.has("k_potato") else 0)
	var b := UI.button(self, "休息（回复 %d 心）" % heal, 134, func():
		G.heal(heal)
		if G.has("k_potato"):   # 烤红薯：补一次重生
			G.run["rebirth"] = maxi(G.run.get("rebirth", 0), mini(2, G.run.get("rebirth", 0) + 1))
		G.run["rest_used"] = _key()
		Au.sfx("heal")
		G.main.goto("rest"), 30.0)
	var need_reb: bool = G.has("k_potato") and G.run.get("rebirth", 0) < 2
	if G.rule("d_norest"):
		UI.set_text(b, "休息（每日异变：神社关门）")
	UI.set_disabled(b, G.rule("d_norest") or _used() or (G.run.hearts >= G.run.max_hearts and not need_reb))
	var b2 := UI.button(self, "祈愿（强化一张符札）", 168, _pick_upgrade, 30.0)
	UI.set_disabled(b2, _used() or G.upgradable().is_empty())
	var b3 := UI.button(self, "遗忘一张秘符（不占用休息）", 202, _pick_forget, 24.0)
	UI.set_disabled(b3, G.run.skills.is_empty())
	var price := _omikuji_price()
	var b4 := UI.button(self, "投赛钱求签（%d 钱）" % price, 230, _omikuji, 24.0)
	UI.set_disabled(b4, G.run.money < price)
	UI.button(self, "离开", 258, func(): G.main.node_done(), 24.0)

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
		if G.run.hearts < G.run.max_hearts and not G.rule("d_norest"):
			G.heal(2)
		elif not G.upgradable().is_empty():
			G.upgradable()[0].lv += 1
	while G.run.money >= _omikuji_price() and G.run.money >= 100:
		draw_lot()
	G.main.node_done()
