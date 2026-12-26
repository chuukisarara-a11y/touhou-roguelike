class_name SpellsYori
## 第三章的第五位精英：依神女苑＆依神紫苑（v0.77）。妹妹撒钱，姐姐撒穷。符卡名出自《东方凭依华》。

const IDS := ["yrg0", "yrg1", "yrg2", "yrg3"]

## 一只展翅的鸽子（头朝 +x）
const PIGEON := [Vector2(10, 0), Vector2(5, 0), Vector2(-1, 0), Vector2(1, -7), Vector2(-3, -13), Vector2(1, 7), Vector2(-3, 13), Vector2(-7, 0)]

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
	var joon := P + Vector2(16.0, 0)
	var shion := P + Vector2(-16.0, 0)
	SpellsMid._tick_later(e, dt)
	match id:
		"yrg0":  # 热身：女苑一把一把撒硬币，紫苑身上慢慢漏出霉运
			if Spells.every(e, "a", 1.15, dt):
				Spells.fan(b, joon, Spells.aim(b, joon), 5, 0.9, 78.0, 1, 7)
				Spells.fan(b, joon, Spells.aim(b, joon), 6, 1.1, 62.0, 0, 7)
			if Spells.every(e, "b", 0.34, dt):
				var k := _n(e, "k")
				for i in 3:
					var bl = Spells.shot(b, shion, k * 0.37 + TAU * i / 3.0, 40.0, 6, 1)
					bl.w = 0.16
		"yrg1":  # 财祸「Pluck Pigeon」：鸽群从两边飞过去，一路掉羽毛；女苑在后面撒硬币
			if Spells.every(e, "_a", 1.5, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				for i in 4:   # 一只跟着一只，从同一边进来
					var at := Vector2(W / 2.0 - s * (W / 2.0 + 4.0), H * (0.18 + 0.1 * i) + randf_range(-8, 8) + (H * 0.12 if k % 4 > 1 else 0.0))
					var v := Vector2(s * 58.0, 12.0 - i * 5.0)
					e.tm.get_or_add("later", []).append([0.01 + i * 0.32, func():
						var bird := SpellsTemple._shape(b, at, PIGEON, v.angle(), v, 0.0, 2, 6)
						for q in bird:
							q.face = v.angle()
						bird[0].col = 7])
			if Spells.every(e, "f", 0.52, dt):   # 羽毛：从还在场上的鸽子身上掉下来，飘着落
				var birds: Array = b.bullets.list.filter(func(x): return not x.dead and x.shape == 2 and x.col == 7 and x.pos.x > 8.0 and x.pos.x < W - 8.0)
				for q in birds.slice(0, 8):
					var bl = b.bullets.add(q.pos, Vector2(randf_range(-34, 34), 30.0), 3, 6)
					bl.acc = Vector2(0, 14.0)
					bl.maxs = 70.0
			if Spells.every(e, "c", 1.9, dt):
				Spells.ring(b, joon, 20, 52.0, randf() * TAU, 1, 7)
		"yrg2":  # 不幸「欢迎来到极端贫困的世界」：催款单围成一圈收过来，留着一个缺口；天上还在下单子
			if Spells.every(e, "_a", 2.5, dt):
				var k := _n(e, "k")
				var gap := randf() * TAU
				var c := Vector2(clampf(pp.x, 46.0, W - 46.0), clampf(pp.y, H * 0.4, H - 50.0))
				for i in 30:
					var a := gap + TAU * i / 30.0
					if i < 4 or i > 26:   # 缺口
						continue
					var bl = b.bullets.add(c + Vector2.from_angle(a) * 78.0, Vector2.from_angle(a + PI) * 40.0, 6, [1, 4][k % 2])
					Spells.hold(bl, 0.8)
				Spells.ring(b, shion, 16, 44.0, k * 0.4, 1, 1)
			if Spells.every(e, "b", 0.42, dt):
				var k2 := _n(e, "k2")
				for i in 2:
					var bl = b.bullets.add(Vector2(fposmod(k2 * 37.0 + i * 95.0, W), -4.0), Vector2(sin(k2 * 0.5) * 12.0, 44.0), 6, 6)
					bl.w = sin(k2 * 1.3) * 0.12
			if Spells.every(e, "c", 1.6, dt):
				Spells.fan(b, joon, Spells.aim(b, joon), 3, 0.5, 74.0, 1, 7)
		"yrg3":  # 「Queen of Bubble」：泡泡飘下来，过一会儿「啵」地破掉
			if Spells.every(e, "_a", 0.95, dt):
				var k := _n(e, "k")
				var r := [15.0, 21.0, 12.0][k % 3] as float
				var n := int(r * 0.85)
				var at := Vector2(clampf(joon.x + sin(k * 2.1) * 62.0, r + 4.0, W - r - 4.0), P.y + 6.0)
				var pts := []
				for i in n:
					pts.append(Vector2.from_angle(TAU * i / n) * r)
				var v := Vector2(cos(k * 1.7) * 16.0, 46.0)
				var bub := SpellsTemple._shape(b, at, pts, 0.0, v, 0.0, 0, [3, 5, 4][k % 3])
				var tip := SpellsTemple._shape(b, at, [Vector2(-r * 0.45, -r * 0.45)], 0.0, v, 0.0, 2, 6)   # 高光
				tip[0].face = -PI / 4.0
				for i in bub.size():
					bub[i].split = 2.5 + (k % 3) * 0.5
					bub[i].split_n = 2
					bub[i].split_spread = 2.2
			if Spells.every(e, "b", 0.5, dt):
				var k2 := _n(e, "k2")
				for i in 4:
					var bl = Spells.shot(b, shion, k2 * 0.5 + TAU * i / 4.0, 46.0, 0, 1)
					bl.w = -0.14
			if Spells.every(e, "c", 2.2, dt):
				Spells.ring(b, joon, 18, 56.0, randf() * TAU, 1, 7)
