class_name SpellsEx
## Extra 关的符卡（v0.44）。写法和 spells2.gd 一样：每张一个躲法主题，弹幕铺到下半屏，留安全区，带一点随机。

const IDS := ["kex1", "kex2", "mok1", "mok2", "mok3", "mok4", "mok5", "mok6", "mok7", "mok8", "kax1", "kax2", "kax3", "kax4", "kax5"]

static func run(e, id: String, dt: float, b) -> void:
	var t: float = e.pt
	var P: Vector2 = e.pos
	var W: float = G.FIELD_W
	var H: float = b.field_h
	var pp: Vector2 = b.player.position
	match id:
		# ---- 满月的慧音
		"kex1":  # 转世「一条归桥」：飞出去的弹停下来，又沿着原路飞回来
			if Spells.every(e, "a", 0.95, dt):
				var k: int = _n(e, "k")
				var off := randf() * TAU
				for bl in Spells.ring(b, P, 22, 66.0, off, 0 if k % 2 else 2, [1, 2, 5][k % 3]):
					bl.w = 0.18 if k % 2 else -0.18
			if Spells.every(e, "_b", 2.3, dt):   # 从屏幕下方两侧升起、往回飞的一队
				var y := H * randf_range(0.42, 0.62)
				for i in 9:
					for s in [-1.0, 1.0]:
						var q := Vector2(W / 2.0 + s * (W / 2.0 - 4.0 - i * 5.0), y + i * 14.0)
						if q.distance_to(pp) < 34.0 or q.y > H - 8.0:
							continue
						var bl = b.bullets.add(Vector2(-9, -9), (P - q).normalized() * 46.0, 6, 6 if i % 2 else 0)
						Spells.hold(bl, 0.9 + i * 0.06)
						Spells2.lay(e, bl, q, i * 0.05)
			Spells2.lay_tick(e, dt)
			if Spells.every(e, "c", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.7, 76.0, 1, 4)
		"kex2":  # 新史「新幻想史 -现代史-」：一行行写好的文字从左右两边错开着合拢，再各自翻页
			if Spells.every(e, "_a", 1.0, dt):
				var k: int = _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var y := 26.0 + fmod(k * 47.0, H * 0.5)
				var hole := randi_range(2, 9)
				for i in 12:
					if absi(i - hole) <= 1:
						continue
					var q := Vector2(8.0 + i * (W - 16.0) / 11.0, y + (5.0 if i % 2 else 0.0))
					if q.distance_to(pp) < 30.0:
						continue
					var bl = b.bullets.add(Vector2(-9, -9), Vector2(s * 14.0, 44.0), 6, [2, 5, 1, 4][k % 4])
					bl.w = s * 0.08
					Spells.hold(bl, 0.75 + i * 0.03)
					Spells2.lay(e, bl, q, 0.02 + (i if s > 0 else 11 - i) * 0.03)
			Spells2.lay_tick(e, dt)
			if Spells.every(e, "b", 0.13, dt):
				for m in 2:
					Spells.shot(b, P, -t * 1.5 + m * PI, 56.0, 0, 6 if m else 2)
			if Spells.every(e, "c", 2.1, dt):
				Spells.ring(b, P, 16, 46.0, randf() * TAU, 1, 1)

		# ---- 藤原妹红
		"mok1":  # 时效「月岩笠的诅咒」：红刀一圈圈放出去，两侧的墙上同时钉满小刀，等一下再横着飞过来
			if Spells.every(e, "a", 0.8, dt):
				var k: int = _n(e, "k")
				for bl in Spells.ring(b, P, 22, 54.0, t * 0.55, 3, 0):
					bl.w = 0.16 if k % 2 else -0.16
			if Spells.every(e, "_b", 2.4, dt):
				var s := 1.0 if randf() < 0.5 else -1.0
				for i in 15:
					var y := 60.0 + i * (H - 74.0) / 14.0
					var x := 5.0 if s * (1.0 if i % 2 else -1.0) > 0.0 else W - 5.0
					var bl = b.bullets.add(Vector2(-9, -9), Vector2((1.0 if x < W / 2.0 else -1.0) * 58.0, randf_range(-5, 9)), 3, 1)
					Spells.hold(bl, 1.15 + i * 0.03)
					Spells2.lay(e, bl, Vector2(x, y), 0.03 + i * 0.03)
			Spells2.lay_tick(e, dt)
			if Spells.every(e, "c", 1.4, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.6, 84.0, 3, 6)
		"mok2":  # 不死「火鸟 -凤翼天翔-」：一只只火鸟张开翅膀扑下来，身后落下一路火星
			if Spells.every(e, "_a", 1.75, dt):
				var a := Spells.aim(b, P) + randf_range(-0.22, 0.22)
				_bird(b, P, a, 92.0, 11, 0)
				b.fx.burst(P, Color(1, 0.5, 0.2), 24, 46.0)
				var dir := Vector2.from_angle(a)
				for i in 15:   # 火星
					var q := P + dir * (18.0 + i * 24.0) + dir.orthogonal() * randf_range(-30, 30)
					if q.y > H - 6.0 or q.x < 2.0 or q.x > W - 2.0:
						continue
					var bl = b.bullets.add(Vector2(-9, -9), Vector2(randf_range(-20, 20), randf_range(16, 30)), 0, 3 if i % 2 else 0)
					Spells.hold(bl, 0.5 + i * 0.26)
					Spells2.lay(e, bl, q, 0.25 + i * 0.26)
			Spells2.lay_tick(e, dt)
			if Spells.every(e, "b", 1.35, dt):
				Spells.ring(b, P, 14, 42.0, randf() * TAU, 2, 0)
		"mok3":  # 灭罪「正直者之死」：两道光从两边夹过来，停在跟前就消失。老实站着反而没事，乱跑才会撞上
			if Spells.every(e, "_a", 3.0, dt):
				var c := Spells.aim(b, P)
				e.tm["dir"] = c
				for s in [-1.0, 1.0]:
					var l = b.bullets.laser(P, c + s * 1.15, 520.0, 8.0, 0.8, 1.5, 6 if s > 0 else 5, -s * 0.44, e)
					l.stop_a = c + s * 0.2
					l.has_stop = true
			if Spells.every(e, "b", 0.13, dt):   # 直直的几条弹道，中间留着路
				var c2: float = e.tm.get("dir", PI / 2.0)
				var k: int = _n(e, "k")
				for s in [-1.0, 1.0]:
					Spells.shot(b, P, c2 + s * (0.17 + 0.05 * sin(t * 2.0)), 96.0, 2, 0)
					if k % 2:
						Spells.shot(b, P, c2 + s * 0.52, 84.0, 0, 3)
					if k % 2 == 0:
						Spells.shot(b, P, c2 + s * randf_range(0.75, 1.5), 60.0, 9, 6 if k % 4 else 0)
			if Spells.every(e, "c", 1.5, dt):
				Spells.shot(b, P, Spells.aim(b, P) + randf_range(-0.05, 0.05), 70.0, 1, 0)
		"mok4":  # 虚人「无」：弹在外面围成一圈，朝里收拢，穿过中心之后又向外散开
			if Spells.every(e, "_a", 1.1, dt):
				var k: int = _n(e, "k")
				var c := Vector2(W / 2.0 + randf_range(-34, 34), H * randf_range(0.26, 0.44))
				var a0 := randf() * TAU
				var rad := 82.0
				for i in 26:
					var u := Vector2.from_angle(a0 + i * TAU / 26.0)
					var q := c + u * rad
					if q.x < 2.0 or q.x > W - 2.0 or q.y < 4.0 or q.distance_to(pp) < 34.0:
						continue
					var bl = b.bullets.add(Vector2(-9, -9), (-u).rotated(0.22 if k % 2 else -0.22) * 50.0, 6 if i % 2 else 0, [0, 4, 1][k % 3])
					Spells.hold(bl, 1.0)
					Spells2.lay(e, bl, q, 0.02 + i * 0.012)
			Spells2.lay_tick(e, dt)
			if Spells.every(e, "b", 0.7, dt):
				Spells.ring(b, P, 14, 56.0, -t * 0.6, 1, 6)
			if Spells.every(e, "c", 0.2, dt):
				Spells.shot(b, P, t * 2.3, 60.0, 2, 3)
		"mok5":  # 不灭「不死鸟之尾」：长长的火尾左右甩动，羽毛不停往下落
			if Spells.every(e, "a", 0.085, dt):
				var a := PI / 2.0 + sin(t * 1.0) * 0.8
				for j in 3:
					var bl = Spells.shot(b, P + Vector2((j - 1) * 9.0, 0), a + (j - 1) * 0.13, 78.0, 1 if j == 1 else 0, 0 if j == 1 else 3)
					bl.w = -cos(t * 1.0) * 0.22
			if Spells.every(e, "b", 0.24, dt):   # 羽毛
				var fb = b.bullets.add(Vector2(randf() * W, -4.0), Vector2(randf_range(-16, 16), randf_range(38, 60)), 2, 6 if randf() < 0.4 else 0)
				fb.w = randf_range(-0.35, 0.35)
			if Spells.every(e, "c", 2.4, dt):
				Spells.ring(b, P, 16, 46.0, randf() * TAU, 0, 5)
		"mok6":  # 蓬莱「凯风快晴 -富士火山-」：大火球落到半空炸开，山顶和山脚都是火
			if Spells.every(e, "_a", 0.9, dt):
				var k: int = _n(e, "k")
				for m in 3:
					var c := Vector2(W * (m + 0.5) / 3.0 + randf_range(-22, 22), H * (0.22 + 0.14 * float((k + m) % 3)) + randf_range(-10, 10))
					if c.distance_to(pp) < 52.0:
						continue
					b.fx.burst(c, Color(1, 0.45, 0.2), 12, 20.0)
					var a0 := randf() * TAU
					for i in 13:
						var bl = b.bullets.add(c, Vector2.from_angle(a0 + i * TAU / 13.0) * (52.0 if i % 2 else 40.0), 0 if i % 2 else 1, 0 if m != 1 else 3)
						Spells.hold(bl, 0.7)
						bl.acc = Vector2(0, 12.0)
						bl.maxs = 66.0
			if Spells.every(e, "b", 1.2, dt):
				Spells.fan(b, P, Spells.aim(b, P), 7, 1.0, 78.0, 2, 6)
		"mok7":  # 「不死鸟附体」：两只火鸟缠着你转，把火撒在你身边。一直慢慢挪，别停也别急
			for s in [0, 1]:
				var q: Vector2 = pp + Vector2.from_angle(t * 0.9 + s * PI) * (74.0 + 10.0 * sin(t * 1.7))
				if Spells.every(e, "_f%d" % s, 0.05, dt):
					b.fx.spark(q, Color(1, 0.55, 0.2))
				if t > 1.2 and Spells.every(e, "o%d" % s, 0.15, dt) and q.x > 0.0 and q.x < W and q.y > 0.0 and q.y < H:
					var bl = b.bullets.add(q, (pp - q).normalized().rotated(randf_range(0.35, 0.8) * (1.0 if s else -1.0)) * 40.0, 0, 0 if s else 3)
					Spells.hold(bl, 0.9)
			if Spells.every(e, "a", 1.25, dt):
				var k: int = _n(e, "k")
				for rb in Spells.ring(b, P, 20, 50.0, randf() * TAU, 2, 0 if k % 2 else 4):
					rb.w = 0.2 if k % 2 else -0.2
			if Spells.every(e, "c", 2.6, dt):
				_bird(b, P, Spells.aim(b, P) + randf_range(-0.15, 0.15), 74.0, 9, 6)
		"mok8":  # 「蓬莱人形」：四角的人形依次点亮，越到最后火越密。撑到最后
			var left: float = e.hp / e.max_hp
			if left > 0.0 and e.time_limit() - e.spell_t < 24.0:   # 时间过半也会加快，不能一直拖着不打
				left = minf(left, 0.45)
			var n := 2 if left > 0.66 else (3 if left > 0.4 else 4)
			var spots := [Vector2(16, 34), Vector2(W - 16, 34), Vector2(16, H * 0.46), Vector2(W - 16, H * 0.46)]
			for k in n:
				var q: Vector2 = spots[k]
				if Spells.every(e, "_s%d" % k, 0.07, dt):
					b.fx.spark(q, Color(1, 0.5, 0.3))
				if q.distance_to(pp) > 40.0 and Spells.every(e, "a%d" % k, 0.165, dt):
					var s := 1.0 if k % 2 else -1.0
					for m in (3 if k < 2 else 2):
						Spells.shot(b, q, s * t * 1.05 + m * TAU / (3.0 if k < 2 else 2.0) + k, 55.0, 0 if k < 2 else 6, [0, 1, 4, 3][k])
			if Spells.every(e, "b", 1.5, dt):
				Spells.ring(b, P, 16 if left > 0.4 else 20, 48.0, randf() * TAU, 1, 0)
			if left <= 0.4 and Spells.every(e, "c", 2.4, dt):
				_bird(b, P, Spells.aim(b, P), 80.0, 9, 0)

		# ---- 认真的辉夜（妹红的 Extra 对手）
		"kax1":  # 神宝「耀眼的龙玉」：五色的光柱慢慢转，光柱之间滚下五色的珠子
			if Spells.every(e, "_a", 3.4, dt):
				var off := randf() * TAU
				var s := 1.0 if randf() < 0.5 else -1.0
				for k in 5:
					b.bullets.laser(P, off + k * TAU / 5.0, 520.0, 7.0, 1.1, 1.9, [0, 1, 2, 7, 4][k], s * 0.2, e)
			if Spells.every(e, "b", 0.5, dt):
				var k: int = _n(e, "k")
				Spells.ring(b, P, 20, 54.0, k * 0.19, 1 if k % 3 == 0 else 0, [0, 1, 2, 7, 4][k % 5])
			if Spells.every(e, "c", 1.6, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.6, 76.0, 4, 6)
		"kax2":  # 神宝「佛体的金刚石」：星星排成钻石的形状，一层层张开
			if Spells.every(e, "a", 0.75, dt):
				var k: int = _n(e, "k")
				var rot := randf() * TAU
				for i in 28:
					var an := TAU * i / 28.0
					var side := fmod(an, PI / 2.0) - PI / 4.0
					var r := cos(PI / 4.0) / cos(side)   # 正方形的边
					var bl = b.bullets.add(P, Vector2.from_angle(rot + an) * 66.0 * r, 4 if i % 7 else 1, 6 if k % 2 else 5)
					bl.w = 0.1 if k % 2 else -0.1
			if Spells.every(e, "_l", 2.8, dt):
				var c := Spells.aim(b, P)
				for s in [-1.5, -0.5, 0.5, 1.5]:
					b.bullets.laser(P, c + s * 0.4, 520.0, 5.0, 1.0, 0.5, 6, 0.0, e)
			if Spells.every(e, "c", 0.1, dt):
				Spells.shot(b, P, t * 1.9, 60.0, 0, 3)
				Spells.shot(b, P, t * 1.9 + PI, 60.0, 0, 3)
		"kax3":  # 神宝「火蜥蜴之盾」：两股火焰贴着边卷下来，中间的路左右摇摆
			if Spells.every(e, "a", 0.11, dt):
				var mid := W / 2.0 + sin(t * 1.0) * 48.0
				for s in [-1.0, 1.0]:
					for j in 2:
						var x: float = mid + s * (27.0 + j * 24.0 + randf_range(0, 14))
						if x > 2.0 and x < W - 2.0:
							var bl = b.bullets.add(Vector2(x, -4.0), Vector2(s * randf_range(0, 6), 76.0 - j * 10.0), 0 if j else 2, 0 if j else 3)
							bl.w = -s * 0.05
			if Spells.every(e, "b", 1.0, dt):
				Spells.ring(b, P, 16, 52.0, randf() * TAU, 1, 0)
			if Spells.every(e, "c", 0.6, dt):
				Spells.shot(b, P, Spells.aim(b, P) + randf_range(-0.15, 0.15), 68.0, 1, 6)
		"kax4":  # 神宝「蓬莱的玉枝 -梦色之乡-」：七色的珠子开成七重花，一重比一重慢
			if Spells.every(e, "a", 1.5, dt):
				var off := randf() * TAU
				var s := 1.0 if _n(e, "k") % 2 else -1.0
				for c in 7:
					for bl in Spells.ring(b, P, 12, 78.0 - c * 6.5, off + c * 0.09 * s, 1 if c == 0 else 0, [0, 3, 6, 2, 5, 1, 4][c]):
						bl.w = s * 0.12
			if Spells.every(e, "b", 0.17, dt):
				for m in 2:
					Spells.shot(b, P, -t * 1.2 + m * PI, 46.0, 2, 6 if m else 3)
			if Spells.every(e, "c", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.75, 76.0, 1, 4)
		"kax5":  # 「永夜归返 -拂晓-」：交错的米弹一层压着一层，天越亮转得越快
			var k2: float = 1.0 - e.hp / e.max_hp
			if Spells.every(e, "a", 0.42 - 0.14 * k2, dt):
				var k: int = _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				for bl in Spells.ring(b, P, 20, 52.0 + 8.0 * k2, s * t * 0.6, 2, [5, 3, 6, 4][k % 4]):
					bl.w = s * 0.3
			if Spells.every(e, "_b", 2.6, dt):
				var y := H * randf_range(0.3, 0.5)
				for i in 11:
					var q := Vector2(6.0 + i * (W - 12.0) / 10.0, y + sin(i * 0.9 + t) * 18.0)
					if q.distance_to(pp) < 36.0:
						continue
					var bl = b.bullets.add(Vector2(-9, -9), Vector2(randf_range(-10, 10), 40.0), 1 if i % 3 == 0 else 4, 6)
					Spells.hold(bl, 1.0)
					Spells2.lay(e, bl, q, 0.03 + i * 0.03)
			Spells2.lay_tick(e, dt)
			if Spells.every(e, "c", 1.4, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.7, 76.0, 5, 0)

## 第几次（从 0 数起）
static func _n(e, key: String) -> int:
	var k: int = e.tm.get(key, 0)
	e.tm[key] = k + 1
	return k

## 一只火鸟：头朝 a 方向飞，两边是往后弯的翅膀
static func _bird(b, pos: Vector2, a: float, spd: float, n: int, col: int) -> void:
	var d := Vector2.from_angle(a)
	var side := d.orthogonal()
	var v := d * spd
	b.bullets.add(pos + d * 12.0, v, 1, col)
	b.bullets.add(pos + d * 3.0, v, 1, 3)
	b.bullets.add(pos - d * 8.0, v, 0, 3)
	for s in [-1.0, 1.0]:
		for i in n / 2 + 1:
			var x := 7.0 + i * 8.0
			var y := 5.0 + 7.0 * sin(i * 0.75) - i * i * 0.55   # 先扬起再往后收
			b.bullets.add(pos + side * s * x + d * y, v, 1 if i == 0 else 0, col if i % 2 else 3)
