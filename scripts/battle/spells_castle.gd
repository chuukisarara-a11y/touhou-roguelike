class_name SpellsCastle
## 终章的第三条路「辉针城」（v0.94）：秦心、九十九姐妹、堀川雷鼓、比那名居天子，最后是少名针妙丸和鬼人正邪。
## 终章的手感：层数多，但每一层都有自己的形状和路。正邪的符卡都有一个「翻过来」的瞬间，翻之前会变色提醒。

const IDS := ["kkb0", "kkb1", "kkb2", "kkb3", "tkb0", "tkb1", "tkb2", "tkb3", "rkb0", "rkb1", "rkb2", "rkb3", "rkb4",
	"tnb0", "tnb1", "tnb2", "tnb3", "tnb4", "smb1", "smb2", "smb3", "smb4", "smb5", "smb6", "lwsmb",
	"sjb1", "sjb2", "sjb3", "sjb4", "sjb5", "sjb6", "lwsjb"]

static func _n(e, key: String) -> int:
	return SpellsTemple._n(e, key)

static func _later(e, sec: float, f: Callable) -> void:
	SpellsMid._later(e, sec, f)

static func _tagged(b, tag: String) -> Array:
	return b.bullets.list.filter(func(x): return not x.dead and x.tag == tag)

## 换形状：判定大小也跟着换
static func _reshape(bl, shape: int, col: int) -> void:
	bl.shape = shape
	bl.r = BulletLayer.RADII[shape]
	bl.col = col

## 所有带 tag 的弹一起变速：k 是现在应有的倍率（每颗弹记着自己上一次的倍率会很麻烦，所以只记全局的一个）
static func _pulse(e, b, tag: String, k: float) -> void:
	var old: float = e.tm.get("pulse", 1.0)
	e.tm["pulse"] = k
	for bl in _tagged(b, tag):
		bl.vel *= k / old

## 狼面：两只尖耳、脸颊、长嘴，朝 +y
static func _wolf_pts() -> Array:
	var pts := []
	for s in [-1.0, 1.0]:
		for p in [Vector2(5, -14), Vector2(10, -20), Vector2(15, -27), Vector2(18, -18), Vector2(20, -9), Vector2(19, 0), Vector2(14, 8), Vector2(9, 15), Vector2(6, 23)]:
			pts.append(Vector2(p.x * s, p.y))
		pts.append(Vector2(9.0 * s, -4.0))   # 眼睛
	pts.append(Vector2(0, -12))
	pts.append(Vector2(0, 28))
	return pts

## 要石：上宽下尖
static func _stone_pts(n: int, gap: float) -> Array:
	var pts := []
	for j in n:
		var w := n - j
		for i in w:
			pts.append(Vector2((i - (w - 1) / 2.0) * gap, j * gap * 0.95))
	return pts

static func _circle(n: int, r: float) -> Array:
	return range(n).map(func(i): return Vector2.from_angle(TAU * i / n) * r)

static func run(e, id: String, dt: float, b) -> void:
	var t: float = e.pt
	var P: Vector2 = e.pos
	var W: float = G.FIELD_W
	var H: float = b.field_h
	var pp: Vector2 = b.player.position
	SpellsMid._tick_later(e, dt)
	match id:
		# ---------------------------------------------------------------- 秦心
		"kkb0":  # 热身：怒、哀、喜、乐，一张面一种弹
			if Spells.every(e, "a", 0.75, dt):
				match _n(e, "k") % 4:
					0: Spells.fan(b, P, Spells.aim(b, P), 9, 1.5, 82.0, 3, 0)
					1:
						for i in 12:
							b.bullets.add(P + Vector2((i - 5.5) * 12.0, -absf(i - 5.5) * 3.0), Vector2((i - 5.5) * 2.0, 44.0), 2, 1)
					2: Spells.ring(b, P, 20, 54.0, t, 4, 7)
					3:
						for bl in Spells.ring(b, P, 16, 48.0, t, 5, 3):
							bl.w = 0.5
		"kkb1":  # 怒面「愤怒的忌狼之面」：狼面在两侧浮起来，盯住你，然后扑过去；扑空的地方留下三道爪痕
			if Spells.every(e, "_a", 1.7, dt):
				var s := 1.0 if _n(e, "k") % 2 else -1.0
				var c := Vector2(W / 2.0 + s * randf_range(34.0, 62.0), P.y + 26.0)
				var arr := SpellsTemple._shape(b, c, _wolf_pts(), 0.0, Vector2(0, 0.1), 0.0, 0, 0)
				arr[9].col = 7
				arr[19].col = 7
				_later(e, 0.8, func():
					var d: Vector2 = (b.player.position - c).normalized()
					for bl in arr:
						if not bl.dead:
							bl.pos = c + (bl.pos - c).rotated(d.angle() - PI / 2.0)
							bl.vel = d * 60.0
							bl.acc = d * 95.0
							bl.maxs = 165.0)
				_later(e, 1.5, func():
					for j in 3:
						for i in 9:
							var bl = b.bullets.add(c + Vector2(s * (i * 7.0 - 28.0), i * 8.0 + j * 13.0 - 30.0), Vector2(-s * 30.0, 44.0), 2, 4)
							Spells.hold(bl, 0.35 + i * 0.03))
			if Spells.every(e, "b", 1.25, dt):
				Spells.ring(b, P, 20, 44.0, t * 0.6, 0, 6)
		"kkb2":  # 「Monkey Possession」：一群猴子从两边蹦进来，一蹦一个抛物线，落地的时候甩出果核
			if Spells.every(e, "_a", 0.62, dt):
				var s := 1.0 if _n(e, "k") % 2 else -1.0
				var vx := randf_range(30.0, 62.0)
				var y := P.y + randf_range(-10.0, 40.0)
				for p in [Vector2.ZERO, Vector2(-5, -6), Vector2(5, -6), Vector2(0, -8), Vector2(-7, 3), Vector2(7, 3)]:
					var bl = b.bullets.add(Vector2(3.0 if s > 0.0 else W - 3.0, y) + p * Vector2(0.4, 1.0), Vector2(s * vx, -52.0), 1 if p == Vector2.ZERO else 0, 7 if p == Vector2.ZERO else 0, "ape")
					bl.acc = Vector2(0, 72.0)
					bl.bounce = 3
			for bl in _tagged(b, "ape"):
				if bl.vel.y > 74.0 and bl.pos.y < H * 0.72:   # 踩到看不见的树枝，再蹦起来
					bl.vel.y = -48.0
					if bl.shape == 1:
						Spells.fan(b, bl.pos, PI / 2.0, 3, 1.3, 58.0, 2, 2)
			if Spells.every(e, "b", 1.6, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.8, 74.0, 6, 0)
		"kkb3":  # 忧符「忧世之苦不绝如轮」：一只只大车轮从两边滚下来，辐条也在转；轮子之间落着眼泪
			if Spells.every(e, "_a", 2.4, dt):
				var s := 1.0 if _n(e, "k") % 2 else -1.0
				var c := Vector2(W / 2.0 - s * 74.0, P.y + 6.0)
				var arr := SpellsTemple._shape(b, c, _circle(22, 34.0), 0.0, Vector2(0, 0.1), 0.0, 0, 1)
				for j in 4:
					arr.append_array(SpellsTemple._shape(b, c, [Vector2(9, 0), Vector2(18, 0), Vector2(26, 0)], TAU * j / 4.0, Vector2(0, 0.1), 0.0, 2, 5))
				e.tm.get_or_add("wheels", []).append([arr, c, Vector2(s * 25.0, 46.0), s])
			for w in e.tm.get("wheels", []):
				w[1] += w[2] * dt
				for bl in w[0]:
					if not bl.dead:
						bl.pos = w[1] + (bl.pos + w[2] * dt - w[1]).rotated(w[3] * 1.1 * dt)
						bl.vel = w[2] * 0.01
						bl.face = (bl.pos - w[1]).angle()
			if e.tm.has("wheels"):
				e.tm["wheels"] = e.tm["wheels"].filter(func(w): return w[1].y < H + 40.0)
				for w in e.tm["wheels"]:
					if w[1].y > H - 10.0:
						for bl in w[0]:
							if bl.pos.y > H:
								bl.dead = true
			if Spells.every(e, "b", 0.42, dt):
				b.bullets.add(Vector2(fposmod(_n(e, "k2") * 61.8, W - 12.0) + 6.0, -3.0), Vector2(0, 56.0), 2, 1)
			if Spells.every(e, "c", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 70.0, 6, 4)
		# ---------------------------------------------------------------- 九十九弁弁 & 九十九八桥
		"tkb0":  # 热身：琵琶一拨，古筝一拨，两把弹交叉着开
			if Spells.every(e, "a", 0.52, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				for i in 9:
					var bl = Spells.shot(b, P + Vector2(s * 14.0, 0), PI / 2.0 + (i - 4) * 0.26, 58.0 + i * 3.0 * s, 2 if s > 0.0 else 6, 0 if s > 0.0 else 4)
					bl.w = s * 0.22
			if Spells.every(e, "b", 1.8, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.4, 82.0, 1, 7)
		"tkb1":  # 弦乐「风暴的合奏」：琴弦绷在天地之间，一根一根地拨亮；拨过的弦会抖出两排音符，被风卷着走
			if Spells.every(e, "_a", 1.9, dt):
				var k := _n(e, "k")
				var x0 := 14.0 + (k * 13) % 29
				for i in 5:
					var x := x0 + i * 38.0
					if x > W - 6.0:
						continue
					var tilt := 0.14 if k % 2 else -0.14
					b.bullets.laser(Vector2(x - tan(tilt) * -H * 0.5, -4.0), PI / 2.0 + tilt, H * 1.2, 3.0, 0.95 + i * 0.12, 0.28, 7 if k % 2 else 4)
					_later(e, 1.05 + i * 0.12, func():
						for j in 5:
							var y := H * (0.1 + j * 0.11)
							for s in [-1.0, 1.0]:
								var bl = b.bullets.add(Vector2(x + sin(j) * 4.0, y), Vector2(s * 26.0, 26.0), 6 if s > 0.0 else 2, 5 if s > 0.0 else 4)
								bl.w = s * 0.3)
			if Spells.every(e, "b", 0.3, dt):
				var a := t * 1.3
				for s in [-1.0, 1.0]:
					var bl = Spells.shot(b, P + Vector2(s * 14.0, 0), PI / 2.0 + s * (0.3 + absf(sin(a)) * 1.1), 60.0, 2, 1)
					bl.w = -s * 0.25
		"tkb2":  # 怨灵「平家的大怨灵」：沉在海底的船队回来了。一排排船头的火光压下来，火光之间飘着蓝白的鬼火
			if Spells.every(e, "_a", 2.1, dt):
				var k := _n(e, "k")
				for j in 3:
					var cx := W * (0.18 + j * 0.32) + (18.0 if k % 2 else -18.0)
					for i in 11:   # 船身：两头翘起来
						var u := (i - 5) / 5.0
						var bl = b.bullets.add(Vector2(cx + u * 21.0, 14.0 - u * u * 12.0), Vector2(0, 47.0 + j * 2.0), 1 if i in [0, 10] else 0, 0 if i in [0, 10] else 4)
						bl.w = 0.0
					for i in 3:   # 桅杆
						b.bullets.add(Vector2(cx, 6.0 - i * 8.0), Vector2(0, 47.0 + j * 2.0), 2, 6)
			if Spells.every(e, "b", 0.34, dt):
				var k2 := _n(e, "k2")
				var s := 1.0 if k2 % 2 else -1.0
				var bl = b.bullets.add(P + Vector2(s * 20.0, 0), Vector2.from_angle(PI / 2.0 - s * randf_range(0.2, 1.4)) * 52.0, 5, 5)
				bl.w = s * 0.7
				bl.emit = 0.0
			if Spells.every(e, "c", 1.7, dt):
				Spells.ring(b, P, 14, 40.0, t, 1, 1)
		"tkb3":  # 两吟「星辰降落之歌」：姐姐的星往右下落，妹妹的星往左下落，织成一格一格的菱形；副歌的时候，星星会各自开花
			if Spells.every(e, "a", 0.86, dt):
				var k := _n(e, "k")
				for s in [-1.0, 1.0]:
					for i in 8:
						var x: float = i * 44.0 - 66.0 + (k % 2) * 22.0
						b.bullets.add(Vector2(x if s > 0.0 else W - x, -2.0), Vector2(s * 27.0, 48.0), 4, 7 if s > 0.0 else 4)
			if Spells.every(e, "b", 2.3, dt):
				for s in [-1.0, 1.0]:
					var bl = b.bullets.add(P + Vector2(s * 16.0, 0), Vector2(s * randf_range(10.0, 50.0), 50.0), 1, 3 if s > 0.0 else 5)
					bl.split = 1.25
					bl.split_n = 12
					bl.split_spread = TAU * 11.0 / 12.0
			if Spells.every(e, "c", 1.4, dt):
				Spells.fan(b, P, Spells.aim(b, P), 2, 0.22, 78.0, 2, 6)
		# ---------------------------------------------------------------- 堀川雷鼓
		"rkb0":  # 热身：咚、咚、哒哒
			if Spells.every(e, "a", 0.42, dt):
				match _n(e, "k") % 4:
					0, 1: Spells.ring(b, P, 18, 56.0, t * 0.8, 1, 0)
					2: Spells.fan(b, P, Spells.aim(b, P), 5, 1.0, 82.0, 2, 7)
					3: Spells.fan(b, P, Spells.aim(b, P), 4, 0.9, 86.0, 2, 5)
		"rkb1":  # 三鼓「午夜零时的三振」：左、右、中，三声鼓，每一声都从那面鼓上荡开；第三声落雷
			if Spells.every(e, "_a", 0.68, dt):
				var k := _n(e, "k")
				var c: Vector2 = [Vector2(W * 0.2, P.y + 10.0), Vector2(W * 0.8, P.y + 10.0), P, P][k % 4]
				if k % 4 < 3:
					var n := 26
					var gap := randi() % n
					for i in n:
						if posmod(i - gap, n) < 3:   # 鼓皮上有一条缝
							continue
						for j in 2:
							Spells.shot(b, c, TAU * i / n, 48.0 + j * 9.0, 0 if j else 2, [0, 7, 4][k % 4])
				if k % 4 == 2:
					for j in 3:
						var x := clampf(pp.x + (j - 1) * 46.0, 8.0, W - 8.0)
						b.bullets.laser(Vector2(x, -4.0), PI / 2.0, H + 10.0, 7.0, 0.95, 0.3, 7)
			if Spells.every(e, "b", 0.9, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.6, 72.0, 6, 5)
		"rkb2":  # 死鼓「Land Percuss」：大鼓从天上砸下来，砸在半空的「地面」上，震起一圈土
			if Spells.every(e, "_a", 1.35, dt):
				var k := _n(e, "k")
				var x := clampf(pp.x + [0.0, -58.0, 58.0][k % 3], 24.0, W - 24.0)
				var land := H * 0.5
				var arr := SpellsTemple._shape(b, Vector2(x, 24.0), _circle(12, 13.0) + _circle(5, 5.0), 0.0, Vector2(0, 40.0), 0.0, 1 if k % 3 == 0 else 0, 0)
				for bl in arr:
					bl.acc = Vector2(0, 190.0)
					bl.maxs = 230.0
					bl.tag = "drum"
				_later(e, 1.0, func():
					var y := land
					for bl in arr:
						if not bl.dead:
							y = maxf(y, bl.pos.y)
							bl.dead = true
					y = minf(y, H * 0.62)
					b.fx.burst(Vector2(x, y), Color(1.0, 0.8, 0.5), 12, 46.0)
					for i in 15:
						var bl = b.bullets.add(Vector2(x, y), Vector2.from_angle(-PI * (i + 0.5) / 15.0) * randf_range(46.0, 84.0), 0 if i % 3 else 6, 7 if i % 3 else 0)
						bl.acc = Vector2(0, 62.0)
						bl.maxs = 92.0
					for s in [-1.0, 1.0]:   # 沿着地面跑出去的震波
						for i in 4:
							b.bullets.add(Vector2(x, y), Vector2(s * (44.0 + i * 12.0), 4.0), 2, 6))
			for bl in _tagged(b, "drum"):   # 不会真砸到底
				if bl.pos.y > H * 0.52:
					bl.vel = Vector2(0, 0.1)
					bl.acc = Vector2.ZERO
			if Spells.every(e, "b", 1.1, dt):
				Spells.ring(b, P, 18, 46.0, t * 0.7, 2, 4)
		"rkb3":  # 七鼓「高速和太鼓火箭」：鼓点着了火，拖着火花斜着窜出去，在墙上弹一下，又窜回来
			if Spells.every(e, "_a", 0.8, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var bl = b.bullets.add(P, Vector2.from_angle(PI / 2.0 - s * randf_range(0.55, 1.05)) * 62.0, 1, 0, "rocket")
				bl.acc = bl.vel * 0.5
				bl.maxs = 120.0
				bl.bounce = 2
				bl.emit = 0.17
			if Spells.every(e, "b", 1.3, dt):
				var a := Spells.aim(b, P)
				for i in 3:
					Spells.fan(b, P, a, 5, 1.2, 58.0 + i * 9.0, 2, [5, 1, 4][i])
		"rkb4":  # 「Pristine Beat」：满场的弹一起踩拍子。咚的一下全都往前冲，两拍之间几乎停住
			var bt := fposmod(t, 0.92) / 0.92
			_pulse(e, b, "beat", 0.22 + 2.6 * pow(1.0 - bt, 2.6))
			var k0 := int(t / 0.92)
			if k0 != int(e.tm.get("bk", -1)):
				e.tm["bk"] = k0
				var f: float = e.tm["pulse"]
				var n := 34
				for i in n:
					b.bullets.add(P, Vector2.from_angle(TAU * i / n + k0 * 0.13) * 52.0 * f, 1 if k0 % 4 == 0 else 6, [0, 7, 4, 5][k0 % 4], "beat")
				if k0 % 2:
					for s in [-1.0, 1.0]:
						for i in 10:
							b.bullets.add(P + Vector2(s * 58.0, 6.0), Vector2.from_angle(PI / 2.0 + (i - 4.5) * 0.31) * 46.0 * f, 2, 6, "beat")
				if k0 % 4 == 3:
					Spells.fan(b, P, Spells.aim(b, P), 5, 0.7, 76.0, 4, 7)
		# ---------------------------------------------------------------- 比那名居天子
		"tnb0":  # 热身：小要石一块块往下按
			if Spells.every(e, "a", 0.7, dt):
				var x := fposmod(_n(e, "k") * 61.8, W - 40.0) + 20.0
				SpellsTemple._shape(b, Vector2(x, 8.0), _stone_pts(4, 6.0), 0.0, Vector2(0, 72.0), 0.0, 6, 7)
			if Spells.every(e, "b", 1.1, dt):
				Spells.ring(b, P, 18, 50.0, t, 0, 0)
		"tnb1":  # 天符「天道是非之剑」：绯想之剑抡成一个大扇面，剑尖够不到最下面；抡过的地方掉下绯色的云气
			var a := PI / 2.0 + sin(t * 1.25) * 1.15
			var pts := []
			for i in 17:
				pts.append(Vector2(14.0 + i * 8.0, 0))
				if i < 3:
					pts.append(Vector2(14.0, (i - 1) * 7.0))
			if SpellsTemple._carry(e, b, "cv", pts, P, a, 0, 0, dt) and t > 0.7 and Spells.every(e, "sp", 0.13, dt):
				var d := signf(cos(t * 1.25))
				var bl = b.bullets.add(P + Vector2.from_angle(a) * randf_range(60.0, 148.0), Vector2(-d * randf_range(4.0, 26.0), randf_range(6.0, 20.0)), 2, 3 if randf() < 0.5 else 0)
				bl.acc = Vector2(0, 26.0)
				bl.maxs = 60.0
			if Spells.every(e, "b", 1.35, dt):
				Spells.ring(b, P, 22, 46.0, t * 0.5, 6, 7)
			if Spells.every(e, "c", 2.0, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.7, 74.0, 1, 0)
		"tnb2":  # 地震「避难险路」：落石一排接一排，只留一条弯弯曲曲的路；路上偶尔滚过一块大的
			if Spells.every(e, "a", 0.27, dt):
				var k := _n(e, "k")
				var c := W / 2.0 + sin(k * 0.115) * 46.0 + sin(k * 0.047 + 1.0) * 24.0
				for i in 12:
					var x := (i + 0.5) * W / 12.0 + (4.0 if k % 2 else -4.0)
					if absf(x - c) < 25.0 or (absf(x - c) > 58.0 and (i + k) % 3):
						continue
					b.bullets.add(Vector2(x, -3.0), Vector2(0, 62.0), 6 if (i + k) % 4 else 1, 7 if (i + k) % 4 else 0)
			if Spells.every(e, "b", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 2, 0.3, 64.0, 2, 5)
		"tnb3":  # 地符「一击震乾坤」：一整块大要石悬在头顶，影子落在你站的地方；砸下去之后，碎石和尘土往两边炸开
			if Spells.every(e, "_a", 2.5, dt):
				var x := clampf(pp.x, 34.0, W - 34.0)
				var arr := SpellsTemple._shape(b, Vector2(x, 18.0), _stone_pts(7, 8.0), 0.0, Vector2(0, 0.1), 0.0, 6, 7)
				for i in 7:   # 注连绳
					arr[i].col = 6
				b.bullets.laser(Vector2(x, 60.0), PI / 2.0, H, 3.0, 0.95, 0.05, 0)
				_later(e, 0.95, func():
					for bl in arr:
						bl.vel = Vector2(0, 120.0)
						bl.acc = Vector2(0, 260.0)
						bl.maxs = 330.0)
				_later(e, 1.75, func():
					for s in [-1.0, 1.0]:
						for i in 7:
							var bl = b.bullets.add(Vector2(x + s * 16.0, H * 0.56), Vector2(s * randf_range(16.0, 88.0), -randf_range(50.0, 120.0)), 1 if i % 4 == 0 else 6, 0 if i % 4 == 0 else 7)
							bl.acc = Vector2(0, 74.0)
							bl.maxs = 96.0)
			if Spells.every(e, "b", 0.95, dt):
				Spells.ring(b, P, 20, 48.0, t * 0.7, 2, 3)
			if Spells.every(e, "z2", 0.22, dt):   # 天界的桃花
				var zb = b.bullets.add(Vector2(randf_range(4.0, G.FIELD_W - 4.0), -4.0), Vector2(randf_range(-9.0, 9.0), 42.0), 8, 3 if randf() < 0.6 else 5)
				zb.w = 0.0
		"tnb4":  # 气符「天启气象之剑」：剑一挥就换一种天气：雨、雪、风、星
			var w := int(t / 3.2) % 4
			if w != int(e.tm.get("wx", -1)):
				e.tm["wx"] = w
				Spells.ring(b, P, 26, 58.0, 0.0, 1, [1, 5, 2, 7][w])
			match w:
				0:
					if Spells.every(e, "a", 0.085, dt):
						b.bullets.add(Vector2(randf_range(0.0, W + 24.0), -3.0), Vector2(-13.0, 92.0), 2, 1)
				1:
					if Spells.every(e, "a", 0.12, dt):
						var bl = b.bullets.add(Vector2(randf_range(4.0, W - 4.0), -3.0), Vector2(randf_range(-20.0, 20.0), 42.0), 4 if randf() < 0.4 else 0, 5)
						bl.w = randf_range(-0.35, 0.35)
				2:
					if Spells.every(e, "a", 0.4, dt):
						var s := 1.0 if _n(e, "k") % 6 < 3 else -1.0
						for i in 5:
							var bl = b.bullets.add(Vector2(0.0 if s > 0.0 else W, 14.0 + i * 24.0 + randf() * 10.0), Vector2(s * 82.0, 16.0), 3, 2)
							bl.w = s * 0.42
				3:
					if Spells.every(e, "a", 0.5, dt):
						var k := _n(e, "k")
						for i in 10:
							var bl = Spells.shot(b, P, TAU * i / 10.0 + k * 0.21, 62.0, 4, 7)
							bl.w = 0.3 if k % 2 else -0.3
			if Spells.every(e, "b", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 4, 0.7, 72.0, 6, 0)
		# ---------------------------------------------------------------- 少名针妙丸
		"smb1":  # 小弹「小人的道路」：五条细细的小路从天上铺下来（v0.113 前是六条，太窄），一起往左弯、往右弯；路和路之间刚好走得下一个人
			if Spells.every(e, "a", 0.11, dt):
				var k := _n(e, "k")
				for i in 5:
					var x := (i + 0.5) * W / 5.0 + sin(k * 0.036) * 24.0
					b.bullets.add(Vector2(x, -2.0), Vector2(cos(k * 0.036) * 6.0, 66.0), 0, [0, 7][i % 2] if k % 9 else 6)
			if Spells.every(e, "b", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 1 + _n(e, "k2") % 2 * 2, 0.5, 70.0, 3, 6)
			if Spells.every(e, "c", 3.2, dt):
				Spells.ring(b, P, 10, 40.0, t, 5, 3)
		"smb2":  # 小槌「变得更大吧」：针尖大的小弹撒得满天都是；小槌一敲，圈里的全都胖成大弹，慢吞吞地往下掉
			if Spells.every(e, "a", 0.36, dt):
				var k := _n(e, "k")
				for bl in Spells.ring(b, P, 15, 62.0, k * 0.21, 2, 7 if k % 2 else 3):
					bl.tag = "tiny"
			if Spells.every(e, "_h", 1.9, dt):
				var c := Vector2(W * [0.25, 0.75, 0.5][_n(e, "h") % 3], H * 0.36)
				for i in 16:   # 小槌敲下来的圈
					var bl = b.bullets.add(c + Vector2.from_angle(TAU * i / 16.0) * 48.0, Vector2(0, 0.1), 0, 6)
					bl.life = 0.8
				_later(e, 0.8, func():
					for bl in _tagged(b, "tiny"):
						if bl.pos.distance_to(c) < 50.0:
							_reshape(bl, 1, 0)
							bl.tag = ""
							bl.vel = bl.vel * 0.45 + Vector2(0, 12.0)
							bl.acc = Vector2(0, 9.0)
							bl.maxs = 48.0)
			if Spells.every(e, "c", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 72.0, 3, 6)
		"smb3":  # 妖剑「辉针剑」：针带着线穿过夜空。每一针先亮出要走的路，再穿过去，留下的针脚慢慢松开
			if Spells.every(e, "_a", 0.95, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var o := Vector2(W / 2.0 - s * (W / 2.0 - 4.0), P.y + randf_range(-22.0, 26.0))
				var a := (pp + Vector2(randf_range(-24.0, 24.0), 0) - o).angle()
				b.bullets.laser(o, a, H * 1.3, 4.0, 0.75, 0.18, 7)
				_later(e, 0.8, func():
					for i in 17:
						var p := o + Vector2.from_angle(a) * (i * 19.0 + 8.0)
						if p.x < 2.0 or p.x > W - 2.0 or p.y > H * 0.94:
							continue
						var side := 1.0 if i % 2 else -1.0
						var bl = b.bullets.add(p, Vector2.from_angle(a + PI / 2.0 * side) * 24.0 + Vector2(0, 10.0), 2, 0 if i % 2 else 6)
						Spells.hold(bl, 0.45 + i * 0.03)
						bl.acc = Vector2(0, 8.0)
						bl.maxs = 52.0)
			if Spells.every(e, "b", 1.05, dt):
				Spells.ring(b, P, 20, 48.0, t * 0.9, 3, 5)
		"smb4":  # 「Wall of Issun」：一寸高的砖砌成一整面墙压下来，每面墙上有两扇门；下一面墙的门，开在旁边
			if Spells.every(e, "a", 1.5, dt):
				var k := _n(e, "k")
				var d1 := 28.0 + (k * 37) % 72
				var d2 := d1 + 76.0
				for j in 3:
					for i in 21:
						var x := i * 10.0 + (5.0 if j % 2 else 0.0)
						if absf(x - d1) < 20.0 or absf(x - d2) < 20.0:
							continue
						b.bullets.add(Vector2(x, -2.0 - j * 6.5), Vector2(0, 56.0), 6, [0, 7][k % 2] if j != 1 else 6)
			if Spells.every(e, "b", 0.95, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.9, 72.0, 2, 5)
		"smb5":  # 「七个一寸法师」：七个小人在半空排成一道弧，一人一种颜色，从左到右、再从右到左轮流出手
			var k7 := int(t / 0.24) % 14
			var who := k7 if k7 < 7 else 13 - k7
			if Spells.every(e, "_o", 0.07, dt):   # 小人自己：一直站在那里的亮点
				for i in 7:
					var c := Vector2(W / 2.0 + (i - 3) * 27.0, P.y + 34.0 - absf(i - 3) * 8.0 + sin(t * 2.0 + i) * 4.0)
					var bl = b.bullets.add(c, Vector2(0, 0.1), 1, [0, 7, 2, 5, 1, 4, 3][i])
					bl.life = 0.08
			if Spells.every(e, "a", 0.24, dt):
				var c := Vector2(W / 2.0 + (who - 3) * 27.0, P.y + 34.0 - absf(who - 3) * 8.0)
				for i in 7:
					var bl = Spells.shot(b, c, PI / 2.0 + (i - 3) * 0.33 + (who - 3) * -0.06, 58.0 + absf(i - 3) * 4.0, 2, [0, 7, 2, 5, 1, 4, 3][who])
					bl.w = (who - 3) * 0.05
			if Spells.every(e, "b", 1.9, dt):
				Spells.fan(b, P, Spells.aim(b, P), 2, 0.26, 80.0, 3, 6)
		"smb6":  # 「进击的小人」：排成三角的小队踏着步子往前走：走两步，停一停。号令一响，最前面的那个人冲出来
			var st := fposmod(t, 1.1)
			_pulse(e, b, "army", 0.12 if st > 0.72 else 1.45)
			if Spells.every(e, "_a", 1.1, dt):
				var f: float = e.tm["pulse"]
				var k := _n(e, "k")
				for j in 3:
					var c := Vector2(W * (j + 0.5) / 3.0 + (16.0 if k % 2 else -16.0), 2.0)
					for r in 4:
						for i in r + 1:
							b.bullets.add(c + Vector2((i - r / 2.0) * 9.0, -r * 8.0 + 24.0), Vector2(0, 54.0) * f, 1 if r == 0 else 0, 0 if r == 0 else (7 if (j + k) % 2 else 5), "army")
				if k % 2:
					for bl in _tagged(b, "army"):
						if bl.shape == 1 and bl.pos.y > H * 0.2 and bl.pos.y < H * 0.5:
							bl.tag = ""
							bl.vel = (pp - bl.pos).normalized() * 36.0
							bl.acc = bl.vel * 1.4
							bl.maxs = 118.0
			if Spells.every(e, "b", 1.4, dt):
				Spells.ring(b, P, 16, 46.0, t, 3, 6)
		"lwsmb":  # 「小人的地狱」：在小人眼里，一颗米粒也有这么大。小弹一圈圈转着开，隔一会儿小槌敲满整个天空，大的变小，小的变大
			if Spells.every(e, "a", 0.2, dt):
				var k := _n(e, "k")
				for i in 5:
					for s in [-1.0, 1.0]:
						var bl = Spells.shot(b, P, TAU * i / 5.0 + s * k * 0.13, 56.0, 0, 7 if s > 0.0 else 0)
						bl.tag = "sz"
						bl.w = s * 0.1
			if Spells.every(e, "b", 1.35, dt):
				for bl in Spells.ring(b, P, 9, 44.0, randf() * TAU, 1, 4):
					bl.tag = "sz"
			if Spells.every(e, "_h", 3.0, dt):
				b.shake = maxf(b.shake, 0.18)
				var n := 0
				for bl in _tagged(b, "sz"):
					if bl.pos.y > H * 0.5 or bl.pos.distance_to(pp) < 60.0:   # 离得近的不变，免得贴脸变大
						continue
					n += 1
					if bl.shape == 1:
						bl.dead = true
						for i in 6:
							Spells.shot(b, bl.pos, TAU * i / 6.0, 40.0, 2, 3)
					elif n % 4 == 0:
						_reshape(bl, 1, 4)
						bl.vel *= 0.72
			if Spells.every(e, "c", 1.8, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.44, 74.0, 3, 6)
		# ---------------------------------------------------------------- 鬼人正邪
		"sjb1":  # 欺符「逆针击」：针先朝两边和上面飞，看着和你没关系；变红的那一刻，全都掉头
			if Spells.every(e, "a", 0.8, dt):
				var k := _n(e, "k")
				var arr := []
				for i in 15:
					var bl = Spells.shot(b, P + Vector2(0, 10), -PI * (i + 0.5) / 15.0 + (0.1 if k % 2 else -0.1), 58.0, 3, 6)
					bl.drag = 0.6
					bl.life = 9.0
					arr.append(bl)
				_later(e, 0.75, func():
					for bl in arr:
						if not bl.dead:
							bl.col = 0
							bl.drag = 0.0
							var v := Vector2(bl.vel.x * -0.75, absf(bl.vel.y) + 16.0).normalized() * 74.0
							bl.vel = v * 0.06
							Spells.hold(bl, 0.25)
							bl.hold = v)
			if Spells.every(e, "b", 1.2, dt):
				Spells.ring(b, P, 18, 46.0, t * 0.5, 0, 4)
			if Spells.every(e, "c", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.36, 72.0, 2, 7)
		"sjb2":  # 逆符「镜之国的弹幕」：弹幕走到镜面（半空那条线）就跳到另一边去，左右颠倒着继续落
			if Spells.every(e, "_m", 0.5, dt):
				for i in 14:   # 镜面
					var bl = b.bullets.add(Vector2((i + 0.5) * W / 14.0, H * 0.36), Vector2(0, 0.1), 0, 6)
					bl.life = 0.09
			if Spells.every(e, "a", 0.17, dt):
				var k := _n(e, "k")
				var a := PI / 2.0 + sin(k * 0.12) * 1.0
				for i in 3:
					Spells.shot(b, P, a + (i - 1) * 0.3, 70.0, 6, 5).tag = "mir"
			if Spells.every(e, "b", 1.5, dt):
				for bl in Spells.fan(b, P, Spells.aim(b, P), 9, 2.0, 60.0, 4, 1):
					bl.tag = "mir"
			for bl in _tagged(b, "mir"):
				if bl.pos.y > H * 0.36:
					bl.tag = ""
					bl.pos.x = W - bl.pos.x
					bl.vel.x = -bl.vel.x
					bl.col = 0 if bl.shape == 6 else 3
			if Spells.every(e, "c", 1.25, dt):
				Spells.ring(b, P, 14, 42.0, t, 2, 4)
		"sjb3":  # 逆符「天下翻覆」：天和地轮流当「下面」。蓝的时候往下掉，红的时候往上掉，半空的弹来回翻
			var up := fposmod(t, 4.6) > 2.7
			if up != bool(e.tm.get("up", false)):
				e.tm["up"] = up
				for bl in _tagged(b, "grav"):
					bl.col = 0 if up else 1
			for bl in _tagged(b, "grav"):
				bl.vel.y = clampf(bl.vel.y + (-46.0 if up else 46.0) * dt, -44.0, 72.0)
			if Spells.every(e, "a", 0.3, dt):
				var k := _n(e, "k")
				for i in 4:
					var bl = b.bullets.add(Vector2(fposmod(k * 23.0 + i * W / 4.0, W), 6.0 + (i % 2) * 8.0), Vector2(randf_range(-7.0, 7.0), 34.0), 6 if k % 3 else 1, 0 if up else 1, "grav")
					bl.life = 11.0
			if Spells.every(e, "b", 1.3, dt):
				Spells.ring(b, P, 18, 50.0, t * 0.6, 2, 7)
			if Spells.every(e, "c", 1.9, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.8, 70.0, 3, 4)
		"sjb4":  # 逆转「Reverse Hierarchy」：倒过来的金字塔：上面一排大的，底下一个小的。落到一半，大小互换
			if Spells.every(e, "_a", 1.25, dt):
				var k := _n(e, "k")
				var c := Vector2(W * [0.24, 0.76, 0.5][k % 3], 6.0)
				var arr := []
				for r in 5:
					for i in 5 - r:
						arr.append(b.bullets.add(c + Vector2((i - (4 - r) / 2.0) * 15.0, r * 11.0), Vector2(0, 50.0), 1 if r < 2 else 0, 0 if r < 2 else 6))
				_later(e, 1.5, func():
					for bl in arr:
						if not bl.dead:
							_reshape(bl, 0 if bl.shape == 1 else 1, 6 if bl.shape == 1 else 4)
							if bl.shape == 0:   # 掉下来的「上面的人」散开了
								bl.vel = Vector2(randf_range(-26.0, 26.0), 60.0))
			if Spells.every(e, "b", 0.55, dt):
				var k2 := _n(e, "k2")
				for bl in Spells.ring(b, P, 11, 52.0, k2 * 0.31, 2, 7 if k2 % 2 else 3):
					bl.w = 0.25 if k2 % 2 else -0.25
			if Spells.every(e, "c", 1.8, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 74.0, 3, 5)
		"sjb5":  # 逆转「Change Air Brave」：风向说变就变。所有的箭头一起转，朝左、朝下、朝右
			var seg := int(t / 1.5) % 4
			var dirs := [PI / 2.0 + 0.62, PI / 2.0, PI / 2.0 - 0.62, PI / 2.0]
			var want: float = dirs[seg]
			for bl in _tagged(b, "air"):
				bl.vel = Vector2.from_angle(lerp_angle(bl.vel.angle(), want, minf(1.0, dt * 2.6))) * bl.vel.length()
				bl.col = [0, 7, 1, 7][seg]
			if Spells.every(e, "a", 0.34, dt):
				var k := _n(e, "k")
				for i in 6:
					var x := fposmod(k * 17.0 + i * 46.0, 276.0) - 38.0
					b.bullets.add(Vector2(x, -2.0), Vector2.from_angle(want) * 62.0, 3, [0, 7, 1, 7][seg], "air")
			if Spells.every(e, "b", 1.2, dt):
				Spells.ring(b, P, 18, 46.0, t * 0.7, 0, 4)
			if Spells.every(e, "c", 2.1, dt):
				Spells.fan(b, P, Spells.aim(b, P), 4, 0.6, 72.0, 4, 3)
		"sjb6":  # 逆符「Evil in the Mirror」：镜子里的你站在头顶上，你往左它往右，它朝你转过身来
			var m := Vector2(W - pp.x, H * 0.3)
			var o: Vector2 = e.tm.get("mp", Vector2(W / 2.0, H * 0.3))
			o = o.move_toward(m, 70.0 * dt)
			e.tm["mp"] = o
			if Spells.every(e, "_o", 0.06, dt):
				for p in [Vector2.ZERO, Vector2(-6, 6), Vector2(6, 6), Vector2(0, -8)]:
					var bl = b.bullets.add(o + p, Vector2(0, 0.1), 1 if p == Vector2.ZERO else 0, 0 if p == Vector2.ZERO else 4)
					bl.life = 0.07
			if Spells.every(e, "a", 0.44, dt):
				var k := _n(e, "k")
				for i in 14:
					var bl = Spells.shot(b, o, TAU * i / 14.0 + k * 0.17, 54.0, 6, 0 if k % 2 else 4)
					bl.w = 0.18 if k % 2 else -0.18
			if Spells.every(e, "b", 1.3, dt):
				Spells.fan(b, o, Spells.aim(b, o), 3, 0.5, 70.0, 3, 6)
			if Spells.every(e, "c", 0.9, dt):
				Spells.ring(b, P, 16, 58.0, t, 2, 7)
		"lwsjb":  # 逆弓「天壤梦弓的诏敕」：天上一张弓，地上一张弓。天上的箭落下来，地上的箭先亮出一条线，再往上射
			if Spells.every(e, "a", 0.95, dt):
				var k := _n(e, "k")
				for i in 13:   # 弓：弯过来的一排箭
					var u := (i - 6) / 6.0
					var bl = b.bullets.add(P + Vector2(u * 62.0, 18.0 - u * u * 26.0), Vector2.from_angle(PI / 2.0 - u * (0.75 if k % 2 else 0.35)) * 70.0, 3, 5 if k % 2 else 1)
					Spells.hold(bl, 0.5)
			if Spells.every(e, "_u", 1.6, dt):
				var k := _n(e, "k2")
				var x0 := 12.0 + (k * 31) % 34
				for i in 4:
					var x := x0 + i * 50.0
					if x > W - 6.0:
						continue
					b.bullets.laser(Vector2(x, H + 2.0), -PI / 2.0, H, 2.0, 1.1, 0.04, 0)
					_later(e, 1.15, func():
						for j in 4:
							_later(e, 0.01 + j * 0.09, func():
								var bl = b.bullets.add(Vector2(x, H - 3.0), Vector2(0, -112.0), 3, 0)
								bl.life = 4.0))
			if Spells.every(e, "b", 0.6, dt):
				for bl in Spells.ring(b, P, 12, 46.0, t * 1.1, 0, 4):
					bl.w = 0.2
			if Spells.every(e, "c", 1.9, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 72.0, 2, 7)
