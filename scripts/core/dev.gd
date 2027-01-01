class_name Dev
## 开发者菜单：跳章、直接打 Boss、无敌、素材一览、局内作弊。

const SHORT := {"yuiman_ex": "浅间", "beiko_ex": "贝子", "kokoro_b": "心", "tsukumo_b": "弁八桥", "raiko_b": "雷鼓", "tenshi_b": "天子", "shinmyo_b": "针妙丸", "seija_b": "正邪", "aki": "秋姐妹", "mike_b": "三花", "momiji_b": "椛", "hatate": "极", "kanako": "神奈子", "kasen": "华扇", "takane": "高岭", "sannyo": "山如", "misumaru": "魅须丸", "tsukasa": "典", "momoyo": "百百世", "megumu_b": "龙", "eika": "璎花", "urumi": "润美", "enoko": "慧之子", "mayumi": "磨弓", "yachie": "八千慧", "saki_b": "早鬼", "mayumi_ex": "磨弓", "keiki_ex": "袿姬", "shinmyo": "针妙丸", "saki": "早鬼", "futo_ex": "布都屠自古", "miko_ex": "神子", "yuuma": "尤魔", "chimata": "千亦", "sange": "三妖精", "tsukumo": "九十九", "prismriver": "骚灵", "yorigami": "依神", "reisen": "铃仙", "seiran": "清兰", "tewi": "帝", "kagerou": "影狼", "doremy": "哆来", "yorihime": "依姬", "clownpiece": "皮丝", "ran": "蓝", "suika": "萃香", "koishi": "恋", "iku": "衣玖"}   # 一排四个人时的短名

static func open(parent: Node) -> void:
	var ov := UI.Overlay.new("开发者菜单", 336.0)
	parent.add_child(ov)
	ov.add_close()
	UI.button(ov.panel, "新内容一览 ▶", ov.y, func(): ov.close(); tour(parent), 24.0, false, {}, 8.0, 90.0)
	UI.button(ov.panel, "手机体检 ▶", ov.y, func(): ov.close(); Checkup.start(), 24.0, false, {}, 102.0, 90.0)
	ov.y += 28.0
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
	UI.button(ov.panel, "试玩调参 ▶", ov.y, func(): tune(ov), 24.0, false, {}, 8.0, 90.0)
	UI.button(ov.panel, "系统开关 ▶", ov.y, func(): systems(ov), 24.0, false, {}, 102.0, 90.0)
	ov.y += 28.0
	ov.add_button("直接打 Boss / 精英 ▶", func(): ov.close(); _pick_boss(parent))
	var box := []
	box.append(ov.add_button("无敌：" + ("开" if G.dev_god else "关"), func():
		G.dev_god = not G.dev_god; UI.set_text(box[0], "无敌：" + ("开" if G.dev_god else "关"))))
	ov.add_button("素材一览（图片、音效、音乐）", func(): ov.close(); G.main.goto("assets"))
	ov.add_button("关闭开发者模式", func():
		G.meta.dev = false; G.save_meta(); ov.close(); G.main.goto("title"))

## 开发者试玩会占用存档的位置：第一次试玩前把真正的那一局另存一份
const KEEP := "user://run_keep.dat"
static func keep() -> void:
	if not G.has_save():
		return
	var d = FileAccess.open(G.RUN_PATH, FileAccess.READ).get_var()
	if d is Dictionary and not d.get("run", {}).get("dev", false):
		DirAccess.copy_absolute(G.RUN_PATH, KEEP)

static func restore() -> void:
	if FileAccess.file_exists(KEEP):
		DirAccess.copy_absolute(KEEP, G.RUN_PATH)
		DirAccess.remove_absolute(KEEP)

## 新内容一览（v0.103）：给隔了很多版本回来的人看。[名字, 看什么, 怎么开]
const TOUR := [
	["早苗（第八个角色）", "Claude 自己加的。自动请神，左边青蛙、右边御柱，好玩吗？", "char:sanae"],
	["咲夜（第七个角色）", "Claude 自己加的。停住时间的手感好玩吗？", "char:sakuya"],
	["妖梦（第六个角色）", "Claude 自己加的，喜欢吗？", "char:youmu"],
	["回看倒下的瞬间", "只有 1 心，随便撞一下，再点「回看倒下时」。", "die"],
	["第一章·命莲寺", "对手：娜兹玲、一轮、村纱、千亦、星、圣白莲", "way:1:temple"],
	["第一章·妖怪之山", "对手：秋姐妹、三花、椛、极、神奈子、华扇", "way:1:yama"],
	["第二章·旧地狱", "琪斯美、帕露西、勇仪……章末空和勇仪", "way:2:under"],
	["第二章·虹龙洞", "高岭、山如、魅须丸、典、百百世、龙", "way:2:cave"],
	["第三章·寂静月都", "探女和纯狐的弹会不会太花？", "way:3:moon"],
	["第三章·畜生界", "璎花、润美、慧之子、磨弓、八千慧、早鬼", "way:3:beast"],
	["终章·后户之国", "隐岐奈和两位童子", "way:4:back"],
	["终章·辉针城", "心、九十九姐妹、雷鼓、天子、针妙丸、正邪", "way:4:castle"],
	["神社的主人", "三选一难不难选？", "go:rest"],
	["换人看店", "规矩看得懂吗？再点一次会换人。", "go:shop"],
	["宝箱", "你会选哪个箱子？", "go:chest"],
	["夜市", "五种小游戏，哪个最没意思？", "go:fair"],
	["偶遇", "同行的人有没有存在感？", "go:ally"],
	["弹幕试炼", "只躲不打，换换口味。", "go:trial"],
	["助阵", "对话里可以叫来她的熟人，更难，多一件宝具。", "boss:yukari"],
	["新样子的弹·冰晶", "冰、火、花瓣、音符……看得清吗？", "boss:cirno"], ["新样子的弹·心弹", "对手：古明地觉", "boss:satori"],
	["会画画的弹", "阿燐：猫脸和火车轮。别的符卡还有雨伞、骨头。", "boss:orin"],
	["能力卡", "行囊里带了两张，战斗中点左边的卡。", "cards"],
	["长夜", "通关以后继续走。", "night"],
	["Extra·竹林深处", "", "extra:extra"], ["Extra·地狱", "", "extra:extra2"], ["Extra·夜空", "", "extra:extra3"],
	["Extra·仙界", "", "extra:extra4"], ["Extra·灵长园", "", "extra:extra5"], ["Extra·虚构都市", "", "extra:extra6"],
	["文花帖", "拍下 130 张符卡。", "open:photos"],
	["符卡工房", "自己写一张符卡，还能画一幅小画当弹幕。", "open:forge"],
	["难题", "八个人出的题，加辉夜的五道。", "open:riddle"],
	["自选规则", "", "open:rules"],
]

static func tour(parent: Node) -> void:
	var h := G.field_h() - 24.0
	var ov := UI.Overlay.new("新内容一览", h)
	parent.add_child(ov)
	ov.add_close()
	var sc := UI.Scroll.new(Vector2(4, 26), Vector2(G.FIELD_W - 8.0, h - 34.0))
	ov.panel.add_child(sc)
	var note := UI.label(sc.content, "用的是「试玩角色」。你自己的那一局会另外存好，回到这里可以找回。", 0, 10, Color(0.75, 0.75, 0.92), 8, G.FIELD_W - 24.0)
	var y := note.size.y + 6.0
	if FileAccess.file_exists(KEEP):
		var rb := UI.button(sc.content, "找回试玩之前的那一局", y, func(): pass, 24.0, false, {}, 6.0, G.FIELD_W - 24.0)
		rb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rb.self_modulate = Color(1.3, 1.15, 0.9)
		sc.add_tap(Rect2(6, y, G.FIELD_W - 24.0, rb.size.y), func():
			restore()
			ov.close()
			G.main.goto("title"))
		y += rb.size.y + 3.0
	for t in TOUR:
		var what: String = t[2]
		var b := UI.button(sc.content, t[0] + ("" if t[1] == "" else "\n" + t[1]), y, func(): pass, 24.0, true, {}, 6.0, G.FIELD_W - 24.0)
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE   # 由 Scroll 判断是点还是拖
		sc.add_tap(Rect2(6, y, G.FIELD_W - 24.0, b.size.y), func():
			ov.close()
			play(what))
		y += b.size.y + 3.0
	sc.content_h = y

static func play(what: String) -> void:
	var p := what.split(":")
	var m = G.main
	match p[0]:
		"open":
			m.goto(p[1])
		"char":
			G.meta["dev_char"] = p[1]
			m.dev_start_chapter(1)
		"way":
			m.dev_start_chapter(int(p[1]), p[2])
		"go":
			m.dev_start_chapter(1 + G.rng.randi_range(0, 2))
			G.run.pos = 0
			G.run.floor = 3
			G.run["keeper"] = "tewi"   # 不是第一家，才会换人
			m.goto(p[1])
		"boss":
			m.dev_fight(p[1])
		"die":
			m.dev_start_chapter(1)
			G.run.pos = G.run.map.size() - 1
			G.run.hearts = 1
			G.run.shield = 0
			G.run["rebirth"] = 0
			m.goto("battle", {"kind": "boss"})
		"cards":
			m.dev_start_chapter(2)
			G.run.pos = 0
			for i in 2:
				ACard.gain(ACard.roll())
			m.goto("battle", {"kind": "battle"})
		"night":
			m.dev_start_chapter(4)
			m.next_night()
		"extra":
			keep()
			m.start_rush(G.meta.get("dev_char", "reimu"), 0, p[1])
			G.run["dev"] = true
			var d = FileAccess.open(G.RUN_PATH, FileAccess.READ).get_var() if G.has_save() else null
			if d is Dictionary:   # 刚才已经自动存过一次，补上记号
				d.run["dev"] = true
				FileAccess.open(G.RUN_PATH, FileAccess.WRITE).store_var(d)

## 觉得太难或太简单时，先在这里试出合适的数值（只在开发者模式下生效；暂停菜单里也能打开）
static func tune(parent: Node) -> void:
	var ov := UI.Overlay.new("试玩调参", 158.0)
	parent.add_child(ov)
	UI.stepper(ov, "敌弹速度", func(): return int(G.meta.get("dev_spd", 10)), func(v): G.meta["dev_spd"] = v, 5, 15, "%s0%%")
	UI.stepper(ov, "敌人体力", func(): return int(G.meta.get("dev_hp", 10)), func(v): G.meta["dev_hp"] = v, 3, 20, "%s0%%")
	ov.add_label("100% 就是正常。弹速马上生效，体力从下一场开始。", Color(0.65, 0.65, 0.8))
	ov.add_button("好了", func(): G.save_meta(); ov.close())

## 觉得花样太多时，一样一样关掉比比看（下一张地图、下一场战斗开始生效）
static func systems(parent: Node) -> void:
	var h := G.field_h() - 24.0
	var ov := UI.Overlay.new("系统开关", h)
	parent.add_child(ov)
	ov.add_close()
	var sc := UI.Scroll.new(Vector2(4, 26), Vector2(G.FIELD_W - 8.0, h - 34.0))
	ov.panel.add_child(sc)
	var note := UI.label(sc.content, "点一下开或关，从下一章、下一场开始。只在开发者模式下有用。全部关掉会变难：机器人从 60 局赢 39 局掉到 24 局。", 0, 10, Color(0.75, 0.75, 0.92), 8, G.FIELD_W - 24.0)
	var y := note.size.y + 6.0
	for k in G.SYSTEMS:
		var id: String = k
		var d: Array = G.SYSTEMS[id]
		var txt := func() -> String: return "%s：%s\n%s" % [d[0], "关" if G.meta.get("sys_off", []).has(id) else "开", d[1]]
		var b := UI.button(sc.content, txt.call(), y, func(): pass, 34.0, true, {}, 6.0, G.FIELD_W - 24.0)
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var paint := func(): b.self_modulate = Color(1, 1, 1, 0.45) if G.meta.get("sys_off", []).has(id) else Color.WHITE
		paint.call()
		sc.add_tap(Rect2(6, y, G.FIELD_W - 24.0, b.size.y), func():
			var l: Array = G.meta.get_or_add("sys_off", [])
			if l.has(id):
				l.erase(id)
			else:
				l.append(id)
			UI.set_text(b, txt.call())
			paint.call()
			Au.sfx("click")
			G.save_meta())
		y += b.size.y + 3.0
	sc.content_h = y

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
