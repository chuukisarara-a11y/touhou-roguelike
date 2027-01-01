class_name SpellsSange
## 光之三妖精：桑尼（左，日光）、露娜（右，月光）、斯塔（中，星光）。v0.80，每条路线的第一章都会遇到。
## 第一章的精英，弹要好看，但空当留得大。

const IDS := ["sge0", "sge1", "sge2", "sge3", "sge4"]
const RAINBOW := [0, 7, 3, 2, 5, 1, 4]

static func _n(e, key: String) -> int:
	var k: int = e.tm.get(key, 0)
	e.tm[key] = k + 1
	return k

static func run(e, id: String, dt: float, b) -> void:
	var t: float = e.pt
	var P: Vector2 = e.pos
	var W: float = G.FIELD_W
	var H: float = b.field_h
	var sunny := P + Vector2(-22.0, 2.0)
	var luna := P + Vector2(22.0, 2.0)
	SpellsMid._tick_later(e, dt)
	match id:
		"sge0":  # 热身：三个人排着队，一人放一下
			if Spells.every(e, "flw", 2.5, dt):   # 一圈星星花，里外两层
				var fo := randf() * TAU
				Spells.flower(b, P, 6, 36, 50.0, fo, 4, 3)
				Spells.flower(b, P, 6, 18, 34.0, fo + PI / 6.0, 0, 5)
			if Spells.every(e, "a", 0.4, dt):
				match _n(e, "k") % 3:
					0: Spells.fan(b, sunny, Spells.aim(b, sunny), 7, 1.2, 66.0, 2, 0)
					1: Spells.ring(b, P, 20, 50.0, randf() * TAU, 4, 5)
					2: Spells.ring(b, luna, 24, 42.0, randf() * TAU, 0, 7)
		"sge1":  # 虹光「Prism Flash」：七色的光斜着射出去，碰到两边的墙再折回来，织成格子
			if Spells.every(e, "_a", 1.25, dt):
				var k := _n(e, "k")
				var tilt := randf_range(-0.12, 0.12)
				for i in 7:
					for s in 2:
						var a := PI / 2.0 + ((0.3 if k % 2 else 0.62) + tilt) * (1.0 if s else -1.0)
						e.tm.get_or_add("later", []).append([0.01 + i * 0.13, func():
							for m in 3:
								var bl = Spells.shot(b, sunny.lerp(luna, float(s)) + Vector2.from_angle(a) * m * 7.0, a, 72.0, 2, RAINBOW[(i + k) % 7])
								bl.bounce = 2])
			if Spells.every(e, "b", 1.0, dt):
				Spells.ring(b, P, 22, 48.0, randf() * TAU, 0, 0)
		"sge2":  # 月光「Silent Flower」：没有声音的花。一朵一朵在空中开出来，停一下，再散成花瓣
			if Spells.every(e, "_a", 0.95, dt):
				var k := _n(e, "k")
				var c := Vector2(W * [0.25, 0.72, 0.5, 0.82, 0.18][k % 5] + randf_range(-8, 8), H * [0.24, 0.3, 0.2, 0.18, 0.32][k % 5])
				var off := randf() * TAU
				var col: int = [7, 6, 5][k % 3]
				for i in 35:   # 五片花瓣
					var a := TAU * i / 35.0
					var r := 9.0 + 15.0 * absf(cos(a * 2.5))
					var bl = b.bullets.add(c + Vector2.from_angle(a + off) * r, Vector2.from_angle(a + off) * (22.0 + r * 1.1), 2, col)
					Spells.hold(bl, 0.9)
				var mid = b.bullets.add(c, Vector2(0, 40.0), 1, 7 if col != 7 else 0)
				Spells.hold(mid, 0.9)
			if Spells.every(e, "b", 1.5, dt):
				Spells.fan(b, luna, Spells.aim(b, luna), 5, 0.8, 70.0, 0, 6)
		"sge3":  # 星光「Star Laser」：星星一颗颗挂上去，过一会儿垂下光来；光与光之间就是路
			if Spells.every(e, "_a", 2.3, dt):
				var k := _n(e, "k")
				var shift := (k % 2) * 24.0 + randf_range(-5, 5)
				for i in 4:
					var x := 14.0 + shift + i * 48.0
					if x > W - 6.0:
						continue
					var star = b.bullets.add(Vector2(x, H * 0.13), Vector2(0, 46.0), 4, 5)
					Spells.hold(star, 2.4)
					b.bullets.laser(Vector2(x, H * 0.13), PI / 2.0, 520.0, 6.0, 1.3, 0.9, [5, 1, 4, 7][i], 0.0)
			if Spells.every(e, "b", 0.5, dt):
				var k2 := _n(e, "k2")
				for i in 9:
					Spells.shot(b, P, k2 * 0.41 + TAU * i / 9.0, 50.0, 4, [5, 7, 6][k2 % 3])
			if Spells.every(e, "d", 0.3, dt):   # 天上慢慢落下来的小星星
				b.bullets.add(Vector2(randf_range(4, W - 4), -4.0), Vector2(randf_range(-7, 7), randf_range(30, 42)), 4, [6, 7, 1][randi() % 3])
			if Spells.every(e, "c", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.7, 74.0, 2, 1)
		"sge4":  # 协力技「Fairy Overdrive」：三个人手拉手转圈，日、月、星三色的光拧成一股
			var c := Vector2(W / 2.0, H * 0.2)
			if Spells.every(e, "a", 0.13, dt):
				var k := _n(e, "k")
				for i in 3:
					var a := t * 1.25 + TAU * i / 3.0
					var from := c + Vector2.from_angle(a) * 20.0
					var bl = Spells.shot(b, from, a + 0.7, 56.0, [2, 0, 4][i], [0, 7, 5][i])
					bl.w = -0.18
					if k % 2:
						Spells.shot(b, from, -a * 0.8 + 0.7, 48.0, [2, 0, 4][i], [0, 7, 5][i])
			if Spells.every(e, "b", 1.6, dt):
				Spells.ring(b, c, 26, 46.0, randf() * TAU, 0, 6)
