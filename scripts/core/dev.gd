class_name Dev
## 开发者菜单：跳章、直接打 Boss、无敌、素材一览、局内作弊。

const SHORT := {"yuiman_ex": "浅间", "beiko_ex": "贝子", "kokoro_b": "心", "tsukumo_b": "弁八桥", "raiko_b": "雷鼓", "tenshi_b": "天子", "shinmyo_b": "针妙丸", "seija_b": "正邪", "aki": "秋姐妹", "mike_b": "三花", "momiji_b": "椛", "hatate": "极", "kanako": "神奈子", "kasen": "华扇", "takane": "高岭", "sannyo": "山如", "misumaru": "魅须丸", "tsukasa": "典", "momoyo": "百百世", "megumu_b": "龙", "eika": "璎花", "urumi": "润美", "enoko": "慧之子", "mayumi": "磨弓", "yachie": "八千慧", "saki_b": "早鬼", "mayumi_ex": "磨弓", "keiki_ex": "袿姬", "shinmyo": "针妙丸", "saki": "早鬼", "futo_ex": "布都屠自古", "miko_ex": "神子", "yuuma": "尤魔", "chimata": "千亦", "sange": "三妖精", "tsukumo": "九十九", "prismriver": "骚灵", "yorigami": "依神", "reisen": "铃仙", "seiran": "清兰", "tewi": "帝", "kagerou": "影狼", "doremy": "哆来", "yorihime": "依姬", "clownpiece": "皮丝", "ran": "蓝", "suika": "萃香", "koishi": "恋", "iku": "衣玖"}   # 一排四个人时的短名

static func open(parent: Node) -> void:
	var ov := UI.Overlay.new("开发者菜单", 350.0)
	parent.add_child(ov)
	ov.add_label("从某章开始（自动给构筑）", Color(0.8, 0.8, 0.95))
	var row := Control.new()
	row.position = Vector2(0, ov.y)
	ov.panel.add_child(row)
	for i in 4:
		var n := i + 1
		UI.button(row, "第%d章" % n, 0, func(): ov.close(); G.main.dev_start_chapter(n), 22.0, false, {}, 8 + i * 46, 42)
	ov.y += 28
	var cb := []
	cb.append(ov.add_button("试玩角色：" + Db.CHARS[G.meta.get("dev_char", "reimu")].name, func():
		var ks := Db.CHARS.keys()
		G.meta["dev_char"] = ks[(ks.find(G.meta.get("dev_char", "reimu")) + 1) % ks.size()]
		UI.set_text(cb[0], "试玩角色：" + Db.CHARS[G.meta.dev_char].name)))
	UI.button(ov.panel, "解锁全部角色", ov.y, func():
		for k in Db.CHARS: G.meta.chars[k] = true
		G.save_meta(); Au.sfx("win"), 24.0, false, {}, 8.0, 90.0)
	UI.button(ov.panel, "解锁全部立绘", ov.y, func():
		for id in UI.GALLERY: G.meta.seen[id] = true
		G.save_meta(); Au.sfx("win"), 24.0, false, {}, 102.0, 90.0)
	ov.y += 28.0
	ov.add_button("试玩调参 ▶", func(): tune(ov))
	ov.add_button("直接打 Boss / 精英 ▶", func(): ov.close(); _pick_boss(parent))
	var box := []
	box.append(ov.add_button("无敌：" + ("开" if G.dev_god else "关"), func():
		G.dev_god = not G.dev_god; UI.set_text(box[0], "无敌：" + ("开" if G.dev_god else "关"))))
	ov.add_button("素材一览（图片、音效、音乐）", func(): ov.close(); G.main.goto("assets"))
	ov.add_button("关闭开发者模式", func():
		G.meta.dev = false; G.save_meta(); ov.close(); G.main.goto("title"))
	ov.add_button("返回", func(): ov.close())

## 觉得太难或太简单时，先在这里试出合适的数值（只在开发者模式下生效；暂停菜单里也能打开）
static func tune(parent: Node) -> void:
	var ov := UI.Overlay.new("试玩调参", 158.0)
	parent.add_child(ov)
	UI.stepper(ov, "敌弹速度", func(): return int(G.meta.get("dev_spd", 10)), func(v): G.meta["dev_spd"] = v, 5, 15, "%s0%%")
	UI.stepper(ov, "敌人体力", func(): return int(G.meta.get("dev_hp", 10)), func(v): G.meta["dev_hp"] = v, 3, 20, "%s0%%")
	ov.add_label("100% 就是正常。弹速马上生效，体力从下一场开始。", Color(0.65, 0.65, 0.8))
	ov.add_button("好了", func(): G.save_meta(); ov.close())

## 先选角色路线，再选那条路线上的精英 / Boss（同一个 Boss 在不同路线上的弹幕可能不同）
static func _pick_boss(parent: Node) -> void:
	var ov := UI.Overlay.new("谁的路线？", 96.0 + Db.CHARS.size() * 30.0)
	parent.add_child(ov)
	for cid in Db.CHARS:
		var who: String = cid
		ov.add_button(Db.CHARS[who].name, func(): ov.close(); _pick_route_boss(parent, who), 24.0)
	ov.add_button("道中乱入的人 ▶", func(): ov.close(); _pick_mid(parent), 24.0)
	ov.add_button("返回", func(): ov.close())

static func _pick_mid(parent: Node) -> void:
	var ids := Mids.LINES.keys()
	var ov := UI.Overlay.new("道中乱入", 66.0 + (ids.size() + 1) / 2 * 26.0)
	parent.add_child(ov)
	var row := Control.new()
	row.position = Vector2(0, ov.y)
	ov.panel.add_child(row)
	for i in ids.size():
		var id: String = ids[i]
		UI.button(row, Db.BOSSES[id].name, (i / 2) * 26.0, func(): ov.close(); G.main.dev_fight(id), 23.0, false, {}, 8.0 + (i % 2) * 94.0, 90.0)
	ov.y += (ids.size() + 1) / 2 * 26.0
	ov.add_button("返回", func(): ov.close())

static func _pick_route_boss(parent: Node, who: String) -> void:
	var rows := []
	for c in Db.CHAPTERS:
		for r in G.routes(c, who):
			rows.append([r[1].name, r[1].elites, [r[1].boss] + ([r[1].boss2] if r[1].has("boss2") else [])])
	var ov := UI.Overlay.new(Db.CHARS[who].name + "的路线", 60.0 + rows.size() * 58.0)
	parent.add_child(ov)
	var row := Control.new()
	row.position = Vector2(0, ov.y)
	ov.panel.add_child(row)
	var y := 0.0
	for r in rows:
		UI.label(row, r[0], y, 12, Color(0.75, 0.72, 0.95))
		for k in 2:   # 上面一排精英，下面一排 Boss
			var ids: Array = r[k + 1]
			var n := ids.size()
			var w := (184.0 - (n - 1) * 4.0) / n
			for i in n:
				var bid: String = ids[i]
				var nm: String = Db.BOSSES[bid].name
				if n >= 4 and SHORT.has(bid):
					nm = SHORT[bid]
				if nm.length() > 4:   # 按钮窄，只写名
					nm = nm.right(nm.length() - 3)
				UI.button(row, nm, y + 16 + k * 22, func():
					ov.close()
					G.meta["dev_char"] = who
					G.main.dev_fight(bid), 20.0, false, {}, 8.0 + i * (w + 4.0), w)
		y += 58.0
	ov.y += y
	ov.add_button("返回", func(): ov.close())

## 地图界面的作弊按钮
static func map_tools(parent: Node, y: float) -> void:
	var items := [
		["+300钱", func(): G.run.money += 300],
		["满级", func():
			for w in G.run.weapons: w.lv = 3],
		["宝具", func(): G.add_relic(G.roll_relic(0, 2))],
		["跳层", func():
			var r: Array = G.run.map[G.run.pos].next if G.run.pos >= 0 else []
			if G.run.pos == -1:
				for k in G.run.map.size():
					if G.run.map[k].f == 0:
						r = [k]
						break
			if not r.is_empty():
				G.run.pos = r[0]; G.run.floor = G.run.map[r[0]].f + 1
			G.main.goto("map")],
	]
	for i in items.size():
		var b := UI.button(parent, items[i][0], y, items[i][1], 18.0, false, {}, 4 + i * 49, 46)
		b.self_modulate = Color(1, 0.8, 0.6)
