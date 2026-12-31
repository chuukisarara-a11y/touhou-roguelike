extends Node2D
## 长夜（无尽玩法）：打赢终章之后，带着整副牌再走一遍四章。每一夜先在这里挑一张「入夜帖」：一个祝福配一个代价，代价一直留到最后。
## 存在 run.night（第几夜，从 2 开始）、run.night_rules（身上的代价，G.rule() 会一起看）。
const BOON := {
	"slot": ["多备一格", "秘符栏位 +1，再得一张史诗秘符"],
	"relic": ["三件行李", "得到三件宝具"],
	"heart": ["热腾腾的宵夜", "心的上限 +2，全部回满"],
	"power": ["夜里的力气", "伤害永久 +50%"],
	"loot": ["别人的宝物", "得到两件章末 Boss 的战利品"],
	"arms": ["趁手的家伙", "攻符全部升到 Lv3，攻符栏位 +1"],
	"money": ["赛钱箱满了", "得到 400 钱"],
}
const CURSE := ["d_fast", "d_rate", "d_alt", "d_shop", "d_norest", "c_dark", "c_elite", "c_lw", "c_bomb", "c_double"]
const LINE := ["月亮还是没有动。\n幻想乡安静得像什么都没发生过。", "又是同一条路，同一个月亮。\n只有你的影子比昨晚长了一点。", "远处有人在数：「一夜，两夜……」\n数到你的时候停了一下。", "八云紫坐在路边打哈欠：\n「还不回去睡吗？我可要先睡了。」"]
var _went := false
var _cards := []   # [[祝福, 代价], …]

static func num(n: int) -> String:
	return "第%s夜" % (["零", "一", "二", "三", "四", "五", "六", "七", "八", "九", "十"][n] if n <= 10 else str(n))

func setup(arg: Dictionary) -> void:
	_cards = arg.get("cards", deal())   # 发到的三张跟着存档走，退出重进也不会变

static func deal() -> Array:
	var run: Dictionary = G.run
	var good := BOON.keys().filter(func(k):
		match k:
			"slot": return run.max_skills < 10
			"arms": return run.max_weapons < 5 or run.weapons.any(func(w): return w.lv < 3)
			"loot": return Db.LOOT.values().filter(func(r): return not run.relics.has(r)).size() >= 2
		return true)
	var bad := CURSE.filter(func(k): return not G.rule(k) and (k != "c_double" or run.get("night", 1) >= 3))
	var out := []
	for i in 3:
		out.append([good.pop_at(G.rng.randi_range(0, good.size() - 1)), bad.pop_at(G.rng.randi_range(0, bad.size() - 1)) if not bad.is_empty() else ""])
	return out

func _ready() -> void:
	UI.backdrop(self)
	UI.status(self)
	var n: int = G.run.get("night", 1) + 1
	var y := 22.0
	if G.field_h() >= 430.0:   # 矮屏幕把地方让给入夜帖
		UI.picture(self, "ev_fork0", 22)
		y = 90.0
	UI.label(self, "长夜　" + num(n), y, 12, Color(1, 0.85, 0.5))
	y += 16.0
	var note := "挑一张入夜帖，代价会一直跟着你" + ("\n从今晚起，被弹一次扣 %d 颗心" % (2 if n == 3 else n - 2) if n == 3 or n >= 5 else "\n（心最多 10 颗，结界最多 3 层，人偶最多 1 个）" if n == 2 else "")
	var nh := UI.text_h(note, G.FIELD_W - 20.0, 10) + 5.0
	var hs := _cards.map(_need)
	var sum: float = hs.reduce(func(a, x): return a + x + 5.0, 0.0)
	var line: String = LINE[(n - 2) % LINE.size()]
	var lh := UI.text_h(line, G.FIELD_W - 20.0, 10) + 6.0
	if y + lh + nh + sum <= G.field_h() - 4.0:   # 帖子写得长、屏幕又矮的时候，省掉这两句闲话
		UI.label(self, line, y, 10, Color(0.9, 0.9, 1.0), 10)
		y += lh
	UI.label(self, note, y, 10, Color(0.75, 0.72, 0.95), 10)
	y += nh
	var more := clampf((G.field_h() - 6.0 - y - sum) / 3.0, 0.0, 14.0)   # 有富余就把帖子撑高一点
	for k in _cards.size():
		_card(_cards[k], y, hs[k] + more)
		y += hs[k] + more + 5.0

static func _bad(c: Array) -> Array:
	return Db.rule_def(c[1]) if c[1] != "" else ["没有代价", "能给的代价，你身上已经全有了"]

## 这张帖子写完要多高
static func _need(c: Array) -> float:
	return 40.0 + UI.text_h(BOON[c[0]][1], G.FIELD_W - 38.0, 10) + UI.text_h(_bad(c)[1], G.FIELD_W - 38.0, 10)

func _card(c: Array, y: float, h: float) -> void:
	UI.button(self, "", y, func(): _go(c), h)
	var yy := y + 4.0
	for r in [["○ ", BOON[c[0]], Color(0.7, 1.0, 0.8)], ["× ", _bad(c), Color(1.0, 0.62, 0.62)]]:
		var a := UI.label(self, r[0] + r[1][0], yy, 12, r[2], 14, G.FIELD_W - 28.0)
		a.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var b := UI.label(self, r[1][1], yy + 14, 10, Color(0.88, 0.88, 0.98), 26, G.FIELD_W - 38.0)
		b.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		yy += 18.0 + UI.text_h(r[1][1], G.FIELD_W - 38.0, 10)

func _go(c: Array) -> void:
	if _went:
		return
	_went = true
	Au.sfx("bell", -4.0)
	begin(c[0], c[1])

## 进入下一夜：拿祝福、背代价，然后从第一章重新走
static func begin(good: String, bad: String) -> void:
	var run: Dictionary = G.run
	run["night"] = run.get("night", 1) + 1
	var rs: Array = run.get("night_rules", [])
	if bad != "":
		rs.append(bad)
	run["night_rules"] = rs
	G.heal(2)
	match good:
		"slot":
			run.max_skills += 1
			var pool := Db.SKILLS.keys().filter(func(k): return Db.SKILLS[k].rar == 2 and G.skill_ok(k) and not run.skills.has(k) and (not Db.SKILLS[k].has("fam") or G.has_fam(Db.SKILLS[k].fam)))
			if not pool.is_empty() and run.skills.size() < run.max_skills:
				G.add_skill(pool[G.rng.randi_range(0, pool.size() - 1)])
		"relic":
			for i in 3:
				var r := G.roll_relic()
				if r != "":
					G.add_relic(r)
		"heart":
			run.max_hearts += 2
			G.heal(99)
		"power":
			run.power += 5
		"loot":
			var ls := Db.LOOT.values().filter(func(r): return not run.relics.has(r))
			for i in mini(2, ls.size()):
				G.add_relic(ls.pop_at(G.rng.randi_range(0, ls.size() - 1)))
		"arms":
			for w in run.weapons:
				w.lv = maxi(3, w.lv)
			run.max_weapons = mini(5, run.max_weapons + 1)
		"money":
			run.money += 400
	G.night_trim()
	G.run.erase("shop_n")   # 每一夜，保命道具的价钱从头算
	run["seen_ev"] = []
	run.erase("fell")
	if G.bot:
		print("NIGHT %d 祝福 %s 代价 %s 心%d/%d 人偶%d 结界%d 钱%d 灵力%d 秘符%d 宝具%d" % [run.night, good, bad, run.hearts, run.max_hearts, run.dolls, run.shield, run.money, run.power, run.skills.size(), run.relics.size()])
	run["way"] = ""
	if G.way_open():
		G.main.goto("fork")
	else:
		G.main.go_next()

func bot_step() -> void:
	_go(_cards[G.rng.randi_range(0, 2)])
