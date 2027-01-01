class_name Forge
## 「符卡工房」（v0.76）：玩家自己拼的符卡。一张符卡 = 名字 + 谁来放 + 1～3 层弹幕，每层 7 个选项（都是小整数）。
## 界面在 screens/forge.gd，试着躲一次在 forgetrial.gd。符卡码是一行能直接发给朋友的文字。

const EM := ["圆环", "朝你撒", "螺旋", "花瓣", "方阵", "天上掉", "两侧来", "万花筒", "布阵", "飞轮", "画一幅"]
const SH := ["小圆弹", "大圆弹", "米粒弹", "小刀", "星弹", "蝶弹", "札弹", "人偶弹", "花瓣弹", "火焰弹", "冰晶弹", "音符弹", "鳞弹", "灵弹", "心弹"]
const CO := ["红", "蓝", "绿", "粉", "紫", "青", "白", "黄", "七色"]
const LV := ["很少", "少", "适中", "多", "很多"]
const SP := ["很慢", "慢", "适中", "快", "很快"]
const GA := ["很稀", "稀", "适中", "密", "很密"]
const MV := ["直着飞", "往左拐", "往右拐", "左右交错", "越飞越快", "越飞越慢", "停一下再飞", "停住再瞄你", "碰边弹回", "半路炸开"]
const ROWS := [["怎么放", EM], ["弹种", SH], ["颜色", CO], ["颗数", LV], ["速度", SP], ["密度", GA], ["怎么飞", MV]]
const PIC := 10          # EM 里「画一幅」排第几：照 card.pic 的 8×8 小画摆弹，整幅一起飞
const PIC_SIZE := ["很小", "小", "适中", "大", "很大"]   # 「画一幅」时，颗数那一行改成大小
const _STEP := [5.0, 6.0, 7.0, 8.5, 10.0]
## 现成的小画：每个数字是一颗弹的颜色（0红 1蓝 2绿 3粉 4紫 5青 6白 7黄），点是空的
const PICS := [
	["心", "........|.33..33.|33333333|33633333|.333333.|..3333..|...33...|........"],
	["猫", "6......6|66....66|66666666|60666066|66666666|66633666|.666666.|........"],
	["星", "...77...|...77...|77777777|.777777.|..7777..|.777777.|.77..77.|........"],
	["蝴蝶", "44....44|44466444|44766744|.446644.|..4664..|.446644.|.44..44.|........"],
	["花", "..3333..|.337733.|33777733|33777733|.337733.|..3333..|...2....|..22...."],
	["阴阳玉", "..6666..|.666600.|66066000|66660000|66600000|66000600|.600000.|..0000.."],
	["鱼", "........|..555..5|.5555.55|56555555|55555555|.5555.55|..555..5|........"],
	["伞", "...4....|..4444..|.444444.|44444444|4..6..4.|...6....|...6.0..|...000.."],
	["青蛙", "22....22|26222262|22222222|22222222|20000002|22222222|.222222.|22....22"],
	["火箭", "6......6|66.00.66|.666666.|.661166.|.666666.|..6666..|..6666..|...00..."],
	["雪人", "..4444..|..4444..|.666666.|.616616.|.667766.|66666666|66666666|.666666."],
	["骨头", "........|66....66|666..666|66666666|66666666|666..666|66....66|........"],
	["鸟居", "00000000|.000000.|..0..0..|.000000.|..0..0..|..0..0..|..0..0..|..0..0.."],
	["蘑菇", "..0000..|.006600.|00000060|06000000|00000600|..6666..|..6666..|..6666.."],
	["笑脸", "..7777..|.777777.|77077077|77777777|70777707|77000077|.777777.|..7777.."],
	["月亮", "..7777..|.777....|777.....|777.....|777.....|7777...7|.7777777|..7777.."],
]
const MAX_LAYERS := 3
const MAX_DENSE := 100   # 超过就不能试躲
const KEEP := 12         # 最多存几张

const _COUNT := [6, 10, 16, 24, 34]
const _SPEED := [34.0, 46.0, 60.0, 76.0, 94.0]
const _GAP := [1.7, 1.2, 0.8, 0.52, 0.34]

const PRE := ["梦符", "恋符", "星符", "月符", "花符", "蝶符", "夜符", "冥符", "光符", "幻符", "风符", "水符", "魔符", "秘术", "奇迹", "禁忌", "永符", "鬼符", "雪符", "樱符", "灯符", "歌符"]
const T1 := ["不眠的", "停住的", "满月下的", "倒映的", "一千零一夜的", "打烊之后的", "没有尽头的", "忘了回家的", "半夜三点的", "偷偷绽放的", "迷路的", "刚睡醒的", "看不见的", "第八天的", "掉进湖里的", "逆流的"]
const T2 := ["萤火虫", "花瓣雨", "流星群", "时钟塔", "纸灯笼", "万花筒", "游行队伍", "夜行列车", "月见团子", "蝴蝶梦", "回声", "水面", "风铃", "旧电影", "猫的集会", "烟花大会"]

# ---------------------------------------------------------------- 生成与读写
static func fresh() -> Dictionary:
	return {"name": "梦符「不眠的萤火虫」", "who": "reimu", "layers": [[0, 2, 3, 2, 2, 2, 0]]}

static func random_name(r: RandomNumberGenerator) -> String:
	return "%s「%s%s」" % [PRE[r.randi() % PRE.size()], T1[r.randi() % T1.size()], T2[r.randi() % T2.size()]]

## 能当「出题人」的：图鉴里见过、又有对手立绘的人
static func casters() -> Array:
	var out := []
	for id in Db.BOSSES:
		var w: String = Db.BOSSES[id].tex.trim_prefix("c_").trim_suffix("_0")
		if not out.has(w) and G.meta.seen.get(w, false) and ResourceLoader.exists("res://assets/sprites/p_%s.png" % w):
			out.append(w)
	for w in Db.CHARS:
		if not out.has(w) and G.meta.seen.get(w, false):
			out.append(w)
	return out if not out.is_empty() else ["reimu"]

## 场上的小人：琪露诺这样会扇翅膀的，图名后面带 _0
static func tex(w: String) -> String:
	return "c_%s_0" % w if ResourceLoader.exists("res://assets/sprites/c_%s_0.png" % w) else "c_" + w

static func who_name(w: String) -> String:
	for id in Db.BOSSES:
		if Db.BOSSES[id].tex.trim_suffix("_0") == "c_" + w:
			return Db.BOSSES[id].name
	return Db.CHARS[w].name if Db.CHARS.has(w) else "？"

static func random_card(r: RandomNumberGenerator, who := "") -> Dictionary:
	var c := {"name": random_name(r), "who": who if who != "" else casters()[r.randi() % casters().size()], "layers": []}
	var n := 2 if r.randf() < 0.6 else 3
	for i in 30:
		c.layers = []
		for k in n:
			c.layers.append([r.randi() % PIC, r.randi() % SH.size(), r.randi() % CO.size(), r.randi_range(1, 4), r.randi_range(0, 3), r.randi_range(1, 4), r.randi() % MV.size()])
		var d := dense(c)
		if d >= 45 and d <= 85:   # 太空的没意思，太满的躲不过
			break
	while dense(c) > MAX_DENSE:
		c.layers.pop_back()
	if r.randf() < 0.3:   # 三成机会：第一层换成一幅现成的小画，其余的留一层陪衬
		c["pic"] = PICS[r.randi() % PICS.size()][1].replace("|", "")
		c.layers = [[PIC, 0, 8, r.randi_range(1, 3), r.randi_range(1, 3), r.randi_range(2, 3), 0 if r.randf() < 0.7 else r.randi() % MV.size()], c.layers[-1]]
		if dense(c) > MAX_DENSE:
			c.layers.pop_back()
		if dense(c) > MAX_DENSE:
			c.layers[0][6] = 0
			c.layers[0][5] = 2
	return c

## 今天的符卡：同一天所有人都一样。出题人从固定的名单里挑，和图鉴看过多少无关
static func daily(date: String) -> Dictionary:
	var r := RandomNumberGenerator.new()
	r.seed = hash("forge" + date)
	var all := []
	for id in Db.LOOT:
		var w: String = Db.BOSSES[id].tex.trim_prefix("c_").trim_suffix("_0")
		if not all.has(w):
			all.append(w)
	return random_card(r, all[r.randi() % all.size()])

## 每秒出多少颗，折成 0～100 多的数
static func layer_dense(l: Array, cells := 36) -> float:
	var n: float = _COUNT[l[3]]
	var g: float = _GAP[l[5]]
	var per := n / g
	match int(l[0]):
		1: per = ceilf(n / 3.0) / (g * 0.7)
		2: per = (2.0 + l[3]) / (g * 0.16)
		3: per = n * 1.5 / (g * 1.3)
		4: per = n / (g * 1.1)
		5, 6: per = n / g * 0.5
		7: per = 2.0 * (1.0 + int(l[3]) / 2) / (g * 0.12)
		8: per = 5.0 * ceilf(n / 6.0) / (g * 1.5)
		9: per = n / (g * 1.4)
		PIC: per = cells / (g * 1.6)
	return per * (2.4 if int(l[6]) == 9 else 1.3 if int(l[6]) in [5, 8] else 1.0) * (1.25 if int(l[1]) == 1 else 1.0)

static func dense(c: Dictionary) -> int:
	var s := 0.0
	for l in c.layers:
		s += layer_dense(l, cells(c))
	return int(round(s / 1.3))

## 这张符卡的小画（64 个字，一行 8 个）；没画过就用一颗心
static func pic(c: Dictionary) -> String:
	return c.get("pic", PICS[0][1].replace("|", ""))

static func cells(c: Dictionary) -> int:
	return 64 - pic(c).count(".")

## 小画写进符卡码：连着的空格缩成一个字母（a=1 个，z=26 个）
static func pack(p: String) -> String:
	var out := ""
	var run := 0
	for i in p.length() + 1:
		if i < p.length() and p[i] == "." and run < 26:
			run += 1
			continue
		if run > 0:
			out += char(96 + run)
			run = 0
		if i < p.length():
			if p[i] == ".":
				run = 1
			else:
				out += p[i]
	return out

## 读不懂就返回空字
static func unpack(s: String) -> String:
	var out := ""
	for ch in s:
		if ch >= "0" and ch <= "7":
			out += ch
		elif ch >= "a" and ch <= "z":
			out += ".".repeat(ch.unicode_at(0) - 96)
		else:
			return ""
	return out if out.length() == 64 and out.count(".") < 64 else ""

const _D := "0123456789abcdefghijklmnopqrstuvwxyz"
static func _sum(s: String) -> String:
	return _D[absi(hash("yakou" + s)) % 36]

## 符卡码：【夜行符卡】梦符「不眠的萤火虫」#reimu#0232220#x
static func encode(c: Dictionary) -> String:
	var body := ""
	for l in c.layers:
		for v in l:
			body += _D[int(v)]
	if c.has("pic"):
		body += "~" + pack(c.pic)
	return "【夜行符卡】%s#%s#%s#%s" % [c.name, c.who, body, _sum(c.name + c.who + body)]

## 读不懂就返回空的
static func decode(s: String) -> Dictionary:
	var i := s.find("【夜行符卡】")
	if i < 0:
		return {}
	var p := s.substr(i + 6).strip_edges().split("#")
	if p.size() < 4 or p[0].length() < 1 or p[0].length() > 24:
		return {}
	var full: String = p[2]
	var body := full.get_slice("~", 0)
	if body.length() == 0 or body.length() % ROWS.size() != 0 or body.length() / ROWS.size() > MAX_LAYERS or p[3].left(1) != _sum(p[0] + p[1] + full):
		return {}
	if not p[1].is_valid_identifier() or not ResourceLoader.exists("res://assets/sprites/%s.png" % tex(p[1])):
		return {}
	var c := {"name": p[0], "who": p[1], "layers": []}
	if "~" in full:
		c["pic"] = unpack(full.get_slice("~", 1))
		if c.pic == "":
			return {}
	for k in body.length():
		if k % ROWS.size() == 0:
			c.layers.append([])
		var v := _D.find(body[k])
		if v < 0 or v >= ROWS[k % ROWS.size()][1].size():
			return {}
		c.layers[-1].append(v)
	return c

# ---------------------------------------------------------------- 弹幕
## st 是这张符卡自己的计时器（每次开始都是空的），at = 从哪里放，b 要有 bullets、player、field_h
## 地图上的试炼用：自己存的符卡里弹量够的随便挑一张；太稀的不算（不然等于白送奖励）
const NODE_DENSE := 40
static func for_node(r: RandomNumberGenerator) -> Dictionary:
	var l: Array = G.meta.get("forge", []).map(func(it): return decode(it.code)).filter(func(c): return not c.is_empty() and dense(c) >= NODE_DENSE and dense(c) <= MAX_DENSE and c.who != G.run.char)
	return {} if l.is_empty() else l[r.randi_range(0, l.size() - 1)]

## 地图上的试炼页面要的资料，和 Db.TRIALS 的一项同样的格式
static func trial_def(c: Dictionary) -> Dictionary:
	var w := who_name(c.who)
	return {"id": c.who, "who": w, "short": w, "tex": tex(c.who), "art": "ev_script", "pt": tex(c.who), "name": c.name, "goal": "dodge",
		"say": "这张符卡是你写的？那你自己来躲躲看。",
		"win": "作者本人，果然不一样。", "ok": "自己写的都会被打到啊。", "bad": "下次写之前，先想想躲的人。"}

static func step(c: Dictionary, st: Dictionary, t: float, dt: float, b, at: Vector2) -> void:
	st["pic"] = pic(c)
	for i in c.layers.size():
		_layer(c.layers[i], i, st, t, dt, b, at)
	var l: Array = st.get("turn", [])
	for x in l:   # 「停一下再飞」
		x[1] -= dt
		if x[1] <= 0.0 and not x[0].dead:
			if x[2] == 0:
				x[3] = x[0].vel
				x[0].vel = Vector2.ZERO
				x[2] = 1
				x[1] = 0.8
			else:
				x[0].vel = x[3]
				x[2] = 2
	if not l.is_empty():
		st["turn"] = l.filter(func(x): return x[2] < 2 and not x[0].dead)

static func _tick(st: Dictionary, key: String, iv: float, dt: float) -> bool:
	st[key] = st.get(key, iv * 0.5) - dt
	if st[key] <= 0.0:
		st[key] = maxf(-iv * 3.0, st[key] + iv)
		st[key + "n"] = st.get(key + "n", 0) + 1
		return true
	return false

static func _layer(l: Array, i: int, st: Dictionary, t: float, dt: float, b, at: Vector2) -> void:
	var g: float = _GAP[l[5]]
	var iv: float = g * [1.0, 0.7, 0.16, 1.3, 1.1, 1.0, 1.0, 0.12, 1.5, 1.4, 1.6][l[0]]
	var key := "k%d" % i
	if l[0] in [5, 6]:   # 一颗一颗来的
		iv = g / (_COUNT[l[3]] * 0.5)
	for q in 4:   # 间隔比一帧还短时，一帧里补几次
		if not _tick(st, key, iv, dt if q == 0 else 0.0):
			break
		_fire(l, i, int(st[key + "n"]), st, t, b, at)

static func _fire(l: Array, i: int, k: int, st: Dictionary, t: float, b, at: Vector2) -> void:
	var n: int = _COUNT[l[3]]
	var sp: float = _SPEED[l[4]]
	var pp: Vector2 = b.player.position
	var off := k * 2.39996 + i   # 黄金角，永远不会排成一条缝
	match int(l[0]):
		0:
			for j in n:
				_put(l, k, j, st, b, at, Vector2.from_angle(off + TAU * j / n) * sp)
		1:
			var m := ceili(n / 3.0)
			var a := (pp - at).angle() + randf_range(-0.06, 0.06)
			for j in m:
				_put(l, k, j, st, b, at, Vector2.from_angle(a + (j - (m - 1) / 2.0) * minf(0.24, 1.3 / m)) * sp * 1.15)
		2:
			var arms: int = 2 + l[3]
			for j in arms:
				_put(l, k, j, st, b, at, Vector2.from_angle(k * 0.21 + TAU * j / arms) * sp)
		3:
			var m3 := int(n * 1.5)
			for j in m3:
				var a3 := TAU * j / m3
				_put(l, k, j, st, b, at, Vector2.from_angle(a3 + off) * sp * (0.65 + 0.55 * absf(sin(a3 * 2.5))))
		4:
			var e := maxi(2, n / 4)
			for s in 4:
				for j in e:
					var v := Vector2(1.0, -1.0 + 2.0 * j / e).rotated(off + PI / 2.0 * s)
					_put(l, k, j, st, b, at + v * 8.0, v * sp * 0.85)
		5:
			_put(l, k, k, st, b, Vector2(randf_range(4.0, G.FIELD_W - 4.0), -4.0), Vector2(randf_range(-8.0, 8.0), sp))
		6:
			var left := k % 2 == 0
			_put(l, k, k, st, b, Vector2(-4.0 if left else G.FIELD_W + 4.0, randf_range(30.0, b.field_h * 0.86)), Vector2((1.0 if left else -1.0) * sp * 0.8, randf_range(4.0, 16.0)))
		7:
			var pr: int = 1 + l[3] / 2
			for j in pr:
				for s in [1.0, -1.0]:
					var a7: float = PI / 2.0 + s * (k * 0.17 + TAU * j / pr)
					_put(l, k, j, st, b, at, Vector2.from_angle(a7) * sp)
		8:
			for j in ceili(n / 6.0):   # 半空中摆几个阵眼，过一会儿一起张开
				var c := Vector2(randf_range(24.0, G.FIELD_W - 24.0), randf_range(24.0, b.field_h * 0.45))
				if c.distance_to(pp) < 50.0:
					continue
				for q in 5:
					var bl = _put(l, k, j, st, b, c + Vector2.from_angle(TAU * q / 5.0 + off) * 7.0, Vector2.from_angle(TAU * q / 5.0 + off) * sp * 0.8)
					Spells.hold(bl, 0.7)
		9:
			for j in n:
				var a9 := TAU * j / n + off
				_put(l, k, j, st, b, at + Vector2.from_angle(a9) * 26.0, Vector2.from_angle(a9 + 1.15 * (1.0 if k % 2 == 0 else -1.0)) * sp)

		PIC:   # 先在身边摆好，停一下，再整幅飞过来；朝你、偏左、偏右轮着来
			var ps: String = st.pic
			var dv := Vector2.from_angle((pp - at).angle() + [0.0, 0.5, -0.5][k % 3] + randf_range(-0.12, 0.12)) * sp * 0.85
			for j in 64:
				if ps[j] != ".":
					Spells.hold(_put(l, k, j, st, b, at + Vector2(j % 8 - 3.5, j / 8 - 3.5) * _STEP[l[3]], dv, int(ps[j])), 0.45)

static func _put(l: Array, k: int, j: int, st: Dictionary, b, pos: Vector2, vel: Vector2, own := -1):
	var col: int = l[2] if l[2] < 8 else own if own >= 0 else (k + j) % 8
	var mv: int = l[6]
	if mv == 5:
		vel *= 1.7
	elif mv == 4:
		vel *= 0.45
	var bl = b.bullets.add(pos, vel, int(l[1]), col)
	if bl == null:
		return null
	match mv:
		1: bl.w = -0.32
		2: bl.w = 0.32
		3: bl.w = 0.4 if k % 2 == 0 else -0.4
		4:
			bl.acc = bl.vel * 1.1
			bl.maxs = bl.vel.length() * 3.6
		5:
			bl.drag = 0.55
			bl.life = 6.0
		6: st.get_or_add("turn", []).append([bl, 0.6, 0, Vector2.ZERO])
		7:
			bl.tag = "sa"
			bl.go_spread = randf_range(-0.25, 0.25)
		8: bl.bounce = 2
		9:
			bl.split = 1.1
			bl.split_n = 3
			bl.split_spread = 1.1
	return bl
