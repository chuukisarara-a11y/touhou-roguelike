extends Node2D
## 夜市（v0.98）：地图上的一种房间，五个摊子里今晚来三个，挑一个玩，二十秒左右的小游戏，赢到什么拿什么。
## 翻牌（记位置）、捞金鱼（按住拖动）、打靶（点一下开枪）、叠团子（看准了放）、烤八目鳗（同时看四串的火候）。手感和弹幕完全不同，路上换换口味。

const STALLS := {
	"cards": {"name": "翻牌", "who": "tewi", "owner": "因幡帝", "short": "记位置，翻一样的两张", "say": "先给你看两眼。翻错三次，就收摊啦！",
		"how": "记住 12 张牌的位置，翻出一样的两张就归你。翻错 3 次结束"},
	"fish": {"name": "捞金鱼", "who": "wakasagi", "owner": "若鹭姬", "short": "按住拖动，用纸网罩鱼", "say": "轻一点捞……它们都有名字的。",
		"how": "按住屏幕把纸网放进水里，罩住金鱼一小会儿就捞到。网在水里会慢慢破，松手能省着用"},
	"gun": {"name": "打靶", "who": "reisen", "owner": "铃仙", "short": "点一下开枪，打中就归你", "say": "六发木塞。打中什么，拿走什么。",
		"how": "点一下，木塞就从那里往上飞。奖品在动，要打它前面一点；近的会挡住远的"},
	"tower": {"name": "叠团子", "who": "ringo", "owner": "铃瑚", "short": "看准了点一下，越叠越高", "say": "月见团子就要高高地堆。掉下来的……我会负责吃掉。",
		"how": "团子在上面左右晃，点一下放下来，叠在前一个上面。叠歪了会滑下去，掉 3 个就结束。放在正中间，钱更多"},
	"grill": {"name": "烤八目鳗", "who": "mystia", "owner": "米斯蒂娅", "short": "看火候，烤成金黄就拿走", "say": "客人都坐满啦！帮我看一会儿火，别烤焦了哦～",
		"how": "四串一起烤，快慢不一样。下面的指针走到金色那一格时点它，正好在中间更值钱。没熟就拿或者烤焦，坏 3 串就结束"},
}
## 牌面：[编号, 贴图, 奖品的说法, 奖励]
const PAIRS := [
	["coin", "fr_dango", "团子：10 钱", ["money", 10]], ["daruma", "fr_daruma", "达摩：15 钱", ["money", 15]], ["neko", "fr_neko", "招财猫：20 钱", ["money", 20]],
	["heart", "fr_omamori", "御守：回 1 心", ["heal", 1]], ["lamp", "gd_lantern", "灯笼：符卡槽充满", ["bomb"]], ["mallet", "gd_mallet", "小槌：改造一张符札", ["mod"]],
]
const MISS := 3
const PEEK := 3.0
## 鱼：[贴图, 几钱, 速度, 要罩住几秒]
const FISH := [["fr_fish0", 5, 26.0, 0.6], ["fr_fish1", 9, 38.0, 0.75], ["fr_fish2", 0, 56.0, 0.85]]   # 金色的：强化一张攻符
const NET_R := 15.0
const FISH_T := 25.0
const SHOTS := 6
const LAYERS := 10       # 叠团子
const DROPS := 3
const STEP := 15.0
const LEAN := 12.0       # 和前一个差多少还站得住
const LAYER_WIN := {5: ["gd_lantern", "五层！符卡槽充满", ["bomb"]], 8: ["fr_omamori", "八层！回 1 心", ["heal", 1]], 10: ["gd_mallet", "十层！改造一张符札", ["mod"]]}
const GRILL_T := 24.0    # 烤八目鳗
const DONE := [0.66, 0.89]
const BEST := [0.74, 0.83]
const GOOD_ACH := 18
## 靶：[贴图, 说法, 奖励, 半宽]
const PRIZES := {
	"dango": ["fr_dango", "团子：8 钱", ["money", 8], 8.0], "daruma": ["fr_daruma", "达摩：14 钱", ["money", 14], 9.0], "neko": ["fr_neko", "招财猫：22 钱", ["money", 22], 9.0],
	"omamori": ["fr_omamori", "御守：回 1 心", ["heal", 1], 7.0], "gift": ["fr_gift", "礼盒：一件宝具", ["relic", 0], 9.0],
}

var game := ""
var t := 0.0
var over := -1.0         # 玩完以后过了多久
var won := []            # 赢到的：[贴图, 说法, 奖励]
var cards := []          # 翻牌：[第几种, 翻开的程度 0～1, 已经拿走]
var open_ids := []
var miss := 0
var wait_t := 0.0
var net := Vector2.ZERO  # 捞金鱼
var wet := false
var hp := 1.0
var fish := []           # {p, v, k 种类, on 罩住多久, got}
var caught := 0
var left := SHOTS        # 打靶
var tg := []             # {k 种类, row, x, hit}
var corks := []          # [位置]
var hits := 0
var gun_x := 100.0
var tower := []          # 叠团子：每一个的 x
var ball := {}           # 正在往下掉的：{x, y, v, c, off 滑下去的方向}
var drops := 0
var swing := 0.0
var eels := []           # 烤八目鳗：{k 熟到几成, v 快慢, gone 拿走以后过了多久, how}
var good := 0
var spoil := 0
var pick := []           # 今晚来的三家
var _pops := []          # 飘字：[位置, 字, 过了多久]
var _choices := []
var _nodes := []
var _done := false
var _finger := -1

func _ready() -> void:
	UI.backdrop(self)
	UI.status(self)
	net = Vector2(G.FIELD_W / 2.0, G.field_h() * 0.6)
	var ids := STALLS.keys()
	while pick.size() < 3:
		pick.append(ids.pop_at(G.rng.randi_range(0, ids.size() - 1)))
	_ask()

## 背景上拼出今晚来的三家
func _scene() -> void:
	UI.low(self)
	_nodes.append(UI.picture(self, "ev_fairbg", 22))
	for i in 3:
		var s := UI.picture(self, "fr_st_" + pick[i], 46)
		s.position.x = roundf(G.FIELD_W / 2.0 + (i - 1) * 60.0 - s.texture.get_width() / 2.0)
		_nodes.append(s)

func _ask() -> void:
	_scene()
	_nodes.append(UI.label(self, "夜市", 90, 12, Color(1, 0.85, 0.5)))
	_nodes.append(UI.label(self, "夜太长了，有人摆起了摊。挑一样玩。", 107, 10, Color(0.9, 0.9, 1.0), 4))
	var y := 126.0
	for id in pick:
		var d: Dictionary = STALLS[id]
		var sid: String = id
		y = _opt("%s（%s）\n%s" % [d.name, d.owner, d.short], y, func(): _intro(sid))
	_opt("不玩了，继续赶路", minf(y, UI.room() - 32.0), func(): G.main.node_done())

func _opt(txt: String, y: float, cb: Callable) -> float:
	var b := UI.button(self, txt, y, cb, 28.0)
	_nodes.append(b)
	_choices.append(cb)
	return y + b.size.y + 4.0

func _clear() -> void:
	for n in _nodes:
		n.queue_free()
	_nodes.clear()
	_choices.clear()

## 先说清楚怎么玩，点了「开始」才开始
func _intro(id: String) -> void:
	var d: Dictionary = STALLS[id]
	var ov := UI.Overlay.new(d.name, 100.0 + UI.text_h(d.how, G.FIELD_W - 24.0) + UI.text_h(d.say, G.FIELD_W - 60.0))
	add_child(ov)
	ov.add_label(d.how)
	ov.add_label("%s：「%s」" % [d.owner, d.say], Color(1, 0.88, 0.65))
	ov.add_button("开始", func():
		ov.queue_free()
		start(id), 28.0)

func start(id: String) -> void:
	if game != "":
		return
	_clear()
	UI.low(self, false)   # 玩的时候用满整块屏幕
	game = id
	t = 0.0
	G.save_run("map", {})   # 已经开始玩了：中途退出就当玩过，不能反复重来
	_nodes.append(UI.label(self, "%s · %s" % [STALLS[id].name, STALLS[id].owner], 28, 12, Color(1, 0.88, 0.55)))
	Au.sfx("card")
	match id:
		"cards":
			var ks := []
			for i in PAIRS.size():
				ks.append_array([i, i])
			for i in range(ks.size() - 1, 0, -1):
				var j := G.rng.randi_range(0, i)
				var tmp = ks[i]
				ks[i] = ks[j]
				ks[j] = tmp
			for k in ks:
				cards.append([k, 1.0, false])
		"fish":
			for i in 9:
				_add_fish(0 if i < 5 else 1 if i < 8 else 2)
		"gun":
			var rows := [["dango", "daruma", "dango", "daruma"], ["neko", "omamori", "neko"], ["gift", "omamori"]]
			for r in 3:
				for i in rows[r].size():
					tg.append({"k": rows[r][i], "row": r, "x": (G.FIELD_W + 40.0) * i / rows[r].size(), "hit": -1.0})
		"grill":
			for i in 4:
				eels.append(_eel(0.12 * i))

func pool() -> Rect2:
	return Rect2(8, 50, G.FIELD_W - 16.0, G.field_h() - 50.0 - 40.0)

func _add_fish(k: int) -> void:
	var r := pool().grow(-14.0)
	fish.append({"p": Vector2(randf_range(r.position.x, r.end.x), randf_range(r.position.y, r.end.y)), "v": Vector2.from_angle(randf() * TAU) * FISH[k][2], "k": k, "on": 0.0, "got": -1.0, "turn": randf_range(-1.0, 1.0)})

func card_rect(i: int) -> Rect2:
	var gap := 8.0
	var w := 38.0
	var x0 := (G.FIELD_W - w * 4.0 - gap * 3.0) / 2.0
	var hh := minf(62.0, (G.field_h() - 120.0) / 3.0)
	return Rect2(x0 + (i % 4) * (w + gap), 60.0 + (i / 4) * (hh + 10.0), w, 48.0)

func row_y(r: int) -> float:
	return G.field_h() * [0.52, 0.37, 0.24][r]

func tg_pos(o: Dictionary) -> Vector2:
	return Vector2(fposmod(o.x, G.FIELD_W + 40.0) - 20.0, row_y(o.row))

func _win(tex: String, say: String, op: Array, at: Vector2) -> void:
	won.append([tex, say, op])
	_pops.append([at, say, 0.0])

func _process(dt: float) -> void:
	if game == "":
		return
	dt = minf(dt, 0.05)
	t += dt
	for p in _pops:
		p[2] += dt
	_pops = _pops.filter(func(p): return p[2] < 1.3)
	if over >= 0.0:
		over += dt
		if over > 1.1 and not _done:
			_result()
	else:
		call("_t_" + game, dt)
	queue_redraw()

func _end() -> void:
	if over < 0.0:
		over = 0.0
		wet = false
		Au.sfx("win" if not won.is_empty() else "deny", -4.0)

func _t_cards(dt: float) -> void:
	for i in cards.size():
		var c: Array = cards[i]
		var up: bool = t < PEEK or c[2] or open_ids.has(i)
		c[1] = move_toward(c[1], 1.0 if up else 0.0, dt * 6.0)
	if wait_t > 0.0:
		wait_t -= dt
		if wait_t <= 0.0:
			open_ids.clear()
			if miss >= MISS:
				_end()
	if cards.all(func(c): return c[2]):
		_end()

func _flip(i: int) -> void:
	if t < PEEK or wait_t > 0.0 or cards[i][2] or open_ids.has(i):
		return
	open_ids.append(i)
	Au.sfx("card", -4.0, 0.0, 1.2)
	if open_ids.size() < 2:
		return
	var a: int = open_ids[0]
	if cards[a][0] == cards[i][0]:
		cards[a][2] = true
		cards[i][2] = true
		open_ids.clear()
		var p: Array = PAIRS[cards[i][0]]
		_win(p[1], p[2], p[3], card_rect(i).get_center())
		Au.sfx("coin", 2.0)
	else:
		miss += 1
		wait_t = 0.8
		Au.sfx("deny", -8.0)

func _t_fish(dt: float) -> void:
	var r := pool().grow(-10.0)
	if wet:
		hp -= dt * 0.055
	var held := false
	for f in fish:
		if f.got >= 0.0:
			f.got += dt
			continue
		var fd: Array = FISH[f.k]
		if randf() < dt * 0.8:
			f.turn = randf_range(-1.6, 1.6)
		f.v = f.v.rotated(f.turn * dt)
		var near: float = f.p.distance_to(net)
		var fast := 1.0
		if wet and near < 42.0 and near > 0.1:   # 看见网会慢慢躲开；已经罩住了就跑不快
			var away: Vector2 = (f.p - net).normalized()
			f.v = f.v.lerp(away * fd[2], minf(1.0, dt * 1.6))
			fast = 0.55 if near < NET_R else 1.25
		f.p += f.v * fast * dt
		if f.p.x < r.position.x and f.v.x < 0.0 or f.p.x > r.end.x and f.v.x > 0.0:
			f.v.x = -f.v.x
		if f.p.y < r.position.y and f.v.y < 0.0 or f.p.y > r.end.y and f.v.y > 0.0:
			f.v.y = -f.v.y
		if wet and near < NET_R:
			held = true
			f.on += dt
			if f.on >= fd[3]:
				f.got = 0.0
				caught += 1
				hp -= 0.035
				if f.k == 2:
					_win("fr_fish2", "金色的：强化一张攻符", ["upgrade"], f.p)
				else:
					_win(fd[0], "%d 钱" % fd[1], ["money", fd[1]], f.p)
				Au.sfx("water", -2.0, 0.0, 1.3)
				if f.k < 2:
					_add_fish.call_deferred(f.k)
		else:
			f.on = maxf(0.0, f.on - dt)
	if held:
		hp -= dt * 0.02
	fish = fish.filter(func(f): return f.got < 0.5)
	if hp <= 0.0 or t > FISH_T:
		if hp <= 0.0:
			_pops.append([net, "网破了", 0.0])
		_end()

func _t_gun(dt: float) -> void:
	for o in tg:
		if o.hit >= 0.0:
			o.hit += dt
		else:
			o.x += [30.0, -42.0, 58.0][o.row] * dt
	for c in corks:
		c[0].y -= 330.0 * dt
		for o in tg:
			var p := tg_pos(o)
			if o.hit < 0.0 and absf(c[0].y - p.y) < 13.0 and absf(c[0].x - p.x) < PRIZES[o.k][3] + 3.0:
				o.hit = 0.0
				c[0].y = -99.0
				hits += 1
				var d: Array = PRIZES[o.k]
				_win(d[0], d[1], d[2], p)
				Au.sfx("coin", 2.0)
				break
	corks = corks.filter(func(c): return c[0].y > 40.0)
	if left <= 0 and corks.is_empty():
		_end()
	elif t > 40.0:
		_end()

## 团子从上面晃过去，越高晃得越快
func swing_x() -> float:
	return G.FIELD_W / 2.0 + sin(swing) * 56.0

func base_y() -> float:
	return G.field_h() - 72.0

## 第 i 个团子现在在哪：叠得越歪，整摞晃得越厉害
func layer_pos(i: int) -> Vector2:
	var lean := 0.0
	for k in range(1, tower.size()):
		lean += absf(tower[k] - tower[k - 1])
	return Vector2(tower[i] + sin(t * 1.8) * minf(0.55, lean * 0.012) * i, base_y() - i * STEP)

func _t_tower(dt: float) -> void:
	swing += dt * (1.6 + 0.14 * tower.size())
	if ball.is_empty():
		if tower.size() >= LAYERS or drops >= DROPS or t > 45.0:
			_end()
		return
	ball.v += 900.0 * dt
	ball.y += ball.v * dt
	if ball.off != 0.0:   # 滑下去了
		ball.x += ball.off * 70.0 * dt
		if ball.y > G.field_h() + 20.0:
			ball = {}
		return
	var n := tower.size()
	var top: float = base_y() - n * STEP
	if ball.y < top:
		return
	var under: float = G.FIELD_W / 2.0 if n == 0 else layer_pos(n - 1).x
	var d: float = ball.x - under
	if absf(d) > (24.0 if n == 0 else LEAN):
		ball.off = signf(d)
		ball.v = -90.0
		drops += 1
		_pops.append([Vector2(ball.x, top), "滑下去了", 0.0])
		Au.sfx("deny", -4.0)
		return
	var fine := absf(d) <= 3.5 and n > 0
	tower.append(ball.x if n == 0 else tower[n - 1] + (0.0 if fine else d))
	ball = {}
	won.append(["fr_dango", "", ["money", 7 if fine else 4]])
	_pops.append([Vector2(under, top - 4.0), "正中！7 钱" if fine else "4 钱", 0.0])
	Au.sfx("coin" if fine else "card", 0.0, 0.0, 1.0 + 0.06 * n)
	if LAYER_WIN.has(n + 1):
		var w: Array = LAYER_WIN[n + 1]
		_win(w[0], w[1], w[2], Vector2(under, top - 20.0))
		Au.sfx("power")

func _drop() -> void:
	if t > 0.3 and ball.is_empty() and tower.size() < LAYERS and drops < DROPS:
		ball = {"x": swing_x(), "y": 78.0, "v": 60.0, "c": tower.size() % 3, "off": 0.0}
		Au.sfx("click", -4.0)

func _eel(k: float) -> Dictionary:
	return {"k": k, "v": randf_range(0.14, 0.26), "gone": -1.0, "how": 0}

func eel_x(i: int) -> float:
	return 100.0 + (i - 1.5) * 44.0

func grill_y() -> float:
	return G.field_h() * 0.5

func _t_grill(dt: float) -> void:
	for i in eels.size():
		var e: Dictionary = eels[i]
		if e.gone >= 0.0:
			e.gone += dt
			if e.gone > 0.55:
				eels[i] = _eel(0.0)
			continue
		e.k += e.v * dt
		if e.k >= 1.0:
			_take(i)
	if spoil >= DROPS or t > GRILL_T:
		_end()

func _take(i: int) -> void:
	var e: Dictionary = eels[i]
	if e.gone >= 0.0 or t < 0.3:
		return
	e.gone = 0.0
	var at := Vector2(eel_x(i), grill_y() - 24.0)
	if e.k < DONE[0] or e.k > DONE[1]:
		spoil += 1
		e.how = 0
		_pops.append([at, "还没熟" if e.k < DONE[0] else "焦了", 0.0])
		Au.sfx("deny", -4.0)
		return
	var fine: bool = e.k >= BEST[0] and e.k <= BEST[1]
	e.how = 2 if fine else 1
	good += 1
	won.append(["fr_eel2", "", ["money", 4 if fine else 2]])
	_pops.append([at, "刚刚好！4 钱" if fine else "2 钱", 0.0])
	Au.sfx("coin", 0.0, 0.0, 1.15 if fine else 1.0)
	if good == 10:
		_win("fr_omamori", "客人请你吃一串：回 1 心", ["heal", 1], Vector2(100, grill_y() - 50.0))
		Au.sfx("heal")

func _shoot(x: float) -> void:
	if left <= 0 or t < 0.3 or not corks.is_empty() and corks[-1][0].y > G.field_h() * 0.62:
		return
	left -= 1
	gun_x = clampf(x, 10.0, G.FIELD_W - 10.0)
	corks.append([Vector2(gun_x, G.field_h() - 62.0)])
	Au.sfx("shoot", 4.0, 0.0, 0.7)

func _unhandled_input(ev: InputEvent) -> void:
	if game == "" or over >= 0.0:
		return
	if ev is InputEventScreenTouch and ev.pressed:
		match game:
			"cards":
				for i in cards.size():
					if card_rect(i).grow(3.0).has_point(ev.position):
						_flip(i)
			"fish":
				if _finger < 0 and pool().grow(6.0).has_point(ev.position):
					_finger = ev.index
					net = _net_at(ev.position)
					wet = true
					Au.sfx("water", -8.0)
			"gun":
				_shoot(ev.position.x)
			"tower":
				_drop()
			"grill":
				if absf(ev.position.y - grill_y()) < 80.0:
					var i := clampi(roundi((ev.position.x - 100.0) / 44.0 + 1.5), 0, 3)
					_take(i)
	elif ev is InputEventScreenTouch and ev.index == _finger:
		_finger = -1
		wet = false
	elif ev is InputEventScreenDrag and ev.index == _finger:
		net = _net_at(ev.position)

## 纸网放在手指上方一点，手指才不会挡住鱼
func _net_at(p: Vector2) -> Vector2:
	var r := pool()
	return Vector2(clampf(p.x, r.position.x, r.end.x), clampf(p.y - 26.0, r.position.y, r.end.y))

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		wet = false
		_finger = -1

## 赢到的合在一起：钱加总，其他一件一件给
func ops() -> Array:
	var out := []
	var money := 0
	for w in won:
		if w[2][0] == "money":
			money += w[2][1]
		else:
			out.append(w[2])
	return ([["money", money]] if money > 0 else []) + out

func _result() -> void:
	_done = true
	_clear()
	var d: Dictionary = STALLS[game]
	var perfect: bool = {"cards": miss == 0 and won.size() == PAIRS.size(), "fish": caught >= 10, "gun": hits >= SHOTS, "tower": tower.size() >= LAYERS and drops == 0, "grill": good >= GOOD_ACH and spoil == 0}[game]
	_note(perfect)
	var lines := Ops.apply(ops())
	Quest.add("fair", 1)
	G.save_run("map", {})
	var say := {"cards": ["一张都没翻错？……你是不是在牌背上做记号了！", "还行嘛。下次我换大一点的牌。", "今天的运气全留在我这边啦！"],
		"fish": ["十、十条……请好好养它们……", "这几条就拜托你了。它们喜欢吃饭粒。", "没关系，它们也想多玩一会儿。"],
		"gun": ["六发全中……你要不要来我们部队？", "准头不错。剩下的奖品我收回去了。", "……枪没有问题。真的没有问题。"],
		"tower": ["十层，一个都没掉……那我吃什么？", "堆得不错。掉下来的我已经吃掉了。", "没关系，全都在我肚子里了。"],
		"grill": ["火候完美！明天也来帮忙，好不好？", "谢谢！客人们都吃得很开心～", "呜……这一炉，喂鸟好了。"]}
	var i := 0 if perfect else 1 if won.size() > 0 else 2
	_scene()
	var did: String = {"cards": "翻开 %d 对" % won.size(), "fish": "捞到 %d 条" % caught, "gun": "打中 %d 发" % hits, "tower": "叠了 %d 层" % tower.size(), "grill": "烤好 %d 串" % good}[game]
	UI.label(self, "%s：%s" % [d.name, did], 90, 12, Color(1, 0.85, 0.5))
	var l := UI.label(self, "%s：「%s」" % [d.owner, say[game][i]], 108, 12, Color(0.92, 0.92, 1.0), 10)
	var y := 108.0 + l.size.y + 8.0
	var got := UI.label(self, "\n".join(lines) if not lines.is_empty() else "什么都没有拿到。", y, 12, Color(1, 0.9, 0.55), 10)
	y += got.size.y + 10.0
	game = ""
	queue_redraw()
	_opt("继续", minf(y, UI.room() - 34.0), func(): G.main.node_done())

func _note(perfect: bool) -> void:
	if G.bot:
		return
	var m: Dictionary = G.meta.get_or_add("fair", {})
	m[game] = int(m.get(game, 0)) + 1
	if m.size() >= 3:
		G.ach("fair3")
	if m.size() >= STALLS.size():
		G.ach("fair5")
	if perfect:
		G.ach("fair_" + game)
	G.save_meta()

## —— 画 ——
func _tex(n: String, p: Vector2, c := Color.WHITE, k := 1.0) -> void:
	var tx := G.tex(n)
	var s := tx.get_size() * k
	draw_texture_rect(tx, Rect2(p - s / 2.0, s), false, c)

func _draw() -> void:
	if game == "":
		return
	call("_d_" + game)
	for p in _pops:
		var k: float = p[2] / 1.3
		var w := G.font10.get_string_size(p[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		var at := Vector2(clampf(p[0].x - w / 2.0, 3.0, G.FIELD_W - w - 3.0), p[0].y - 16.0 - k * 14.0).round()
		draw_string_outline(G.font10, at, p[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, 4, Color(0.05, 0.03, 0.1, 1.0 - k * k))
		draw_string(G.font10, at, p[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(1, 0.92, 0.6, 1.0 - k * k))

func _foot(s: String) -> void:
	var w := G.font10.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
	draw_string(G.font10, Vector2((G.FIELD_W - w) / 2.0, G.field_h() - 12.0).round(), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.85, 0.85, 1.0))

func _d_cards() -> void:
	for i in cards.size():
		var c: Array = cards[i]
		var r := card_rect(i)
		var k: float = absf(c[1] * 2.0 - 1.0)   # 翻面：横向压扁再打开
		var p := r.get_center()
		var a := 0.35 if c[2] and not open_ids.has(i) else 1.0
		draw_set_transform(p, 0.0, Vector2(maxf(0.05, k), 1.0))
		_tex("fr_face" if c[1] > 0.5 else "fr_back", Vector2.ZERO, Color(1, 1, 1, a))
		if c[1] > 0.5:
			_tex(PAIRS[c[0]][1], Vector2.ZERO, Color(1, 1, 1, a))
		draw_set_transform(Vector2.ZERO)
	_foot("记住位置…… %d" % ceili(PEEK - t) if t < PEEK else "翻错 %d / %d" % [miss, MISS])

func _d_fish() -> void:
	var r := pool()
	draw_rect(r.grow(4.0), Color(0.42, 0.28, 0.2))
	draw_rect(r, Color(0.16, 0.36, 0.55))
	for i in 14:   # 水纹
		var y: float = r.position.y + fposmod(i * 37.0 + t * 5.0, r.size.y)
		var x: float = r.position.x + 8.0 + fposmod(i * 61.0, r.size.x - 44.0)
		draw_line(Vector2(x, y), Vector2(x + 18.0 + 8.0 * sin(t + i), y), Color(0.6, 0.85, 1.0, 0.22), 1.0)
	if not wet:
		_net(false)
	for f in fish:
		var tx := G.tex(FISH[f.k][0])
		var up := f.got >= 0.0 as bool
		draw_set_transform(f.p + (Vector2(0, -f.got * 60.0) if up else Vector2.ZERO), 0.0 if up else f.v.angle() + sin(t * 9.0 + f.p.x) * 0.12, Vector2.ONE * (1.0 + (0.5 * f.got if up else 0.0)))
		draw_texture(tx, -tx.get_size() / 2.0, Color(1, 1, 1, 1.0 - 2.0 * f.got if up else 0.95))
		draw_set_transform(Vector2.ZERO)
		if f.on > 0.05 and not up:
			draw_arc(f.p, 11.0, -PI / 2.0, -PI / 2.0 + TAU * f.on / FISH[f.k][3], 20, Color(1, 1, 0.7), 1.4)
	if wet:
		_net(true)
	draw_rect(Rect2(40, G.field_h() - 30.0, 120, 4), Color(0.2, 0.17, 0.3))
	draw_rect(Rect2(40, G.field_h() - 30.0, 120.0 * maxf(0.0, hp), 4), Color(0.6, 0.95, 1.0) if hp > 0.35 else Color(1.0, 0.5, 0.4))
	_foot("纸网　还有 %d 秒　捞到 %d 条" % [ceili(maxf(0.0, FISH_T - t)), caught])

func _net(under: bool) -> void:
	var tx := G.tex("fr_poi")
	draw_texture(tx, net - Vector2(11, 11) + (Vector2.ZERO if under else Vector2(3, -8)), Color(1, 1, 1, 0.5 if under else 0.95))
	if under:
		draw_arc(net, NET_R, 0, TAU, 28, Color(1, 1, 1, 0.6), 1.0)
		for i in int((1.0 - hp) * 7.0):   # 破洞
			draw_circle(net + Vector2.from_angle(i * 2.4) * (3.0 + i), 1.6, Color(0.16, 0.36, 0.55, 0.9))

func _d_gun() -> void:
	var h := G.field_h()
	for r in 3:
		var y := row_y(r) + 14.0
		draw_rect(Rect2(0, y - 40.0, G.FIELD_W, 40), Color(0.2, 0.13, 0.22, 0.75))
		draw_rect(Rect2(0, y, G.FIELD_W, 4), Color(0.55, 0.36, 0.24))
		draw_rect(Rect2(0, y + 4, G.FIELD_W, 2), Color(0.32, 0.2, 0.16))
	for o in tg:
		var p := tg_pos(o)
		if o.hit >= 0.6:
			continue
		if o.hit >= 0.0:
			draw_set_transform(p + Vector2(0, o.hit * o.hit * 90.0), o.hit * 5.0)
			_tex(PRIZES[o.k][0], Vector2.ZERO, Color(1, 1, 1, 1.0 - o.hit / 0.6))
			draw_set_transform(Vector2.ZERO)
		else:
			_tex(PRIZES[o.k][0], p)
	for c in corks:
		_tex("fr_cork", c[0])
	draw_rect(Rect2(0, h - 52.0, G.FIELD_W, 28), Color(0.45, 0.3, 0.22))
	draw_rect(Rect2(0, h - 52.0, G.FIELD_W, 2), Color(0.66, 0.46, 0.32))
	_tex("fr_gun", Vector2(gun_x, h - 46.0))
	for i in left:
		_tex("fr_cork", Vector2(12.0 + i * 11.0, h - 33.0))
	_foot("点一下开枪　还有 %d 发" % left)

func _d_tower() -> void:
	_tex("fr_sanbou", Vector2(G.FIELD_W / 2.0, base_y() + 18.0))
	draw_rect(Rect2(0, base_y() + 28.0, G.FIELD_W, G.field_h()), Color(0.45, 0.3, 0.22))
	draw_rect(Rect2(0, base_y() + 28.0, G.FIELD_W, 2), Color(0.66, 0.46, 0.32))
	for i in tower.size():
		_tex("fr_ball%d" % (i % 3), layer_pos(i))
	if not ball.is_empty():
		_tex("fr_ball%d" % ball.c, Vector2(ball.x, ball.y))
	elif over < 0.0 and tower.size() < LAYERS and drops < DROPS:
		var x := swing_x()
		draw_line(Vector2(G.FIELD_W / 2.0, 50.0), Vector2(x, 72.0), Color(0.8, 0.7, 0.55), 1.0)
		_tex("fr_ball%d" % (tower.size() % 3), Vector2(x, 78.0))
	for n in LAYER_WIN:   # 到这一层有奖
		var y: float = base_y() - (n - 1) * STEP
		var got: bool = tower.size() >= n
		draw_dashed_line(Vector2(22, y), Vector2(G.FIELD_W - 8.0, y), Color(1, 0.9, 0.6, 0.12 if got else 0.3), 1.0, 4.0)
		_tex(LAYER_WIN[n][0], Vector2(12, y), Color(1, 1, 1, 0.3 if got else 1.0), 0.8)
	_foot("点一下放下来　%d 层　掉了 %d / %d" % [tower.size(), drops, DROPS])

func _d_grill() -> void:
	var y := grill_y()
	draw_rect(Rect2(6, y - 34.0, 188, 68), Color(0.2, 0.17, 0.23))
	draw_rect(Rect2(10, y - 30.0, 180, 60), Color(0.42, 0.13, 0.08))
	for i in 26:   # 炭火
		var a := 0.35 + 0.3 * sin(t * 3.0 + i * 1.9)
		draw_circle(Vector2(14.0 + fposmod(i * 47.0, 172.0), y - 26.0 + fposmod(i * 29.0, 52.0)), 3.0, Color(1.0, 0.5, 0.2, a))
	for i in 12:   # 网
		draw_line(Vector2(10, y - 28.0 + i * 5.0), Vector2(190, y - 28.0 + i * 5.0), Color(0.6, 0.6, 0.66, 0.28), 1.0)
	for i in eels.size():
		var e: Dictionary = eels[i]
		var p := Vector2(eel_x(i), y)
		var st := 0 if e.k < 0.4 else 1 if e.k < DONE[0] else 2 if e.k <= DONE[1] else 3
		if e.gone >= 0.0:
			var a: float = clampf(1.0 - e.gone / 0.4, 0.0, 1.0)
			_tex("fr_eel%d" % st, p + Vector2(0, (-60.0 if e.how > 0 else 40.0) * e.gone), Color(1, 1, 1, a))
			continue
		_tex("fr_eel%d" % st, p)
		if st >= 2:
			for k in 3:   # 冒烟
				var q := fposmod(t * 0.9 + k * 0.33 + i * 0.2, 1.0)
				draw_circle(p + Vector2(sin(t * 3.0 + k * 2.0) * 4.0, -26.0 - q * 22.0), 2.0 + q * 3.0, Color(0.9, 0.9, 0.95, (0.35 if st == 2 else 0.55) * (1.0 - q)))
		var b := Rect2(p.x - 18.0, y + 42.0, 36, 9)   # 火候
		draw_rect(b.grow(1.0), Color(0.05, 0.04, 0.1))
		draw_rect(b, Color(0.36, 0.33, 0.44))
		draw_rect(Rect2(b.position.x + 36.0 * DONE[0], b.position.y, 36.0 * (DONE[1] - DONE[0]), 9), Color(0.95, 0.66, 0.25))
		draw_rect(Rect2(b.position.x + 36.0 * BEST[0], b.position.y, 36.0 * (BEST[1] - BEST[0]), 9), Color(1.0, 0.94, 0.6))
		draw_rect(Rect2(b.position.x + 36.0 * DONE[1], b.position.y, 36.0 * (1.0 - DONE[1]), 9), Color(0.5, 0.16, 0.16))
		var x: float = b.position.x + 36.0 * minf(1.0, e.k)
		draw_rect(Rect2(x - 1.0, b.position.y - 3.0, 2, 15), Color.WHITE)
	_foot("还有 %d 秒　烤好 %d 串　坏了 %d / %d" % [ceili(maxf(0.0, GRILL_T - t)), good, spoil, DROPS])

## 测试机器人：随便玩一样，拿一份普通人的成绩
func bot_step() -> void:
	if game != "" or _choices.is_empty():
		return
	if _choices.size() == 1:
		_choices[0].call()
		return
	game = pick[G.rng.randi_range(0, 2)]
	match game:
		"cards":
			for i in [0, 1, 3]:
				won.append([PAIRS[i][1], PAIRS[i][2], PAIRS[i][3]])
		"fish":
			for i in 5:
				won.append(["fr_fish0", "", ["money", 6]])
			caught = 5
		"gun":
			for k in ["dango", "daruma", "neko"]:
				won.append([PRIZES[k][0], PRIZES[k][1], PRIZES[k][2]])
			hits = 3
		"tower":
			tower = [100.0, 100.0, 100.0, 100.0, 100.0, 100.0]
			won = [["", "", ["money", 30]], LAYER_WIN[5]]
		"grill":
			good = 10
			won = [["", "", ["money", 38]], ["", "", ["heal", 1]]]
	_result()
