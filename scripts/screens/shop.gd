extends Node2D
## 商店：看店的多半是霖之助，也可能是别人（core/keeper.gd），各有各的规矩。四个分页（符札 / 宝具 / 道具 / 强化）。点商品看大图和说明，在详情里购买。
## 每批货有一次「秘符交换」：买一张新秘符，栏位满了就挑一张旧的换掉。右下角可以花钱换一批货。

const TABS := ["符札", "宝具", "道具", "强化"]
const SALE := 0.6      # 每批货有一件特价
var items := []   # {tab, card:[kind,id], name, desc, price, buy:Callable, repeat, sold, swap}
var tab := 0
var sc: UI.Scroll
var _tabs := []
var h := 356.0
var who := "rinnosuke" # 今晚谁看店
var restock := 0    # 这次进店已经换过几批货
var _rb: Button

func _ready() -> void:
	G.tip.call_deferred("shop")
	h = G.field_h()
	UI.backdrop(self)
	UI.status(self)
	who = Keeper.pick()
	var kd: Dictionary = Keeper.LIST[who]
	if who == "rinnosuke":
		G.see("rinnosuke")
	UI.label(self, kd.name, 17, 12, Color(1, 0.85, 0.5))
	var rs := Sprite2D.new()
	rs.texture = G.tex(kd.tex)
	rs.position = Vector2(18, 44)
	add_child(rs)
	var g := UI.label(self, "「%s」" % Keeper.greet(who), 32, 10, Color(0.85, 0.85, 0.98), 36, G.FIELD_W - 42)
	g.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var dy := 0.0
	if kd.rule != "":   # 今晚的规矩：单独一行
		dy = 13.0
		UI.label(self, kd.rule, 62, 10, Color(1, 0.88, 0.5))
	_stock()
	for i in TABS.size():
		var ti := i
		_tabs.append(UI.button(self, TABS[i], 65 + dy, func(): tab = ti; _show(), 22.0, false, {}, 6 + i * 47.5, 45))
	sc = UI.Scroll.new(Vector2(0, 91 + dy), Vector2(G.FIELD_W, h - 91 - dy - 34))
	add_child(sc)
	UI.button(self, "离开", h - 30, func(): G.main.node_done(), 24.0, false, {}, 6, 90)
	_rb = UI.button(self, "", h - 30, _restock, 24.0, false, {}, 104, 90)
	_show()

func _add(t: int, card: Array, name: String, desc: String, price: int, buy: Callable, repeat := false) -> Dictionary:
	for br in ["（", "〔"]:   # 名字后面的类型、稀有度挪到说明开头，名字就不会被截断
		var k := name.rfind(br)
		if k > 0:
			desc = "〔%s〕%s" % [name.substr(k + 1, name.length() - k - 2), desc]
			name = name.substr(0, k)
	var it := {"tab": t, "card": card, "name": name, "desc": desc, "price": price, "buy": buy, "repeat": repeat, "sold": false, "swap": ""}
	items.append(it)
	return it

func _disc() -> float:
	return (0.7 if G.has("member") else 1.0) * (0.9 if G.has("l_moriya") else 1.0) * (1.2 if G.asc() >= 3 else 1.0) * (1.6 if G.rule("d_shop") else 1.0) * (1.0 - Twins.total("shop"))

## 换货：符札和宝具两页全部换成新的，每换一次涨价 30
func _restock_price() -> int:
	return int((40 + 30 * restock) * _disc())

func _restock() -> void:
	if G.run.money < _restock_price():
		return
	G.run.money -= _restock_price()
	restock += 1
	items = items.filter(func(it): return it.tab >= 2)
	_stock_goods()
	Au.sfx("card")
	if tab >= 2:
		tab = 0
	_show()

func _stock() -> void:
	_stock_goods()
	_stock_util()

func _stock_goods() -> void:
	var disc := _disc()
	# 符札
	for c in G.roll_cards((5 if G.has("rod") else 3) - (1 if who == "nazrin" else 0)):
		if c.kind == "money":
			continue
		var txt: PackedStringArray = G.card_text(c).split("\n")
		var price := 80
		match c.kind:
			"new": price = 70
			"up": price = 60 if G.weapon(c.id).lv == 1 else 90
			"skill": price = [70, 110, 160][Db.SKILLS[c.id].rar]
		_add(0, ["skill" if c.kind == "skill" else "weapon", c.id], txt[0], txt[1], int(price * disc), func(): G.apply_card(c))
	var pool := Db.SKILLS.keys().filter(func(k): return not G.has(k) and G.skill_ok(k) and (not Db.SKILLS[k].has("fam") or G.has_fam(Db.SKILLS[k].fam)) and not items.any(func(it): return it.card[1] == k))   # 不卖别的角色的专属秘符，也不卖用不上的系列秘符
	if not pool.is_empty():
		var sid: String = pool[G._weighted(pool.map(func(k): return [6.0, 3.0, 1.2][Db.SKILLS[k].rar]))]
		var sd: Dictionary = Db.SKILLS[sid]
		var it := _add(0, ["skill", sid], "交换·%s〔%s〕" % [sd.name, Db.RAR[sd.rar]], sd.desc + "（栏位满了就换掉一张旧的）", int([70, 110, 160][sd.rar] * 0.8 * disc), func(): G.add_skill(sid))
		it.swap = sid
	# 宝具
	var picked := []
	for i in (4 if G.has("rod") else 3) + (2 if who == "nazrin" else -2 if who == "kosuzu" else 0):
		var rid := G.roll_relic(0, 2, picked)
		if rid == "":
			continue
		picked.append(rid)
		var rd: Dictionary = Db.RELICS[rid]
		_add(1, ["relic", rid], "%s〔%s〕" % [rd.name, Db.RAR[rd.rar]], rd.desc + ("" if Twins.hint(rid) == "" else "\n★ " + Twins.hint(rid)), int([80, 130, 180][rd.rar] * disc), func(): G.add_relic(rid))
	_reprice(0, 1)
	var cand := items.filter(func(it): return it.tab < 2)
	if not cand.is_empty():
		var sale: Dictionary = cand[G.rng.randi_range(0, cand.size() - 1)]
		sale.price = int(sale.price * SALE)
		sale["sale"] = true

func _stock_util() -> void:
	var disc := _disc()
	var run: Dictionary = G.run
	# 道具
	_add(2, ["util", "心"], "团子", "回复 1 心", int(30 * disc), func(): G.heal(1), true)
	var n: Dictionary = run.get("shop_n", {})   # 这一局买过几次：保命的东西越买越贵，免得后面攒的钱全换成一长串结界
	for x in [["偶", "替身人偶", "心归零时复活一次并回 2 心（可叠加，越买越贵）", 120, 60, func(): run.dolls += 1], ["盾", "护身结界", "抵挡接下来 2 次被弹（越买越贵）", 100, 40, func(): run.shield += 2]]:
		var it := _add(2, ["util", x[0]], x[1], x[2], int((x[3] + x[4] * n.get(x[0], 0)) * disc), x[5], true)
		it["step"] = x[4] * disc
	_add(2, ["util", "符"], "灵符补充", "符卡槽充满", int(60 * disc), func(): G.fill_bomb(), true)
	for i in (0 if G.off("acard") else 4 if who == "chimata" else 2):   # 能力卡：一次进两张
		var ac := ACard.roll(items.map(func(it): return it.card[1]))
		var ad: Dictionary = ACard.LIST[ac]
		_add(2, ["acard", ac], "%s〔能力卡〕" % ad.name, ad.desc + "（用一次就没）", int(ACard.PRICE[ad.rar] * disc * (0.5 if who == "chimata" else 1.0)), func(): ACard.gain(ac))
	# 强化
	for w in run.weapons:
		if w.lv >= 3 and not w.get("awake", false):
			_add(3, ["weapon", w.id], "觉醒·" + Db.WEAPONS[w.id].name, "这张攻符的伤害 +60%", int(240 * disc), func(): w["awake"] = true)
	_add(3, ["util", "晶"], "灵力结晶", "伤害永久 +10%（每买一次涨价 50）", int((150 + 50 * run.power) * disc), func(): run.power += 1)
	if run.max_skills < 8:
		_add(3, ["util", "秘"], "秘符栏位 +1", "可以多带一张秘符（最多 8 张）", int(160 * disc), func(): run.max_skills += 1)
	if run.max_weapons + (1 if G.has("m_power") else 0) < 5:
		_add(3, ["util", "攻"], "第五个攻符栏位", "可以多带一张攻符", int(300 * disc), func(): run.max_weapons += 1)
	_reprice(2, 3)
	if who == "mamizou":   # 当铺：价钱写成负的，买下来就是拿到钱
		for id in Keeper.pawnable():
			var rid: String = id
			_add(2, ["relic", rid], "当掉·" + Db.RELICS[rid].name, Db.RELICS[rid].desc, -Keeper.PAWN[Db.RELICS[rid].rar], func(): run.relics.erase(rid))

## 按看店的人改价钱
func _reprice(lo: int, hi: int) -> void:
	for it in items:
		if it.tab < lo or it.tab > hi:
			continue
		var k: float = Keeper.LIST[who].mul[it.tab]
		if who == "tewi":
			k = G.rng.randf_range(0.55, 1.35)
		elif who == "kosuzu" and it.card[0] == "skill":
			k = 0.7
		it.price = int(it.price * k)
		if it.has("step"):
			it.step *= k

func _why_not(it: Dictionary) -> String:
	if it.sold:
		return "已售出"
	if G.run.money < it.price:
		return "钱不够"
	if it.name == "替身人偶" and G.run.get("night", 1) > 1 and G.run.dolls >= G.NIGHT_DOLL:
		return "夜里只带得住 1 个"
	if it.card[0] == "acard" and ACard.held().size() >= ACard.cap():
		return "卡带满了"
	if it.name == "团子" and G.run.hearts >= G.run.max_hearts:
		return "心是满的"
	if it.name == "灵符补充" and G.run.bomb >= G.bomb_max():
		return "符卡槽是满的"
	if it.card[0] == "skill" and it.swap == "" and G.run.skills.size() >= G.run.max_skills:
		return "秘符栏已满"
	return ""

func _show() -> void:
	for i in _tabs.size():
		UI.set_text(_tabs[i], TABS[i])
		_tabs[i].self_modulate = Color(1.5, 1.3, 1.0) if i == tab else Color.WHITE
	UI.set_text(_rb, "换货 %d钱" % _restock_price())
	UI.set_disabled(_rb, G.run.money < _restock_price())
	for c in sc.content.get_children():
		c.queue_free()
	sc.taps.clear()
	sc.content.position.y = 0
	var y := 0.0
	for it in items:
		if it.tab != tab:
			continue
		var item: Dictionary = it
		var dh := UI.text_h(it.desc, G.FIELD_W - 52.0, 10)
		var rh := maxf(42.0, 20.0 + dh + 4.0)
		var bg := ColorRect.new()
		bg.color = Color(0.16, 0.12, 0.30, 0.95)
		bg.position = Vector2(6, y)
		bg.size = Vector2(G.FIELD_W - 12, rh)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sc.content.add_child(bg)
		var card := UI.Card.new(it.card[0], it.card[1], Vector2(27, 36))
		card.position = Vector2(9, y + 3)
		sc.content.add_child(card)
		var nl := UI.label(sc.content, it.name, y + 3, 12, Color(0.97, 0.95, 1.0), 40, G.FIELD_W - 40 - 46)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		nl.autowrap_mode = TextServer.AUTOWRAP_OFF
		nl.clip_text = true
		if G.font.get_string_size(it.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x > nl.size.x:
			nl.add_theme_font_override("font", G.font10)
			nl.add_theme_font_size_override("font_size", 10)
		var why := _why_not(it)
		var pl := UI.label(sc.content, "已售出" if it.sold else "+%d钱" % -it.price if it.price < 0 else "%d钱" % it.price, y + 3, 12, Color(1, 0.88, 0.45) if why == "" else Color(0.6, 0.55, 0.6), G.FIELD_W - 50, 42)
		pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		var dl := UI.label(sc.content, it.desc, y + 19, 10, Color(0.78, 0.78, 0.92), 40, G.FIELD_W - 52)
		dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		if it.get("sale", false) and not it.sold:
			pl.modulate = Color(1.0, 0.75, 0.75)
			var tag := UI.label(sc.content, "特价", y + rh - 14.0, 10, Color(1.0, 0.55, 0.5), 8, 30)
			tag.z_index = 1
		if it.sold:
			for n in [card, nl, dl]:
				n.modulate.a = 0.4
		sc.add_tap(Rect2(6, y, G.FIELD_W - 12, rh), func(): _detail(item))
		y += rh + 4
	if y == 0.0:
		UI.label(sc.content, "（这一页没有货了）", 12, 12, Color(0.6, 0.6, 0.75))
	sc.content_h = y

func _detail(it: Dictionary) -> void:
	var th := UI.text_h(it.desc, G.FIELD_W - 24.0)
	var ov := UI.Overlay.new("", 100.0 + 40.0 + th + 66.0)
	add_child(ov)
	var c := UI.Card.new(it.card[0], it.card[1], Vector2(66, 88))
	c.position = Vector2((G.FIELD_W - 66) / 2.0, 8)
	ov.panel.add_child(c)
	ov.add_close()
	ov.y = 100
	var nl := UI.label(ov.panel, it.name, ov.y, 12, Color(1, 0.85, 0.55))
	UI.fit(nl, 14.0)
	ov.y += 18
	var l := ov.add_label(it.desc)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var why := _why_not(it)
	var b := ov.add_button(("当掉（得 %d 钱）" % -it.price if it.price < 0 else "购买（%d 钱，持有 %d）" % [it.price, G.run.money]) if why == "" else why, func():
		ov.close()
		_buy(it), 26.0)
	UI.set_disabled(b, why != "")
	ov.add_button("再看看", func(): ov.close(), 22.0)

func _buy(it: Dictionary) -> void:
	if _why_not(it) != "":
		return
	if it.swap != "" and G.run.skills.size() >= G.run.max_skills:
		_pick_swap(it)
		return
	_pay(it)

func _pay(it: Dictionary) -> void:
	G.run.money -= it.price
	Keeper.bought(who)
	if G.has("rainbow_band"):   # 彩虹发箍
		G.run["band_n"] = G.run.get("band_n", 0) + 1
	it.buy.call()
	Au.sfx("buy")
	if it.name == "灵力结晶":
		it.price += 50
	elif it.has("step"):
		it.price += int(it.step)
		var n: Dictionary = G.run.get_or_add("shop_n", {})
		n[it.card[1]] = n.get(it.card[1], 0) + 1
	elif not it.repeat:
		it.sold = true
	_show()

func _pick_swap(it: Dictionary) -> void:
	UI.pick_old(self, false, "用「%s」换掉哪一张？" % Db.SKILLS[it.swap].name, func(id: String):
		G.remove_skill(id)
		_pay(it))

func bot_step() -> void:
	for it in items:
		if _why_not(it) == "" and it.price >= 0:
			if it.swap != "" and G.run.skills.size() >= G.run.max_skills:
				G.remove_skill(G.run.skills[0])
			_pay(it)
			return
	if restock < 2 and G.run.money >= _restock_price() + 60:
		_restock()
		return
	G.main.node_done()
