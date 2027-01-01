class_name SpellsMoon
## 第三章的另一条路「寂静月都」（v0.60）：哆来咪、铃瑚、克劳恩皮丝、绵月依姬，章末的稀神探女和纯狐。

const IDS := ["dor0", "dor1", "dor2", "dor3", "rin0", "rin1", "rin2", "rin3", "clo0", "clo1", "clo2", "clo3", "yor0", "yor1", "yor2", "yor3",
	"sag1", "sag2", "sag3", "sag4", "sag5", "lwsag", "jun1", "jun2", "jun3", "jun4", "jun5", "jun6", "lwjun"]

static func _n(e, key: String) -> int:
	var k: int = e.tm.get(key, 0)
	e.tm[key] = k + 1
	return k

## 一串团子：三颗大弹排成一列往同一个方向飞，前面一小截竹签
static func _dango(b, pos: Vector2, ang: float, spd: float, wait := 0.0) -> void:
	var d := Vector2.from_angle(ang)
	for i in 3:
		var bl = b.bullets.add(pos - d * (i * 8.0), d * spd, 1, [3, 6, 2][i])
		if wait > 0.0:
			Spells.hold(bl, wait)
	var st = b.bullets.add(pos + d * 8.0, d * spd, 2, 6)
	if wait > 0.0:
		Spells.hold(st, wait)

static func run(e, id: String, dt: float, b) -> void:
	var t: float = e.pt
	var P: Vector2 = e.pos
	var W: float = G.FIELD_W
	var H: float = b.field_h
	var pp: Vector2 = b.player.position
	match id:
		# ---------------------------------------------------------------- 哆来咪·苏伊特
		"dor0":  # 热身：梦的泡泡，三种颜色轮着冒，飘着飘着拐弯
			if Spells.every(e, "a", 0.7, dt):
				var k: int = _n(e, "k")
				for bl in Spells.ring(b, P, 16, 50.0, k * 0.23, [0, 1, 0][k % 3], [3, 1, 4][k % 3]):
					bl.w = 0.3 if k % 2 else -0.3
			if Spells.every(e, "b", 1.6, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.7, 74.0, 0, 6)
		"dor1":  # 梦符「绯红色的噩梦」：六条红色的带子从她身上甩出来，一拨往左卷、一拨往右卷
			if Spells.every(e, "a", 0.1, dt):
				var turn := 1.0 if fmod(t, 5.0) < 2.5 else -1.0
				for i in 6:
					var bl = Spells.shot(b, P, turn * t * 0.5 + TAU * i / 6.0, 64.0, 2, 0 if i % 2 else 3)
					if bl != null:
						bl.w = turn * 0.55
			if Spells.every(e, "_b", 2.5, dt):   # 换方向的一瞬间冒一圈大泡泡
				Spells.ring(b, P, 12, 40.0, randf() * TAU, 1, 4)
			if Spells.every(e, "c", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 2, 0.5, 70.0, 0, 6)
		"dor2":  # 梦符「捕梦网」：织出一张圆网停在半空，过一会儿网线松开，慢慢散落
			if Spells.every(e, "_a", 2.3, dt):
				var k: int = _n(e, "k")
				var c := Vector2(W * [0.3, 0.7, 0.5][k % 3] + randf_range(-10.0, 10.0), H * randf_range(0.2, 0.32))
				var off := randf() * TAU
				for r in 3:
					for i in 14:
						var a := off + TAU * (i + r * 0.5) / 14.0
						var bl = b.bullets.add(c + Vector2.from_angle(a) * (12.0 + r * 12.0), Vector2.from_angle(a + (0.5 if k % 2 else -0.5)) * (30.0 + r * 8.0), 0, [1, 5, 4][r])
						Spells.hold(bl, 0.9 + r * 0.18)
				for i in 3:   # 网底垂着三根羽毛
					Spells.hold(b.bullets.add(c + Vector2((i - 1) * 14.0, 44.0), Vector2((i - 1) * 9.0, 58.0), 5, 3), 1.0)
			if Spells.every(e, "b", 0.9, dt):
				Spells.ring(b, P, 12, 48.0, t * 0.6, 0, 3)
			if Spells.every(e, "c", 1.9, dt):
				Spells.shot(b, P, Spells.aim(b, P), 70.0, 1, 4)
		"dor3":  # 超特急「梦幻快车」：先亮一条轨道，再有一列车横着开过去；车与车之间错开高度
			if Spells.every(e, "sheep", 2.8, dt):   # 排队数着的羊
				Spells.stamp(b, P + Vector2(randf_range(-30.0, 30.0), 10.0), [".66666..", "66666644", "66666646", "66666644", ".66666..", ".4..4..."], Vector2.from_angle(Spells.aim(b, P) + randf_range(-0.55, 0.55)) * 44.0, 6.0, 0.4)
			if Spells.every(e, "_a", 1.25, dt):
				var k: int = _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var y: float = H * [0.36, 0.62, 0.48, 0.76, 0.55][k % 5]
				b.bullets.laser(Vector2(0.0 if s > 0 else W, y), 0.0 if s > 0 else PI, W, 0.6, 0.85, 0.12, 5)   # 轨道
				for c in 4:   # 四节车厢，每节六颗
					for i in 6:
						var bl = b.bullets.add(Vector2(-99, -99), Vector2(s * 105.0, 0.0), 6, [1, 5, 4, 3][c])
						var d := 0.9 + c * 0.24 + (i / 2) * 0.07
						Spells.hold(bl, d)
						Spells2.lay(e, bl, Vector2(-6.0 if s > 0 else W + 6.0, y + (-4.0 if i % 2 else 4.0)), d - 0.02)
			Spells2.lay_tick(e, dt)
			if Spells.every(e, "b", 1.0, dt):
				Spells.ring(b, P, 14, 44.0, t * 0.7, 2, 4)
			if Spells.every(e, "c", 2.0, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 64.0, 0, 6)
		# ---------------------------------------------------------------- 铃瑚
		"rin0":  # 热身：一边吃一边扔，团子串成扇面
			if Spells.every(e, "a", 1.1, dt):
				var a := Spells.aim(b, P)
				for i in 3:
					_dango(b, P, a + (i - 1) * 0.6, 62.0)
			if Spells.every(e, "b", 0.8, dt):
				Spells.ring(b, P, 16, 50.0, t * 0.5, 0, 0)
		"rin1":  # 兔符「草莓团子」：竹签先转着排成一圈停住，再一起飞出去；中间补红色的草莓籽
			if Spells.every(e, "_a", 1.7, dt):
				var k: int = _n(e, "k")
				var n := 9
				for i in n:
					var a := k * 0.35 + TAU * i / n
					_dango(b, P + Vector2.from_angle(a) * 30.0, a, 56.0, 0.6)
			if Spells.every(e, "b", 0.16, dt):
				for s in [-1.0, 1.0]:
					Spells.shot(b, P, PI / 2.0 + s * (0.25 + absf(sin(t * 0.9)) * 1.3), 68.0, 2, 0)
			if Spells.every(e, "c", 1.3, dt):
				Spells.fan(b, P, Spells.aim(b, P), 4, 0.6, 72.0, 0, 3)
		"rin2":  # 兔符「浆果浆果团子」：大团子落到半路裂开，蹦出一圈浆果
			if Spells.every(e, "_a", 0.95, dt):
				var k: int = _n(e, "k")
				var bl = b.bullets.add(P, Vector2(randf_range(-48.0, 48.0), randf_range(48.0, 66.0)), 1, [3, 6, 2][k % 3])
				if bl != null:
					bl.split = randf_range(1.1, 1.7)
					bl.split_n = 12
					bl.split_spread = TAU * 11.0 / 12.0
			if Spells.every(e, "b", 1.1, dt):
				Spells.ring(b, P, 18, 46.0, t * 0.8, 2, 3)
			if Spells.every(e, "c", 1.8, dt):
				_dango(b, P, Spells.aim(b, P), 76.0)
		"rin3":  # 赏月「九月的满月」：月亮升起来，满月的一整圈慢慢涨开；兔子朝月亮旁边扔团子
			if Spells.every(e, "_a", 2.4, dt):
				var off := randf() * TAU
				var gap := randf() * TAU
				for r in 4:
					for i in 26:
						var a := off + TAU * i / 26.0
						if absf(wrapf(a - gap, -PI, PI)) < 0.34:   # 月亮缺一口
							continue
						Spells.hold(b.bullets.add(P + Vector2.from_angle(a) * (8.0 + r * 7.0), Vector2.from_angle(a) * (40.0 + r * 5.0), 0, 6 if r == 3 else 7), 0.5)
			if Spells.every(e, "b", 1.0, dt):
				for s in [-1.0, 1.0]:
					_dango(b, Vector2(W / 2.0 + s * (W / 2.0 - 8.0), 34.0), PI / 2.0 - s * randf_range(0.0, 0.45) * -1.0, 58.0)
			if Spells.every(e, "c", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.45, 72.0, 2, 0)
		# ---------------------------------------------------------------- 克劳恩皮丝
		"clo0":  # 热身：火把左右挥，红白蓝三色条纹
			if Spells.every(e, "a", 0.12, dt):
				var a := PI / 2.0 + sin(t * 2.2) * 1.3
				Spells.fan(b, P, a, 3, 0.5, 70.0, 4, [0, 6, 1][int(t * 2.5) % 3])
			if Spells.every(e, "b", 1.4, dt):
				Spells.ring(b, P, 18, 46.0, t, 0, 0)
		"clo1":  # 狱符「地狱月食」：月亮绕着她转，一路洒下蓝光；太阳那边喷出火；月亮挡住太阳的时候最安静
			var m := P + Vector2.from_angle(t * 1.4) * Vector2(52.0, 26.0)
			if Spells.every(e, "a", 0.3, dt):
				b.fx.burst(m, Color(0.6, 0.7, 1.0), 4, 12.0)
				for i in 5:
					Spells.shot(b, m, t * 1.7 + TAU * i / 5.0, 46.0, 1 if i == 0 else 0, 1)
			if Spells.every(e, "b", 0.55, dt) and sin(t * 1.4) < 0.72:   # 月亮在正前方时停火
				var k: int = _n(e, "k")
				Spells.ring(b, P, 16, 60.0, k * 0.19, 4, 0)
			if Spells.every(e, "c", 1.8, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.4, 78.0, 4, 3)
		"clo2":  # 狱符「闪光与条纹」：一条条横杠从上面压下来，每条留一个缺口；缺口一步一步挪，跟着走
			if Spells.every(e, "_a", 0.95, dt):
				var k: int = _n(e, "k")
				var gx: float = e.tm.get("gx", W / 2.0)
				gx = clampf(gx + randf_range(-32.0, 32.0), 32.0, W - 32.0)
				e.tm["gx"] = gx
				var x := 4.0
				while x < W:
					if absf(x - gx) > 24.0:
						b.bullets.add(Vector2(x, -6.0), Vector2(0, 52.0), 2 if k % 2 else 0, [0, 6, 1][k % 3])
					x += 9.0
			if Spells.every(e, "b", 1.3, dt):   # 星星
				Spells.ring(b, P, 11, 58.0, randf() * TAU, 4, 6)
		"clo3":  # 狱炎「擦弹地狱火」：地上先冒火星，再窜起一根根火柱；火柱之间正好站一个人，贴着擦弹最划算
			if Spells.every(e, "_a", 2.2, dt):
				var k: int = _n(e, "k")
				var x0 := randf_range(4.0, 34.0)
				for c in 5:
					var x := x0 + c * 42.0
					if x > W - 2.0:
						break
					b.fx.burst(Vector2(x, H - 8.0), Color(1.0, 0.5, 0.2), 6, 12.0)
					for i in 12:
						var bl = b.bullets.add(Vector2(-99, -99), Vector2(sin(i * 1.3) * 5.0, -88.0), 4 if i % 3 == 0 else 0, [0, 0, 3][i % 3])
						var d := 0.9 + i * 0.07
						Spells.hold(bl, d)
						Spells2.lay(e, bl, Vector2(x + sin(i * 2.1) * 5.0, H + 6.0), d - 0.02)
			Spells2.lay_tick(e, dt)
			if Spells.every(e, "b", 0.85, dt):
				Spells.ring(b, P, 15, 48.0, t * 0.9, 4, 1)
			if Spells.every(e, "c", 2.2, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.7, 66.0, 1, 0)
		# ---------------------------------------------------------------- 绵月依姬
		"yor0":  # 热身：拔剑，横一道、竖一道
			if Spells.every(e, "a", 0.95, dt):
				var k: int = _n(e, "k")
				var a := Spells.aim(b, P) + (0.35 if k % 2 else -0.35)
				for i in 11:
					var bl = b.bullets.add(P + Vector2.from_angle(a + PI / 2.0) * (i - 5) * 6.0, Vector2.from_angle(a) * (74.0 - absi(i - 5) * 3.0), 3, 6)
					Spells.hold(bl, 0.25)
			if Spells.every(e, "b", 0.9, dt):
				Spells.ring(b, P, 16, 48.0, t * 0.6, 0, 4)
		"yor1":  # 「火雷神」：先在地图上画出雷的落点，劈下来之后，七条火龙从落点窜开
			if Spells.every(e, "_a", 1.9, dt):
				var k: int = _n(e, "k")
				var x := clampf(pp.x + randf_range(-46.0, 46.0), 16.0, W - 16.0) if k % 2 else randf_range(20.0, W - 20.0)
				var y := H * randf_range(0.34, 0.5)
				b.bullets.laser(Vector2(x, -4.0), PI / 2.0, y + 4.0, 7.0, 0.8, 0.3, 5)
				for i in 7:
					var a := TAU * i / 7.0 + k * 0.4
					for j in 5:   # 一条龙：五颗一串，边飞边扭
						var bl = b.bullets.add(Vector2(-99, -99), Vector2.from_angle(a) * 56.0, 1 if j == 0 else 0, 0)
						if bl != null:
							bl.w = 0.35 if i % 2 else -0.35
						Spells.hold(bl, 0.85 + j * 0.1)
						Spells2.lay(e, bl, Vector2(x, y), 0.83 + j * 0.1)
			Spells2.lay_tick(e, dt)
			if Spells.every(e, "b", 1.0, dt):
				Spells.ring(b, P, 15, 46.0, t * 0.7, 2, 3)
			if Spells.every(e, "c", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 74.0, 3, 5)
		"yor2":  # 「天津瓮星」：一整片星河斜着流过去，中间漂着几颗特别亮的
			if Spells.every(e, "_a", 0.095, dt):
				var turn := fmod(t, 7.0) < 3.5
				var s := 1.0 if turn else -1.0
				var x := randf_range(-30.0, W) if turn else randf_range(0.0, W + 30.0)
				b.bullets.add(Vector2(x, -6.0), Vector2(s * 20.0, 62.0).rotated(randf_range(-0.05, 0.05)), 4, [6, 5, 1][randi() % 3])
			if Spells.every(e, "_b", 1.1, dt):
				var c := Vector2(randf_range(20.0, W - 20.0), randf_range(26.0, H * 0.28))
				for i in 10:
					Spells.hold(b.bullets.add(c, Vector2.from_angle(TAU * i / 10.0) * (58.0 if i % 2 else 36.0), 4, 7), 0.6)
			if Spells.every(e, "d", 0.3, dt):   # 星河的倒影：从她身边卷出来的两道细流
				var k := int(t / 0.3)
				for i in 2:
					Spells.shot(b, P, k * 0.2 + PI * i, 44.0, 2, 1)
			if Spells.every(e, "c", 1.4, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 76.0, 3, 6)
		"yor3":  # 「天照大御神」：岩户打开，日光一道道照出来，光与光之间慢慢转；日轮一圈一圈往外推
			if Spells.every(e, "_a", 4.2, dt):
				var k: int = _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var a0 := Spells.aim(b, P) + PI / 7.0
				for i in 7:
					b.bullets.laser(P, a0 + TAU * i / 7.0, 620.0, 6.0, 1.1, 2.3, [7, 6][i % 2], s * 0.13, e)
			if Spells.every(e, "b", 0.9, dt):
				var k2: int = _n(e, "k2")
				Spells.ring(b, P, 24, 52.0, k2 * 0.16, 0 if k2 % 2 else 2, 0 if k2 % 2 else 7)
			if Spells.every(e, "c", 1.3, dt):
				Spells.fan(b, P, Spells.aim(b, P), 4, 0.7, 68.0, 4, 6)
		# ---------------------------------------------------------------- 稀神探女
		"sag1":  # 玉符「乌合之咒」：一群黑乌鸦似的玉先四散，停住，再掉头朝你扑过来
			if Spells.every(e, "_a", 1.5, dt):
				var k: int = _n(e, "k")
				var n := 14
				for i in n:
					var bl = b.bullets.add(P, Vector2.from_angle(k * 0.3 + TAU * i / n) * randf_range(52.0, 78.0), 1 if i % 2 else 0, 4 if i % 2 else 6, "sa")
					if bl != null:
						bl.go_spread = randf_range(-0.55, 0.55)
			if Spells.every(e, "b", 0.6, dt):
				var k2: int = _n(e, "k2")
				Spells.ring(b, P, 17, 54.0, k2 * 0.17, 2, 4)
		"sag2":  # 玉符「秽身探知型水雷」：水雷慢慢漂下来，靠近你或者漂久了就闪一下、炸开
			var ms: Array = e.tm.get_or_add("mines", [])
			if Spells.every(e, "_a", 0.8, dt) and ms.size() < 9:
				var mb = b.bullets.add(Vector2(randf_range(16.0, W - 16.0), -8.0), Vector2(randf_range(-7.0, 7.0), randf_range(30.0, 42.0)), 1, 1)
				if mb != null:
					ms.append([mb, randf_range(3.0, 5.2), -1.0])
			for m in ms:
				m[1] -= dt
				if m[2] < 0.0:
					if m[1] <= 0.0 or m[0].pos.distance_to(pp) < 44.0:   # 探到了：停下，变红
						m[2] = 0.6
						m[0].vel = Vector2.ZERO
						m[0].col = 0
						b.fx.burst(m[0].pos, Color(1.0, 0.4, 0.4), 6, 16.0)
				else:
					m[2] -= dt
					if m[2] <= 0.0 and not m[0].dead:
						m[0].dead = true
						Spells.ring(b, m[0].pos, 11, 58.0, randf() * TAU, 0, 0)
						b.fx.burst(m[0].pos, Color(1.0, 0.6, 0.4), 12, 26.0)
			e.tm["mines"] = ms.filter(func(m): return not m[0].dead)
			if Spells.every(e, "b", 0.85, dt):
				var k: int = _n(e, "k")
				Spells.ring(b, P, 20, 50.0, k * 0.21, 2, 4 if k % 2 else 5)
			if Spells.every(e, "c", 2.0, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.6, 66.0, 0, 6)
		"sag3":  # 玉符「众神的弹冠」：头顶一顶顶冠冕落下来：一道弧，弧上立着尖；弧与弧之间错开
			if Spells.every(e, "_a", 1.15, dt):
				var k: int = _n(e, "k")
				var base: float = PI / 2.0 + [-0.5, 0.45, 0.0, -0.25, 0.3][k % 5]
				for i in 17:
					var a := base + (i - 8) * 0.125
					var tip := 1.0 + (0.22 if i % 4 == 0 else 0.0)   # 冠尖飞得快一点
					Spells.hold(b.bullets.add(P + Vector2.from_angle(a) * 14.0, Vector2.from_angle(a) * 62.0 * tip, 6 if i % 4 == 0 else 0, 7 if i % 4 == 0 else 6), 0.3)
			if Spells.every(e, "b", 0.24, dt):   # 两侧垂下来的玉串
				for s in [-1.0, 1.0]:
					Spells.shot(b, P + Vector2(s * 24.0, 0), PI / 2.0 + s * (0.75 + sin(t * 1.3) * 0.45), 60.0, 0, 4)
			if Spells.every(e, "c", 1.9, dt):
				Spells.ring(b, P, 14, 40.0, randf() * TAU, 1, 3)
		"sag4":  # 玉符「铜墙铁壁的阴阳玉」：一堵玉墙从左或右推过来，撞到边上弹回去；墙上有两个洞
			if Spells.every(e, "_a", 1.9, dt):
				var k: int = _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var hole := randf_range(0.42, 0.78) * H
				var y := H * 0.2
				while y < H - 4.0:
					if absf(y - hole) > 25.0:
						var bl = b.bullets.add(Vector2(3.0 if s > 0 else W - 3.0, y), Vector2(s * 44.0, 4.0), 0 if int(y) % 2 else 1, 0 if s > 0 else 6)
						if bl != null:
							bl.life = 6.0
							Spells.hold(bl, 0.8)
					y += 13.0
			if Spells.every(e, "b", 1.0, dt):
				Spells.ring(b, P, 15, 50.0, t * 0.6, 2, 4)
		"sag5":  # 玉符「众神的难摄之弹冠」：冠冕在你头顶合拢，再向外张开；合拢之前往旁边挪
			if Spells.every(e, "_a", 1.7, dt):
				var k: int = _n(e, "k")
				var c := Vector2(clampf(pp.x + randf_range(-30.0, 30.0), 34.0, W - 34.0), pp.y - 84.0)
				b.fx.burst(c, Color(1.0, 0.9, 0.6), 12, 22.0)
				for i in 20:
					var a := TAU * i / 20.0
					var r := 26.0 + (8.0 if i % 2 else 0.0)
					Spells.hold(b.bullets.add(c + Vector2.from_angle(a) * r, Vector2.from_angle(a) * (-52.0 if k % 2 else 52.0), 6 if i % 2 else 0, 7 if k % 2 else 6), 0.85)
			if Spells.every(e, "b", 0.75, dt):
				var k2: int = _n(e, "k2")
				Spells.ring(b, P, 19, 54.0, k2 * 0.2, 2, 4 if k2 % 2 else 1)
			if Spells.every(e, "c", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 2, 0.4, 68.0, 1, 4)
		"lwsag":  # 「孤翼的白鹭」：只有一边的翅膀。白羽从右侧一层层扫下来，扇到左边就收回，再扇一次
			var ph := fmod(t, 3.6)
			if ph < 2.4 and Spells.every(e, "a", 0.1, dt):
				var a := lerpf(-0.25, PI * 0.92, ph / 2.4)
				for j in 3:   # 一根羽毛三节
					var bl = Spells.shot(b, P + Vector2.from_angle(a) * (10.0 + j * 9.0), a, 52.0 + j * 13.0, 3, 6)
					if bl != null:
						bl.w = -0.16
			if Spells.every(e, "_b", 0.32, dt):   # 掉下来的白羽
				var fl = b.bullets.add(Vector2(randf_range(4.0, W - 4.0), -6.0), Vector2(0, randf_range(34.0, 46.0)), 5, 6)
				if fl != null:
					fl.w = randf_range(-0.2, 0.2)
			if Spells.every(e, "c", 1.2, dt):
				var k: int = _n(e, "k")
				Spells.ring(b, P, 14, 48.0, k * 0.3, 1, 4)
		# ---------------------------------------------------------------- 纯狐
		"jun1":  # 「掌上的纯光」：两只手心各托一团光，光点一颗接一颗铺成交叉的网
			if Spells.every(e, "a", 0.14, dt):
				for s in [-1.0, 1.0]:
					for i in 3:
						Spells.shot(b, P + Vector2(s * 30.0, 4.0), s * t * 0.85 + TAU * i / 3.0, 58.0, 0, 6 if s > 0 else 3)
			if Spells.every(e, "_b", 1.7, dt):
				var a := Spells.aim(b, P)
				for i in 8:   # 一束光：先聚在手心，再直直射出去
					for s in [-1.0, 1.0]:
						Spells.hold(b.bullets.add(P + Vector2(s * 30.0, 4.0), Vector2.from_angle(a + s * 0.2) * 96.0, 2, 0), 0.6 + i * 0.05)
		"jun2":  # 「杀意的百合」：六片花瓣的百合一朵一朵开，花瓣向外翻；开到最大的时候花瓣之间最宽
			if Spells.every(e, "_a", 1.25, dt):
				var k: int = _n(e, "k")
				var off := k * 0.3
				for p in 6:
					for i in 9:
						var u := (i - 4) / 4.0
						var a := off + TAU * p / 6.0 + u * 0.36
						var bl = b.bullets.add(P, Vector2.from_angle(a) * (72.0 - absf(u) * 26.0), 2, 3 if k % 2 else 6)
						if bl != null:
							bl.w = u * 0.22
			if Spells.every(e, "b", 0.5, dt):   # 花蕊
				var k2: int = _n(e, "k2")
				Spells.ring(b, P, 6, 42.0, k2 * 0.5, 1, 0)
			if Spells.every(e, "c", 1.6, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.35, 80.0, 0, 4)
		"jun3":  # 「战栗的寒冷之星」：蓝色的寒星从四面慢慢聚过来，一齐停住发抖，再散掉；停住的时候穿过去
			if Spells.every(e, "_a", 0.42, dt):
				var a := randf() * TAU
				var bl = b.bullets.add(P + Vector2.from_angle(a) * 10.0, Vector2.from_angle(a) * randf_range(70.0, 120.0), 4, [5, 1, 6][randi() % 3])
				if bl != null:
					bl.drag = 1.3
					bl.split = 1.7
					bl.split_n = 7
					bl.split_spread = TAU * 6.0 / 7.0
					bl.maxs = 0.0
			if Spells.every(e, "b", 0.95, dt):
				var k: int = _n(e, "k")
				Spells.ring(b, P, 24, 50.0, k * 0.13, 2, 1 if k % 2 else 5)
			if Spells.every(e, "c", 1.8, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.8, 66.0, 4, 6)
		"jun4":  # 「地上秽的纯化」：秽从地面冒上来，半路被白光洗干净，变成慢慢散开的白点
			if Spells.every(e, "_a", 0.36, dt):
				var x := randf_range(8.0, W - 8.0)
				if absf(x - pp.x) > 13.0:   # 不会正好从脚下冒出来
					b.fx.burst(Vector2(x, H - 4.0), Color(0.7, 0.3, 0.8), 4, 9.0)
					var bl = b.bullets.add(Vector2(x, H + 4.0), Vector2(randf_range(-6.0, 6.0), -randf_range(56.0, 76.0)), 1, 4)
					if bl != null:
						Spells.hold(bl, 0.7)
						bl.split = randf_range(2.4, 3.4)
						bl.split_n = 6
						bl.split_spread = TAU * 5.0 / 6.0
			if Spells.every(e, "b", 0.8, dt):
				var k: int = _n(e, "k")
				Spells.ring(b, P, 20, 54.0, k * 0.17, 0, 6)
			if Spells.every(e, "c", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 72.0, 2, 3)
		"jun5":  # 纯符「纯粹的弹幕地狱」：没有花样，只有弹。一圈接一圈，密，但是匀；找到缝就站得住
			if Spells.every(e, "a", 0.36, dt):
				var k: int = _n(e, "k")
				Spells.ring(b, P, 23, 56.0, k * 0.137, 0, [0, 3, 6][k % 3])
			if Spells.every(e, "_b", 3.0, dt):
				Spells.ring(b, P, 30, 38.0, randf() * TAU, 1, 0)
		"jun6":  # 「原始的神灵界」：一尊尊神灵从两侧浮上来，朝中间吐出弯弯的光带
			if Spells.every(e, "_a", 1.3, dt):
				var k: int = _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var c := Vector2(W / 2.0 - s * (W / 2.0 - 14.0), H * [0.2, 0.34, 0.26, 0.42][k % 4])
				b.fx.burst(c, Color(0.8, 0.6, 1.0), 12, 20.0)
				for i in 16:
					var bl = b.bullets.add(c, Vector2.from_angle((0.0 if s > 0 else PI) + s * (-0.35 + i * 0.1)) * 58.0, 5 if i % 4 == 0 else 2, [4, 5, 3][k % 3])
					Spells.hold(bl, 0.5 + i * 0.05)
					if bl != null:
						bl.w = s * 0.18
			if Spells.every(e, "b", 0.85, dt):
				var k2: int = _n(e, "k2")
				Spells.ring(b, P, 18, 50.0, k2 * 0.22, 0, 6 if k2 % 2 else 4)
			if Spells.every(e, "c", 1.9, dt):
				Spells.shot(b, P, Spells.aim(b, P), 72.0, 1, 0)
		"lwjun":  # 「用于杀人的纯粹弹幕」：越来越密的两层反向弹圈，每过一阵子歇一口气
			var ph2 := fmod(t, 6.0)
			if ph2 < 4.6 and Spells.every(e, "a", lerpf(0.55, 0.3, ph2 / 4.6), dt):
				var k: int = _n(e, "k")
				Spells.ring(b, P, 21, 60.0, k * 0.11, 2, 0 if k % 2 else 3)
				if k % 2 == 0:
					Spells.ring(b, P, 14, 42.0, -k * 0.09, 0, 6)
			if Spells.every(e, "_b", 6.0, dt):
				for s in [-1.0, 1.0]:
					for i in 14:
						Spells.hold(Spells.shot(b, P + Vector2(s * 34.0, 0), TAU * i / 14.0, 46.0, 1, 4), 0.6)
			if Spells.every(e, "c", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.4, 84.0, 3, 6)
