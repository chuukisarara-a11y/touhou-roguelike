extends Node2D
## 战斗奖励：结算钱，精英给宝具，Boss 三选一宝具；之后符札三选一。

var info := {}
var _nodes := []
var _choices := []
var _rolls := 0        # 这次奖励已经重抽了几次

func setup(arg: Dictionary) -> void:
	info = arg

func _ready() -> void:
	G.tip.call_deferred("reward")
	UI.backdrop(self)
	UI.status(self)
	var y := 26.0
	UI.label(self, info.title if info.has("title") else "整理装备" if info.get("rush", false) else "战斗胜利" if not info.get("skipped", false) else "卯酉东海道：直接通过", y, 12, Color(1, 0.9, 0.6))
	y += 18
	var bonus := 0
	if info.no_hit and info.earned > 0:
		bonus = int(info.earned * 0.5)
		G.run.money += bonus
	if info.get("rush", false):   # 连战里多抽的几次
		_show_cards(y)
		return
	UI.label(self, "获得 %d 钱%s" % [info.earned, ("（无伤奖励 +%d）" % bonus) if bonus > 0 else ""], y, 12, Color(0.9, 0.9, 1.0))
	y += 18
	if info.has("unlock"):
		UI.label(self, "解锁新角色：" + info.unlock, y, 12, Color(1, 0.8, 0.4))
		y += 18
	if info.get("vamp", false):
		UI.label(self, "吸血：回复 1 心", y, 12, Color(1, 0.5, 0.6))
		y += 18
	if info.get("shard_miss", false):
		UI.label(self, "（毫发无伤地战胜强敌，才能得到这里的境界碎片）", y, 12, Color(0.7, 0.6, 0.85), 8)
		y += 28
	if info.no_hit and G.has("heart_coin") and not info.get("skipped", false):
		G.run.money += 15
	if info.get("shard", false):
		UI.label(self, "获得境界碎片（%d/3）" % G.run.shards, y, 12, Color(0.85, 0.6, 1.0))
		y += 16
		if info.has("shard_say"):
			var sl := UI.label(self, info.shard_say, y, 12, Color(0.8, 0.7, 1.0), 10)
			y += sl.size.y + 6
	if info.has("aura"):
		var aul := UI.label(self, info.aura, y, 12, Color(0.8, 0.75, 1.0), 8)
		y += aul.size.y + 4
	if info.has("bet"):
		var bl := UI.label(self, info.bet, y, 12, Color(1, 0.8, 0.5), 8)
		y += bl.size.y + 4
	if info.kind == "elite":
		var rid := G.roll_relic(0, 1)
		if rid != "":
			G.add_relic(rid)
			y += UI.card_row(self, y, ["relic", rid], "获得" + G.relic_text(rid)) + 5
	if info.kind == "boss":
		if G.run.has("rush"):   # 连战不回满
			G.heal(2)
		else:
			G.run.hearts = G.run.max_hearts
		UI.label(self, "击破 Boss！" + ("回复 2 心" if G.run.has("rush") else "心已回满"), y, 12, Color(1, 0.6, 0.7))
		y += 20
		_show_relics(y)
	else:
		_show_cards(y)

func _clear() -> void:
	for n in _nodes:
		n.queue_free()
	_nodes.clear()
	_choices.clear()

## 可以上下拖动的选项列表，占满 y 到底部按钮之间
func _list(y: float, bottom: float) -> UI.Scroll:
	var sc := UI.Scroll.new(Vector2(0, y), Vector2(G.FIELD_W, maxf(60.0, G.field_h() - y - bottom)))
	add_child(sc)
	_nodes.append(sc)
	return sc

func _show_relics(y: float) -> void:
	_nodes.append(UI.label(self, "选择一件宝具" + ("，或者借走她的符卡" if Borrow.OF.has(info.get("boss_id", "")) and Borrow.OF[info.boss_id] != G.borrowed() else ""), y, 12, Color(0.85, 0.8, 1.0)))
	var sc := _list(y + 18.0, 6.0)
	var picked := []
	var cy := 0.0
	for i in 3:
		var rid := G.roll_relic(1, 2, picked)
		if i == 0 and info.get("loot", "") != "" and not G.has(info.loot):   # 第一件是这位 Boss 的战利品
			rid = info.loot
		if rid == "":
			rid = G.roll_relic(0, 2, picked)
		if rid == "":
			continue
		picked.append(rid)
		var cb := func():
			G.add_relic(rid)
			G.main.node_done()
		var rh := UI.card_row(sc.content, cy, ["relic", rid], G.relic_text(rid))
		sc.add_tap(Rect2(6, cy, G.FIELD_W - 12.0, rh), cb)
		_choices.append(cb)
		cy += rh + 4.0
	var bk: String = Borrow.OF.get(info.get("boss_id", ""), "")
	if bk != "" and bk != G.borrowed():   # 不拿宝具，改成借走她的符卡
		var tk := func():
			G.run["borrow"] = bk
			var bl: Array = G.meta.get("borrows", [])
			if not bl.has(bk):
				bl.append(bk)
				G.meta["borrows"] = bl
				G.save_meta()
			if bl.size() >= 10:
				G.ach("borrow10")
			G.main.toast("借来了 " + Borrow.LIST[bk][0])
			G.main.node_done()
		var dead: Array = G.run.skills.filter(func(x): return Db.SKILLS[x].has("kit"))
		var warn := "" if dead.is_empty() else "\n「%s」会失去作用" % "」「".join(dead.map(func(x): return Db.SKILLS[x].name))
		var bh := UI.card_row(sc.content, cy, ["util", "符"], "借走 %s\n换掉你自己的符卡，这一局都用它。%s。%s" % [Borrow.LIST[bk][0], Borrow.LIST[bk][1], warn])
		sc.add_tap(Rect2(6, cy, G.FIELD_W - 12.0, bh), tk)
		_choices.append(tk)
		cy += bh + 4.0
	sc.content_h = cy
	if picked.is_empty() and bk == "":
		G.main.node_done()

## 重抽的价格：15 → 30 → 45……（四叶草：第一次免费）
func reroll_price() -> int:
	var n := _rolls - (1 if G.has("clover") else 0)
	return maxi(0, 15 * (n + 1))

func _show_cards(y: float) -> void:
	_nodes.append(UI.label(self, "选择一张符札", y, 12, Color(0.85, 0.8, 1.0)))
	var sc := _list(y + 18.0, 34.0)
	var cy := 0.0
	for c in G.roll_cards((4 if G.has("lucky") else 3) - (1 if G.asc() >= 8 else 0)):
		var cb := func():
			G.apply_card(c)
			G.main.node_done()
		var card: Array = ["skill" if c.kind == "skill" else "weapon", c.id] if c.kind != "money" else ["util", "钱"]
		var rh := UI.card_row(sc.content, cy, card, G.card_text(c), G.synergy(c))
		sc.add_tap(Rect2(6, cy, G.FIELD_W - 12.0, rh), cb)
		_choices.append(cb)
		cy += rh + 4.0
	sc.content_h = cy
	var by := minf(y + 18.0 + cy + 4.0, G.field_h() - 30.0)   # 按钮紧跟在卡片下面，放不下就固定在屏幕底部
	var skip := func():
		G.run.money += 8
		G.main.node_done()
	var half := (G.FIELD_W - 20.0) / 2.0
	_nodes.append(UI.button(self, "跳过（+8 钱）", by, skip, 24.0, false, {}, 8.0, half))
	var cost := reroll_price()
	var rb := UI.button(self, "重抽（免费）" if cost == 0 else "重抽（%d 钱）" % cost, by, func(): _reroll(y), 24.0, false, {}, 12.0 + half, half)
	UI.set_disabled(rb, G.run.money < cost)
	_nodes.append(rb)

func _reroll(y0: float) -> void:
	var cost := reroll_price()
	if G.run.money < cost:
		return
	G.run.money -= cost
	_rolls += 1
	Au.sfx("card")
	_clear()
	_show_cards(y0)

func bot_step() -> void:
	if not _choices.is_empty():
		_choices[G.rng.randi_range(0, _choices.size() - 1)].call()
