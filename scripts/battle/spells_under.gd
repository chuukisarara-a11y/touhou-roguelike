class_name SpellsUnder
## 第二章的另一条路「旧地狱」（v0.65）：琪斯美、庭渡久侘歌、火焰猫燐，章末的星熊勇仪和灵乌路空。

const IDS := ["kis0", "kis1", "kis2", "kis3", "kut0", "kut1", "kut2", "kut3", "ori0", "ori1", "ori2", "ori3",
	"yug1", "yug2", "yug3", "yug4", "yug5", "lwyug", "uts1", "uts2", "uts3", "uts4", "uts5", "lwuts"]

static func _n(e, key: String) -> int:
	var k: int = e.tm.get(key, 0)
	e.tm[key] = k + 1
	return k

## 一只水桶：底下一排大弹，两边立起来，顶上一根提梁。整只往同一个方向走
static func _bucket(b, c: Vector2, vel: Vector2, wait: float, col: int) -> Array:
	var out := []
	for p in [Vector2(-9, 0), Vector2(0, 2), Vector2(9, 0), Vector2(-11, -9), Vector2(11, -9)]:
		out.append(b.bullets.add(c + p, vel, 1, col))
	for i in 5:
		var a := PI + PI * i / 4.0
		out.append(b.bullets.add(c + Vector2(cos(a) * 11.0, -12.0 + sin(a) * 9.0), vel, 0, 7))
	if wait > 0.0:
		for bl in out:
			Spells.hold(bl, wait)
	return out

## 一颗太阳：n 颗大弹挤成的圆盘，慢慢往外飞
static func _sun(b, c: Vector2, r: float, vel: Vector2, cols: Array, wait := 0.0) -> void:
	for k in 3:
		var n: int = [1, 6, 12][k]
		for i in n:
			var bl = b.bullets.add(c + Vector2.from_angle(TAU * i / n) * r * k / 2.0, vel, 1, cols[k % cols.size()])
			if wait > 0.0:
				Spells.hold(bl, wait)

static func run(e, id: String, dt: float, b) -> void:
	var t: float = e.pt
	var P: Vector2 = e.pos
	var W: float = G.FIELD_W
	var H: float = b.field_h
	var pp: Vector2 = b.player.position
	SpellsMid._tick_later(e, dt)
	match id:
		# ---------------------------------------------------------------- 琪斯美
		"kis0":  # 热身：井水一圈圈荡开，隔一会儿朝你泼一瓢
			if Spells.every(e, "a", 0.95, dt):
				var o := _n(e, "k") * 0.17
				for i in 32:   # 水纹：一起一伏的八瓣
					Spells.shot(b, P, o + TAU * i / 32.0, 44.0 + 5.0 * cos(TAU * i / 4.0), 0, 5 if i % 4 else 1)
			if Spells.every(e, "b", 1.7, dt):
				for bl in Spells.jitter(Spells.fan(b, P, Spells.aim(b, P), 6, 0.5, 78.0, 2, 1), 0.08, 0.22):
					pass
		"kis1":  # 怪奇「钓瓶落之怪」：水桶吊在屏幕顶上，先看见绳子，再一只接一只砸下来，摔碎时水花四溅
			if Spells.every(e, "_a", 2.5, dt):
				var k := _n(e, "k")
				var xs := [0.2, 0.5, 0.8] if k % 2 else [0.34, 0.66]
				for i in xs.size():
					var c := Vector2(clampf(W * xs[i] + randf_range(-9.0, 9.0), 16.0, W - 16.0), 26.0)
					var w := 0.75 + i * 0.32
					b.bullets.laser(Vector2(c.x, 0), PI / 2.0, H, 0.6, w, 0.1, 6)   # 绳子
					var bk := _bucket(b, c, Vector2(0, 118.0), w, 0 if i % 2 else 3)
					var y1 := H * randf_range(0.5, 0.66)
					SpellsMid._later(e, w + (y1 - 26.0) / (118.0 * b.bullets.speed_mult()), func():
						var hit := false
						for bl in bk:
							hit = hit or not bl.dead
							bl.dead = true
						if hit:
							b.fx.burst(Vector2(c.x, y1), Color(0.6, 0.9, 1.0), 14, 34.0)
							for j in 14:
								var s = b.bullets.add(Vector2(c.x, y1), Vector2.from_angle(TAU * j / 14.0) * (30.0 if j % 2 else 46.0), 0, 5 if j % 2 else 1)
								s.acc = Vector2(0, 14.0)
								s.maxs = 66.0)
			if Spells.every(e, "b", 1.1, dt):
				Spells.ring(b, P, 11, 48.0, t * 0.8, 2, 2)
		"kis2":  # 钓瓶「飞入井中」：外圈的弹先围成一口井，再一齐往井心掉，掉穿之后从对面飞出去
			if Spells.every(e, "_a", 1.9, dt):
				var c := Vector2(clampf(pp.x + randf_range(-46.0, 46.0), 50.0, W - 50.0), H * randf_range(0.3, 0.4))
				var off := randf() * TAU
				for r in 2:
					for i in 22:
						var a := off + TAU * (i + r * 0.5) / 22.0
						if (i + r) % 11 < 2:   # 井栏上留两个口
							continue
						var bl = b.bullets.add(c + Vector2.from_angle(a) * (44.0 + r * 13.0), Vector2.from_angle(a + PI + (0.16 if r else -0.16)) * (44.0 + r * 5.0), 1 if r == 0 else 0, 1 if r == 0 else 5)
						Spells.hold(bl, 0.85 + r * 0.2)
			if Spells.every(e, "b", 0.75, dt):
				Spells.fan(b, P, PI / 2.0 + sin(t * 0.9) * 0.7, 8, 2.2, 58.0, 2, 3)
		"kis3":  # 钓瓶「井下的毁灭者」：她左右荡着绳子，桶甩到哪边，水就往哪边泼
			var sw := sin(t * 1.5)
			var o := P + Vector2(sw * 62.0, 26.0 - absf(sw) * 10.0)
			if Spells.every(e, "a", 0.14, dt):
				var bl = b.bullets.add(o, Vector2(cos(t * 1.5) * 58.0, 40.0), 2, 5)
				bl.acc = Vector2(0, 34.0)
				bl.maxs = 92.0
				var b2 = b.bullets.add(o, Vector2(-cos(t * 1.5) * 40.0, -26.0), 0, 1)
				b2.acc = Vector2(0, 44.0)
				b2.maxs = 80.0
			if Spells.every(e, "b", 1.9, dt):
				_bucket(b, o, (pp - o).normalized() * 66.0, 0.35, 3)
			if Spells.every(e, "c", 1.2, dt):   # 井壁上的回声：一圈圈荡开
				Spells.ring(b, P, 16, 43.0, t * 0.9, 2, 1)
		# ---------------------------------------------------------------- 庭渡久侘歌
		"kut0":  # 热身：羽毛扇着往两边落
			if Spells.every(e, "flw", 2.6, dt):   # 八瓣金菊，里外两层
				var fo := randf() * TAU
				Spells.flower(b, P, 8, 40, 50.0, fo, 2, 7)
				Spells.flower(b, P, 8, 20, 34.0, fo + PI / 8.0, 0, 0)
			if Spells.every(e, "a", 0.5, dt):
				var k := _n(e, "k")
				for i in 7:
					var bl = Spells.shot(b, P + Vector2((-14.0 if k % 2 else 14.0), 0), PI / 2.0 + (0.1 + i * 0.24) * (1.0 if k % 2 else -1.0), 62.0 - i * 4.0, 5, 7 if i % 2 else 6)
					bl.w = 0.35 if k % 2 else -0.35
			if Spells.every(e, "b", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 76.0, 0, 0)
		"kut1":  # 水符「分水的试练」：河水分成几股往下流，水道慢慢往一边拐，过一阵又拐回来，跟着旱地走
			if not e.tm.has("off"):
				e.tm["off"] = randf_range(0.0, 56.0)
				e.tm["dir"] = 1.0 if randf() < 0.5 else -1.0
			if Spells.every(e, "_c", 2.6, dt) and randf() < 0.6:
				e.tm["dir"] = -float(e.tm["dir"])
			e.tm["off"] += float(e.tm["dir"]) * 13.0 * dt
			if Spells.every(e, "a", 0.13, dt):
				var off: float = e.tm["off"]
				for i in 4:
					var x := fposmod(off + i * 56.0, 224.0) - 12.0
					for s in [-6.0, 6.0]:
						var bl = b.bullets.add(Vector2(x + s + sin(t * 1.5) * 7.0, -6.0), Vector2(0.0, 78.0), 2, 1 if s < 0.0 else 5)
						bl.r = minf(bl.r, 2.0)
			if Spells.every(e, "b", 1.9, dt):
				Spells.ring(b, P, 11, 48.0, t, 0, 7)
			if Spells.every(e, "d", 3.0, dt):
				Spells.shot(b, P, Spells.aim(b, P), 62.0, 1, 3)
		"kut2":  # 光符「瞭望的试练」：她往下看一眼，视线所及的扇形里就落下一整片光；扇形的边先亮出来
			if Spells.every(e, "_a", 2.6, dt):
				var a := Spells.aim(b, P) + randf_range(-0.12, 0.12)
				for s in [-0.42, 0.42]:
					b.bullets.laser(P, a + s, 480.0, 2.0, 0.8, 0.9, 7)
				for r in 6:
					for i in 7:
						if (i + r) % 3 == 0:
							continue
						var bl = b.bullets.add(P, Vector2.from_angle(a - 0.33 + i * 0.11) * 86.0, 6, 7 if r % 2 else 6)
						Spells.hold(bl, 0.8 + r * 0.16)
			if Spells.every(e, "b", 0.62, dt):
				var k := _n(e, "k")
				Spells.ring(b, P, 15, 46.0, k * 0.31, 8 if k % 2 else 0, 2 if k % 2 else 7)
		"kut3":  # 鬼符「鬼渡的试练」：两岸各站一排鬼火，左边的往右渡，右边的往左渡，河中央错身而过
			if Spells.every(e, "hen", 3.0, dt):   # 一只大公鸡
				Spells.stamp(b, P + Vector2(randf_range(-30.0, 30.0), 10.0), ["..0....", ".66...6", "766..66", ".666666", "..6666.", "...66..", "..7.7.."], Vector2.from_angle(Spells.aim(b, P) + randf_range(-0.55, 0.55)) * 46.0, 6.0, 0.4)
			if Spells.every(e, "_a", 2.2, dt):
				var k := _n(e, "k")
				var gap := randi_range(2, 7)
				for i in 10:
					if absi(i - gap) < 1:
						continue
					var y := H * 0.26 + i * H * 0.07
					var s := 1.0 if (i + k) % 2 else -1.0
					var bl = b.bullets.add(Vector2(4.0 if s > 0.0 else W - 4.0, y), Vector2(s * 42.0, 12.0), 1, 4 if s > 0.0 else 0)
					Spells.hold(bl, 0.7 + i * 0.05)
					var b2 = b.bullets.add(Vector2(4.0 if s > 0.0 else W - 4.0, y + 9.0), Vector2(s * 50.0, 16.0), 0, 3)
					Spells.hold(b2, 0.95 + i * 0.05)
			if Spells.every(e, "b", 0.9, dt):
				for bl in Spells.ring(b, P, 12, 54.0, t * 0.5, 2, 7):
					bl.w = 0.3
			if Spells.every(e, "c", 0.3, dt):   # 渡船的灯，从她手里一左一右转着放下来
				var k2 := _n(e, "k2")
				for s in [-1.0, 1.0]:
					Spells.shot(b, P, PI / 2.0 + s * k2 * 0.26, 46.0, 9, 4 if s > 0.0 else 0)
		# ---------------------------------------------------------------- 火焰猫燐
		"ori0":  # 热身：左一爪右一爪
			if Spells.every(e, "a", 0.8, dt):
				var s := 1.0 if _n(e, "k") % 2 else -1.0
				for i in 3:
					for j in 5:
						var bl = b.bullets.add(P + Vector2(s * (26.0 - i * 9.0) - s * j * 5.0, -8.0 + j * 6.0), Vector2(-s * 16.0, 66.0 + j * 3.0), 2, 0)
						Spells.hold(bl, j * 0.05 + i * 0.07)
			if Spells.every(e, "b", 1.3, dt):
				Spells.ring(b, P, 14, 46.0, t * 0.7, 0, 4)
		"ori1":  # 猫符「怨灵猫乱步」：她在场上东窜西窜，每个落脚点都炸开一圈怨灵
			if Spells.every(e, "_a", 1.05, dt):
				var k := _n(e, "k")
				var q := Vector2(W * [0.2, 0.75, 0.4, 0.85, 0.15, 0.6][k % 6] + randf_range(-10.0, 10.0), H * [0.14, 0.24, 0.3, 0.16, 0.26, 0.2][k % 6])
				b.fx.burst(q, Color(1.0, 0.4, 0.5), 10, 26.0)
				var off := randf() * TAU
				for i in 16:
					var bl = b.bullets.add(q, Vector2.from_angle(off + TAU * i / 16.0) * (54.0 if i % 2 else 40.0), 1 if i % 4 == 0 else 2, 0 if i % 2 else 4)
					Spells.hold(bl, 0.45)
					bl.w = 0.28 if k % 2 else -0.28
				for i in 12:   # 里圈再套一圈小怨灵，往反方向转，两圈交错成一朵花
					var bl = b.bullets.add(q, Vector2.from_angle(off + TAU * i / 12.0) * 31.0, 0, 5)
					Spells.hold(bl, 0.45)
					bl.w = -0.28 if k % 2 else 0.28
			if Spells.every(e, "b", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.3, 80.0, 2, 6)
			if Spells.every(e, "cat", 2.6, dt):   # 竖着耳朵的猫脸，朝你慢慢飘
				Spells.stamp(b, P + Vector2(0, 14), ["0.....0", "00...00", "0000000", "0.0.0.0", "0000000", ".00300.", "..000.."], Vector2.from_angle(Spells.aim(b, P) + randf_range(-0.6, 0.6)) * 46.0, 6.0, 0.35)
		"ori2":  # 咒精「僵尸妖精」：妖精慢慢飘下来，过一会儿「死」掉，炸开；再过一会儿又站起来，补一枪
			if Spells.every(e, "wh", 2.8, dt):   # 火车的车轮从一边滚到另一边
				var ws := 1.0 if _n(e, "wh") % 2 else -1.0
				var wc := Vector2(26.0 if ws > 0 else W - 26.0, H * randf_range(0.2, 0.36))
				for i in 16:
					Spells.hold(b.bullets.add(wc + Vector2.from_angle(TAU * i / 16.0) * 17.0, Vector2(ws * 38.0, 22.0), 0, 0 if i % 2 else 7), 0.5)
				for i in 6:
					Spells.hold(b.bullets.add(wc + Vector2.from_angle(TAU * i / 6.0) * 8.0, Vector2(ws * 38.0, 22.0), 0, 7), 0.5)
			if Spells.every(e, "_a", 1.5, dt):
				var k := _n(e, "k")
				var q := Vector2(randf_range(24.0, W - 24.0), 20.0)
				var v := Vector2(randf_range(-7.0, 7.0), 46.0)
				var f = b.bullets.add(q, v, 7, 3 if k % 2 else 5)
				SpellsMid._later(e, 1.7, func():
					if f.dead:
						return
					f.dead = true
					var c: Vector2 = f.pos
					b.fx.burst(c, Color(0.8, 0.5, 1.0), 10, 24.0)
					for i in 10:
						b.bullets.add(c, Vector2.from_angle(TAU * i / 10.0) * 44.0, 0, 4)
					var g = b.bullets.add(c, Vector2(0, 0.1), 7, 6)
					SpellsMid._later(e, 1.1, func():
						if g.dead:
							return
						g.dead = true
						for i in 3:
							b.bullets.add(g.pos, (b.player.position - g.pos).normalized().rotated((i - 1) * 0.22) * 74.0, 2, 0)))
			if Spells.every(e, "b", 0.85, dt):
				Spells.ring(b, P, 17, 48.0, t * 0.6, 13 if _n(e, "k3") % 2 else 2, 5 if int(e.tm.get("k3", 0)) % 2 else 0)
		"ori3":  # 赎罪「旧地狱的针山」：细针从地里往上顶，先看见一点红光；针山每次留一条小路
			if Spells.every(e, "_a", 2.4, dt):
				var gap := clampf(pp.x + randf_range(-60.0, 60.0), 30.0, W - 30.0)
				for i in 14:
					var x := 6.0 + i * (W - 12.0) / 13.0
					if absf(x - gap) < 17.0:
						continue
					var h := H * (0.16 + 0.1 * absf(sin(i * 1.7 + t)))
					b.bullets.laser(Vector2(x, H + 2.0), -PI / 2.0, h, 4.0, 1.05, 0.5, 0)
					var bl = b.bullets.add(Vector2(x, H - h), Vector2(0, -34.0), 2, 3)
					Spells.hold(bl, 1.15)
					bl.life = 4.0
			if Spells.every(e, "b", 0.42, dt):
				var k := _n(e, "k")
				for i in 3:
					Spells.shot(b, P, k * 0.37 + TAU * i / 3.0, 52.0, 1, 4 if i else 0)
			if Spells.every(e, "c", 1.0, dt):
				Spells.ring(b, P, 14, 58.0, -t * 0.7, 2, 6)
			if Spells.every(e, "d", 1.4, dt):   # 罪人的魂，飘在针山上头
				Spells.ring(b, P, 16, 36.0, t * 0.5, 13, 5)
		# ---------------------------------------------------------------- 星熊勇仪
		"yug1":  # 怪轮「地狱之苦轮」：两只大铁轮滚着从两边压过来，轮辐往外甩火星
			if Spells.every(e, "_a", 2.8, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var c := Vector2(W * 0.5 - s * 58.0, P.y + 26.0)
				var v := Vector2(s * 17.0, 37.0)
				for i in 20:
					var a := TAU * i / 20.0
					var bl = b.bullets.add(c + Vector2.from_angle(a) * 27.0, v, 1, 0)
					Spells.hold(bl, 0.5)
					if i % 5 == 0:
						for r in [9.0, 18.0]:
							Spells.hold(b.bullets.add(c + Vector2.from_angle(a) * r, v, 0, 7), 0.5)
				for j in 5:   # 甩出来的火星
					SpellsMid._later(e, 0.9 + j * 0.55, func():
						var c2: Vector2 = c + v * b.bullets.speed_mult() * (0.4 + j * 0.55)
						for i in 8:
							b.bullets.add(c2 + Vector2.from_angle(TAU * i / 8.0 + j * 0.4) * 30.0, Vector2.from_angle(TAU * i / 8.0 + j * 0.4 + s * 0.9) * 50.0, 2, 3))
			if Spells.every(e, "b", 0.95, dt):
				Spells.ring(b, P, 16, 52.0, t * 0.5, 0, 6)
			if Spells.every(e, "c", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.36, 72.0, 2, 1)
		"yug2":  # 枷符「罪人不释之枷」：一环扣一环的锁链甩下来，左右交叉，链环之间能钻过去
			if Spells.every(e, "_a", 1.7, dt):
				var k := _n(e, "k")
				for s in ([-1.0, 1.0] if k % 2 else [-1.0, 0.0, 1.0]):
					var a: float = PI / 2.0 + s * (0.34 + 0.2 * (k % 3))
					for i in 7:
						for j in 6:
							var bl = b.bullets.add(P, Vector2.from_angle(a) * 64.0, 0, 6 if i % 2 else 4)
							var p := Vector2.from_angle(TAU * j / 6.0) * Vector2(9.0, 5.0)
							bl.pos += p.rotated(a)
							Spells.hold(bl, 0.05 + i * 0.3)
			if Spells.every(e, "b", 0.6, dt):
				var k2 := _n(e, "k2")
				Spells.ring(b, P, 12, 50.0, k2 * 0.24, 1, 0)
			if Spells.every(e, "c", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 4, 0.8, 78.0, 2, 7)
		"yug3":  # 四天王奥义「三步必杀」：一步、两步，圈越来越密；第三步满场都是，慢下来让你找路
			if Spells.every(e, "_a", 4.4, dt):
				b.fx.text(P + Vector2(0, -26), "一步", Color(1, 0.8, 0.4))
				b.shake = maxf(b.shake, 0.08)
				var o1 := randf() * TAU
				for r in 2:
					Spells.ring(b, P, 24, 66.0 - r * 14.0, o1 + r * 0.13, 1, 0)
				SpellsMid._later(e, 1.0, func():
					b.fx.text(e.pos + Vector2(0, -26), "两步", Color(1, 0.65, 0.3))
					b.shake = maxf(b.shake, 0.12)
					for r in 3:
						Spells.ring(b, e.pos, 28, 68.0 - r * 12.0, o1 + 0.1 + r * 0.11, 1 if r == 0 else 0, 7))
				SpellsMid._later(e, 2.0, func():
					b.fx.text(e.pos + Vector2(0, -26), "必杀", Color(1, 0.4, 0.3))
					b.shake = maxf(b.shake, 0.22)
					Au.sfx("drum", 0.0, 0.0, 0.8)
					var o3 := randf() * TAU
					for r in 6:
						for i in 28:
							var a := o3 + TAU * (i + r * 0.5) / 28.0
							if absf(wrapf(a - Spells.aim(b, e.pos) - 0.5 * sin(o3), -PI, PI)) < 0.09:   # 靠近你的地方留一条缝
								continue
							var bl = b.bullets.add(e.pos + Vector2.from_angle(a) * (6.0 + r * 13.0), Vector2.from_angle(a) * (74.0 - r * 4.0), 1 if r % 3 == 0 else 0, [0, 7, 3][r % 3])
							bl.drag = 0.35)
			if t > 1.0 and Spells.every(e, "b", 0.85, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 68.0, 2, 6)
		"yug4":  # 力业「大江山岚」：一阵山风从侧面刮过来，所有的弹都被吹得往一边斜
			var wind := 1.0 if fmod(t, 7.0) < 3.5 else -1.0
			if Spells.every(e, "a", 0.09, dt):
				var x := randf_range(-50.0, W + 50.0)
				var bl = b.bullets.add(Vector2(x, -6.0), Vector2(wind * randf_range(16.0, 32.0), randf_range(56.0, 78.0)), 2, [5, 6, 1][randi() % 3])
				bl.acc = Vector2(wind * 9.0, 0)
				bl.maxs = 96.0
			if Spells.every(e, "b", 1.35, dt):
				for bl in Spells.ring(b, P, 14, 48.0, t * 0.6, 1, 2):
					bl.acc = Vector2(wind * 12.0, 0)
					bl.maxs = 70.0
			if Spells.every(e, "c", 1.8, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 1.0, 70.0, 0, 0)
			if Spells.every(e, "w", 1.7, dt):   # 一团旋风：三条弯弯的风尾，整团横着吹过去
				var c := Vector2(24.0 if wind > 0.0 else W - 24.0, randf_range(H * 0.2, H * 0.45))
				for arm in 3:
					for j in 6:
						Spells.hold(b.bullets.add(c + Vector2.from_angle(TAU * arm / 3.0 + j * 0.42 * wind) * (4.0 + j * 4.0), Vector2(wind * 46.0, 20.0), 0, 5), 0.6)
		"yug5":  # 鬼声「毁灭之咆哮」：大吼一声，一层层弧形的声浪推下来，每层的缺口错开
			if Spells.every(e, "_a", 2.3, dt):
				b.shake = maxf(b.shake, 0.1)
				for r in 4:
					var gap := randf_range(0.5, PI - 0.5)
					SpellsMid._later(e, r * 0.26, func():
						for i in 25:
							var a := PI * i / 24.0
							if absf(a - gap) < 0.17:
								continue
							b.bullets.add(e.pos + Vector2.from_angle(a) * 8.0, Vector2.from_angle(a) * 72.0, 1 if r % 2 == 0 else 0, [0, 7, 3, 7][r]))
			if Spells.every(e, "b", 0.7, dt):
				Spells.ring(b, P, 7, 44.0, t * 1.1, 2, 4)
		"lwyug":  # 鬼符「怪力乱神」：她一拳打在地上，全场的弹先浮起来停住，再往四面八方乱飞
			if Spells.every(e, "fl", 3.3, dt):   # 拳风：一圈带尖角的金光
				Spells.flower(b, P, 12, 60, 64.0, t, 2, 7, 0.35)
				Spells.ring(b, P, 18, 38.0, t, 1, 0)
			if Spells.every(e, "_a", 3.3, dt):
				var k := _n(e, "k")
				b.shake = maxf(b.shake, 0.2)
				Au.sfx("drum", -2.0, 0.0, 0.9)
				var n := 46
				for i in n:
					var q := Vector2(fposmod(i * 61.8 + k * 23.0, W), H * (0.08 + 0.62 * fposmod(i * 0.382 + k * 0.17, 1.0)))
					if q.distance_to(pp) < 46.0:
						continue
					var a := i * 2.4 + k
					var bl = b.bullets.add(q, Vector2.from_angle(a) * (36.0 + (i % 3) * 9.0), 1 if i % 3 == 0 else 0, [0, 7, 3, 4][i % 4])
					Spells.hold(bl, 1.0 + (i % 5) * 0.12)
			if Spells.every(e, "b", 0.5, dt):
				var k2 := _n(e, "k2")
				Spells.ring(b, P, 10, 58.0, k2 * 0.29, 2, 0 if k2 % 2 else 7)
			if Spells.every(e, "c", 1.4, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.34, 76.0, 1, 6)
		# ---------------------------------------------------------------- 灵乌路空
		"uts1":  # 核热「核聚变」：两团火球从两边飞到中间撞在一起，合成一颗更大的再炸开
			if Spells.every(e, "_a", 2.2, dt):
				var c := Vector2(W * randf_range(0.36, 0.64), H * randf_range(0.24, 0.34))
				var sp: float = 62.0
				var d := 74.0
				for s in [-1.0, 1.0]:
					for i in 7:
						var p := Vector2.ZERO if i == 6 else Vector2.from_angle(TAU * i / 6.0) * 8.0
						var bl = b.bullets.add(c + Vector2(s * d, -10.0) + p, Vector2(-s * sp, 8.0), 1, 0 if s < 0.0 else 7)
						bl.life = d / (sp * b.bullets.speed_mult())
				SpellsMid._later(e, d / (sp * b.bullets.speed_mult()), func():
					b.fx.burst(c, Color(1.0, 0.8, 0.4), 22, 46.0)
					b.shake = maxf(b.shake, 0.1)
					var off := randf() * TAU
					for r in 3:
						for i in 22:
							b.bullets.add(c, Vector2.from_angle(off + TAU * (i + r * 0.33) / 22.0) * (36.0 + r * 13.0), 1 if r == 1 else 0, [7, 0, 3][r]))
			if Spells.every(e, "b", 0.85, dt):
				Spells.ring(b, P, 18, 48.0, -t * 0.6, 2, 2)
			if Spells.every(e, "c", 1.9, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 66.0, 1, 1)
		"uts2":  # 爆符「百万耀斑」：制御棒对准你，先亮一条细线，再轰出一道粗光；光走过的地方往两边冒火
			if Spells.every(e, "rad", 3.0, dt):   # 核能标志
				Spells.stamp(b, Vector2(randf_range(38.0, W - 38.0), P.y + 4.0), ["77...77", "777.777", ".7...7.", "...0...", ".......", "..777..", ".77777."], Vector2(randf_range(-9.0, 9.0), 42.0), 6.0, 0.4)
			if Spells.every(e, "_a", 3.2, dt):
				var a := Spells.aim(b, P)
				b.bullets.laser(P, a, 520.0, 24.0, 1.1, 0.9, 7)
				var d := Vector2.from_angle(a)
				for i in 9:
					for s in [-1.0, 1.0]:
						SpellsMid._later(e, 1.15 + i * 0.07, func():
							var bl = b.bullets.add(P + d * (40.0 + i * 36.0), d.rotated(s * PI / 2.0) * 38.0, 1 if i % 2 else 0, 0 if i % 2 else 3)
							bl.acc = Vector2(0, 8.0)
							bl.maxs = 56.0)
			if Spells.every(e, "b", 0.5, dt):
				var k := _n(e, "k")
				Spells.ring(b, P, 15, 50.0, k * 0.2, 0, 7 if k % 2 else 0)
			if Spells.every(e, "c", 1.6, dt):
				Spells.fan(b, P, PI / 2.0, 11, 2.8, 60.0, 2, 2)
		"uts3":  # 「地狱的人造太阳」：一颗大太阳挂在中间，不停地往外喷日珥，火舌一边转一边弯
			var c := Vector2(W / 2.0, H * 0.27)
			if not e.tm.has("sun"):
				e.tm["sun"] = true
				b.fx.burst(c, Color(1, 0.7, 0.3), 30, 60.0)
			if Spells.every(e, "_s", 1.2, dt):   # 太阳本体：一层一层的大弹，碰到会痛
				for i in 12:
					var bl = b.bullets.add(c + Vector2.from_angle(TAU * i / 12.0 + t * 0.4) * 21.0, Vector2(0, 0.1), 1, [0, 7][i % 2])
					bl.life = 1.24
			if Spells.every(e, "a", 0.12, dt):
				for i in 4:
					var bl = b.bullets.add(c + Vector2.from_angle(t * 0.55 + TAU * i / 4.0) * 24.0, Vector2.from_angle(t * 0.55 + TAU * i / 4.0) * 60.0, 2 if i % 2 else 0, 0 if i % 2 else 7)
					bl.w = 0.5
			if Spells.every(e, "b", 1.9, dt):
				for bl in Spells.ring(b, c, 16, 40.0, randf() * TAU, 1, 3):
					bl.w = -0.2
			if Spells.every(e, "d", 1.6, dt):
				Spells.fan(b, c, (pp - c).angle(), 3, 0.5, 66.0, 0, 6)
			if Spells.every(e, "z4", 1.4, dt):   # 外面一圈日冕
				Spells.ring(b, P, 20, 40.0, -t * 0.5, 9, 0)
		"uts4":  # 焰星「十凶星」：十颗星在她身边排成一圈，转着转着一颗接一颗朝你掉下来
			if Spells.every(e, "_a", 3.6, dt):
				var off := randf() * TAU
				for i in 10:
					var q := P + Vector2.from_angle(off + TAU * i / 10.0) * Vector2(58.0, 34.0)
					q.x = clampf(q.x, 10.0, W - 10.0)
					q.y = maxf(q.y, 12.0)
					var st := []
					for j in 5:
						st.append(b.bullets.add(q + Vector2.from_angle(TAU * j / 5.0 - PI / 2.0) * 6.0, Vector2(0, 0.1), 4, 7 if i % 2 else 0))
					SpellsMid._later(e, 0.9 + i * 0.22, func():
						var v: Vector2 = (b.player.position - q).normalized().rotated(randf_range(-0.12, 0.12)) * 74.0 * b.bullets.speed_mult()
						for bl in st:
							bl.vel = v)
			if Spells.every(e, "b", 0.75, dt):
				Spells.ring(b, P, 14, 46.0, t * 0.55, 0, 4)
			if Spells.every(e, "c", 0.9, dt):
				Spells.fan(b, P, PI / 2.0 + sin(t) * 0.8, 4, 0.9, 58.0, 2, 3)
		"uts5":  # 核热「核反应失控」：反应堆一下一下地涨，圈的间隔越来越短，涨到头停一口气
			var u := fmod(t, 6.4)
			var iv := lerpf(0.75, 0.2, clampf(u / 4.6, 0.0, 1.0))
			if u < 4.6 and Spells.every(e, "a", iv, dt):
				var k := _n(e, "k")
				for bl in Spells.ring(b, P, 20, 56.0, k * 0.17, 1 if k % 3 == 0 else 0, [0, 7, 2][k % 3]):
					bl.w = 0.16 if k % 2 else -0.16
			if Spells.every(e, "_w", 6.4, dt):
				for x in [0.12, 0.88]:   # 警示灯
					b.bullets.laser(Vector2(W * x, 0), PI / 2.0, H, 12.0, 1.4, 2.4, 0)
			if Spells.every(e, "c", 1.0, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 74.0, 2, 6)
				Spells.ring(b, P, 18, 38.0, t, 9, 0)
		"lwuts":  # 「地底太阳」：太阳在头顶越烧越大，把弹往回吸，吸够了再一口气喷出来
			var c3 := Vector2(W / 2.0, H * 0.18)
			var u2 := fmod(t, 5.6)
			if u2 < 3.4 and Spells.every(e, "a", 0.1, dt):   # 从四周吸进来的火星，走直线，看得清
				for i in 2:
					var a := randf_range(0.12, PI - 0.12)
					var q := c3 + Vector2.from_angle(a) * 230.0
					if q.distance_to(pp) < 40.0:
						continue
					var bl = b.bullets.add(q, (c3 - q).normalized() * 66.0, 0, 7 if i else 3)
					bl.life = 214.0 / (66.0 * b.bullets.speed_mult())
			if Spells.every(e, "_b", 5.6, dt):
				for r in 6:
					SpellsMid._later(e, 3.6 + r * 0.24, func():
						if r == 0:
							b.shake = maxf(b.shake, 0.22)
							Au.sfx("fire", -2.0, 0.0, 0.8)
						Spells.ring(b, c3, 24, 70.0 - r * 3.0, r * 0.11 * (1.0 if int(t) % 2 else -1.0), 1 if r % 2 == 0 else 2, [0, 7, 3][r % 3]))
			if Spells.every(e, "_s", 0.6, dt):
				for i in 14:
					var bl = b.bullets.add(c3 + Vector2.from_angle(TAU * i / 14.0 - t * 0.5) * (17.0 + minf(u2, 3.4) * 4.0), Vector2(0, 0.1), 1, [7, 0][i % 2])
					bl.life = 0.64
			if Spells.every(e, "c", 1.5, dt):
				Spells.fan(b, c3, (pp - c3).angle(), 3, 0.44, 70.0, 2, 6)
			if Spells.every(e, "d", 0.2, dt):   # 日冕：两股火舌一正一反地卷出来，越靠下越散
				var k := _n(e, "kd")
				for i in 3:
					Spells.shot(b, c3, k * 0.17 + TAU * i / 3.0, 48.0, 9, 0)
					Spells.shot(b, c3, -k * 0.13 + TAU * i / 3.0, 40.0, 9, 7)
