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
	UI.low(self)
	var y := 26.0
	UI.label(self, info.title if info.has("title") else "加演成功！" if info.get("encore", "") == "win" else "加演到此为止" if info.has("encore") else "整理装备" if info.get("rush", false) else "战斗胜利" if not info.get("skipped", false) else "卯酉东海道：直接通过", y, 12, Color(1, 0.9, 0.6))
	y += 18
	if info.has("encore"):   # 加演回来：钱和回心刚才已经给过了
		UI.label(self, "她笑着把东西都推了过来。" if info.encore == "win" else "她笑着把那件东西收回了袖子里。", y, 12, Color(1, 0.75, 0.85) if info.encore == "win" else Color(0.75, 0.72, 0.9), 8)
		_show_relics(y + 34.0)
		return
	var bonus := 0
	if info.no_hit and info.earned > 0:
		bonus = int(info.earned * 0.5)
		G.run.money += bonus
	if info.get("rush", false):   # 连战里多抽的几次
		_show_cards(y)
		return
	var top := y
	var first := get_child_count()
	UI.label(self, "获得 %d 钱%s" % [info.earned, ("（无伤奖励 +%d）" % bonus) if bonus > 0 else ""], y, 12, Color(0.9, 0.9, 1.0))
	y += 18
	if info.has("unlock"):
		UI.label(self, "解锁新角色：" + info.unlock, y, 12, Color(1, 0.8, 0.4))
		y += 18
	if info.get("vamp", false):
		UI.label(self, "吸血：回复 1 心", y, 12, Color(1, 0.5, 0.6))
		y += 18
	if info.get("shard_miss", false):
		UI.label(self, "（无伤打赢精英，才有这里的境界碎片）", y, 10, Color(0.7, 0.6, 0.85), 4)
		y += 16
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
	if not info.get("feats", []).is_empty() and not G.off("feats"):
		if not info.has("feat_say"):   # 退回来再进时不重复发
			info["feat_say"] = Feats.award(info.feats)
		var ftl := UI.label(self, info.feat_say, y, 12, Color(0.75, 0.95, 0.85), 8)
		y += ftl.size.y + 4
	if info.get("raid", "") != "":
		var rl := UI.label(self, info.raid, y, 12, Color(1.0, 0.85, 0.65), 8)
		y += rl.size.y + 4
	if info.get("gift", "") != "":
		y += UI.card_row(self, y, ["relic", info.gift], "获得" + G.relic_text(info.gift)) + 5
	if info.has("bet"):
		var bl := UI.label(self, info.bet, y, 12, Color(1, 0.8, 0.5), 8)
		y += bl.size.y + 4
	if info.kind == "elite":
		var rid := G.roll_relic(0, 1)
		if rid != "":
			G.add_relic(rid)
			y += UI.card_row(self, y, ["relic", rid], "获得" + G.relic_text(rid)) + 5
	var ac := ACard.drop(info)
	if ac != "":
		ACard.gain(ac)
		if UI.room() - y < 250.0:   # 上面的话多，再放一整行就挤到按钮了：只写名字
			UI.label(self, "捡到能力卡「%s」" % ACard.LIST[ac].name, y, 12, UI.RAR_COL[ACard.LIST[ac].rar], 4)
			y += 18
		else:
			y += UI.card_row(self, y, ["acard", ac], "捡到　" + ACard.text(ac)) + 5
	if info.kind == "boss":
		if G.run.has("rush"):   # 连战不回满
			G.heal(2)
		else:
			G.run.hearts = G.run.max_hearts
		UI.label(self, "击破 Boss！" + ("回复 2 心" if G.run.has("rush") else "心已回满"), y, 12, Color(1, 0.6, 0.7))
		y += 20
	if UI.room() - y < 160.0:   # 上面的话太多，剩下的地方放不下几张牌：先看完这些，点「继续」再选
		var head := get_children().slice(first)
		var next := func():
			for n in head:
				n.queue_free()
			_clear()
			_pick(top)
		_nodes.append(UI.button(self, "继续", minf(y + 6.0, UI.room() - 34.0), next, 28.0))
		_choices.append(next)
		return
	_pick(y)

func _pick(y: float) -> void:
	if info.kind == "boss":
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
	var sc := UI.Scroll.new(Vector2(0, y), Vector2(G.FIELD_W, maxf(60.0, UI.room() - y - bottom)))
	add_child(sc)
	_nodes.append(sc)
	return sc

## 章末 Boss 的奖励：三件宝具，或者她的符卡，选一样；「再来一张」演成了可以选两样，没演成就少了她的战利品
func _show_relics(y: float) -> void:
	var enc: String = info.get("encore", "")
	var opts := []
	var picked := []
	for i in 3:
		var rid := G.roll_relic(1, 2, picked)
		if i == 0 and info.get("loot", "") != "" and not G.has(info.loot):   # 第一件是这位 Boss 的战利品
			if enc == "fail":
				continue
			rid = info.loot
		if rid == "":
			rid = G.roll_relic(0, 2, picked)
		if rid == "":
			continue
		picked.append(rid)
		opts.append(["relic", rid])
	var bk: String = Borrow.OF.get(info.get("boss_id", ""), "")
	if bk != "" and bk != G.borrowed():
		opts.append(["borrow", bk])
	_offer(y, opts, 2 if enc == "win" else 1)

func _offer(y: float, opts: Array, left: int) -> void:
	if opts.is_empty():
		_engrave(y)
		return
	var tail := "，或者借走她的符卡" if opts.any(func(o): return o[0] == "borrow") else ""
	_nodes.append(UI.label(self, ("两样都归你，先选一样" if left == 2 else "选择一件宝具" + tail), y, 12, Color(0.85, 0.8, 1.0)))
	var again: bool = info.kind == "boss" and not info.has("encore") and not G.run.has("rush") and not info.get("skipped", false) and not _encores().is_empty()
	var sc := _list(y + 18.0, 40.0 if again else 6.0)
	var cy := 0.0
	for o in opts:
		var opt: Array = o
		var cb := func():
			if opt[0] == "relic":
				G.add_relic(opt[1])
			else:
				_borrow(opt[1])
			if left <= 1:
				_engrave(y)
				return
			var rest := opts.filter(func(x): return x != opt)
			_clear()
			_offer(y, rest, left - 1)
		var rh := 0.0
		if opt[0] == "relic":
			rh = UI.card_row(sc.content, cy, ["relic", opt[1]], G.relic_text(opt[1]))
		else:   # 不拿宝具，改成借走她的符卡
			var dead: Array = G.run.skills.filter(func(x): return Db.SKILLS[x].has("kit"))
			var warn := "" if dead.is_empty() else "\n「%s」会失去作用" % "」「".join(dead.map(func(x): return Db.SKILLS[x].name))
			rh = UI.card_row(sc.content, cy, ["util", "符"], "借走 %s\n换掉你自己的符卡，这一局都用它。%s。%s" % [Borrow.LIST[opt[1]][0], Borrow.LIST[opt[1]][1], warn])
		sc.add_tap(Rect2(6, cy, G.FIELD_W - 12.0, rh), cb)
		_choices.append(cb)
		cy += rh + 4.0
	sc.content_h = cy
	if again:
		var by := minf(y + 18.0 + cy + 4.0, UI.room() - 34.0)
		_nodes.append(UI.button(self, "「再来一张！」", by, _ask_encore, 28.0))

## 最后一步：她在你的符卡上添一笔（刻印，三选一）。连战和跳过的战斗没有
func _engrave(y: float) -> void:
	var opts := [] if info.kind != "boss" or G.off("engr") or G.run.has("rush") or info.get("skipped", false) else Engrave.roll()
	if opts.is_empty():
		G.main.node_done()
		return
	_clear()
	Au.sfx("card")
	var who: String = Db.BOSSES.get(info.get("boss_id", ""), {}).get("name", "对手")
	var say := UI.label(self, "「%s」\n在你的符卡上添了一笔，选一种：" % who, y, 12, Color(0.85, 0.8, 1.0), 8)
	_nodes.append(say)
	var top := y + say.size.y + 6.0
	var sc := _list(top, 6.0)
	var cy := 0.0
	for o in opts:
		var id: String = o
		var cb := func():
			Engrave.add(id)
			if G.run.engr.size() >= 3 and not G.bot:
				G.ach("engr3")
			G.main.node_done()
		var rh := UI.card_row(sc.content, cy, ["util", Engrave.LIST[id][2]], Engrave.text(id))
		sc.add_tap(Rect2(6, cy, G.FIELD_W - 12.0, rh), cb)
		_choices.append(cb)
		cy += rh + 4.0
	sc.content_h = cy

func _borrow(bk: String) -> void:
	G.run["borrow"] = bk
	var bl: Array = G.meta.get("borrows", [])
	if not bl.has(bk):
		bl.append(bk)
		G.meta["borrows"] = bl
		G.save_meta()
	if bl.size() >= 10:
		G.ach("borrow10")
	G.main.toast("借来了 " + Borrow.LIST[bk][0])

## 她还能加演哪几张：有名字的都行
func _encores() -> Array:
	var ph: Array = Db.BOSSES.get(info.get("boss_id", ""), {}).get("phases", [])
	return range(ph.size()).filter(func(i): return ph[i].name != "")

func _ask_encore() -> void:
	var say := "请%s再放一张符卡。\n\n碰到一下就结束，不扣心，也不能放符卡。打完，或者撑到时间到，都算成功。\n\n成功：奖励选两样。\n失败：%s" % [Db.BOSSES[info.boss_id].name, "她的战利品收回去，剩下的选一样。" if info.get("loot", "") != "" and not G.has(info.loot) else "还是选一样。"]
	var ov := UI.Overlay.new("再来一张！", 104.0 + UI.text_h(say, G.FIELD_W - 24.0))
	add_child(ov)
	ov.add_label(say)
	ov.add_button("请赐教", _go_encore, 28.0)
	ov.add_button("还是算了", func(): ov.close(), 24.0)

func _go_encore() -> void:
	var all := _encores()
	var back := info.duplicate(true)
	back["encore"] = "fail"
	G.main.goto("battle", {"kind": "boss", "boss": info.boss_id, "encore": all[randi() % all.size()], "back": back})
	G.save_run("reward", back)   # 中途退出算没演成

## 重抽的价格：15 → 30 → 45……（四叶草：第一次免费）
func reroll_price() -> int:
	var n := _rolls - (1 if G.has("clover") else 0)
	return maxi(0, 15 * (n + 1))

func _show_cards(y: float) -> void:
	var cards := G.roll_cards((4 if G.has("lucky") else 3) - (1 if G.asc() >= 8 else 0), true)
	var swap: bool = cards.any(func(c): return c.kind in ["trade", "arm"])
	_nodes.append(UI.label(self, "选一张：「交换」换掉旧的一张" if swap else "选择一张符札", y, 12, Color(0.85, 0.8, 1.0)))
	var sc := _list(y + 18.0, 34.0)
	var cy := 0.0
	for c in cards:
		var cb := func():
			if c.kind in ["trade", "arm"] and not G.bot:
				_pick_old(c)
				return
			G.apply_card(c)
			G.main.node_done()
		var card: Array = ["util", G.GIFTS[c.kind][2]] if G.GIFTS.has(c.kind) else ["skill" if c.kind in ["skill", "trade"] else "weapon", c.id]
		var rh := UI.card_row(sc.content, cy, card, G.card_text(c), G.synergy(c))
		sc.add_tap(Rect2(6, cy, G.FIELD_W - 12.0, rh), cb)
		_choices.append(cb)
		cy += rh + 4.0
	sc.content_h = cy
	var by := minf(y + 18.0 + cy + 4.0, UI.room() - 30.0)   # 按钮紧跟在卡片下面，放不下就固定在屏幕底部
	var skip := func():
		G.run.money += 8
		G.main.node_done()
	var half := (G.FIELD_W - 20.0) / 2.0
	_nodes.append(UI.button(self, "跳过（+8 钱）", by, skip, 24.0, false, {}, 8.0, half))
	var cost := reroll_price()
	var rb := UI.button(self, "重抽（免费）" if cost == 0 else "重抽（%d 钱）" % cost, by, func(): _reroll(y), 24.0, false, {}, 12.0 + half, half)
	UI.set_disabled(rb, G.run.money < cost)
	_nodes.append(rb)

## 「交换」「换攻符」：挑一张旧的换掉
func _pick_old(c: Dictionary) -> void:
	UI.pick_old(self, c.kind == "arm", "用「%s」换掉哪一张？" % (Db.WEAPONS if c.kind == "arm" else Db.SKILLS)[c.id].name, func(id: String):
		c["old"] = id
		G.apply_card(c)
		Au.sfx("select")
		G.main.node_done())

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
