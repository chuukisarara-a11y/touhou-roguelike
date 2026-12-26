class_name SpellsElite
## 第三章的清兰、终章的永江衣玖（v0.52）。写法和 spells_ex.gd 一样。

const IDS := ["sei0", "sei1", "sei2", "iku0", "iku1", "iku2"]

static func run(e, id: String, dt: float, b) -> void:
	var t: float = e.pt
	var P: Vector2 = e.pos
	var W: float = G.FIELD_W
	var H: float = b.field_h
	var pp: Vector2 = b.player.position
	match id:
		"sei0":  # 热身：捣团子，咚一下散开一圈，隔一下补一把扇面
			if Spells.every(e, "a", 0.85, dt):
				var k: int = _n(e, "k")
				Spells.ring(b, P, 20, 56.0, k * 0.16, 1 if k % 3 == 2 else 0, [3, 6, 2][k % 3])
			if Spells.every(e, "b", 1.4, dt):
				for s in [-1.0, 1.0]:
					Spells.fan(b, P + Vector2(s * 12.0, 0), Spells.aim(b, P) + s * 0.42, 4, 0.36, 72.0, 2, 1)
		"sei1":  # 弹符「鹰已击中」：半空里开出一排排准星，亮一下之后各自朝不同方向打出一串子弹，留出中间的路
			if Spells.every(e, "_a", 1.55, dt):
				var k: int = _n(e, "k")
				var tilt := (0.42 if k % 2 else -0.42) + randf_range(-0.08, 0.08)
				var hole := randi_range(1, 4)
				for i in 6:
					var at := Vector2(14.0 + i * (W - 28.0) / 5.0, 40.0 + (12.0 if i % 2 else 0.0) + (k % 3) * 16.0)
					b.fx.burst(at, Color(0.55, 0.75, 1.0), 5, 13.0)
					if i == hole:
						continue
					for j in 7:   # 从另一个次元射出来：一颗接一颗
						var bl = b.bullets.add(Vector2(-99, -99), Vector2.from_angle(PI / 2.0 + tilt) * 82.0, 2, 1 if i % 2 else 5)
						Spells.hold(bl, 0.62 + j * 0.09)
						Spells2.lay(e, bl, at, 0.6 + j * 0.09)
			Spells2.lay_tick(e, dt)
			if Spells.every(e, "b", 1.2, dt):
				Spells.ring(b, P, 16, 46.0, t * 0.9, 0, 3)
			if Spells.every(e, "c", 2.1, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 86.0, 1, 0)
		"sei2":  # 铳符「Lunatic Gun」：枪口绕着她转，两圈反着转的子弹画出月亮，隔一会儿朝你补一排快枪
			if Spells.every(e, "a", 0.09, dt):
				var a := t * 2.1
				var m := P + Vector2.from_angle(a) * 26.0
				Spells.shot(b, m, a + 0.9, 60.0, 2, 1)
				Spells.shot(b, P + Vector2.from_angle(-a) * 26.0, -a - 0.9, 52.0, 0, 6)
			if Spells.every(e, "_b", 2.0, dt):   # 快枪：先亮线
				var a2 := Spells.aim(b, P) + randf_range(-0.06, 0.06)
				for j in 6:
					for s in [-1.0, 0.0, 1.0]:
						var bl = b.bullets.add(P, Vector2.from_angle(a2 + s * 0.38) * 128.0, 3, 0)
						Spells.hold(bl, 0.5 + j * 0.07)
			if Spells.every(e, "c", 2.6, dt):   # 月亮：一个缺了口的大弹圈
				var g := randf() * TAU
				for i in 20:
					var a3 := TAU * i / 20.0
					if absf(wrapf(a3 - g, -PI, PI)) > 0.5:
						Spells.shot(b, P, a3, 38.0, 1, 5)
		"iku0":  # 热身：羽衣左右飘，两条弯弯的弹带
			if Spells.every(e, "a", 0.13, dt):
				for s in [-1.0, 1.0]:
					var bl = Spells.shot(b, P + Vector2(s * 14.0, 0), PI / 2.0 + s * (0.5 + sin(t * 1.9) * 0.75), 66.0, 2, 3 if s > 0 else 6)
					bl.w = -s * 0.28
			if Spells.every(e, "b", 1.0, dt):
				Spells.ring(b, P, 18, 50.0, randf() * TAU, 0, 4)
			if Spells.every(e, "c", 2.2, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.9, 74.0, 1, 1)
		"iku1":  # 龙鱼「龙宫使者的游泳弹」：带电的大泡在水里左右游下来，每隔一会儿向两边放电
			if Spells.every(e, "_a", 0.62, dt):
				var k: int = _n(e, "k")
				var f := b.bullets.add(Vector2(fposmod(k * 67.0 + randf_range(-10, 10), W - 24.0) + 12.0, 20.0), Vector2(26.0 if k % 2 else -26.0, 40.0), 1, 4) as BulletLayer.Bullet
				f.bounce = 4
				f.tag = "swim"
			if Spells.every(e, "_z", 1.5, dt):   # 放电：每个泡同时向周围撒一小圈
				for f in b.bullets.list.duplicate():
					if f.tag == "swim" and not f.dead and f.pos.distance_to(pp) > 40.0:
						b.fx.burst(f.pos, Color(0.8, 0.7, 1.0), 4, 12.0)
						for i in 6:
							Spells.shot(b, f.pos, TAU * i / 6.0 + t, 34.0, 0, 5 if i % 2 else 6)
			if Spells.every(e, "b", 0.95, dt):
				Spells.ring(b, P, 14, 52.0, t * 0.7, 2, 3)
		"iku2":  # 棘符「雷云棘鱼」：她蜷成一团放电，一圈圈尖刺伸出去又停一下，再转个角度射完；间或落下一道雷
			if Spells.every(e, "_a", 1.35, dt):
				var k: int = _n(e, "k")
				var off := randf() * TAU
				var turn := 0.35 if k % 2 else -0.35
				for i in 16:
					var a := off + TAU * i / 16.0
					for j in 5:
						var bl = b.bullets.add(P + Vector2.from_angle(a) * (12.0 + j * 9.0), Vector2.from_angle(a + turn) * (50.0 + j * 5.0), 3 if j == 4 else 2, 4 if k % 2 else 5)
						Spells.hold(bl, 0.55)
			if Spells.every(e, "_l", 2.7, dt):   # 雷：两道竖着落下，先亮线；一道在你附近
				b.bullets.laser(Vector2(clampf(pp.x + randf_range(-10, 10), 8.0, W - 8.0), -4.0), PI / 2.0, 700.0, 8.0, 1.1, 0.45, 6)
				b.bullets.laser(Vector2(randf_range(10.0, W - 10.0), -4.0), PI / 2.0, 700.0, 8.0, 1.1, 0.45, 4)
			if Spells.every(e, "b", 0.15, dt):
				Spells.shot(b, P, t * 2.7, 48.0, 0, 6)

static func _n(e, key: String) -> int:
	var k: int = e.tm.get(key, 0)
	e.tm[key] = k + 1
	return k
