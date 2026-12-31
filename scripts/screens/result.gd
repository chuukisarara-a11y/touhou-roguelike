extends Node2D
## 结算界面：通关或失败。

var win := false
var true_end := false
var new_end := false   # 第一次看到这个结局

func setup(arg: Dictionary) -> void:
	win = arg.get("win", false)
	true_end = arg.get("true_end", false)
	if not G.bot:
		_history()
		if win and G.run.get("night", 1) <= 1:
			new_end = Endings.note(true_end)
	if G.run.has("rush"):
		if not G.bot:
			G.rush_record(win)
		return
	if G.run.get("night", 1) > 1:   # 长夜：第一次打赢时已经算过通关了
		return
	if G.is_custom():   # 自选规则：只记挑战值，不解锁别的
		if win and not G.bot:
			G.rule_note()
			if Riddles.note():
				G.main.toast("难题「%s」解开了" % Riddles.get_def(G.run.daily.riddle)[3])
		return
	if G.run.has("daily") and not G.bot:
		var sc := G.daily_score(win, true_end)
		var rec: Dictionary = G.meta.get("daily", {})
		if rec.get("date", "") != G.run.daily.date:
			rec = {"date": G.run.daily.date, "best": 0, "days": rec.get("days", 0) + (1 if win else 0), "won": win}
		elif win and not rec.get("won", false):
			rec["won"] = true
			rec["days"] = rec.get("days", 0) + 1
		rec["best"] = maxi(rec.best, sc)
		G.meta["daily"] = rec
		if win:
			G.ach("daily1")
			if rec.days >= 7:
				G.ach("daily7")
		G.save_meta()
	if win and not G.bot:
		G.meta.wins += 1
		if G.meta.wins == 1:
			G.main.toast("前三章各多了两条新路，出发时能选")
		var ch: String = G.run.char
		if G.asc() >= G.meta.asc.get(ch, 0):   # 解锁下一级异变
			G.meta.asc[ch] = mini(10, G.asc() + 1)
		if G.asc() < 0:
			var ew: Dictionary = G.meta.get_or_add("easy_win", {})
			ew[ch] = true
		G.ach("first_win")
		if G.run.get("kit", 0) == 1:
			G.ach("kit_win")
			if not G.kit3_open(ch):
				G.main.toast("%s的第三套装备解锁了" % Db.CHARS[ch].short)
			G.meta.get_or_add("kit2_win", {})[ch] = true
		if G.run.get("kit", 0) == 2:
			G.ach("kit3_win")
		if true_end:
			if not G.extra_open():
				G.main.toast("Extra 关开放了，在「其他玩法」里")
				G.main.toast("终章多了两条路：后户之国、辉针城")
			G.ach("true_end")
		if ch == "marisa":
			G.ach("marisa_win")
		elif ch == "remilia":
			G.ach("remilia_win")
		elif ch == "mokou":
			G.ach("mokou_win")
		elif ch == "renko":
			G.ach("renko_win")
		elif ch == "youmu":
			G.ach("youmu_win")
		elif ch == "sakuya":
			G.ach("sakuya_win")
		elif ch == "sanae":
			G.ach("sanae_win")
		if G.cleared_n() >= 2 and G.unlock_char("mokou"):
			G.main.toast("新角色解锁：藤原妹红")
		if true_end and G.unlock_char("renko"):
			G.main.toast("新角色解锁：宇佐见莲子")
		if G.youmu_ok() and G.unlock_char("youmu"):
			G.main.toast("新角色解锁：魂魄妖梦")
		if G.sakuya_ok() and G.unlock_char("sakuya"):
			G.main.toast("新角色解锁：十六夜咲夜")
		if G.sanae_ok() and G.unlock_char("sanae"):
			G.main.toast("新角色解锁：东风谷早苗")
		if G.asc() >= 1:
			G.ach("asc1")
		if G.asc() >= 5:
			G.ach("asc5")
		if G.asc() >= 10:
			G.ach("asc10")
		G.save_meta()

## 战绩：只留最近 30 局（图鉴里看）
func _history() -> void:
	var run: Dictionary = G.run
	var ws := []
	for w in run.weapons:
		ws.append([w.id, w.lv])
	var hist: Array = G.meta.get("hist", [])
	hist.push_front({
		"date": G.today(), "char": run.char, "kit": run.get("kit", 0), "asc": G.asc(), "daily": run.has("daily"), "custom": G.is_custom(), "rush": run.rush.i if run.has("rush") else -1, "ex": G.is_extra(), "night": run.get("night", 1) * 10 + run.chapter if run.get("night", 1) > 1 else 0,
		"score": G.daily_score(win, true_end), "weapons": ws, "skills": run.skills.duplicate(), "relics": run.relics.size(),
		"kills": run.kills, "hits": run.get("stats", {}).get("hits", 0), "time": run.get("stats", {}).get("time", 0.0),
	})
	G.meta["hist"] = hist.slice(0, 30)
	G.save_meta()

func _ready() -> void:
	var h := G.field_h()
	UI.backdrop(self)
	var run: Dictionary = G.run
	var y := h * 0.04
	var fp := _fell_phase()
	var foot := (68.0 if run.has("stats") else 38.0) + (30.0 if fp >= 0 or not Rewind.clip.is_empty() else 0.0)
	var sc := UI.Scroll.new(Vector2(0, y + 32), Vector2(G.FIELD_W, h - y - 32 - foot))   # 文字太长时可以上下拖
	add_child(sc)
	var body: Label
	var pic := "end_lose"
	var rush: bool = run.has("rush")
	var eid := Endings.of_run(true_end) if win else ""
	if win:
		pic = "end_normal" if rush and not G.is_extra() else Endings.pic(run.char, eid)
	UI.picture(sc.content, pic, 0)   # 结局插图
	const PIC_H := 70.0
	if win:
		UI.label(self, "Extra 通关" if G.is_extra() else "连战全胜" if rush else "真·异变解决" if true_end else "异变解决", y, 24, Color(1, 0.9, 0.6))
		var msg: String = Endings.text(run.char, eid) if eid != "" else "七个对手全部认输了。"
		if rush:
			msg = "%s\n用时 %s，被弹 %d 次。" % [msg, G.clock(run.stats.time), run.stats.hits]
		elif not true_end:
			msg += "\n（前三章各藏着一片境界碎片，获得方法都不一样。一局集齐 3 片，就能追到幕后的人。本局 %d/3）" % run.shards
		if new_end:
			msg += "\n★ 新结局「%s」，已收进「结局收集」" % Endings.LIST.filter(func(e): return e[0] == eid)[0][1]
		body = UI.label(sc.content, msg, PIC_H, 12, Color(0.9, 0.9, 1.0), 10)
	else:
		UI.label(self, "天还没亮" if run.get("night", 1) > 1 else "满身疮痍", y, 24, Color(1, 0.45, 0.55))
		body = UI.label(sc.content, "打赢了 %d 场，倒在了%s面前。\n下次会更顺利的。" % [run.rush.i, _by(run.rush.list[run.rush.i].name if run.rush.list[run.rush.i].id == "" else Db.BOSSES[run.rush.list[run.rush.i].id].name)] if rush else ("在%s的第 %d 层倒下了。" % [G.chap(run.chapter).name, run.floor] if not run.has("fell") else "在%s倒在了%s面前。" % [G.chap(run.chapter).name, _by("")]) + ("\n下次会更顺利的。" if G.asc() != 0 or G.meta.wins > 0 or G.meta.runs < 3 else "\n觉得太难的话，选角色时可以把难度换成「轻松」。"), PIC_H, 12, Color(0.9, 0.9, 1.0), 10)
	y = body.position.y + body.size.y + 10
	var fw: String = run.get("fell", {}).get("boss", "")
	if not win and not rush and Again.WON.has(fw):   # 打赢你的那位 Boss 留下一句话
		var ql := UI.label(sc.content, Again.WON[fw], y, 12, Color(1.0, 0.85, 0.75), 44, G.FIELD_W - 54.0)
		ql.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var qh := maxf(26.0, ql.size.y)
		var fx: String = Db.BOSSES[fw].tex
		if not ResourceLoader.exists("res://assets/sprites/%s.png" % fx):   # 会动的那几位有两帧
			fx += "_0"
		var fk := minf(1.0, 34.0 / G.tex(fx).get_width())   # 三个人一起的那几张比较宽，缩一点免得压到字
		var fs := G.tex(fx).get_size() * fk
		var face := UI.picture(sc.content, fx, y + (qh - fs.y) / 2.0)
		face.scale = Vector2(fk, fk)
		face.position.x = 24.0 - fs.x / 2.0
		y += qh + 10.0
	var ws := []
	for w in run.weapons:
		ws.append("%s Lv%d" % [Db.WEAPONS[w.id].name, w.lv])
	var rs := []
	for r in run.relics:
		rs.append(Db.RELICS[r].name)
	for r in run.skills:
		ws.append("〈%s〉" % Db.SKILLS[r].name)
	var dt := ""
	if rush:
		dt = "%s的最好成绩\n%s\n" % [G.cdef().short, G.rush_text(run.char, G.rush_key())]
	if run.get("night", 1) > 1:
		dt = "长夜　%s\n%s的最好成绩：%s\n" % [G.night_text(run.night * 10 + run.chapter), G.cdef().short, G.night_text(int(G.meta.get("night", {}).get(run.char, 0)))]
	elif G.is_custom() and G.run.daily.get("riddle", "") != "":
		var rd := Riddles.get_def(G.run.daily.riddle)
		dt = "难题「%s」\n" % rd[3] + ("%s：「%s」\n" % [rd[2], rd[7]] if win else "还没解开。%s\n" % "、".join(rd[4].map(func(r): return Db.rule_def(r)[0])))
	elif G.is_custom():
		dt = "自选规则　挑战值 %d\n%s\n" % [G.rule_value(run.daily.rules, G.asc()), "、".join(run.daily.rules.map(func(r): return Db.rule_def(r)[0]))]
	elif run.has("daily"):
		dt = "每日异变 %s　今天最好：%s\n" % [run.daily.date.substr(5), G.daily_text(int(G.meta.get("daily", {}).get("best", 0)))]
	var txt := dt + "击破敌人：%d\n完成战斗：%d\n持有钱：%d\n\n符札：%s\n宝具：%s" % [run.kills, run.battles, run.money, "、".join(ws), "、".join(rs) if not rs.is_empty() else "无"]
	var nm: Array = run.get("new_mobs", []).map(MobDex.name_of)
	if not nm.is_empty():
		txt = txt.replace("\n\n符札：", "\n新认识的妖怪：%s%s\n\n符札：" % ["、".join(nm.slice(0, 4)), " 等 %d 种" % nm.size() if nm.size() > 4 else ""])
	var fd: Dictionary = run.get("feats", {})
	if not fd.is_empty():
		var fk: Array = fd.keys()
		fk.sort_custom(func(p, q): return fd[p] > fd[q])
		txt = txt.replace("\n\n符札：", "\n战评：%s\n\n符札：" % "、".join(fk.slice(0, 4).map(func(k): return Feats.LIST[k][0] + ("×%d" % fd[k] if fd[k] > 1 else ""))))
	if run.has("engr"):
		txt += "\n刻印：" + "、".join(run.engr.map(func(k): return Engrave.LIST[k][0]))
	var l := UI.label(sc.content, txt, y, 12, Color(0.8, 0.8, 0.95), 10)
	sc.content_h = y + l.size.y + 4
	if run.has("stats"):
		var hw := (G.FIELD_W - 20.0) / 2.0
		UI.button(self, "这一局的统计", h - 64, _stats, 24.0, false, {}, 8.0, hw)
		UI.button(self, "看号外", h - 64, func(): Gazette.open(self, win, true_end, _by("") if run.has("fell") else "", _src_name), 24.0, false, {}, 12.0 + hw, hw)
	if fp >= 0:
		var fb: String = run.fell.boss
		var who: String = run.char
		UI.button(self, "练习这张符卡", h - foot + 4.0, func(): G.main.start_practice(fb, fp, who), 24.0, false, {}, 8.0, -1.0 if Rewind.clip.is_empty() else (G.FIELD_W - 20.0) / 2.0)
	if not Rewind.clip.is_empty():   # 慢放倒下前的 4 秒
		var bw := (G.FIELD_W - 20.0) / 2.0
		UI.button(self, "回看倒下的瞬间" if fp < 0 else "回看倒下时", h - foot + 4.0, func(): Rewind.open(self), 24.0, false, {}, 8.0 if fp < 0 else 12.0 + bw, -1.0 if fp < 0 else bw)
	if win and true_end and not run.has("daily") and not rush:   # 带着整副牌继续走
		var half := (G.FIELD_W - 20.0) / 2.0
		UI.button(self, "回到标题", h - 34, func(): G.main.goto("title"), 28.0, false, {}, 8.0, half)
		UI.button(self, "走进长夜", h - 34, G.main.next_night, 28.0, false, {}, 12.0 + half, half)
	else:   # 右手边直接再来：不用回标题、重新选人
		var half := (G.FIELD_W - 20.0) / 2.0
		UI.button(self, "回到标题", h - 34, func(): G.main.goto("title"), 28.0, false, {}, 8.0, half)
		UI.button(self, "再来一局", h - 34, _again, 28.0, false, {}, 12.0 + half, half)

## 同一个角色、同一套装备、同一个难度再来一局。打了几局还没赢过的人，顺便问一句要不要换成「轻松」
func _again() -> void:
	if win or not G.run.get("daily", {}).is_empty() or G.run.has("rush") or G.asc() != 0 or int(G.meta.wins) > 0 or int(G.meta.runs) < 3:
		G.main.again()
		return
	var ov := UI.Overlay.new("再来一局", 176.0)
	add_child(ov)
	ov.add_label("用哪个难度？")
	ov.add_button("普通", func(): G.main.again(), 26.0)
	ov.add_button("轻松（心 +2，敌弹更慢更少）", func(): G.main.again(-1), 26.0)
	ov.add_button("算了", func(): ov.close())

## 倒在谁的哪张符卡面前
func _by(who: String) -> String:
	var f: Dictionary = G.run.get("fell", {})
	if f.is_empty():
		return who
	return Db.BOSSES[f.boss].name + ("的" + f.name if f.name != "" else "")

## 打倒自己的那张符卡是第几张（不是符卡就返回 -1）
func _fell_phase() -> int:
	var f: Dictionary = G.run.get("fell", {})
	if win or f.get("name", "") == "":
		return -1
	for i in Db.BOSSES[f.boss].phases.size():
		if Db.BOSSES[f.boss].phases[i].name == f.name:
			return i
	return -1

## 伤害来源的显示名（攻符、秘符以外的来源在这里起名）
const SRC := {"bomb": "符卡", "engr": "刻印", "acard": "能力卡", "ally": "同行者", "burn": "燃烧", "orb": "灵力光球", "meteor": "流星", "wall": "御柱", "yy_return": "阴阳玉·反击", "yy_skill": "阴阳玉·鸣动", "gapshot": "黑洞·反射", "sl_six": "六根清净斩", "soulshot": "半灵", "swave": "剑气", "bolt_dis": "放电", "bloom": "花·盛开", "clay_shard": "埴轮·碎片", "p_rod": "搭配「引雷」", "p_knife": "搭配「刀剑乱舞」", "p_card": "搭配「式神符札」", "coin": "铜钱", "weather": "天气「烈日」", "": "其他"}
func _src_name(k: String) -> String:
	k = {"yinyang_yy": "yinyang", "yinyang_met": "yinyang_meteor"}.get(k, k)
	if Db.WEAPONS.has(k):
		return Db.WEAPONS[k].name
	if Db.SKILLS.has(k):
		return Db.SKILLS[k].name
	if Db.RELICS.has(k):
		return Db.RELICS[k].name
	return SRC.get(k, SRC[""])

func _foe(k: String) -> String:
	return Db.BOSSES[k].name if Db.BOSSES.has(k) else MobDex.name_of(k)

func _stats() -> void:
	var st: Dictionary = G.run.stats
	var sum := {}
	var tot := 0.0
	for k in st.dmg:
		var n := _src_name(k)
		sum[n] = sum.get(n, 0.0) + st.dmg[k]
		tot += st.dmg[k]
	var ks := sum.keys()
	ks.sort_custom(func(a, c): return sum[a] > sum[c])
	ks = ks.slice(0, 7)
	var hb: Dictionary = st.get("by", {})   # 打中你最多的三位
	var hk := hb.keys().filter(func(k): return _foe(k) != "")
	hk.sort_custom(func(a, c): return hb[a] > hb[c])
	var ht := "打中你最多的：" + "、".join(hk.slice(0, 3).map(func(k): return "%s %d 次" % [_foe(k), hb[k]])) if not hk.is_empty() else ""
	var ov := UI.Overlay.new("这一局的统计", 130.0 + ks.size() * 25.0 + (0.0 if ht == "" else UI.text_h(ht, G.FIELD_W - 24.0) + 6.0))
	add_child(ov)
	ov.add_label("被弹 %d 次　擦弹 %d 次\n战斗时间 %d 分 %02d 秒" % [st.hits, st.graze, int(st.time) / 60, int(st.time) % 60], Color(0.85, 0.85, 1.0))
	if ht != "":
		ov.add_label(ht, Color(1.0, 0.72, 0.72))
	ov.add_label("伤害来源", Color(1, 0.85, 0.55))
	for k in ks:
		var pct: float = sum[k] / maxf(tot, 1.0)
		var bg := ColorRect.new()
		bg.color = Color(0.2, 0.16, 0.34)
		bg.position = Vector2(12, ov.y + 17)
		bg.size = Vector2(G.FIELD_W - 24, 5)
		ov.panel.add_child(bg)
		var bar := ColorRect.new()
		bar.color = Color(1.0, 0.62, 0.72)
		bar.position = bg.position
		bar.size = Vector2((G.FIELD_W - 24) * pct / maxf(sum[ks[0]] / maxf(tot, 1.0), 0.01), 5)
		ov.panel.add_child(bar)
		var a := UI.label(ov.panel, k, ov.y, 12, Color(0.92, 0.92, 1.0), 12, 130)
		a.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var b := UI.label(ov.panel, "%d%%" % roundi(pct * 100.0), ov.y, 12, Color(1, 0.9, 0.6), G.FIELD_W - 60, 48)
		b.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		ov.y += 25.0
	ov.add_button("关闭", func(): ov.close())

func bot_step() -> void:
	var at = G.main.get_children().filter(func(c): return c.has_method("note"))
	var ws := []
	for w in G.run.weapons:
		ws.append("%s%d" % [w.id, w.lv])
	at[0].finish("asc=%d " % G.asc() + "win=%s kills=%d battles=%d money=%d hearts=%d weapons=%s relics=%s" % [win, G.run.kills, G.run.battles, G.run.money, G.run.hearts, ",".join(ws), ",".join(G.run.relics)])
	if at[0].runs_left > 0:
		G.main.goto("title")
