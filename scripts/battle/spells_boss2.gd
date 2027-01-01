class_name SpellsBoss2
## 章末 Boss 的第二张候补符卡（v0.58）。比精英的更密、更好看，但每张都留着一条看得懂的路。

const IDS := ["cirno5", "wak5", "alice5", "nar5", "saku6", "yuu5", "kei5", "sek5", "smi5", "yos5", "rem5", "patb5", "fla5", "sat5", "yyk5", "eik5", "san5", "suw5", "kagu5", "eir6", "yuk5", "okn5"]

static func _n(e, key: String) -> int:
	var k: int = e.tm.get(key, 0)
	e.tm[key] = k + 1
	return k

static func run(e, id: String, dt: float, b) -> void:
	var t: float = e.pt
	var P: Vector2 = e.pos
	var W: float = G.FIELD_W
	var H: float = b.field_h
	var pp: Vector2 = b.player.position
	match id:
		"cirno5":  # 冻符「冷冻之神」：半空中结出一片片六角雪花，停一停，再整片散开
			if Spells.every(e, "_a", 1.35, dt):
				var k: int = _n(e, "k")
				var c := Vector2(randf_range(30.0, W - 30.0), randf_range(40.0, H * 0.33))
				var off := randf() * TAU / 6.0
				for i in 6:
					var a := off + TAU * i / 6.0
					for j in range(1, 5):
						Spells.hold(b.bullets.add(c + Vector2.from_angle(a) * j * 6.5, Vector2.from_angle(a) * (26.0 + j * 9.0), 2, 1 if k % 2 else 5), 0.75)
					for s in [-1.0, 1.0]:   # 小枝杈
						Spells.hold(b.bullets.add(c + Vector2.from_angle(a) * 17.0 + Vector2.from_angle(a + s) * 7.0, Vector2.from_angle(a + s * 0.3) * 44.0, 0, 6), 0.75)
			if Spells.every(e, "b", 0.95, dt):
				Spells.ring(b, P, 13, 50.0, t * 0.8, 0, 1)
			if Spells.every(e, "c", 1.9, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.6, 72.0, 1, 5)
		"wak5":  # 鱼符「鱼群」：一群群小鱼从两边游进来，一起转弯往下游；鱼群和鱼群之间是空的
			if Spells.every(e, "_a", 0.75, dt):
				var k: int = _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var o := Vector2(-8.0 if s > 0 else W + 8.0, randf_range(34.0, H * 0.42))
				var tw := randf_range(0.26, 0.5)
				for i in 13:
					var q := Vector2(-(i % 5) * 9.0 * s, ((i * 7) % 13 - 6) * 3.4)
					var bl = b.bullets.add(o + q, Vector2(s * 58.0, 8.0), 2, [1, 5, 6][k % 3])
					if bl != null:
						bl.w = s * tw
			if Spells.every(e, "fish", 1.9, dt):   # 游得慢的大鱼：头、身子、尾巴都看得清
				var s := 1.0 if _n(e, "f") % 2 else -1.0
				var c := Vector2(18.0 if s > 0 else W - 18.0, randf_range(H * 0.16, H * 0.46))
				var fv := Vector2(s * 40.0, 17.0)
				for q in [Vector2(16, 0), Vector2(11, -6), Vector2(11, 6), Vector2(4, -9), Vector2(4, 9), Vector2(-3, -7), Vector2(-3, 7), Vector2(-9, 0), Vector2(-15, -7), Vector2(-15, 7), Vector2(-15, 0)]:
					Spells.hold(b.bullets.add(c + Vector2(q.x * s, q.y), fv, 0, 1), 0.6)
				Spells.hold(b.bullets.add(c + Vector2(9.0 * s, -1.0), fv, 0, 6), 0.6)
			if Spells.every(e, "b", 1.0, dt):
				Spells.ring(b, P, 24, 46.0, randf() * TAU, 12, 5)
			if Spells.every(e, "c", 2.0, dt):
				Spells.fan(b, P, Spells.aim(b, P), 4, 0.8, 66.0, 1, 1)
		"alice5":  # 回符「轮回的西藏人偶」：两圈人偶朝相反的方向绕着走，绕出去又绕回来
			if Spells.every(e, "_a", 0.85, dt):
				var k: int = _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				for bl in Spells.ring(b, P, 22, 60.0, t * 0.5, 7, [3, 0, 4, 1][k % 4]):
					bl.w = s * 0.62
			if Spells.every(e, "b", 0.6, dt):
				Spells.ring(b, P, 8, 72.0, -t * 1.1, 2, 6)
			if Spells.every(e, "c", 2.1, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 78.0, 1, 3)
			if Spells.every(e, "z1", 1.3, dt):   # 人偶的心
				Spells.ring(b, P, 18, 40.0, t * 0.7, 14, 3)
		"nar5":  # 地藏「菩萨践踏」：地上先亮起一圈脚印，然后一脚踩下来，震出两层波
			if Spells.every(e, "_a", 1.55, dt):
				var k: int = _n(e, "k")
				var c := Vector2(clampf(pp.x + [-52.0, 52.0, 0.0][k % 3] + randf_range(-14.0, 14.0), 20.0, W - 20.0), H * randf_range(0.3, 0.46))
				b.fx.burst(c, Color(1.0, 0.8, 0.5), 10, 20.0)
				for i in 22:
					var a := TAU * i / 22.0
					Spells.hold(b.bullets.add(c + Vector2.from_angle(a) * 15.0, Vector2.from_angle(a) * 54.0, 1 if i % 2 else 0, 3 if i % 2 else 0), 0.8)
				for i in 14:
					Spells.hold(b.bullets.add(c, Vector2.from_angle(TAU * i / 14.0 + 0.3) * 38.0, 2, 6), 1.0)
			if Spells.every(e, "b", 1.1, dt):
				Spells.ring(b, P, 20, 48.0, randf() * TAU, 2, 2)
			if Spells.every(e, "c", 2.3, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 1.0, 62.0, 1, 4)
		"saku6":  # 时符「完美空间」：左、右、上三面摆好飞刀，时间一动就一排接一排地推过来
			if Spells.every(e, "_a", 3.2, dt):
				var k: int = _n(e, "k")
				var sh := 9.0 if k % 2 else 0.0
				for i in 7:   # 左右两面高低错开
					Spells.hold(b.bullets.add(Vector2(4.0, H * 0.34 + sh + i * 34.0), Vector2(43.0, 0.0), 3, 1), 1.0 + i * 0.06)
					Spells.hold(b.bullets.add(Vector2(W - 4.0, H * 0.34 + 17.0 + sh + i * 34.0), Vector2(-43.0, 0.0), 3, 0), 1.0 + i * 0.06)
				for r in 2:
					for i in 9:
						Spells.hold(b.bullets.add(Vector2(8.0 + i * 23.0 + r * 11.5, 26.0 + r * 12.0), Vector2(0.0, 58.0), 3, 5 if r else 6), 1.1 + r * 0.55)
			if Spells.every(e, "b", 1.2, dt):
				for bl in Spells.ring(b, P, 20, 52.0, randf() * TAU, 3, 4):
					bl.w = 0.2
			if Spells.every(e, "c", 2.2, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.32, 84.0, 3, 1)
		"yuu5":  # 花符「数不完的葵花籽」：向日葵的花盘按着籽的排法一颗颗长出来，长满了一起绽开
			if Spells.every(e, "_a", 2.9, dt):
				var k: int = _n(e, "k")
				var c := Vector2(clampf(P.x + [0.0, -54.0, 54.0][k % 3], 34.0, W - 34.0), P.y + 10.0)
				for i in 64:
					var a := i * 2.39996 + k
					var r := 4.6 * sqrt(float(i))
					var out := i >= 48   # 最外面一圈是花瓣
					Spells.hold(b.bullets.add(c + Vector2.from_angle(a) * r, Vector2.from_angle(a) * (28.0 + r * 1.0), 2 if out else 0, 7 if out else (0 if i % 2 else 2)), 1.6 - i * 0.013)
			if Spells.every(e, "b", 0.75, dt):
				for bl in Spells.ring(b, P, 15, 52.0, t * 0.9, 2, 2):
					bl.w = 0.3
			if Spells.every(e, "c", 1.9, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.55, 68.0, 1, 7)
		"kei5":  # 未来「高天原」：三面神镜绕着她转，各自往前后两边洒光；两种光转的方向相反
			if Spells.every(e, "a", 0.11, dt):
				var k: int = _n(e, "k")
				for i in 3:
					var a := t * 0.9 + TAU * i / 3.0
					var o := P + Vector2.from_angle(a) * 26.0
					Spells.shot(b, o, a + t * 0.55, 56.0, 2, 7)
					if k % 2 == 0:
						Spells.shot(b, o, -a * 1.4 + PI, 46.0, 0, 0)
			if Spells.every(e, "b", 1.9, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.9, 66.0, 1, 6)
			if Spells.every(e, "z1", 1.2, dt):   # 天上的星
				Spells.ring(b, P, 20, 40.0, t * 0.5, 4, 7)
		"sek5":  # 眼光「地狱之光」：两只眼睛先盯住你的左右两边，光照下来以后慢慢往外扫，路上留下红点
			if Spells.every(e, "_a", 3.1, dt):
				var a := Spells.aim(b, P)
				for s in [-1.0, 1.0]:
					b.bullets.laser(P + Vector2(s * 5.0, 0), a + s * 0.24, 620.0, 7.0, 0.95, 1.3, 0, s * 0.24, null)
					for i in 9:
						Spells.hold(b.bullets.add(P + Vector2.from_angle(a + s * 0.62) * (30.0 + i * 24.0), Vector2.from_angle(a + s * 0.62 + s * PI / 2.0) * -34.0, 0, 0), 1.5 + i * 0.05)
			if Spells.every(e, "b", 0.8, dt):
				var k: int = _n(e, "k")
				for bl in Spells.ring(b, P, 20, 50.0, k * 0.37, 2, 4 if k % 2 else 1):
					bl.w = 0.22 if k % 2 else -0.22
			if Spells.every(e, "c", 2.0, dt):
				Spells.ring(b, P, 7, 38.0, randf() * TAU, 1, 3)
		"smi5":  # 念力「精神爆发」：一串爆点从她那里往你这边一个接一个炸过来，先亮再炸
			if Spells.every(e, "_a", 1.7, dt):
				var k: int = _n(e, "k")
				var dir := Vector2.from_angle(Spells.aim(b, P) + [0.0, 0.5, -0.5][k % 3])
				for j in 4:
					var c := P + dir * (24.0 + j * 34.0)
					if c.x < 8.0 or c.x > W - 8.0 or c.distance_to(pp) < 40.0:
						continue
					for i in 11:
						var a := TAU * i / 11.0 + j * 0.3
						Spells.hold(b.bullets.add(c + Vector2.from_angle(a) * 5.0, Vector2.from_angle(a) * (46.0 + j * 4.0), 0 if j % 2 else 4, [4, 3, 1, 5][j]), 0.6 + j * 0.22)
			if Spells.every(e, "b", 1.0, dt):
				Spells.ring(b, P, 12, 44.0, randf() * TAU, 6, 4)
			if Spells.every(e, "c", 2.2, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.7, 64.0, 1, 1)
		"yos5":  # 毒爪「僵尸之爪」：左一爪、右一爪，五道平行的爪痕斜着抓下来，从指缝里过
			if Spells.every(e, "_a", 1.3, dt):
				var k: int = _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var dir := Vector2(s * 0.42, 1.0).normalized()
				for f in 5:
					var o := P + Vector2((f - 2) * 27.0 - s * 26.0, -absi(f - 2) * 5.0)
					for i in 7:
						Spells.hold(b.bullets.add(o + dir * i * 6.0, dir * (62.0 + i * 2.0), 2, 2 if f % 2 else 4), 0.35 + i * 0.045)
			if Spells.every(e, "b", 1.25, dt):
				Spells.ring(b, P, 12, 40.0, randf() * TAU, 0, 2)
			if Spells.every(e, "c", 2.4, dt):
				Spells.fan(b, P, Spells.aim(b, P), 2, 0.4, 60.0, 1, 0)
		"rem5":  # 冥符「红色冥界」：红雾从左右两边漫过来，中间她一圈圈地放弹；雾里有缝，看准了再动
			if Spells.every(e, "bat", 2.8, dt):   # 一只大蝙蝠
				Spells.stamp(b, P + Vector2(randf_range(-30.0, 30.0), 10.0), ["0..0.0..0", "00.000.00", "000707000", ".0000000.", "..0.0.0.."], Vector2.from_angle(Spells.aim(b, P) + randf_range(-0.55, 0.55)) * 50.0, 6.0, 0.4)
			if Spells.every(e, "a", 0.2, dt):
				var k: int = _n(e, "k")
				for s in [-1.0, 1.0]:
					var y := fposmod(k * 47.0 + (H * 0.37 if s > 0 else 0.0), H * 0.72) + 14.0
					var bl = b.bullets.add(Vector2(-4.0 if s > 0 else W + 4.0, y), Vector2(s * 34.0, 22.0), 0 if k % 3 else 1, 0)
					if bl != null:
						bl.w = s * 0.07
			if Spells.every(e, "b", 1.15, dt):
				var k2: int = _n(e, "k2")
				Spells.ring(b, P, 20, 54.0, k2 * 0.16, 2, 3 if k2 % 2 else 0)
			if Spells.every(e, "c", 2.1, dt):
				for j in 3:
					Spells.fan(b, P, Spells.aim(b, P), 3, 0.7, 62.0 + j * 10.0, 3, 0)
		"patb5":  # 水木符「水精灵」：绿叶打着旋，蓝色的水泡一颗颗浮起来又落下
			if Spells.every(e, "a", 0.15, dt):
				for i in 4:
					var bl = Spells.shot(b, P, t * 1.15 + TAU * i / 4.0, 62.0, 2, 2)
					bl.w = 0.35
			if Spells.every(e, "d", 1.3, dt):   # 水面的波纹，和叶子反着转
				for bl in Spells.ring(b, P, 20, 42.0, t * 0.5, 12, 5 if int(t) % 2 else 1):
					bl.w = -0.14
			if Spells.every(e, "b", 0.42, dt):
				var bl = b.bullets.add(P, Vector2(randf_range(-56.0, 56.0), randf_range(-52.0, -24.0)), 1, 1 if randf() < 0.5 else 5)
				if bl != null:
					bl.acc = Vector2(0, 40.0)
					bl.maxs = 74.0
			if Spells.every(e, "c", 1.9, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.75, 70.0, 0, 5)
		"fla5":  # 禁忌「恋之迷宫」：一圈圈墙只开一个口，下一圈的口在旁边不远；跟着口子转
			if Spells.every(e, "_a", 0.72, dt):
				var k: int = _n(e, "k")
				var g: float = e.tm.get("g", PI / 2.0)
				var gs: float = e.tm.get("gs", 1.0)
				g += gs * randf_range(0.2, 0.34)
				if g > PI / 2.0 + 0.62:
					gs = -1.0
				elif g < PI / 2.0 - 0.62:
					gs = 1.0
				e.tm["g"] = g; e.tm["gs"] = gs
				for i in 46:
					var a := TAU * i / 46.0
					if absf(angle_difference(a, g)) > 0.23:
						Spells.shot(b, P, a, 52.0, 0 if k % 2 else 2, [0, 3, 1, 5][k % 4])
			if Spells.every(e, "b", 2.6, dt):
				Spells.fan(b, P, Spells.aim(b, P), 2, 0.5, 62.0, 1, 0)
		"sat5":  # 想起「波与粒的界线」：旋转越来越快的弹，看着像波，走近了又像一颗颗的粒
			e.tm["wa"] = e.tm.get("wa", 0.0) + e.tm.get("wv", 0.0) * dt
			e.tm["wv"] = wrapf(e.tm.get("wv", 0.0) + 0.55 * dt, -4.4, 4.4)
			if Spells.every(e, "a", 0.1, dt):
				var k: int = _n(e, "k")
				for i in 7:
					Spells.shot(b, P, e.tm.wa + TAU * i / 7.0, 60.0, 2, [3, 4, 1][int(k / 12.0) % 3])
			if Spells.every(e, "b", 2.0, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.8, 54.0, 1, 3)
		"yyk5":  # 樱符「完全墨染的樱花」：树梢从左到右依次开花，花开完，黑白两色的花瓣纷纷落下
			if Spells.every(e, "_a", 0.62, dt):
				var k: int = _n(e, "k")
				var c := Vector2(W * [0.16, 0.5, 0.84, 0.33, 0.67][k % 5], 34.0 + [10.0, 0.0, 10.0, 26.0, 26.0][k % 5] + randf_range(-6.0, 6.0))
				var off := randf() * TAU
				for i in 15:
					var a := off + TAU * i / 15.0
					var bl = b.bullets.add(c + Vector2.from_angle(a) * (6.0 + 9.0 * absf(sin((a - off) * 2.5))), Vector2.from_angle(a) * 30.0, 2, 4 if k % 2 else 3)
					Spells.hold(bl, 0.55)
					if bl != null:
						bl.acc = Vector2(0, 17.0)
						bl.maxs = 58.0
			if Spells.every(e, "b", 1.5, dt):
				for bl in Spells.ring(b, P, 14, 46.0, t, 5, 6):
					bl.w = 0.25
			if Spells.every(e, "c", 2.3, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 64.0, 1, 4)
		"eik5":  # 谎言「狼之舌」：长长的舌头左右甩着伸过来；舌头两边是空的，别被它赶到角落里
			if Spells.every(e, "_a", 2.3, dt):
				var k: int = _n(e, "k")
				var a := Spells.aim(b, P)
				var s := 1.0 if k % 2 else -1.0
				for i in 26:
					var bl = Spells.shot(b, P, a + s * sin(i * 0.36) * 0.36, 74.0, 1 if i % 4 == 0 else 0, 0 if i % 4 else 3)
					Spells.hold(bl, i * 0.045)
			if Spells.every(e, "b", 0.9, dt):
				var k2: int = _n(e, "k2")
				Spells.ring(b, P, 16, 48.0, k2 * 0.21, 6, 4 if k2 % 2 else 1)
			if Spells.every(e, "c", 1.7, dt):
				for s2 in [-1.0, 1.0]:
					Spells.fan(b, P, PI / 2.0 + s2 * 0.95, 3, 0.34, 58.0, 2, 6)
		"san5":  # 奇迹「神秘果」：果子飞出去，啪地裂开，每一颗又是一圈
			if Spells.every(e, "_a", 2.1, dt):
				var k: int = _n(e, "k")
				for bl in Spells.ring(b, P, 10, 62.0, k * 0.45 + 0.2, 1, [0, 2, 3][k % 3]):
					bl.split = 0.85 + randf() * 0.15
					bl.split_n = 12
					bl.split_spread = TAU * 11.0 / 12.0
			if Spells.every(e, "b", 0.9, dt):
				Spells.ring(b, P, 18, 50.0, -t * 0.6, 2, 2)
			if Spells.every(e, "c", 2.0, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.4, 72.0, 4, 1)
		"suw5":  # 土著神「宝永四年的赤蛙」：红蛙一蹦一蹦地跳下来，每落一次地就溅起一圈泥点
			if Spells.every(e, "_a", 1.2, dt):
				var k: int = _n(e, "k")
				var f = b.bullets.add(Vector2(clampf(P.x + randf_range(-50.0, 50.0), 16.0, W - 16.0), P.y), Vector2((1.0 if k % 2 else -1.0) * randf_range(24.0, 46.0), -20.0), 1, 0)
				if f != null:
					f.tag = "frog"
					f.bounce = 9
					f.go_spread = 0.75
					f.acc = Vector2(0, 90.0)
					f.maxs = 90.0
			for f: BulletLayer.Bullet in b.bullets.list.duplicate():
				if f.tag == "frog" and not f.dead and f.age > f.go_spread:
					f.go_spread += 0.95
					f.vel.y = -34.0
					if f.pos.y < H * 0.62 and f.pos.distance_to(pp) > 34.0:
						Spells.ring(b, f.pos, 7, 38.0, randf() * TAU, 0, 3)
			if Spells.every(e, "b", 1.0, dt):
				Spells.ring(b, P, 14, 48.0, t * 0.7, 2, 2)
			if Spells.every(e, "c", 2.2, dt):
				Spells.fan(b, P, Spells.aim(b, P), 4, 0.8, 64.0, 1, 5)
		"kagu5":  # 难题「燕的子安贝」：八道命线把画面切开、慢慢转，命线之间撒下贝壳
			if Spells.every(e, "_a", 4.4, dt):
				var k: int = _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var a0 := Spells.aim(b, P) + PI / 8.0
				for i in 8:
					b.bullets.laser(P, a0 + TAU * i / 8.0, 620.0, 5.0, 1.0, 2.5, [5, 1, 2, 3][i % 4], s * 0.14, e)
			if Spells.every(e, "b", 0.8, dt):
				var k2: int = _n(e, "k2")
				for bl in Spells.ring(b, P, 22, 46.0, k2 * 0.2, 2, 3 if k2 % 2 else 6):
					bl.w = 0.16 if k2 % 2 else -0.16
			if Spells.every(e, "c", 1.6, dt):
				var a := Spells.aim(b, P)
				for i in 5:   # 一枚贝壳
					Spells.shot(b, P, a + (i - 2) * 0.11, 66.0 - absi(i - 2) * 7.0, 0, 3)
		"eir6":  # 苏活「生命游戏」：格子里的生命一代一代地活、死、繁殖；活着的格子每一代落下一颗
			if Spells.every(e, "_a", 1.0, dt):
				var gw := 11
				var gh := 6
				var cur: Array = e.tm.get("cell", [])
				var nx := []
				var alive := 0
				for i in gw * gh:
					var c := 0
					if not cur.is_empty():
						for dy in [-1, 0, 1]:
							for dx in [-1, 0, 1]:
								if dx != 0 or dy != 0:
									c += cur[posmod(i / gw + dy, gh) * gw + posmod(i % gw + dx, gw)]
					nx.append(1 if not cur.is_empty() and (c == 3 or (c == 2 and cur[i] == 1)) else 0)
					alive += nx[i]
				if alive < 9 or _n(e, "gen") % 9 == 0:   # 快灭绝了，或者僵住了：重新撒一把
					alive = 0
					for i in gw * gh:
						nx[i] = 1 if randf() < 0.32 else 0
				e.tm["cell"] = nx
				var col: int = [2, 5, 1, 3][int(t) % 4]
				for i in gw * gh:
					if nx[i] == 1:
						var o := Vector2(10.0 + (i % gw) * 18.0, 24.0 + (i / gw) * 14.0)
						Spells.hold(b.bullets.add(o, Vector2((o.x - W / 2.0) * 0.08, 52.0), 0, col), 0.7)
			if Spells.every(e, "b", 1.5, dt):
				Spells.ring(b, P, 12, 44.0, randf() * TAU, 1, 0)
			if Spells.every(e, "c", 1.9, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.4, 76.0, 2, 1)
		"yuk5":  # 罔两「八云紫的神隐」：她钻进隙间，从另一处出来，出来的一瞬间甩出两层反着转的弹
			if Spells.every(e, "_a", 1.9, dt):
				var k: int = _n(e, "k")
				b.fx.burst(P, Color(0.7, 0.3, 1.0), 18, 34.0)
				var to := Vector2(W * [0.24, 0.74, 0.5, 0.82, 0.3][k % 5], randf_range(44.0, 96.0))
				e.pos = to
				e.target = to
				b.fx.burst(to, Color(0.9, 0.3, 0.6), 18, 34.0)
				var off := randf() * TAU
				for lay in 3:
					for i in 30:
						var a := off + TAU * (i + lay * 0.5) / 30.0
						var bl = b.bullets.add(to + Vector2.from_angle(a) * (10.0 + lay * 7.0), Vector2.from_angle(a) * (60.0 - lay * 9.0), [5, 2, 0][lay], [4, 3, 0][lay])
						Spells.hold(bl, 0.45 + lay * 0.12)
						if bl != null:
							bl.w = 0.3 if lay % 2 else -0.3
			if Spells.every(e, "b", 0.4, dt):
				Spells.fan(b, P, Spells.aim(b, P) + randf_range(-0.5, 0.5), 4, 1.5, 58.0, 0, 1)
		"okn5":  # 秘仪「后户的狂言」：左右两边一扇扇门打开，弹从你身子两侧钻出来；门先亮，再开
			if Spells.every(e, "_a", 1.05, dt):
				var k: int = _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var c := Vector2(6.0 if s > 0 else W - 6.0, H * [0.3, 0.52, 0.4, 0.62, 0.46][k % 5])
				b.fx.burst(c, Color(1.0, 0.7, 0.3), 10, 14.0)
				for i in 4:   # 门框
					Spells.hold(b.bullets.add(c + Vector2(0, (i - 1.5) * 10.0), Vector2(s * 40.0, (i - 1.5) * 5.0), 6, [3, 2, 1, 0][k % 4]), 0.95)
				for i in 7:
					Spells.hold(b.bullets.add(c, Vector2.from_angle((0.0 if s > 0 else PI) + (i - 3) * 0.24) * 46.0, 0, [3, 2, 1, 0][k % 4]), 0.85 + absi(i - 3) * 0.05)
			if Spells.every(e, "b", 0.9, dt):
				var k2: int = _n(e, "k2")
				Spells.ring(b, P, 26, 52.0, k2 * 0.17, 2, 4 if k2 % 2 else 3)
			if Spells.every(e, "c", 2.0, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.9, 62.0, 1, 4)
