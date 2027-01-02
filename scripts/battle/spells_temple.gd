class_name SpellsTemple
## 第一章的另一条路「命莲寺」（v0.68）：娜兹玲、云居一轮、村纱水蜜，章末的寅丸星和圣白莲。
## 第一章的手感：圈数少、速度慢，花样留给形状。

const IDS := ["naz0", "naz1", "naz2", "naz3", "ich0", "ich1", "ich2", "ich3", "mur0", "mur1", "mur2", "mur3",
	"sho1", "sho2", "sho3", "sho4", "sho5", "lwsho", "bya1", "bya2", "bya3", "bya4", "bya5", "lwbya"]

static func _n(e, key: String) -> int:
	var k: int = e.tm.get(key, 0)
	e.tm[key] = k + 1
	return k

## 按形状摆一组弹，整组一起走：pts 是相对位置
static func _shape(b, c: Vector2, pts: Array, rot: float, vel: Vector2, wait: float, shape: int, col: int) -> Array:
	var out := []
	for p in pts:
		var bl = b.bullets.add(c + p.rotated(rot), vel, shape, col)
		if wait > 0.0:
			Spells.hold(bl, wait)
		out.append(bl)
	return out

## 跟着一个会动的点走的一组弹（灵摆、飞碟）：每帧挪过去。被消掉之后隔 back 秒再出来
static func _carry(e, b, key: String, pts: Array, c: Vector2, rot: float, shape: int, col: int, dt: float, back := 2.5) -> bool:
	var a: Array = e.tm.get(key, [])
	if a.is_empty() or a.all(func(bl): return bl == null or bl.dead):
		var cd: float = e.tm.get(key + "_cd", 0.0) - dt
		e.tm[key + "_cd"] = cd
		if cd > 0.0:
			return false
		a = _shape(b, c, pts, rot, Vector2(0, 0.1), 0.0, shape, col)
		e.tm[key] = a
		e.tm[key + "_cd"] = back
	for i in a.size():
		if a[i] != null and not a[i].dead:
			a[i].pos = c + pts[i].rotated(rot)
			a[i].age = 0.5   # 太小会一直停在「刚出现」的样子
			a[i].life = 1.7   # 换符卡之后自己消失
	return true

## 云山的拳头：四个指节、手背、大拇指。朝 +x 方向
const FIST := [Vector2(12, -9), Vector2(13, -3), Vector2(13, 3), Vector2(12, 9), Vector2(3, -10), Vector2(3, 10), Vector2(-6, -8), Vector2(-7, 0), Vector2(-6, 8), Vector2(4, 0)]
static func _fist(b, c: Vector2, ang: float, spd: float, wait: float, col := 3) -> Array:
	var out := _shape(b, c, FIST, ang, Vector2.from_angle(ang) * spd, wait, 1, col)
	out[9].col = 6
	return out

## 船锚：环、锚杆、横杆、两只锚爪。朝 +y 方向
static func _anchor_pts() -> Array:
	var pts := [Vector2(0, -20), Vector2(-3.6, -24), Vector2(3.6, -24), Vector2(0, -28)]
	for i in 5:
		pts.append(Vector2(0, -13.0 + i * 7.0))
	for s in [-1.0, 1.0]:
		pts.append(Vector2(s * 7.0, -11.0))
		for i in 3:
			var a: float = PI / 2.0 - s * (0.42 + i * 0.4)
			pts.append(Vector2(cos(a), sin(a)) * 17.0 + Vector2(0, -2.0))
	return pts

static func run(e, id: String, dt: float, b) -> void:
	var t: float = e.pt
	var P: Vector2 = e.pos
	var W: float = G.FIELD_W
	var H: float = b.field_h
	var pp: Vector2 = b.player.position
	SpellsMid._tick_later(e, dt)
	match id:
		# ---------------------------------------------------------------- 娜兹玲
		"naz0":  # 热身：小老鼠成群结队地窜出来，左边一队右边一队
			if Spells.every(e, "flw", 2.5, dt):   # 亮晶晶的花，里外两层
				var fo := randf() * TAU
				Spells.flower(b, P, 5, 35, 50.0, fo, 2, 7)
				Spells.flower(b, P, 5, 17, 34.0, fo + PI / 5.0, 0, 6)
			if Spells.every(e, "a", 1.15, dt):
				var s := 1.0 if _n(e, "k") % 2 else -1.0
				for i in 7:
					var bl = b.bullets.add(P + Vector2(s * 12.0, 0), Vector2.from_angle(PI / 2.0 - s * 0.75) * 62.0, 0, 6 if i % 2 else 4)
					bl.w = s * 0.42
					Spells.hold(bl, i * 0.13)
			if Spells.every(e, "b", 1.7, dt):
				Spells.ring(b, P, 12, 44.0, t * 0.7, 2, 1)
		"naz1":  # 棒符「忙碌探宝棒」：两根探宝棒像钟的指针一样左右摆，摆到哪儿弹就洒到哪儿
			for s in [-1.0, 1.0]:
				var a: float = PI / 2.0 + s * (0.55 + sin(t * 1.35 + (0.0 if s < 0.0 else 1.1)) * 0.62)
				var o := P + Vector2(s * 13.0, 4.0)
				if Spells.every(e, "a%d" % int(s), 0.2, dt):
					for k in 2:
						b.bullets.add(o + Vector2.from_angle(a) * (6.0 + k * 9.0), Vector2.from_angle(a) * 74.0, 2, 1 if s < 0.0 else 5)
				if Spells.every(e, "h%d" % int(s), 1.0, dt):   # 棒子尖上弯出来的钩
					b.bullets.add(o + Vector2.from_angle(a) * 14.0, Vector2.from_angle(a + s * 1.2) * 50.0, 1, 6)
			if Spells.every(e, "c", 2.1, dt):
				Spells.ring(b, P, 20, 42.0, randf() * TAU, 10, [7, 3, 5][int(t) % 3])
			if Spells.every(e, "z1", 1.1, dt):   # 探宝棒的回声
				Spells.ring(b, P, 16, 48.0, t * 0.6, 0, 1)
		"naz2":  # 搜符「黄金探测器」：地上先亮起小圈，圈底下埋着金子；挖出来的时候会蹦一地
			if Spells.every(e, "_a", 2.0, dt):
				var k := _n(e, "k")
				var spots := [Vector2(clampf(pp.x + randf_range(-30.0, 30.0), 20.0, W - 20.0), clampf(pp.y - 74.0, H * 0.3, H * 0.62))]
				for i in 2:
					spots.append(Vector2(W * (0.22 + 0.56 * fposmod(k * 0.38 + i * 0.5, 1.0)), H * randf_range(0.22, 0.46)))
				for i in spots.size():
					var q: Vector2 = spots[i]
					var ws := []
					for j in 8:   # 探测圈：一圈小弹朝中间收
						var bl = b.bullets.add(q + Vector2.from_angle(TAU * j / 8.0) * 22.0, Vector2.from_angle(TAU * j / 8.0 + PI) * 20.0, 0, 5)
						bl.life = 1.0 / b.bullets.speed_mult()
						ws.append(bl)
					SpellsMid._later(e, 1.0 + i * 0.12, func():
						b.fx.burst(q, Color(1.0, 0.85, 0.35), 12, 30.0)
						for j in 9:
							var g = b.bullets.add(q, Vector2.from_angle(TAU * j / 9.0 + k) * (32.0 if j % 3 else 48.0), 1 if j % 3 == 0 else 0, 7)
							g.acc = Vector2(0, 10.0)
							g.maxs = 60.0)
			if Spells.every(e, "b", 1.3, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 70.0, 2, 1)
			if Spells.every(e, "c", 1.0, dt):   # 灵摆荡出来的波纹
				Spells.ring(b, P, 20, 42.0, sin(t) * 1.2, 2 if int(t) % 2 else 0, 5 if int(t) % 2 else 7)
		"naz3":  # 视符「娜兹玲灵摆」：三只水晶灵摆吊在头顶来回晃，晃过的地方往下掉碎光
			var DIA := [Vector2(0, -15), Vector2(-5, -9), Vector2(5, -9), Vector2(-9, -2), Vector2(9, -2), Vector2(-6, 6), Vector2(6, 6), Vector2(-3, 12), Vector2(3, 12), Vector2(0, 18), Vector2(0, 0)]
			for i in 3:
				var th: float = sin(t * (1.0 + i * 0.13) + i * 2.1) * (0.5 if i == 1 else 0.3)
				var len: float = H * [0.3, 0.42, 0.3][i]
				var c: Vector2 = Vector2(W * [0.2, 0.5, 0.8][i], -10.0) + Vector2(sin(th), cos(th)) * maxf(24.0, len * minf(1.0, t * 0.8))
				if _carry(e, b, "p%d" % i, DIA, c, -th, 0, 1, dt) and t > 1.2 and Spells.every(e, "d%d" % i, 0.42, dt):
					for s in [-1.0, 1.0]:
						var bl = b.bullets.add(c + Vector2(0, 10), Vector2(s * 16.0 + cos(th) * th * 20.0, 34.0), 0, 5 if s < 0.0 else 6)
						bl.acc = Vector2(0, 12.0)
						bl.maxs = 64.0
			if Spells.every(e, "b", 1.5, dt):   # 探测的波纹：一圈菱形
				for i in 24:
					Spells.shot(b, P, t * 0.5 + TAU * i / 24.0, [54.0, 48.0, 44.0, 48.0][i % 4], 2, 4)
		# ---------------------------------------------------------------- 云居一轮 & 云山
		"ich0":  # 热身：金轮左右各转一圈
			if Spells.every(e, "flw", 2.5, dt):   # 一朵云，里外两层
				var fo := randf() * TAU
				Spells.flower(b, P, 5, 35, 50.0, fo, 0, 3)
				Spells.flower(b, P, 5, 17, 34.0, fo + PI / 5.0, 0, 6)
			if Spells.every(e, "a", 0.42, dt):
				var k := _n(e, "k")
				for s in [-1.0, 1.0]:
					for i in 3:
						Spells.shot(b, P + Vector2(s * 16.0, 0), s * k * 0.42 + TAU / 3.0 * i, 52.0, 0, 7)
			if Spells.every(e, "b", 1.6, dt):
				Spells.fan(b, P, Spells.aim(b, P), 4, 0.6, 70.0, 2, 3)
		"ich1":  # 铁拳「问答无用妖怪拳」：云山的拳头从两边云里伸出来，先亮一条线再打
			if Spells.every(e, "_a", 1.7, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var c := Vector2(W * 0.5 - s * (W * 0.5 - 16.0), H * randf_range(0.16, 0.34))
				var a := (pp - c).angle()
				b.bullets.laser(c, a, 460.0, 1.0, 0.75, 0.1, 3)
				_fist(b, c, a, 132.0, 0.8)
				b.fx.burst(c, Color(1.0, 0.85, 0.92), 10, 26.0)
				for i in 6:   # 拳风
					var bl = b.bullets.add(c, Vector2.from_angle(a + (i - 2.5) * 0.42) * 46.0, 0, 6)
					Spells.hold(bl, 0.95)
			if Spells.every(e, "b", 1.25, dt):
				Spells.ring(b, P, 18, 46.0, t * 0.6, 2, 5)
			if Spells.every(e, "c", 0.42, dt):   # 云山散下来的云絮
				var bl = b.bullets.add(Vector2(randf_range(6, W - 6), -5.0), Vector2(randf_range(-9, 9), randf_range(30, 40)), 1 if randf() < 0.35 else 0, 6)
				bl.w = randf_range(-0.1, 0.1)
		"ich2":  # 拳符「天网沙袋」：拳头从天上一排一排地捶下来，每排留一个空当
			if Spells.every(e, "_a", 2.3, dt):
				var gap := randi_range(0, 3)
				for i in 4:
					if i == gap:
						continue
					var c := Vector2(W * (0.125 + 0.25 * i), 14.0)
					_fist(b, c, PI / 2.0, 92.0, 0.6 + 0.16 * i, 3 if i % 2 else 0)
				for i in 5:   # 空当里飘几片云屑，别站着不动
					var bl = b.bullets.add(Vector2(W * (0.125 + 0.25 * gap) + (i - 2) * 9.0, 6.0), Vector2(sin(i * 2.0) * 6.0, 44.0 + i % 2 * 8.0), 0, 6)
					Spells.hold(bl, 0.5)
			if Spells.every(e, "b", 0.8, dt):
				var k := _n(e, "k")
				for s in [-1.0, 1.0]:
					var bl = Spells.shot(b, P + Vector2(s * 14.0, 0), PI / 2.0 + s * (0.3 + 0.35 * (k % 4)), 56.0, 1, 7)
					bl.w = -s * 0.2
			if Spells.every(e, "z1", 0.95, dt):   # 云山吐出来的云
				Spells.ring(b, P, 18, 42.0, t * 0.6, 0, 6 if fmod(t, 1.9) < 0.95 else 3)
		"ich3":  # 忿怒「天变巨眼焚身」：云里睁开两只大眼睛，目光从外往里扫，扫到一半就停
			if Spells.every(e, "_a", 3.8, dt):
				var k := _n(e, "k")
				for s in [-1.0, 1.0]:
					var c := Vector2(W * 0.5 + s * 58.0, 34.0)
					_shape(b, c, [Vector2(-9, 0), Vector2(-5, -5), Vector2(0, -7), Vector2(5, -5), Vector2(9, 0), Vector2(5, 5), Vector2(0, 7), Vector2(-5, 5)], 0.0, Vector2(0, 0.1), 0.0, 0, 6).map(func(bl): bl.life = 3.0)
					var hot: bool = s > 0.0 if k % 2 else s < 0.0
					b.bullets.laser(c, PI / 2.0 - s * (0.55 if hot else -0.18), 500.0, 9.0, 1.0, 1.7, 0 if hot else 7, s * 0.24 if hot else -s * 0.05)
			if Spells.every(e, "b", 0.5, dt):   # 云絮
				var bl = b.bullets.add(Vector2(randf_range(4.0, W - 4.0), -4.0), Vector2(randf_range(-8.0, 8.0), randf_range(34.0, 48.0)), 1 if randf() < 0.4 else 0, 6)
			if Spells.every(e, "c", 1.4, dt):
				Spells.ring(b, P, 18, 50.0, t * 0.7, 0, 3)
				Spells.ring(b, P, 14, 38.0, -t * 0.5, 9, 0)
		# ---------------------------------------------------------------- 村纱水蜜
		"mur0":  # 热身：一勺一勺地往船里舀水
			if Spells.every(e, "flw", 2.4, dt):   # 浪花，里外两层
				var fo := randf() * TAU
				Spells.flower(b, P, 6, 36, 52.0, fo, 2, 1)
				Spells.flower(b, P, 6, 18, 35.0, fo + PI / 6.0, 0, 5)
			if Spells.every(e, "a", 0.9, dt):
				var s := 1.0 if _n(e, "k") % 2 else -1.0
				for i in 8:
					var bl = b.bullets.add(P + Vector2(s * 10.0, 0), Vector2(-s * (10.0 + i * 8.0), -34.0 + i * 3.0), 0, 1 if i % 2 else 5)
					bl.acc = Vector2(0, 48.0)
					bl.maxs = 70.0
			if Spells.every(e, "b", 1.6, dt):
				Spells.ring(b, P, 12, 46.0, t * 0.6, 2, 6)
		"mur1":  # 倾覆「击沉之锚」：大铁锚朝你扔过来，锚划过的水往两边分开
			if Spells.every(e, "_a", 2.1, dt):
				var a := Spells.aim(b, P)
				var d := Vector2.from_angle(a)
				_shape(b, P + d * 12.0, _anchor_pts(), a - PI / 2.0, d * 98.0, 0.55, 1, 1)
				b.bullets.laser(P, a, 480.0, 1.0, 0.5, 0.1, 5)
				for i in 8:
					SpellsMid._later(e, 0.8 + i * 0.2, func():
						for s in [-1.0, 1.0]:
							var bl = b.bullets.add(P + d * (24.0 + i * 24.0), d.rotated(s * 1.35) * (26.0 + i % 2 * 8.0), 0 if i % 2 else 2, 5)
							bl.acc = Vector2(0, 5.0))
			if Spells.every(e, "b", 1.15, dt):
				Spells.ring(b, P, 11, 48.0, -t * 0.5, 2, 6)
			if Spells.every(e, "z3", 0.26, dt):   # 船舷边的浪花
				for zm in 2:
					Spells.shot(b, P, t * 1.1 + TAU * zm / 2.0, 48.0, 0, 5 if zm else 1)
		"mur2":  # 溺符「沉底漩涡」：水往一个漩涡里打着转流，漩涡中间往上翻大水泡
			if Spells.every(e, "_v", 7.0, dt):
				e.tm["vc"] = Vector2(W * randf_range(0.36, 0.64), H * randf_range(0.36, 0.44))
				e.tm["vs"] = 1.0 if randf() < 0.5 else -1.0
				e.tm["va"] = []
			var vc: Vector2 = e.tm.get("vc", Vector2(W / 2.0, H * 0.4))
			var vs: float = e.tm.get("vs", 1.0)
			var va: Array = e.tm.get_or_add("va", [])
			if fmod(t, 7.0) < 5.4 and Spells.every(e, "a", 0.2, dt):
				var k := _n(e, "k")
				for i in 4:   # 四股水从外面流进来
					var a := vs * k * 0.17 + TAU * i / 4.0
					var q := vc + Vector2.from_angle(a) * 128.0
					q = Vector2(clampf(q.x, -8.0, W + 8.0), q.y)
					if q.distance_to(pp) < 34.0:
						continue
					va.append(b.bullets.add(q, Vector2.from_angle(a + vs * 2.0) * 58.0, 2, 1 if i % 2 else 5))
			for bl in va:   # 越靠近中间转得越快，转到中间就沉下去
				if bl.dead:
					continue
				var d: Vector2 = bl.pos - vc
				var sp: float = (52.0 + 900.0 / maxf(d.length(), 16.0)) * b.bullets.speed_mult()
				bl.vel = d.normalized().rotated(vs * (PI / 2.0 + 0.42)) * sp
				if d.length() < 11.0:
					bl.dead = true
			e.tm["va"] = va.filter(func(bl): return not bl.dead)
			if Spells.every(e, "bub", 1.7, dt):   # 水泡冒上来，朝你漂
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.7, 56.0, 1, 5)
			if Spells.every(e, "b", 1.3, dt):
				for i in 3:
					var bl = b.bullets.add(vc + Vector2(randf_range(-10.0, 10.0), 0), Vector2(randf_range(-22.0, 22.0), -30.0), 1, 6)
					bl.acc = Vector2(0, 26.0)
					bl.maxs = 56.0
			if Spells.every(e, "c", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.4, 68.0, 0, 0)
			if Spells.every(e, "z4", 1.1, dt):   # 漩涡外面的水纹
				Spells.ring(b, P, 18, 44.0, t * 0.7, 0, 5)
		"mur3":  # 港符「幽灵船之港」：幽灵船一艘接一艘地横着开过去，甲板上的人往下倒水
			if Spells.every(e, "_a", 2.7, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var y: float = H * [0.2, 0.32, 0.26][k % 3]
				var v := Vector2(s * 40.0, 0.0)
				var pts := []
				for i in 13:   # 船舷、船底
					pts.append([Vector2(-30.0 + i * 5.0, -absf(i - 6) * 0.9), 6])
				for i in 9:
					pts.append([Vector2(-20.0 + i * 5.0, 8.0), 5 if k % 2 else 4])
				for i in 5:   # 桅杆和帆
					pts.append([Vector2(0, -8.0 - i * 6.0), 6])
				for i in 4:
					pts.append([Vector2(-s * (5.0 + i * 4.0), -10.0 - i * 5.0), 5 if k % 2 else 4])
				for q in pts:   # 从屏幕边上一截一截地开进来
					SpellsMid._later(e, (32.0 - s * q[0].x) / (40.0 * b.bullets.speed_mult()), func():
						b.bullets.add(Vector2(-8.0 if s > 0.0 else W + 8.0, y + q[0].y), v, 0, q[1]))
				for i in 12:
					SpellsMid._later(e, 1.3 + i * 0.36, func():
						var x: float = (-40.0 if s > 0.0 else W + 40.0) + v.x * b.bullets.speed_mult() * (1.3 + i * 0.36)
						if x < 6.0 or x > W - 6.0:
							return
						for j in 3:
							var bl = b.bullets.add(Vector2(x + (j - 1) * 16.0, y + 14.0), Vector2((j - 1) * 13.0, 30.0), 2 if j != 1 else 1, 1)
							bl.acc = Vector2(0, 18.0)
							bl.maxs = 64.0)
			if Spells.every(e, "b", 1.2, dt):
				Spells.fan(b, P, PI / 2.0 + sin(t * 0.8) * 0.6, 5, 2.2, 52.0, 0, 0)
		# ---------------------------------------------------------------- 寅丸星
		"sho1":  # 宝塔「闪亮财宝」：宝塔里射出六道光，慢慢转；五颜六色的宝石从光里滚出来
			if Spells.every(e, "tow", 3.0, dt):   # 毗沙门天的宝塔
				Spells.stamp(b, Vector2(randf_range(38.0, W - 38.0), P.y + 4.0), ["...7...", "..777..", ".77777.", "..666..", "7777777", "..666..", "7777777"], Vector2(randf_range(-9.0, 9.0), 42.0), 6.0, 0.4)
			if Spells.every(e, "_l", 4.4, dt):
				var s := 1.0 if _n(e, "k") % 2 else -1.0
				var off := Spells.aim(b, P) + PI / 6.0
				for i in 6:
					b.bullets.laser(P, off + TAU * i / 6.0, 460.0, 6.0, 1.1, 2.0, 7, s * 0.13, e)
			if Spells.every(e, "a", 0.8, dt):
				var k2 := _n(e, "k2")
				for i in 20:
					var bl = Spells.shot(b, P, TAU * i / 20.0 + k2 * 0.21, 52.0, 1 if i % 4 == 0 else 0, [0, 1, 2, 3, 7][i % 5])
					bl.w = 0.12 if k2 % 2 else -0.12
			if Spells.every(e, "c", 0.2, dt):   # 金粉：两股慢慢卷开的星星
				var k3 := _n(e, "k3")
				for i in 2:
					Spells.shot(b, P, -k3 * 0.19 + PI * i, 42.0, 4, 7)
			if Spells.every(e, "b", 2.0, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 70.0, 6, 6)
		"sho2":  # 光符「正义之威光」：一束一束的光从天上照下来，亮线先出，照不到的地方才是正道
			if Spells.every(e, "_a", 2.5, dt):
				var k := _n(e, "k")
				var gap := clampi(int(pp.x / (W / 6.0)) + [-1, 1, 0][k % 3], 0, 5)
				for i in 6:
					if i == gap or i == (gap + 3) % 6:
						continue
					b.bullets.laser(Vector2(W * (i + 0.5) / 6.0, 0), PI / 2.0, H + 10.0, 17.0, 1.05, 0.55, 7)
			if Spells.every(e, "a", 0.55, dt):
				var k2 := _n(e, "k2")
				Spells.ring(b, P, 9, 50.0, k2 * 0.27, 2, 0 if k2 % 2 else 7)
			if Spells.every(e, "b", 1.9, dt):
				Spells.ring(b, P, 14, 38.0, randf() * TAU, 0, 6)
		"sho3":  # 法力「至宝之独钴杵」：两头尖的金刚杵，八支一轮往外飞，飞到半路横过来
			if Spells.every(e, "_a", 2.1, dt):
				var k := _n(e, "k")
				var off := randf() * TAU
				for i in 8:
					var a := off + TAU * i / 8.0
					var pts := []
					for j in 7:
						pts.append(Vector2((j - 3) * 5.0, 0))
					var st := _shape(b, P + Vector2.from_angle(a) * 14.0, pts, a, Vector2.from_angle(a) * 56.0, 0.0, 0, 7)
					st[3].col = 0
					SpellsMid._later(e, 1.05, func():   # 横过来：每颗移到新位置
						for j in 7:
							if st[j].dead:
								continue
							var dd := Vector2.from_angle(a + PI / 2.0) * (j - 3) * 6.0 - Vector2.from_angle(a) * (j - 3) * 5.0
							st[j].vel += dd / 0.5
							var bl = st[j]
							SpellsMid._later(e, 0.5, func():
								if not bl.dead:
									bl.vel -= dd / 0.5))
			if Spells.every(e, "b", 0.85, dt):
				Spells.ring(b, P, 17, 46.0, t * 0.8, 2, 0)
			if Spells.every(e, "c", 1.7, dt):
				Spells.shot(b, P, Spells.aim(b, P), 64.0, 1, 6)
		"sho4":  # 光符「净化之魔」：红黑的弹飞到半路被光照白，停一停，再轻轻地落下来
			if Spells.every(e, "_a", 1.55, dt):
				var k := _n(e, "k")
				var rg := Spells.ring(b, P, 22, 72.0, k * 0.19, 0, 0 if k % 2 else 4)
				for bl in rg:
					bl.drag = 1.1
				SpellsMid._later(e, 1.5, func():
					for i in rg.size():
						if rg[i].dead:
							continue
						rg[i].col = 6
						rg[i].drag = 0.0
						rg[i].vel = Vector2(sin(i * 1.7) * 7.0, 6.0)
						rg[i].acc = Vector2(0, 20.0)
						rg[i].maxs = 48.0)
			if Spells.every(e, "b", 2.6, dt):
				var a := Spells.aim(b, P)
				b.bullets.laser(P, a, 480.0, 13.0, 0.95, 0.6, 7)
				for s in [-0.6, 0.6]:
					Spells.fan(b, P, a + s, 3, 0.24, 62.0, 2, 7)
		"sho5":  # 天符「焦土曼荼罗」：方的圆的套在一起慢慢张开，四只角对着四个方向
			if Spells.every(e, "_a", 1.5, dt):
				var k := _n(e, "k")
				if k % 2:
					Spells.square(b, P, 28, 48.0, k * 0.2, 0, 7)
					Spells.square(b, P, 12, 38.0, k * 0.2 + PI / 4.0, 1, 0)
				else:
					Spells.ring(b, P, 20, 46.0, k * 0.13, 2, 3)
					for i in 8:   # 八瓣莲花
						for j in 3:
							Spells.shot(b, P, TAU * i / 8.0 + (j - 1) * 0.13 + k * 0.1, 60.0 - absi(j - 1) * 8.0, 0, 0)
			if Spells.every(e, "b", 1.8, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.36, 72.0, 2, 6)
		"lwsho":  # 「完全净化」：八道光绕着她转，一圈圈莲花往外开；光只扫半圈，停下来的时候花落一地
			if Spells.every(e, "pg", 3.6, dt):   # 宝塔：一层一层的屋檐
				Spells.stamp(b, P + Vector2(0, 32), ["...7...", "..777..", "...6...", ".77777.", "..6.6..", "7777777", ".66.66."], Vector2.from_angle(Spells.aim(b, P)) * 40.0, 7.0, 0.4)
			if Spells.every(e, "_l", 4.8, dt):
				var s := 1.0 if _n(e, "k") % 2 else -1.0
				var off := Spells.aim(b, P) + PI / 8.0
				for i in 8:
					b.bullets.laser(P, off + TAU * i / 8.0, 480.0, 8.0, 1.0, 2.3, 7 if i % 2 else 6, s * 0.15, e)
			if Spells.every(e, "a", 1.2, dt):
				var k := _n(e, "k2")
				for i in 8:
					for j in 5:
						var u := (j - 2) / 2.0
						Spells.shot(b, P, TAU * i / 8.0 + u * 0.3 + k * 0.2, 62.0 - absf(u) * 20.0, 0 if j % 2 else 1, [7, 3, 0][k % 3])
				for i in 24:   # 外面再衬一圈莲瓣
					Spells.shot(b, P, TAU * i / 24.0 - k * 0.13, 44.0 if i % 3 else 52.0, 8, 3 if i % 3 else 6)
			if fmod(t, 4.8) > 3.3 and Spells.every(e, "c", 0.12, dt):
				var bl = b.bullets.add(Vector2(randf_range(0, W), -5.0), Vector2(randf_range(-10, 10), 56.0), 5, 3)
				bl.w = randf_range(-0.2, 0.2)
			if Spells.every(e, "d", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.4, 74.0, 2, 0)
		# ---------------------------------------------------------------- 圣白莲
		"bya1":  # 魔法「紫云之兆」：几团紫云从两边慢慢飘过来，飘到半路下起光雨
			if Spells.every(e, "_a", 2.2, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var c := Vector2(W * 0.5 - s * (W * 0.5 + 4.0), H * randf_range(0.14, 0.3))
				var v := Vector2(s * 40.0, 4.0)
				var cl := _shape(b, c, [Vector2(-15, 2), Vector2(-7, -5), Vector2(2, -8), Vector2(10, -4), Vector2(16, 3), Vector2(6, 4), Vector2(-5, 4)], 0.0, v, 0.0, 1, 4)
				for i in 10:
					SpellsMid._later(e, 0.6 + i * 0.36, func():
						var src = cl[(i * 3) % 7]
						if src.dead or src.pos.x < 0.0 or src.pos.x > W:
							return
						var bl = b.bullets.add(src.pos + Vector2(0, 5), Vector2(0, 34.0), 2, 3 if i % 2 else 7)
						bl.acc = Vector2(0, 16.0)
						bl.maxs = 70.0
						b.bullets.add(src.pos, Vector2(randf_range(-14, 14), 42.0), 0, 3))
			if Spells.every(e, "b", 0.85, dt):
				var k2 := _n(e, "k2")
				for bl in Spells.ring(b, P, 19, 50.0, k2 * 0.23, 2, 4 if k2 % 2 else 1):
					bl.w = 0.2 if k2 % 2 else -0.2
			if Spells.every(e, "c", 2.0, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 70.0, 0, 6)
		"bya2":  # 魔法「魔法之蝶」：她身后张开一对蝴蝶的翅膀，翅膀的样子一直留到飞出屏幕
			if Spells.every(e, "_a", 2.0, dt):
				var k := _n(e, "k")
				var rot := randf_range(-0.35, 0.35) if k % 3 else Spells.aim(b, P) - PI / 2.0 + PI
				var n := 78
				for i in n:
					var th := TAU * i / n
					var r := exp(sin(th)) - 2.0 * cos(4.0 * th) + pow(sin((2.0 * th - PI) / 24.0), 5.0)
					var p := Vector2(sin(th) * r, -cos(th) * r).rotated(rot)
					var bl = b.bullets.add(P + p * 3.0, p * 17.0, 5 if i % 6 == 0 else 0, [4, 3, 1][k % 3])
					bl.maxs = 86.0
			if Spells.every(e, "b", 1.1, dt):
				var k2 := _n(e, "k2")
				Spells.ring(b, P, 9, 54.0, k2 * 0.3, 0, 6)
			if Spells.every(e, "c", 2.4, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.3, 74.0, 2, 7)
		"bya3":  # 光魔「星之漩涡」：两道星河一正一反地转，外面套一圈慢慢转的光
			if Spells.every(e, "a", 0.19, dt):
				var k := _n(e, "k")
				for i in 3:
					Spells.shot(b, P, k * 0.19 + TAU * i / 3.0, 58.0, 4, 7)
				if k % 2 == 0:
					for i in 4:
						Spells.shot(b, P, -k * 0.13 + TAU * i / 4.0, 44.0, 4, 1)
			if Spells.every(e, "d", 1.9, dt):   # 星河外面飘着一圈魔法的蝴蝶
				for bl in Spells.ring(b, P, 16, 36.0, _n(e, "k4") * 0.23, 5, 4):
					bl.w = 0.1
			if Spells.every(e, "_l", 4.2, dt):
				var off := Spells.aim(b, P) + PI / 4.0
				for i in 4:
					b.bullets.laser(P, off + TAU * i / 4.0, 460.0, 5.0, 1.1, 1.8, 4, 0.16, e)
		"bya4":  # 飞钵「传说的飞空圆盘」：三只飞碟横着飞来飞去，停下来就往下照一束光
			if Spells.every(e, "lot", 3.0, dt):   # 一朵莲花
				Spells.stamp(b, Vector2(randf_range(38.0, W - 38.0), P.y + 4.0), ["...3...", ".3.3.3.", "3333333", "3366633", ".33333.", "2222222"], Vector2(randf_range(-9.0, 9.0), 40.0), 6.0, 0.4)
			var UFO := [Vector2(-13, 0), Vector2(-7, 3), Vector2(0, 4), Vector2(7, 3), Vector2(13, 0), Vector2(-6, -4), Vector2(0, -7), Vector2(6, -4)]
			for i in 3:
				var ph := t * 0.62 + i * 2.1
				var x := W * 0.5 + (W * 0.5 - 20.0) * clampf(sin(ph) * 1.5, -1.0, 1.0)
				var c := Vector2(x, H * (0.13 + i * 0.09) + sin(t * 2.2 + i) * 3.0)
				if not _carry(e, b, "u%d" % i, UFO, c, sin(t * 2.0 + i) * 0.15, 1, [0, 1, 2][i], dt, 3.0) or t < 1.0:
					continue
				if absf(sin(ph) * 1.5) > 1.0:
					if Spells.every(e, "_l%d" % i, 3.0, dt):
						b.bullets.laser(c + Vector2(0, 5), PI / 2.0, H, 15.0, 0.85, 0.6, [0, 1, 2][i])
				elif Spells.every(e, "d%d" % i, 0.55, dt):
					for s in [-1.0, 1.0]:
						b.bullets.add(c + Vector2(s * 6.0, 6), Vector2(s * 13.0, 48.0), 0, [0, 1, 2][i])
			if Spells.every(e, "b", 1.0, dt):
				Spells.ring(b, P, 18, 48.0, t * 0.7, 4, [0, 1, 2][int(t) % 3])
		"bya5":  # 大魔法「魔神复诵」：四个魔法阵轮流念，念过的弹幕隔一会儿原样再念一遍
			if Spells.every(e, "_a", 3.6, dt):
				var off := randf() * TAU
				for rep in 2:
					for i in 4:
						SpellsMid._later(e, rep * 1.5 + i * 0.3, func():
							var c := P + Vector2.from_angle(off + TAU * i / 4.0) * Vector2(44.0, 26.0)
							b.fx.burst(c, Color(0.8, 0.55, 1.0), 8, 20.0)
							for j in 14:
								b.bullets.add(c, Vector2.from_angle(off + TAU * j / 14.0 + i * 0.12) * (56.0 if rep == 0 else 46.0), 2 if rep == 0 else 0, [4, 3, 1, 7][i]))
			if Spells.every(e, "b", 1.2, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.7, 66.0, 1, 6)
			if Spells.every(e, "z1", 1.5, dt):   # 经文开出来的莲瓣
				Spells.ring(b, P, 20, 38.0, t * 0.4, 8, 4)
		"lwbya":  # 「圣尼公之大空卷轴」：一卷经文从左右展开，一行一行地念下来；每一行都有一个字漏了
			if Spells.every(e, "fl", 2.5, dt):   # 身后开一朵大莲花，里外两层
				Spells.flower(b, P, 8, 48, 52.0, t * 0.3, 8, 3)
				Spells.flower(b, P, 8, 32, 36.0, t * 0.3, 0, 4)
			if Spells.every(e, "_a", 1.25, dt):
				var k := _n(e, "k")
				var gx := clampf(W * (0.5 + 0.36 * sin(k * 0.9)) + randf_range(-10.0, 10.0), 22.0, W - 22.0)
				for i in 17:
					var x := 6.0 + i * (W - 12.0) / 16.0
					if absf(x - gx) < 17.0:
						continue
					var bl = b.bullets.add(Vector2(x, -4.0), Vector2(0, 47.0), 6, [7, 4, 3][k % 3])
					Spells.hold(bl, absf(i - 8) * 0.03)
			if Spells.every(e, "b", 1.7, dt):
				for i in 8:   # 莲花
					for j in 3:
						Spells.shot(b, P, TAU * i / 8.0 + (j - 1) * 0.16 + t * 0.4, 58.0 - absi(j - 1) * 9.0, 0, 3 if j == 1 else 6)
			if Spells.every(e, "c", 2.6, dt):
				b.bullets.laser(P, Spells.aim(b, P), 480.0, 9.0, 0.9, 0.5, 4)
