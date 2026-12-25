extends Node2D
## 结算界面：通关或失败。

var win := false
var true_end := false

func setup(arg: Dictionary) -> void:
	win = arg.get("win", false)
	true_end = arg.get("true_end", false)
	if win and not G.bot:
		G.meta.wins += 1
		var ch: String = G.run.char
		if G.asc() >= G.meta.asc.get(ch, 0):   # 解锁下一级异变
			G.meta.asc[ch] = mini(10, G.asc() + 1)
		G.ach("first_win")
		if true_end:
			G.ach("true_end")
		if ch == "marisa":
			G.ach("marisa_win")
		elif ch == "remilia":
			G.ach("remilia_win")
		elif ch == "mokou":
			G.ach("mokou_win")
		elif ch == "renko":
			G.ach("renko_win")
		if G.meta.asc.size() >= 2 and G.unlock_char("mokou"):
			G.main.toast("新角色解锁：藤原妹红")
		if true_end and G.unlock_char("renko"):
			G.main.toast("新角色解锁：宇佐见莲子")
		if G.asc() >= 1:
			G.ach("asc1")
		if G.asc() >= 5:
			G.ach("asc5")
		if G.asc() >= 10:
			G.ach("asc10")
		G.save_meta()

func _ready() -> void:
	var h := G.field_h()
	UI.backdrop(self)
	var run: Dictionary = G.run
	var y := h * 0.14
	var body: Label
	if win:
		UI.label(self, "真·异变解决" if true_end else "异变解决", y, 24, Color(1, 0.9, 0.6))
		var msg: String = G.cdef().end
		if not true_end:
			msg = G.cdef().end_normal + "\n（前三章各藏着一片境界碎片，获得方法都不一样。一局集齐 3 片，就能追到幕后的人。本局 %d/3）" % G.run.shards
		body = UI.label(self, msg, y + 34, 12, Color(0.9, 0.9, 1.0), 10)
	else:
		UI.label(self, "满身疮痍", y, 24, Color(1, 0.45, 0.55))
		body = UI.label(self, "在%s的第 %d 层倒下了。\n下次会更顺利的。" % [G.chap(run.chapter).name, run.floor], y + 34, 12, Color(0.9, 0.9, 1.0), 10)
	y = body.position.y + body.size.y + 10
	var ws := []
	for w in run.weapons:
		ws.append("%s Lv%d" % [Db.WEAPONS[w.id].name, w.lv])
	var rs := []
	for r in run.relics:
		rs.append(Db.RELICS[r].name)
	for r in run.skills:
		ws.append("〈%s〉" % Db.SKILLS[r].name)
	var txt := "击破敌人：%d\n完成战斗：%d\n持有钱：%d\n\n符札：%s\n宝具：%s" % [run.kills, run.battles, run.money, "、".join(ws), "、".join(rs) if not rs.is_empty() else "无"]
	var l := UI.label(self, txt, y, 12, Color(0.8, 0.8, 0.95), 10)
	if run.has("stats"):
		UI.button(self, "这一局的统计", minf(h - 66, l.position.y + l.size.y + 12), _stats, 24.0)
	UI.button(self, "回到标题", minf(h - 36, l.position.y + l.size.y + (42 if run.has("stats") else 12)), func(): G.main.goto("title"), 28.0)

## 伤害来源的显示名（攻符、秘符以外的来源在这里起名）
const SRC := {"bomb": "符卡", "burn": "燃烧", "orb": "灵力光球", "meteor": "流星", "wall": "御柱", "yy_return": "阴阳玉·反击", "yy_skill": "阴阳玉·鸣动", "": "其他"}
func _src_name(k: String) -> String:
	if Db.WEAPONS.has(k):
		return Db.WEAPONS[k].name
	if Db.SKILLS.has(k):
		return Db.SKILLS[k].name
	return SRC.get(k, SRC[""])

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
	var ov := UI.Overlay.new("这一局的统计", 130.0 + ks.size() * 25.0)
	add_child(ov)
	ov.add_label("被弹 %d 次　擦弹 %d 次\n战斗时间 %d 分 %02d 秒" % [st.hits, st.graze, int(st.time) / 60, int(st.time) % 60], Color(0.85, 0.85, 1.0))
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
	at[0].finish("win=%s kills=%d battles=%d money=%d hearts=%d weapons=%s relics=%s" % [win, G.run.kills, G.run.battles, G.run.money, G.run.hearts, ",".join(ws), ",".join(G.run.relics)])
	if at[0].runs_left > 0:
		G.main.goto("title")
