class_name SpellsYama
## 第一章的第三条路「妖怪之山」（v0.93）：秋姐妹、豪德寺三花、犬走椛、姬海棠极，章末的八坂神奈子和茨木华扇。
## 也是第一章的手感：圈数少、速度慢，花样留给形状。摆形状的小工具用 spells_temple.gd 的。

const IDS := ["aki0", "aki1", "aki2", "aki3", "aki4", "mkb0", "mkb1", "mkb2", "inu0", "inu1", "inu2", "inu3", "hat0", "hat1", "hat2", "hat3", "hat4",
	"kan1", "kan2", "kan3", "kan4", "kan5", "lwkan", "kas1", "kas2", "kas3", "kas4", "kas5", "lwkas"]

static func _n(e, key: String) -> int:
	return SpellsTemple._n(e, key)

static func _later(e, sec: float, f: Callable) -> void:
	SpellsMid._later(e, sec, f)

## 照片的边框：每边 n 颗札弹，缺掉 gap 那一条边中间的几颗
static func _frame(b, c: Vector2, w: float, h: float, n: int, vel: Vector2, wait: float, col: int, gap := -1) -> Array:
	var out := []
	for side in 4:
		for i in n:
			var u := (i + 0.5) / n * 2.0 - 1.0
			if side == gap and absf(u) < 0.5:
				continue
			var p: Vector2 = [Vector2(u * w, -h), Vector2(w, u * h), Vector2(-u * w, h), Vector2(-w, -u * h)][side]
			var bl = b.bullets.add(c + p, vel, 6, col)
			if wait > 0.0:
				Spells.hold(bl, wait)
			out.append(bl)
	return out

static func run(e, id: String, dt: float, b) -> void:
	var t: float = e.pt
	var P: Vector2 = e.pos
	var W: float = G.FIELD_W
	var H: float = b.field_h
	var pp: Vector2 = b.player.position
	SpellsMid._tick_later(e, dt)
	match id:
		# ---------------------------------------------------------------- 秋静叶 & 秋穰子
		"aki0":  # 热身：姐姐那边飘红叶，妹妹那边撒谷子，一左一右轮着来
			if Spells.every(e, "flw", 2.4, dt):   # 一片五个尖的红叶，里外两层
				var fo := randf() * TAU
				Spells.flower(b, P, 5, 40, 52.0, fo, 2, 0)
				Spells.flower(b, P, 5, 20, 35.0, fo + PI / 5.0, 0, 7)
			if Spells.every(e, "a", 0.34, dt):
				var k := _n(e, "k")
				var s := -1.0 if k % 8 < 4 else 1.0
				for i in 4:
					var bl = b.bullets.add(P + Vector2(s * 14.0, 4.0), Vector2.from_angle(PI / 2.0 - s * (0.2 + i * 0.4) + sin(k * 0.8) * 0.2) * (50.0 + i * 5.0), 2 if s < 0.0 else 0, 0 if s < 0.0 else 7)
					if s < 0.0:
						bl.w = 0.5 if i % 2 else -0.5
			if Spells.every(e, "b", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 66.0, 5, 0)
		"aki1":  # 秋符「Autumn Sky」：天很高。两层蓝白的圆环交叉着张开，几只红蜻蜓从两边飞进来，停一下，再朝你扎
			if Spells.every(e, "a", 1.15, dt):
				var k := _n(e, "k")
				for i in 18:
					var bl = Spells.shot(b, P, TAU * i / 18.0 + k * 0.09, 50.0, 2, 1)
					bl.w = 0.22
					var bm = Spells.shot(b, P, TAU * i / 18.0 + k * 0.09, 50.0, 0, 6)
					bm.w = -0.22
			if Spells.every(e, "_d", 2.6, dt):
				var k := _n(e, "k2")
				for i in 4:
					var s := 1.0 if (i + k) % 2 else -1.0
					var y := H * (0.14 + i * 0.07)
					var bl = b.bullets.add(Vector2(W * 0.5 - s * (W * 0.5 + 4.0), y), Vector2(s * (58.0 + i * 12.0), 0), 5, 0)
					_later(e, 1.1 + i * 0.22, func():
						if not bl.dead:
							bl.vel = Vector2.ZERO)
					_later(e, 1.7 + i * 0.22, func():
						if not bl.dead:
							bl.vel = (b.player.position - bl.pos).normalized() * 86.0)
		"aki2":  # 丰符「Otoshi Harvester」：一排镰刀的光从上往下割，割过的地方谷粒往两边溅；每次都留着两条没割的垄
			if Spells.every(e, "_a", 2.5, dt):
				var k := _n(e, "k")
				var keep := randi() % 5
				for i in 7:
					if i % 5 == keep or (i + 1) % 5 == keep:
						continue
					var x := W * (i + 0.5) / 7.0
					b.bullets.laser(Vector2(x, 0), PI / 2.0, H, 9.0, 1.0 + i * 0.07, 0.35, 7)
					_later(e, 1.15 + i * 0.07, func():
						for j in 5:
							for s in [-1.0, 1.0]:
								var bl = b.bullets.add(Vector2(x, H * (0.08 + j * 0.1)), Vector2(s * (9.0 + j * 4.0), 26.0), 0 if (j + k) % 2 else 2, 7 if j % 2 else 0)
								bl.acc = Vector2(0, 16.0)
								bl.maxs = 66.0)
			if Spells.every(e, "b", 1.25, dt):
				Spells.ring(b, P, 13, 48.0, t * 0.6, 2, 2)
		"aki3":  # 实符「Warm Color Harvest」：红的橙的黄的果子从枝头一颗颗掉下来，掉到半空裂开，籽往外洒成一朵花
			if Spells.every(e, "_a", 0.62, dt):
				var k := _n(e, "k")
				var x := W * (0.1 + 0.8 * fposmod(k * 0.382 + 0.1, 1.0))
				var col: int = [0, 7, 3][k % 3]
				var bl = b.bullets.add(Vector2(x, H * (0.05 + 0.05 * (k % 3))), Vector2(0, 8.0), 1, col)
				bl.acc = Vector2(0, 34.0)
				bl.maxs = 70.0
				_later(e, 1.35 + 0.3 * (k % 3), func():
					if bl.dead:
						return
					var c: Vector2 = bl.pos
					bl.dead = true
					for i in 10:
						Spells.shot(b, c, TAU * i / 10.0 + k * 0.5, 44.0 if i % 2 else 30.0, 2 if i % 2 else 0, col))
			if Spells.every(e, "b", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 1.0, 62.0, 6, 0)
			if Spells.every(e, "z3", 0.26, dt):   # 跟着落下来的叶子
				for zm in 2:
					Spells.shot(b, P, t * 1.2 + TAU * zm / 2.0, 48.0, 8, 0 if zm else 7)
		"aki4":  # 烧芋「Sweet Potato Room」：热乎乎的番薯在你四周围成一间小屋，屋顶冒烟；门开着，趁它合上之前出去
			if Spells.every(e, "_a", 3.0, dt):
				var k := _n(e, "k")
				var c := Vector2(clampf(pp.x, 46.0, W - 46.0), clampf(pp.y, H * 0.5, H - 46.0))
				var door := randi() % 4
				for side in 4:
					for i in 7:
						var u := (i - 3) / 3.5
						if side == door and absi(i - 3) <= 1:
							continue
						var p := Vector2(u * 42.0, -42.0).rotated(PI / 2.0 * side)
						var bl = b.bullets.add(c + p, -p.normalized() * 13.0, 1 if i % 2 else 0, 4 if i % 2 else 3)
						Spells.hold(bl, 1.2 + 0.05 * i)
						bl.life = 4.4
				for i in 7:
					var sm = b.bullets.add(c + Vector2(sin(i * 1.3) * 5.0, -50.0 - i * 7.0), Vector2(sin(i * 1.3) * 8.0, -14.0), 0, 6)
					sm.life = 2.4
			if Spells.every(e, "b", 0.95, dt):
				var k := _n(e, "k2")
				Spells.ring(b, P, 11, 46.0, k * 0.29, 1 if k % 3 == 0 else 0, 0 if k % 2 else 7)
			if Spells.every(e, "z2", 0.24, dt):   # 院子里的落叶
				var zb = b.bullets.add(Vector2(randf_range(4.0, G.FIELD_W - 4.0), -4.0), Vector2(randf_range(-9.0, 9.0), 42.0), 8, 0 if randf() < 0.5 else 7)
				zb.w = randf_range(-0.2, 0.2)
		# ---------------------------------------------------------------- 豪德寺三花
		"mkb0":  # 热身：左一个右一个，往下按猫爪印
			if Spells.every(e, "a", 0.8, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var dir := Vector2.from_angle(Spells.aim(b, P) + s * randf_range(0.1, 0.5))
				var pts := [Vector2(-3, 0), Vector2(7, -8), Vector2(10, -3), Vector2(10, 3), Vector2(7, 8)]
				for i in 5:
					b.bullets.add(P + Vector2(s * 14.0, 0) + pts[i].rotated(dir.angle()), dir * 58.0, 1 if i == 0 else 0, 7 if s > 0.0 else 3)
			if Spells.every(e, "b", 1.6, dt):
				Spells.flower(b, P, 5, 40, 52.0, t, 12, 7)   # 小判一样金灿灿的一圈
		"mkb1":  # 招符「弹灾招福」：右手把灾祸弹开，一圈红的往外滚；左手把福气招来，一圈金的转个弯，全往她招手的那边跑
			if Spells.every(e, "_a", 1.5, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				b.fx.burst(P + Vector2(s * 13.0, -8.0), Color(1.0, 0.9, 0.5), 6, 14.0)
				var luck := Spells.ring(b, P, 20, 52.0, k * 0.16, 0, 7)
				for i in luck.size():
					var bl = luck[i]
					_later(e, 0.8 + i * 0.02, func():
						if not bl.dead:
							bl.acc = Vector2(s * 34.0, 22.0)
							bl.maxs = 72.0)
				for i in 9:
					var bl = Spells.shot(b, P + Vector2(-s * 13.0, 0), PI / 2.0 + s * 0.4 + (i - 4) * 0.27, 40.0, 1, 0)
					bl.bounce = 1
			if Spells.every(e, "b", 1.8, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.4, 70.0, 2, 6)
				Spells.ring(b, P, 20, 42.0, t, 4, 7)
		"mkb2":  # 招符「弹幕万来」：举起两只手一起招，两边的客人排着队进门，在门口挤成一团，再一哄而散
			if Spells.every(e, "_a", 1.8, dt):
				var k := _n(e, "k")
				var c := Vector2(W * [0.3, 0.7, 0.5][k % 3], H * 0.3)
				for s in [-1.0, 1.0]:
					for i in 9:
						var o := Vector2(W * 0.5 + s * (W * 0.5 + 4.0), H * 0.06 + i * H * 0.045)
						var d := c + Vector2(s * (4.0 + i * 2.6), (i - 4) * 5.0) - o
						var bl = b.bullets.add(o, d / 1.3, 0 if i % 3 else 1, 7 if s > 0.0 else 3)
						_later(e, 1.3, func():
							if not bl.dead:
								bl.vel = Vector2.ZERO)
						_later(e, 1.75, func():
							if not bl.dead:
								bl.vel = (bl.pos - c + Vector2(0, 3.0)).normalized() * (40.0 + i * 3.0))
			if Spells.every(e, "b", 1.4, dt):
				Spells.ring(b, P, 20, 46.0, t * 0.7, 4, 7)
		# ---------------------------------------------------------------- 犬走椛
		"inu0":  # 热身：盾挡在前面，刀从旁边斜着砍出来
			if Spells.every(e, "flw", 2.4, dt):   # 六角的雪白毛球，里外两层
				var fo := randf() * TAU
				Spells.flower(b, P, 6, 36, 54.0, fo, 2, 6)
				Spells.flower(b, P, 6, 18, 37.0, fo + PI / 6.0, 0, 0)
			if Spells.every(e, "a", 1.1, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				for i in 9:
					var a := PI / 2.0 - s * (0.95 - i * 0.2)
					var bl = Spells.shot(b, P + Vector2.from_angle(a) * 14.0, a, 44.0 + i * 3.4, 3, 6)
					Spells.hold(bl, i * 0.04)
			if Spells.every(e, "b", 1.9, dt):
				for i in 7:
					var a := Spells.aim(b, P) + (i - 3) * 0.16
					b.bullets.add(P + Vector2.from_angle(a) * 12.0, Vector2.from_angle(Spells.aim(b, P)) * 54.0, 1, 0)
		"inu1":  # 狗符「Rabies Bite」：你头顶脚下各亮出一排獠牙，停一停，咔嚓合上，碎牙往天上崩
			if Spells.every(e, "bone", 2.6, dt):   # 丢过来一根大骨头
				Spells.stamp(b, P + Vector2(randf_range(-30.0, 30.0), 10.0), ["66.....66", "666666666", "66.....66"], Vector2.from_angle(Spells.aim(b, P) + randf_range(-0.5, 0.5)) * 48.0, 6.0, 0.4)
			if Spells.every(e, "_a", 2.6, dt):
				var c := Vector2(clampf(pp.x, 30.0, W - 30.0), clampf(pp.y, H * 0.42, H - 34.0))
				for s in [-1.0, 1.0]:
					for i in 5:
						var x := (i - 2) * 10.0
						var tall := 2 if i % 2 else 1
						for j in tall:
							var bl = b.bullets.add(c + Vector2(x, s * (46.0 - j * 6.0 - 6.0 * cos(x / 40.0))), Vector2(0, -s * 104.0), 2, 0 if j == 0 else 6)
							bl.face = -s * PI / 2.0
							Spells.hold(bl, 1.2)
							bl.life = 1.6
				_later(e, 1.62, func():
					Au.sfx("eknife", -14.0)
					b.fx.burst(c, Color(1.0, 0.5, 0.45), 12, 30.0)
					for i in 12:   # 碎牙先往上崩，再落下来
						var bl = b.bullets.add(c, Vector2((i - 5.5) * 9.0, -74.0 + absf(i - 5.5) * 5.0), 2 if i % 2 else 0, 0 if i % 2 else 6)
						bl.acc = Vector2(0, 62.0)
						bl.maxs = 74.0)
			if Spells.every(e, "b", 1.25, dt):   # 吠声：一圈套一圈地荡下来，两圈错开，缝对着缝
				Spells.ring(b, P, 18, 46.0, t * 0.8, 0, 0)
				Spells.ring(b, P, 18, 38.0, t * 0.8 + TAU / 36.0, 2, 6)
			if Spells.every(e, "c", 1.9, dt):   # 爪痕：三道弯弯的爪印从上角斜着划下来
				var s := 1.0 if _n(e, "kc") % 2 else -1.0
				for r in 3:
					for i in 7:
						var bl = b.bullets.add(Vector2(W * 0.5 - s * (W * 0.42 - r * 15.0) + s * i * 7.0, 20.0 + i * 9.0), Vector2(s * 26.0, 44.0), 12, 0)
						Spells.hold(bl, 0.35 + i * 0.05)
		"inu2":  # 山窝「Expellees' Canaan」：三圈弯弯的山路绕着她盘上去，走到一半掉头，散成满山的叶子
			if Spells.every(e, "_a", 2.6, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				for r in 3:
					for i in 18:
						var a := TAU * i / 18.0 + r * 0.12 * s + k * 0.3
						var bl = Spells.shot(b, P, a, 64.0 - r * 13.0, 6 if r == 1 else 2, [0, 6, 7][r])
						bl.w = s * (0.75 - r * 0.12)
						bl.delay = 0.0
						_later(e, 1.35, func():
							if not bl.dead:
								bl.w = -s * 0.25
								bl.vel = bl.vel.rotated(-s * 0.9) * 0.9)
			if Spells.every(e, "c", 0.2, dt):   # 山上飘下来的红叶
				var bl = b.bullets.add(Vector2(randf_range(4, W - 4), -4.0), Vector2(randf_range(-12, 12), randf_range(22, 30)), 8, [0, 7, 3][randi() % 3])
				bl.w = randf_range(-0.2, 0.2)
			if Spells.every(e, "b", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 70.0, 3, 6)
		"inu3":  # 牙符「咀嚼玩味」：左边一排牙，右边一排牙，从上往下一口一口地嚼；每一口都嚼不到中间那一条
			if Spells.every(e, "_a", 1.0, dt):
				var k := _n(e, "k")
				var y := H * (0.2 + 0.11 * (k % 6))
				var mid := W * (0.5 + 0.26 * sin(k * 0.9))
				for s in [-1.0, 1.0]:
					for i in 8:
						var x: float = mid + s * (22.0 + i * 11.0)
						if x < 0.0 or x > W:
							continue
						for j in 2:
							var bl = b.bullets.add(Vector2(x, y - j * 6.0), Vector2(s * 3.0, 46.0), 2, 6 if j else 0)
							Spells.hold(bl, 0.3 + i * 0.05)
							bl.face = PI / 2.0
			if Spells.every(e, "b", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 2, 0.5, 72.0, 1, 0)
		# ---------------------------------------------------------------- 姬海棠极
		"hat0":  # 热身：一边翻手机一边随手拍，小相片一张张掉下来
			if Spells.every(e, "a", 0.95, dt):
				var k := _n(e, "k")
				var x := P.x + sin(k * 1.7) * 60.0
				_frame(b, Vector2(clampf(x, 16.0, W - 16.0), P.y + 6.0), 9.0, 7.0, 3, Vector2(0, 46.0), 0.25, 4 if k % 2 else 3)
			if Spells.every(e, "b", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 1.1, 60.0, 2, 7)
			if Spells.every(e, "fr", 2.4, dt):   # 取景框：一个越来越大的方框，四条边中间留着空
				for i in 40:
					if i % 10 in [4, 5, 6]:
						continue
					var fa := TAU * i / 40.0
					Spells.shot(b, P, fa + PI / 4.0, 40.0 * cos(PI / 4.0) / cos(fmod(fa, PI / 2.0) - PI / 4.0), 0, 6)
		"hat1":  # 连拍「Rapid Shot」：咔嚓咔嚓咔嚓，对着你连按三下快门，相框一张比一张大
			if Spells.every(e, "_a", 2.7, dt):
				var a := Spells.aim(b, P)
				for m in 3:
					_later(e, 0.3 + m * 0.28, func():
						Au.sfx("camera", -16.0)
						b.fx.burst(P, Color(1.0, 1.0, 1.0), 4, 10.0)
						var v := Vector2.from_angle(a + (m - 1) * 0.36)
						var k := 1.0 + m * 0.3
						for side in 4:
							for i in 4:
								var u := i / 4.0 * 2.0 - 1.0
								var p: Vector2 = [Vector2(u, -1), Vector2(1, u), Vector2(-u, 1), Vector2(-1, -u)][side]
								b.bullets.add(P + v * 12.0 + p * 6.0, v * 66.0 + p * 7.0 * k, 6, [4, 3, 7][m]))
			if Spells.every(e, "b", 1.3, dt):
				Spells.ring(b, P, 18, 44.0, _n(e, "r") * 0.31, 0, 4)
		"hat2":  # 远视「天狗念写法」：人不过来，隔空把你框进取景框里；停一秒，相框四散，底片上的影子慢慢显出来
			if Spells.every(e, "_a", 2.4, dt):
				var k := _n(e, "k")
				var c := Vector2(clampf(pp.x, 34.0, W - 34.0), clampf(pp.y, H * 0.4, H - 34.0))
				for bl in _frame(b, c, 32.0, 26.0, 6, Vector2.ZERO, 0.0, 4, k % 4):
					bl.vel = Vector2(0, 0.1)
					var d: Vector2 = bl.pos - c
					_later(e, 1.05, func():
						if not bl.dead:
							bl.vel = d.rotated(PI / 2.0).normalized() * 46.0 + d.normalized() * 10.0)
				_later(e, 1.0, func():
					b.fx.burst(c, Color(1.0, 0.9, 1.0), 10, 26.0)
					Au.sfx("camera", -16.0))
			if Spells.every(e, "_n", 0.2, dt):
				var bl = b.bullets.add(Vector2(randf_range(6.0, W - 6.0), H * randf_range(0.05, 0.34)), Vector2(0, 36.0), 2, 3 if randf() < 0.5 else 6)
				Spells.hold(bl, 0.8)
			if Spells.every(e, "z1", 0.9, dt):   # 洗出来的照片
				Spells.ring(b, P, 18, 44.0, t * 0.7, 6, 3 if fmod(t, 1.8) < 0.9 else 6)
		"hat3":  # 写真「全景拍照」：手机从左到右慢慢转一圈，扫过的地方一格一格显影，连成一长条，再整条往下掉
			if Spells.every(e, "cam", 2.6, dt):   # 一台老式照相机
				Spells.stamp(b, P + Vector2(randf_range(-30.0, 30.0), 10.0), [".44....", "4444444", "4466644", "4465644", "4466644", "4444444"], Vector2(randf_range(-10.0, 10.0), 40.0), 6.0, 0.4)
			if Spells.every(e, "_a", 1.9, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var y := H * (0.12 + 0.06 * (k % 3))
				var gap := randi_range(3, 12)
				for i in 17:
					if absi(i - gap) <= 1:
						continue
					var x := W * 0.5 + s * (i - 8) * 12.4
					var wave := sin(i * 0.55 + k) * 14.0
					for j in 2:
						var bl = b.bullets.add(Vector2(x, y + wave - j * 9.0), Vector2(0, 47.0), 6 if j else 0, [3, 4, 5][k % 3] if j else 6)
						Spells.hold(bl, 0.35 + i * 0.05)
			if Spells.every(e, "b", 1.6, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.7, 68.0, 1, 7)
		"hat4":  # 写真「足不出户的狗仔队」：四台手机架在屏幕四周，各盯着一条线；亮过一下之后，线上的星星往两边散
			if Spells.every(e, "_a", 2.6, dt):
				var k := _n(e, "k")
				var eyes := [Vector2(0, H * 0.18), Vector2(W, H * 0.3), Vector2(0, H * 0.5), Vector2(W, H * 0.08)]
				for i in 3:
					var o: Vector2 = eyes[(i + k) % 4]
					var a: float = ((pp + Vector2((i - 1) * 46.0, 0)) - o).angle()
					b.bullets.laser(o, a, 430.0, 6.0, 1.1 + i * 0.15, 0.3, 3)
					b.fx.burst(o, Color(1.0, 0.8, 1.0), 6, 14.0)
					_later(e, 1.25 + i * 0.15, func():
						for j in 7:
							var p := o + Vector2.from_angle(a) * (24.0 + j * 34.0)
							for s in [-1.0, 1.0]:
								b.bullets.add(p, Vector2.from_angle(a + s * PI / 2.0) * (24.0 + (j % 3) * 7.0), 4, 4 if s > 0.0 else 7))
			if Spells.every(e, "b", 1.0, dt):
				Spells.ring(b, P, 18, 48.0, t * 0.5, 4, 4)
		# ---------------------------------------------------------------- 八坂神奈子
		"kan1":  # 神祭「Expanded Onbashira」：一根根御柱从天上落下来，扎在田里；柱子之间是红蓝两把符札
			if Spells.every(e, "_a", 1.7, dt):
				var k := _n(e, "k")
				for i in 3:
					var x: float = W * (0.12 + 0.76 * fposmod(k * 0.21 + i * 0.36, 1.0))
					var v := 74.0 - i * 9.0
					for j in 9:   # 一截一截地从屏幕上边露出来，才是一整根柱子
						_later(e, 0.25 * i + j * 7.0 / v, func():
							for s in [-1.0, 1.0]:
								b.bullets.add(Vector2(x + s * 4.0, -4.0), Vector2(0, v), 1, 7 if j == 6 else 0))
			if Spells.every(e, "b", 1.1, dt):
				var k := _n(e, "k2")
				for i in 12:
					Spells.shot(b, P, PI / 2.0 + (i - 5.5) * 0.24 + (0.12 if k % 2 else 0.0), 48.0, 6, 0 if (i + k) % 2 else 1)
		"kan2":  # 神秘「Yamato Torus」：大和的环。两个大圆环一正一反地转着张开，停一下，再像水车一样往外甩
			if Spells.every(e, "_a", 2.3, dt):
				var k := _n(e, "k")
				for s in [-1.0, 1.0]:
					for i in 28:
						var a := TAU * i / 28.0 + k * 0.14
						var bl = Spells.shot(b, P, a, 58.0 if s > 0.0 else 42.0, 6, 0 if s > 0.0 else 1)
						_later(e, 0.85, func():
							if not bl.dead:
								bl.vel = Vector2.from_angle(a + s * PI * 0.5) * 20.0)
						_later(e, 1.5, func():
							if not bl.dead:
								bl.vel = Vector2.from_angle(a + s * 0.62) * 56.0)
			if Spells.every(e, "b", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.44, 72.0, 1, 6)
			if Spells.every(e, "c", 1.15, dt):   # 环外的注连绳：黄色的一圈，慢慢沉到下面
				for bl in Spells.ring(b, P, 22, 38.0, _n(e, "k5") * 0.11, 2, 7):
					bl.w = 0.08
		"kan3":  # 天流「天水奇迹」：两股水从她肩头冲上去，在天上绕个弯，变成雨落下来；雨幕里有一条干的路，慢慢地走
			if Spells.every(e, "a", 0.13, dt):
				var k := _n(e, "k")
				var dry := W * (0.5 + 0.34 * sin(t * 0.55))
				for s in [-1.0, 1.0]:
					var x: float = W * 0.5 + s * randf_range(4.0, W * 0.5)
					if absf(x - dry) < 19.0:
						continue
					var bl = b.bullets.add(Vector2(x, -4.0), Vector2(s * -4.0, 40.0), 2, 1 if k % 3 else 5)
					bl.acc = Vector2(0, 20.0)
					bl.maxs = 76.0
			if Spells.every(e, "f", 0.1, dt):
				for s in [-1.0, 1.0]:
					var bl = b.bullets.add(P + Vector2(s * 12.0, -4.0), Vector2(s * (16.0 + 8.0 * sin(t * 3.0)), -76.0), 0, 5)
					bl.life = 0.9
			if Spells.every(e, "b", 1.35, dt):
				Spells.ring(b, P, 12, 44.0, t * 0.4, 1, 1)
				Spells.ring(b, P, 24, 36.0, -t * 0.3, 0, 5)
		"kan4":  # 贽符「御射山御狩神事」：两边的射手拉开弓，箭搭成一个扇面，数到三，一排一排地放出来
			if Spells.every(e, "_a", 1.5, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var o := Vector2(W * 0.5 + s * (W * 0.5 - 12.0), H * (0.14 + 0.07 * (k % 3)))
				b.fx.burst(o, Color(1.0, 0.85, 0.5), 6, 16.0)
				for r in 3:
					for i in 9:
						var a := (pp - o).angle() + (i - 4) * 0.16
						var bl = b.bullets.add(o + Vector2.from_angle(a) * (12.0 + r * 5.0), Vector2.from_angle(a) * (76.0 - r * 8.0), 3, [6, 7, 0][r])
						bl.face = a
						Spells.hold(bl, 0.75 + r * 0.22)
			if Spells.every(e, "b", 0.9, dt):
				Spells.ring(b, P, 20, 44.0, _n(e, "k2") * 0.24, 0, 2 if _n(e, "k3") % 2 else 7)
		"kan5":  # 神符「如水眼之美丽源泉」：泉眼一鼓一鼓地往外冒水，五瓣，一瓣蓝一瓣白，开到远处自己合拢
			if Spells.every(e, "a", 0.2, dt):
				var k := _n(e, "k")
				var u := (k % 12) / 11.0 * 2.0 - 1.0
				for p in 5:
					var a := TAU * p / 5.0 + int(k / 12) * TAU / 10.0 + PI / 2.0
					for s in [-1.0, 1.0]:
						var bl = Spells.shot(b, P, a + s * 0.5 * (1.0 - absf(u)), 46.0 + 10.0 * (1.0 - absf(u)), 2 if s > 0.0 else 0, 1 if (p + int(k / 12)) % 2 else 6)
						bl.w = -s * 0.12
			if Spells.every(e, "b", 1.9, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 68.0, 1, 1)
		"lwkan":  # 「Mountain of Faith」：信仰之山。符札一层一层地往外开，开到一半一起转身，红的往左、蓝的往右，织成一座山
			if Spells.every(e, "_a", 0.92, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				if k % 2 == 0:   # 山脚下的一圈白札，慢慢沉下来
					Spells.ring(b, P, 26, 36.0, k * 0.07, 6, 6)
				for i in 28:
					var a := TAU * i / 28.0 + int(k / 2) * 0.09
					var bl = Spells.shot(b, P, a, 76.0, 6, 0 if s > 0.0 else 1)
					bl.acc = Vector2.from_angle(a) * -58.0
					_later(e, 0.95, func():
						if not bl.dead:
							bl.acc = Vector2.ZERO
							bl.vel = Vector2.from_angle(a + s * 0.95) * 50.0)
			if Spells.every(e, "_o", 4.4, dt):
				var k := _n(e, "k3")
				for i in 2:
					var x: float = W * [0.18, 0.82, 0.34, 0.66][(k * 2 + i) % 4]
					b.bullets.laser(Vector2(x, 0), PI / 2.0, H, 13.0, 1.1, 0.7, 7)
			if Spells.every(e, "c", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 66.0, 1, 6)
		# ---------------------------------------------------------------- 茨木华扇
		"kas1":  # 龙符「Dragon's Growl」：一条龙从云里游出来，弯弯曲曲地横穿过去，鳞片一片片往下掉
			if Spells.every(e, "_a", 3.4, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var y0 := H * (0.2 + 0.07 * (k % 3))
				for i in 22:
					_later(e, i * 0.085, func():
						var bl = b.bullets.add(Vector2(W * 0.5 - s * (W * 0.5 + 4.0), y0 + sin(i * 0.42) * 15.0), Vector2(s * 82.0, sin(i * 0.42 + 1.0) * 12.0), 1, 7 if i < 2 else 2)
						if i % 2 == 0:
							_later(e, 0.55 + (i % 5) * 0.32, func():
								if not bl.dead and bl.pos.x > 0.0 and bl.pos.x < W:
									for m in 2:
										var sc = b.bullets.add(bl.pos, Vector2((m - 0.5) * 22.0, 20.0), 2, 5 if m else 2)
										sc.acc = Vector2(0, 24.0)
										sc.maxs = 66.0))
			if Spells.every(e, "b", 1.3, dt):
				Spells.ring(b, P, 14, 46.0, t * 0.5, 0, 2)
			if Spells.every(e, "c", 2.1, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.4, 70.0, 2, 7)
			if Spells.every(e, "z2", 0.2, dt):   # 龙走过以后的雨
				var zb = b.bullets.add(Vector2(randf_range(4.0, G.FIELD_W - 4.0), -4.0), Vector2(randf_range(-9.0, 9.0), 44.0), 12, 2 if randf() < 0.6 else 5)
				zb.w = 0.0
		"kas2":  # 鹰符「Hawk Beacon」：大鹫收到信号，张着翅膀从天上扎下来，羽毛留在半空，慢慢飘落
			if Spells.every(e, "_a", 2.4, dt):
				var k := _n(e, "k")
				var o := Vector2(W * [0.14, 0.86, 0.5][k % 3], -14.0)
				var a := (pp - o).angle()
				b.fx.burst(Vector2(o.x, 6.0), Color(1.0, 0.8, 0.5), 8, 20.0)
				for i in 13:   # 一字排开的翅膀，中间是头
					var u := i - 6
					var p := Vector2(-absf(u) * 3.4 + (3.0 if u == 0 else 0.0), u * 6.0 + signf(u) * 2.0)
					var bl = b.bullets.add(o + p.rotated(a), Vector2.from_angle(a) * 98.0, 1 if absi(u) < 2 else 3, 7 if u == 0 else 0 if absi(u) % 2 else 6)
					Spells.hold(bl, 0.55)
					bl.face = a
				for i in 9:
					_later(e, 0.8 + i * 0.2, func():
						var c := o + Vector2.from_angle(a) * (i * 0.2 + 0.25) * 98.0
						for s in [-1.0, 1.0]:
							var fe = b.bullets.add(c + Vector2.from_angle(a + PI / 2.0) * s * 24.0, Vector2(s * 14.0, 16.0), 2, 6 if s > 0.0 else 0)
							fe.w = s * 0.5
							fe.acc = Vector2(0, 10.0)
							fe.maxs = 48.0)
			if Spells.every(e, "b", 1.05, dt):
				Spells.ring(b, P, 20, 46.0, -t * 0.6, 8, 3)
		"kas3":  # 雷符「低速的务光」：雷兽滚成一个球，慢吞吞地弹来弹去，走两步放一道拐来拐去的电
			var c := Vector2(W * 0.5 + (W * 0.5 - 24.0) * (1.0 - absf(fposmod(t * 0.17, 2.0) - 1.0) * 2.0), H * 0.24 + absf(sin(t * 1.5)) * -20.0 + 14.0)
			var ball := [Vector2(0, 0)]
			for i in 8:
				ball.append(Vector2.from_angle(TAU * i / 8.0) * 11.0)
			if SpellsTemple._carry(e, b, "raiju", ball, c, t * 3.0, 1, 7, dt) and Spells.every(e, "_z", 0.95, dt):
				var a := (pp - c).angle() + randf_range(-0.35, 0.35)
				for m in 5:
					var p := c
					var d := a + (m - 2) * 0.6
					for i in 10:
						p += Vector2.from_angle(d + (0.8 if int(i / 2) % 2 else -0.8)) * 8.5
						Spells.hold(b.bullets.add(p, Vector2.from_angle(d) * 62.0, 2, 7 if m % 2 == 0 else 5), 0.25 + i * 0.02)
			if Spells.every(e, "b", 1.25, dt):
				Spells.ring(b, P, 12, 44.0, t * 0.7, 0, 4)
		"kas4":  # 虎符「两门的彭祖」：左边开一扇门，右边开一扇门，老虎从哪边出来，哪边就有三道爪痕
			if Spells.every(e, "_a", 1.1, dt):
				var k := _n(e, "k")
				var s := 1.0 if [0, 1, 1, 0, 1, 0][k % 6] else -1.0
				var o := Vector2(W * 0.5 - s * (W * 0.5 - 8.0), H * (0.18 + 0.05 * (k % 4)))
				b.fx.burst(o, Color(1.0, 0.75, 0.3), 8, 20.0)
				for r in 3:
					for i in 11:
						var u := i / 10.0
						var p := o + Vector2(s * u * 74.0, r * 15.0 - 26.0 * u * u + 14.0 * u)
						var bl = b.bullets.add(p, Vector2(s * (26.0 + u * 16.0), 46.0 - r * 3.0), 2, 7 if (i + r) % 3 else 4)
						Spells.hold(bl, 0.45 + u * 0.25 + r * 0.05)
						bl.face = (Vector2(s, 0.4)).angle()
			if Spells.every(e, "b", 1.6, dt):
				Spells.fan(b, P, Spells.aim(b, P), 7, 1.1, 62.0, 1, 7)
		"kas5":  # 包符「假肢变形」：绷带从右手里一圈圈松开，甩成一条长长的带子，再散成一段段
			if Spells.every(e, "_a", 2.8, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				for m in 2:
					for i in 20:
						var u := i / 19.0
						var a := PI / 2.0 + s * (1.35 - u * 2.7) * (1.0 if m == 0 else 0.7)
						_later(e, i * 0.05 + m * 0.5, func():
							var bl = b.bullets.add(P + Vector2(s * -10.0, 2.0), Vector2.from_angle(a) * 72.0, 6, 6 if i % 4 else 3)
							bl.w = s * 0.55 * (1.0 if m == 0 else -1.0)
							_later(e, 1.5 - i * 0.02, func():
								if not bl.dead:
									bl.w = 0.0
									bl.vel = bl.vel.rotated(0.5 if i % 2 else -0.5) * 0.72))
			if Spells.every(e, "b", 1.2, dt):
				var k := _n(e, "k2")
				for i in 9:
					Spells.shot(b, P, PI / 2.0 + (i - 4) * 0.3 + (0.15 if k % 2 else 0.0), 44.0, 1 if i % 2 else 0, 3)
			if Spells.every(e, "z3", 0.24, dt):   # 松开的线头
				for zm in 2:
					Spells.shot(b, P, t * -1.2 + TAU * zm / 2.0, 48.0, 2, 6 if zm else 2)
		"lwkas":  # ＊猿之手啊！捏碎敌人！＊：一只比人还大的手从天上伸下来，五根手指张开，罩住你，慢慢捏紧；指缝就是出路
			if Spells.every(e, "_a", 3.6, dt):
				var k := _n(e, "k")
				var c := Vector2(clampf(pp.x, 44.0, W - 44.0), clampf(pp.y, H * 0.5, H - 50.0))
				b.fx.burst(c, Color(0.8, 0.4, 0.8), 14, 44.0)
				for f in 5:
					var a := -PI / 2.0 + (f - 2) * 0.62 + (0.3 if k % 2 else 0.0)
					for i in 6:
						var from := c + Vector2.from_angle(a) * (44.0 + i * 10.0)
						var bl = b.bullets.add(from, Vector2.from_angle(a + PI) * 25.0, 1, 4 if i else 6)
						Spells.hold(bl, 0.95)
						bl.life = 2.75
				for i in 7:   # 手掌从下面托上来
					var a := PI / 2.0 + (i - 3) * 0.3
					var bl = b.bullets.add(c + Vector2.from_angle(a) * 46.0, Vector2.from_angle(a + PI) * 16.0, 1, 4)
					Spells.hold(bl, 0.95)
					bl.life = 2.75
				_later(e, 2.76, func():
					Au.sfx("eknife", -12.0)
					b.fx.burst(c, Color(1.0, 0.6, 0.9), 16, 40.0)
					for i in 20:
						Spells.shot(b, c, TAU * i / 20.0, 58.0 if i % 2 else 38.0, 2 if i % 2 else 0, 3 if i % 2 else 4))
			if Spells.every(e, "b", 0.85, dt):
				var k := _n(e, "k2")
				Spells.ring(b, P, 20, 46.0, k * 0.17, 6 if k % 2 else 0, 6 if k % 2 else 3)
			if Spells.every(e, "d", 0.36, dt):   # 从手腕上淌下来的影子
				var k := _n(e, "k3")
				for s in [-1.0, 1.0]:
					var bl = b.bullets.add(P + Vector2(s * 12.0, 0), Vector2(s * (16.0 + (k % 5) * 9.0), 34.0), 12, 4)
					bl.w = -s * 0.05
			if Spells.every(e, "c", 2.4, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 66.0, 1, 0)
