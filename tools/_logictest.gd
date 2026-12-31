extends Node
## 开发用：规则检查（--headless -- --logictest）。每条不通过就打印 FAIL。会备份并还原本机存档。
var bad := 0
var n := 0

func ok(c: bool, msg: String) -> void:
	n += 1
	if not c:
		bad += 1
		print("FAIL ", msg)

func _ready() -> void:
	_run.call_deferred()

## 每张符卡的弹幕编号只能有一处写法：撞了号，后写的那张会悄悄打出前一张的弹幕（v0.103 查出过 8 张）
func _pats() -> void:
	var re := RegEx.create_from_string("(?m)^\\t+((?:\"\\w+\"(?:, )?)+):")
	var one := RegEx.create_from_string("\"(\\w+)\"")
	var at := {}
	for f in DirAccess.get_files_at("res://scripts/battle"):
		if not f.begins_with("spells") or not f.ends_with(".gd"):
			continue
		for m in re.search_all(FileAccess.get_file_as_string("res://scripts/battle/" + f)):
			for w in one.search_all(m.get_string(1)):
				at.get_or_add(w.get_string(1), []).append(f)
	for id in Db.BOSSES:
		for ph in Db.BOSSES[id].phases:
			ok(at.get(ph.pat, []).size() == 1, "%s 的弹幕 %s 写了 %s 处 %s" % [id, ph.pat, at.get(ph.pat, []).size(), at.get(ph.pat, [])])

## 代码里写到的每个汉字，像素字体里都要有，不然手机会换成自带的字体，大小和粗细都对不上
func _glyphs(dir: String, seen: Dictionary) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			for l in FileAccess.get_file_as_string(dir + "/" + f).split("\n"):
				for c in l.split("  #")[0]:
					seen[c] = f
	for d in DirAccess.get_directories_at(dir):
		_glyphs(dir + "/" + d, seen)

func _run() -> void:
	_pats()
	var chars := {}
	_glyphs("res://scripts", chars)
	for c in Db.CHARS:   # 标题画面的一句话：每人都有，一行放得下
		ok(Greet.LIST.has(c) and Greet.LIST[c].size() == 6, "标题画面没有台词：" + c)
		for g in Greet.LIST[c]:
			for x in g:
				ok(UI._line_w(x, 12) <= G.FIELD_W - 4.0, "标题画面的话太长：" + x)
	for c in chars:
		if c.unicode_at(0) > 0x2E80:
			ok(G.font.has_char(c.unicode_at(0)), "字体里没有「%s」（%s）" % [c, chars[c]])
	# 心上限：剃刀边缘 / 蓬莱人形遗忘后恢复，期间拿到的上限也算
	G.new_run("reimu", 3)
	var base: int = G.run.max_hearts
	G.add_skill("razor")
	ok(G.run.max_hearts == 2, "剃刀边缘上限")
	G.add_relic("charm")
	ok(G.run.max_hearts == 2, "剃刀边缘下拿护身符")
	G.remove_skill("razor")
	ok(G.run.max_hearts == base + 1, "遗忘剃刀边缘后恢复 %d" % G.run.max_hearts)
	G.new_run("mokou")
	G.add_skill("k_hourai"); G.add_skill("razor")
	G.remove_skill("k_hourai")
	ok(G.run.max_hearts == 2, "只剩剃刀边缘")
	G.remove_skill("razor")
	ok(G.run.max_hearts == 3, "两张都遗忘 %d" % G.run.max_hearts)
	# 商店：不卖别的角色的秘符、不卖没有对应系列的秘符；第五栏
	for ch in Db.CHARS:
		for i in 60:
			G.new_run(ch)
			G.run.money = 9999
			G.main.goto("shop")
			for it in G.main.screen.items:
				if it.card[0] == "skill":
					var d: Dictionary = Db.SKILLS[it.card[1]]
					ok(G.skill_ok(it.card[1]), "%s 商店卖了 %s" % [ch, d.name])
					ok(not d.has("fam") or G.has_fam(d.fam), "%s 商店卖了用不上的 %s" % [ch, d.name])
	G.new_run("marisa")
	G.add_skill("m_power")
	G.main.goto("shop")
	for it in G.main.screen.items:
		if it.name == "第五个攻符栏位":
			it.buy.call()
	ok(G.run.max_weapons == 4, "魔力全开时买第五栏 %d" % G.run.max_weapons)
	G.remove_skill("m_power")
	ok(G.run.max_weapons == 5, "再遗忘 %d" % G.run.max_weapons)
	# 神社求签：价格翻倍、钱扣对、每次都有好处、换神社价格重置
	G.new_run("reimu")
	G.main.goto("rest")
	for i in 40:
		G.run["omikuji"] = [-1, 0]
		G.run.money = 150
		G.run.bomb = 0.0
		G.run.hearts = 3
		var before := [G.run.shield, G.run.relics.size(), G.run.hearts, G.run.bomb]
		var lot: Array = G.main.screen.draw_lot()
		ok(G.run.money == 100, "求签扣 50 钱")
		ok(G.main.screen._omikuji_price() == 100, "第二签 100 钱")
		ok(before != [G.run.shield, G.run.relics.size(), G.run.hearts, G.run.bomb], "求签没有好处 %s" % lot[0])
	# 精英：同一章连打两场不重复
	for ch in Db.CHARS:
		for c in [1, 2, 3]:
			G.new_run(ch)
			while G.run.chapter < c:
				G.next_chapter()
			var got := []
			for k in 2:
				G.run.map[0].type = "elite"
				G.main.enter_node(0)
				got.append(G.main.screen.boss_id)
			ok(got[0] != got[1] or G.chap(c).elites.size() < 2, "%s 第 %d 章精英重复 %s" % [ch, c, got])
	# 第二套装备：初始攻符、秘符池互不串
	for ch in Db.CHARS:
		for k in 3:
			G.new_run(ch, 0, k)
			ok(G.run.weapons[0].id == ([Db.CHARS[ch], Db.CHARS[ch].kit, Db.CHARS[ch].kit3][k].start), "%s 装备 %d 的初始攻符" % [ch, k])
			ok(G.kit_def().bombs.size() == 4, "%s 装备 %d 的符卡名" % [ch, k])
			for id in Db.SKILLS:
				if Db.SKILLS[id].has("kit") and Db.SKILLS[id].chars.has(ch):
					ok(G.skill_ok(id) == (Db.SKILLS[id].kit == k), "%s 装备 %d 秘符 %s" % [ch, k, id])
	# 地图：每章有宝箱，第二章有两个精英的路线，天气只在普通战斗上
	for i in 300:
		for c in [1, 2, 3, 4]:
			var mp := MapGen.generate(c)
			for need in ["ally", "chest", "shop"] + (["trial"] if c <= 3 else []):
				ok(mp.any(func(x): return x.type == need), "第 %d 章的地图有 %s" % [c, need])
			ok(mp.any(func(x): return x.type == "elite"), "第 %d 章有精英" % c)
			ok(c != 2 or MapGen._max_elites(mp) >= 2, "第二章有两个精英的路线")
	# 天气：只影响那一场战斗
	G.new_run("reimu")
	G.next_chapter()
	var plain := G.dmg_mult()
	G.run.pos = 0
	G.run.map[0]["wx"] = "kirisame"
	G.main.goto("battle", {"kind": "battle"})
	ok(is_equal_approx(G.wx_dmg(), 1.25), "雾雨伤害 +25%")
	G.main.goto("battle", {"kind": "elite", "boss": "rumia"})
	ok(is_equal_approx(G.dmg_mult(), plain) and G.weather == "", "精英战没有天气")
	# v0.30 宝具
	G.new_run("reimu")
	var cm: float = Db.CHARS[G.run.char].dmg   # 角色自己的伤害倍率，乘在宝具加成的总和上
	var d0 := G.dmg_mult()
	G.run.money = 1000
	G.add_relic("pagoda")
	ok(is_equal_approx(G.dmg_mult(), d0 + 0.24 * cm), "宝塔最多 +24%")
	G.add_relic("jewel")
	ok(is_equal_approx(G.dmg_mult(), d0 + 0.32 * cm), "弹枝按宝具数量加伤害")
	var mh: int = G.run.max_hearts
	G.add_relic("peach")
	ok(G.run.max_hearts == mh + 2, "桃子心上限 +2")
	ok(G.roll_relic(0, 0, Db.RELICS.keys().filter(func(x): return x != "doll_box")) == "", "没有使魔时不出人偶师的木箱")
	for id in Db.TRIALS:
		var td: Dictionary = Db.TRIALS[id]
		ok(SpellsTrial.IDS.has(id) and ResourceLoader.exists("res://assets/sprites/%s.png" % td.tex) and ResourceLoader.exists("res://assets/sprites/%s.png" % td.art), "试炼 " + id)
	for c in Db.CHARS:   # 出题人不和这一章的对手重复
		G.new_run(c)
		for n in [1, 2, 3]:
			G.run.chapter = n
			var cd2: Dictionary = G.chap(n)
			for i in 10:
				var who: String = Db.TRIALS[load("res://scripts/screens/trial.gd").pick()].id
				ok(who != c and who != cd2.boss and not cd2.elites.has(who), "%s 第 %d 章的出题人" % [c, n])
	# 图鉴「妖怪」：会出场的小怪都有名字，图鉴里的都真的存在
	var dex := []
	for g in MobDex.GROUPS:
		for m in g[1]:
			ok(Db.ENEMIES.has(m[0]) and not dex.has(m[0]), "妖怪图鉴里的 %s 存在且不重复" % m[0])
			dex.append(m[0])
	var pk := {}
	for p in Photos.PAGES.size():
		ok(Photos.PAGES[p].list.size() == 5, "文花帖第 %d 页有五张" % (p + 1))
		for i in 5:
			ok(not Photos.phase(p, i).is_empty() and Photos.phase(p, i).name != "", "文花帖第 %d 页第 %d 张有这张符卡" % [p + 1, i + 1])
			ok(not pk.has(Photos.key(p, i)), "文花帖没有重复 " + Photos.key(p, i))
			pk[Photos.key(p, i)] = true
	for a in Allies.CHAT:
		ok(Allies.LIST.has(a), "同行者插话：有 %s 这个人" % a)
		ok(ResourceLoader.exists("res://assets/sprites/p_%s.png" % a), "同行者 %s 有立绘" % a)
		for b in Allies.CHAT[a]:
			ok(Db.BOSSES.has(b), "同行者插话的对手 %s 存在" % b)
	for a in Allies.JOIN_BY:
		for c in Allies.JOIN_BY[a]:
			ok(Allies.LIST.has(a) and Db.CHARS.has(c), "同行台词 %s/%s" % [a, c])
	var foes := []
	for g in MobDex.FOES:
		for f in g[1]:
			foes += [f[0]] + f.slice(2)
	for b in Db.BOSSES:
		ok(foes.count(b) == 1, "妖怪图鉴里的强敌 %s 出现一次" % b)
	ok(foes.size() == Db.BOSSES.size(), "妖怪图鉴里没有多余的强敌")
	var chs: Array = Db.CHAPTERS.values()
	for c in Db.CHARS:
		chs += Db.CHARS[c].route.values()
	for c in chs:
		for k in ["mobs", "mobs2", "mobs3", "specials"]:
			for id in c.get(k, []):
				ok(dex.has(id), "妖怪图鉴收了 %s" % id)
	for b in Db.LOOT:   # 战利品：Boss 和宝具都存在，效果真的有
		ok(Db.BOSSES.has(b) and Db.RELICS.get(Db.LOOT[b], {}).get("rar", 0) == 3, "战利品 " + b)
	for c in Db.CHARS:
		for n in [1, 2, 3]:
			var cd: Dictionary = Db.CHAPTERS[n].duplicate()
			cd.merge(Db.CHARS[c].route.get(n, {}), true)
			ok(Db.LOOT.has(cd.boss) and (not cd.has("boss2") or Db.LOOT.has(cd.boss2)), "%s 第 %d 章的 Boss 有战利品" % [c, n])
	G.new_run("reimu")
	G.run.chapter = 3
	G.run["way"] = "moon"
	G.next_chapter()
	ok(G.run.way == "", "终章没选岔路时不记着月都")
	G.run.chapter = 1
	G.run["way"] = "cave"
	G.next_chapter()
	ok(G.run.way == "cave", "选好的虹龙洞不会被抹掉")
	var ways0 = G.meta.get("ways", {})
	G.meta["ways"] = {"4moon": 2, "4": 1, "4back": 3, "1temple": 1}
	G._rename_spells()
	ok(G.meta.ways == {"4": 3, "4back": 3, "1temple": 1}, "记错的路并回去：%s" % [G.meta.ways])
	G.meta["ways"] = ways0
	for n in Db.WAYS:
		for w in Db.WAYS[n]:
			for k in ["boss", "boss2"]:
				ok(n == 4 or Db.LOOT.has(Db.WAYS[n][w][k]), "岔路「%s」的 %s 有战利品" % [w, Db.WAYS[n][w][k]])
				ok(Db.ACH.has("boss_" + Db.BOSSES[Db.WAYS[n][w][k]].get("ach", Db.WAYS[n][w][k])), "击败 %s 有成就" % Db.WAYS[n][w][k])
	var won: int = G.meta.wins   # 能选路以后要走后户之国才见得到隐岐奈，这里先当没通关过
	G.meta.wins = 0
	var had: bool = G.meta.ach.has("true_end")   # 终章的隐岐奈：没到过真结局时不来，到过以后两位都会遇到
	for c in Db.CHARS:
		ok(Db.END_OKINA.has(c) and (Db.TALKS if c == "reimu" else Db.TALKS_BY[c]).has("okina"), c + " 有隐岐奈的对话和结局")
		G.new_run(c)
		G.run.chapter = 4
		for y in [false, true]:
			G.meta.ach.erase("true_end")
			if y:
				G.meta.ach["true_end"] = true
			var met := {}
			for i in 40:
				G.roll_alt()
				met[G.chap(4).boss] = true
			ok(met.has("yukari") and met.has("okina") == y, "%s 的终章 Boss %s" % [c, str(met)])
	G.meta.wins = won
	G.meta.ach.erase("true_end")
	if had:
		G.meta.ach["true_end"] = true
	for t in [["l_ribbon", 0.03], ["l_wing", 0.4], ["l_seven", 0.08], ["l_book", 0.04]]:
		G.new_run("reimu")
		G.add_skill("counter")
		var b0 := G.dmg_mult()
		G.add_relic(t[0])
		ok(G.dmg_mult() > b0 + t[1] * 0.9, "战利品加伤害 " + t[0])
	G.new_run("reimu")
	var sp0 := G.asc_speed()
	var rt0 := G.asc_rate()
	G.add_relic("l_ice")
	G.add_relic("l_watch")
	ok(G.asc_speed() < sp0 and G.asc_rate() < rt0, "冰之翼、银表")
	G.add_relic("l_flower")
	var f0 := G.dmg_mult()
	G.run.battles += 4
	ok(is_equal_approx(G.dmg_mult(), f0 + 0.12 * Db.CHARS[G.run.char].dmg), "向日葵每场 +3%")
	var mh2: int = G.run.max_hearts
	G.add_relic("l_scale")
	G.add_relic("l_box")
	G.add_relic("l_wing")
	ok(G.run.max_hearts == mh2 + 2, "宝珠、药箱、羽翼的心上限")
	for id in Db.RELICS:
		ok(ResourceLoader.exists("res://assets/sprites/relic_%s.png" % id), "宝具图标 " + id)
	# 存档：写坏了用备份恢复
	var keep := FileAccess.get_file_as_bytes(G.META_PATH) if FileAccess.file_exists(G.META_PATH) else PackedByteArray()
	G.meta["probe"] = 7
	G.save_meta(); G.load_meta()
	FileAccess.open(G.META_PATH, FileAccess.WRITE).store_string("xx")
	G.meta.erase("probe")
	G.load_meta()
	ok(G.meta.get("probe", 0) == 7, "存档写坏后用备份恢复")
	G.meta.erase("probe")
	if not keep.is_empty():
		FileAccess.open(G.META_PATH, FileAccess.WRITE).store_buffer(keep)
	# 多点触控：换手指接着移动；按在符卡按钮上的手指不移动
	G.new_run("reimu")
	G.touch_mode = true
	G.main.goto("battle", {"kind": "battle"})
	var b = G.main.screen
	var tch := func(i: int, down: bool, pos: Vector2):
		var e := InputEventScreenTouch.new(); e.index = i; e.pressed = down; e.position = pos
		b._input(e)
	var drg := func(i: int, rel: Vector2):
		var e := InputEventScreenDrag.new(); e.index = i; e.relative = rel; e.position = Vector2(60, 200)
		b._input(e)
	tch.call(0, true, Vector2(60, 200)); tch.call(1, true, Vector2(80, 220))
	tch.call(0, false, Vector2(60, 200)); drg.call(1, Vector2(3, 0))
	ok(b.move_finger == 1 and b.player.touch_delta.x == 3.0, "换手指接着移动")
	tch.call(1, false, Vector2(60, 200))
	tch.call(2, true, b.hud.bomb_rect.get_center()); drg.call(2, Vector2(5, 0))
	ok(b.player.touch_delta.x == 3.0, "符卡按钮上的手指不移动")
	var pre: Array = G.main.ALL.ALL.map(func(r): return r.resource_path)   # 启动时预先编译的界面要齐，漏了的第一次打开会卡一下
	for k in G.main.SCREENS:
		ok(G.main.SCREENS[k] in pre, "界面 %s 也写进 allscreens.gd" % k)
	# 双人对话换人换行以后，也要放得进对话框
	var Tk = load("res://scripts/screens/talk.gd")
	var tb0 := [Db.TALKS]
	tb0.append_array(Db.TALKS_BY.values())
	var duo_n := [0, 0]
	for tb in tb0:
		for bo in tb:
			for l in tb[bo].lines.map(func(x): return x[1]) + tb[bo].get("choices", []).map(func(x): return x.reply + "\n回复 1 心"):
				var sp: String = Tk.split_names(l)
				if sp != l:
					duo_n[0] += 1
					duo_n[1] += int(UI.text_h(sp, G.FIELD_W - 20.0, 12) > 62.0)
				ok(UI.text_h(sp, G.FIELD_W - 20.0, 10) <= 62.0, "对话放得下：" + l)
	print("换人换行的对话 %d 句，其中要用小字的 %d 句" % duo_n)
	# 折行：不丢字、不拆「20 钱」、最后一行尽量不只剩一两个字
	var descs := []
	for tb in [Db.WEAPONS, Db.SKILLS, Db.RELICS]:
		for id in tb:
			descs.append_array(tb[id].desc if tb[id].desc is Array else [tb[id].desc])
	var short := [0, 0]
	for s in descs:
		for w in [130.0, 146.0, 184.0]:
			var fo: String = UI.fold(s, w, 10)
			ok(fo.replace("\n", "").replace(" ", "") == s.replace("\n", "").replace(" ", ""), "折行不丢字：" + s)
			for l in fo.split("\n"):
				ok(UI._line_w(l, 10) <= w + 0.5, "折行不超宽：" + l)
				ok(not (l.length() > 1 and l[-1] >= "0" and l[-1] <= "9" and s.contains(l.right(4) + " 钱")), "「钱」不单独折下去：" + l)
			var la: PackedStringArray = UI._fold(s.split("\n")[-1], w, 10)
			short[0] += int(la.size() > 1 and UI._tail_w(la[-1], 10) < 26.0)
			la = UI._even(s.split("\n")[-1], w, 10)
			short[1] += int(la.size() > 1 and UI._tail_w(la[-1], 10) < 26.0)
	print("最后一行只剩一两个字：原来 %d 处，匀过以后 %d 处" % short)
	ok(short[1] * 5 <= short[0], "最后一行只剩一两个字的不到原来的五分之一")
	print("LOGICTEST 共 %d 条，失败 %d 条" % [n, bad])
	get_tree().quit()
