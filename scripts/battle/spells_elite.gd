class_name SpellsElite
## 第三章的清兰、终章的永江衣玖（v0.52），以及这两章每位精英的第二张候补符卡（v0.56，xxx3）。写法和 spells_ex.gd 一样。

const IDS := ["sei0", "sei1", "sei2", "iku0", "iku1", "iku2", "iku3", "sei3", "tewi3", "rei3", "kag3", "ran3", "sui3", "koi3"]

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
				for f: BulletLayer.Bullet in b.bullets.list.duplicate():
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
		"sei3":  # 凶弹「高速撞击」：准星在你附近亮两三下，子弹从屏幕顶上笔直砸下来；慢慢落的弹帘逼你小步走
			if Spells.every(e, "_a", 1.6, dt):
				var k: int = _n(e, "k")
				for i in 2 + int(k % 3 == 2):   # 每三下多砸一发
					var x := clampf(pp.x + [0.0, 56.0, -56.0][i if i == 0 or k % 2 else 3 - i] + randf_range(-6, 6), 8.0, W - 8.0)
					b.fx.burst(Vector2(x, 26.0), Color(1.0, 0.5, 0.5), 6, 14.0)
					b.bullets.laser(Vector2(x, 10.0), PI / 2.0, 700.0, 7.0, 0.8 + i * 0.16, 0.12, 0)   # 先亮线，再砸下来
					for j in 5:
						for s in [-1.0, 1.0]:
							var bl = b.bullets.add(Vector2(-99, -99), Vector2(0, 150.0), 3, 0)
							Spells.hold(bl, 0.8 + i * 0.16 + j * 0.05)
							Spells2.lay(e, bl, Vector2(x + s * 4.0, 14.0), 0.35 + i * 0.16)
			Spells2.lay_tick(e, dt)
			if Spells.every(e, "b", 1.1, dt):
				var off := randf_range(0.0, 33.0)
				for i in 6:
					b.bullets.add(Vector2(off + i * 33.0, 6.0), Vector2(0, 44.0), 0, 1 if i % 2 else 5)
			if Spells.every(e, "c", 1.7, dt):
				Spells.ring(b, P, 14, 54.0, randf() * TAU, 2, 3)
		"tewi3":  # 借符「大穴牟迟大人的药」：蒲公英似的蒲穗从两边飘进来，飘到半路散成绒毛；帝在后面撒药丸
			if Spells.every(e, "car", 2.5, dt):   # 顺手丢几根胡萝卜
				Spells.stamp(b, P + Vector2(randf_range(-30.0, 30.0), 8.0), [".2.2.", "..2..", ".777.", ".777.", ".777.", "..7..", "..7.."], Vector2.from_angle(Spells.aim(b, P) + randf_range(-0.6, 0.6)) * 50.0, 6.0, 0.35)
			if Spells.every(e, "_a", 0.8, dt):
				var k: int = _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var f = b.bullets.add(Vector2(6.0 if s > 0 else W - 6.0, randf_range(50.0, H * 0.42)), Vector2(s * randf_range(44.0, 78.0), 16.0), 1, 6)
				if f != null:
					f.drag = 0.55
					f.tag = "gama"
					f.spd = randf_range(1.3, 1.9)
			for f: BulletLayer.Bullet in b.bullets.list.duplicate():
				if f.tag == "gama" and not f.dead and f.age > f.spd:
					f.dead = true
					var off := randf() * TAU
					for i in 12:   # 绒毛：先炸开一点，再飘着往下落
						var bl = Spells.shot(b, f.pos, off + TAU * i / 12.0, 34.0, 0, 6 if i % 2 else 3)
						bl.acc = Vector2(0, 11.0)
						bl.maxs = 52.0
			if Spells.every(e, "b", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.95, 74.0, 2, 2)
			if Spells.every(e, "c", 1.1, dt):
				Spells.ring(b, P, 14, 50.0, t * 0.8, 0, 2)
		"rei3":  # 幻爆「近眼花火」：烟火一颗颗升到半空开花，看着糊成一团，其实每一圈都在不同的时候散开
			if Spells.every(e, "_a", 0.95, dt):
				var k: int = _n(e, "k")
				var at := Vector2(fposmod(k * 73.0 + 30.0, W - 50.0) + 25.0 + randf_range(-8, 8), randf_range(42.0, H * 0.3))
				b.fx.burst(at, Color(1.0, 0.5, 0.6), 10, 18.0)
				var off := randf() * TAU
				for c in 3:   # 三层：里层先动，外层后动
					for i in 12:
						var a := off + TAU * (i + c * 0.33) / 12.0
						var bl = b.bullets.add(at + Vector2.from_angle(a) * (5.0 + c * 5.0), Vector2.from_angle(a) * (64.0 - c * 13.0), [4, 0, 2][c], [0, 3, 6][(c + k) % 3])
						Spells.hold(bl, 0.5 + c * 0.22)
			if Spells.every(e, "b", 1.6, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 84.0, 1, 0)
			if Spells.every(e, "c", 0.2, dt):
				Spells.shot(b, P, PI / 2.0 + sin(t * 1.4) * 1.3, 58.0, 2, 4)
		"kag3":  # 咆哮「满月的远吠」：一声声远吠，圆圆的声浪往外推，每一圈缺一块；缺口每次只挪一点，跟着挪
			if Spells.every(e, "wolf", 2.8, dt):   # 一张狼脸
				Spells.stamp(b, P + Vector2(randf_range(-30.0, 30.0), 10.0), ["6.....6", "66...66", "6666666", "6066606", ".66666.", "..606..", "...6..."], Vector2.from_angle(Spells.aim(b, P) + randf_range(-0.55, 0.55)) * 48.0, 6.0, 0.4)
			var gx: float = e.tm.get("gap", PI / 2.0)
			if Spells.every(e, "_a", 0.62, dt):
				var k: int = _n(e, "k")
				if k % 8 < 6:   # 吼六声，喘两口气
					gx = clampf(gx + randf_range(-0.34, 0.34), PI / 2.0 - 0.62, PI / 2.0 + 0.62)
					e.tm["gap"] = gx
					for i in 40:
						var a := TAU * i / 40.0
						if absf(wrapf(a - gx, -PI, PI)) > 0.24:
							Spells.shot(b, P, a, 62.0, 1 if i % 4 == 0 else 0, 5 if k % 2 else 6)
				else:   # 换气的时候甩两爪
					for s in [-1.0, 1.0]:
						for bl in Spells.fan(b, P + Vector2(s * 16.0, 0), Spells.aim(b, P) + s * 0.3, 5, 0.4, 82.0, 3, 0):
							bl.w = -s * 0.22
			if Spells.every(e, "_m", 2.6, dt):   # 月亮掉下来的碎光
				for i in 11:
					b.bullets.add(Vector2(randf_range(8.0, W - 8.0), randf_range(4.0, 20.0)), Vector2(0, randf_range(30.0, 46.0)), 4, 1)
		"ran3":  # 式神「仙狐思念」：大弹飞出去停住，一颗接一颗在原地炸成一圈小弹；前后两批往相反方向转
			if Spells.every(e, "_a", 1.3, dt):
				var k: int = _n(e, "k")
				var off := randf() * TAU
				var s := 1.0 if k % 2 else -1.0
				for i in 11:
					var f = Spells.shot(b, P, off + TAU * i / 11.0, 108.0, 1, [0, 4, 1][k % 3])
					if f != null:
						f.drag = 1.5
						f.tag = "senko"
						f.spd = 0.95 + i * 0.09   # 什么时候炸
						f.go_spread = s
			for f: BulletLayer.Bullet in b.bullets.list.duplicate():
				if f.tag == "senko" and not f.dead and f.age > f.spd:
					f.dead = true
					b.fx.burst(f.pos, Color(1.0, 0.85, 0.5), 4, 10.0)
					if f.pos.distance_to(pp) < 34.0:   # 贴着脸的那颗不炸
						continue
					var a0 := randf() * TAU
					for i in 12:
						var bl = Spells.shot(b, f.pos, a0 + TAU * i / 12.0, 46.0, 2, f.col)
						bl.w = f.go_spread * 0.3
			if Spells.every(e, "b", 1.3, dt):
				Spells.fan(b, P, Spells.aim(b, P), 4, 0.7, 72.0, 6, 5)
		"sui3":  # 鬼火「超高密度磷祸术」：一拳砸下去，火球喷上天再落下来，落到半路裂开；一圈圈热浪慢慢推过来
			if Spells.every(e, "_a", 1.25, dt):
				var k: int = _n(e, "k")
				b.fx.burst(P, Color(1.0, 0.6, 0.3), 14, 26.0)
				for i in 7:
					var f = b.bullets.add(P, Vector2((i - 3) * 21.0 + randf_range(-7, 7), randf_range(-52.0, -30.0)), 1, 0 if (i + k) % 2 else 3)
					if f != null:
						f.acc = Vector2(0, 62.0)
						f.maxs = 84.0
						f.split = 1.75 + (i % 3) * 0.2
						f.split_n = 5
						f.split_spread = 2.2
			if Spells.every(e, "b", 1.15, dt):
				Spells.ring(b, P, 22, 42.0, randf() * TAU, 0, 0)
			if Spells.every(e, "c", 2.3, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 1.0, 66.0, 4, 6)
		"koi3":  # 深层「无意识的基因」：两条双螺旋从上面拧着转下来，横档时有时无；两股交叉的地方是断开的，从那里换格子
			if Spells.every(e, "_a", 0.13, dt):
				var k: int = _n(e, "k")
				for h in 2:
					var cx := W * (0.27 if h == 0 else 0.73) + sin(t * 0.43 + h * 2.0) * 10.0
					var ph := t * 2.0 * (1.0 if h == 0 else -1.0)
					var amp := 34.0
					for s in ([-1.0, 1.0] if absf(sin(ph)) > 0.42 else []):   # 两股交叉的地方断开，可以换到下一格
						b.bullets.add(Vector2(cx + sin(ph) * amp * s, 4.0), Vector2(0, 54.0), 0, [3, 5][h] if s > 0 else [0, 1][h])
					if k % 14 == 0 and absf(sin(ph)) > 0.5:   # 横档：只有一半，另一半是路
						var side := 1.0 if randf() < 0.5 else -1.0
						for j in 3:
							b.bullets.add(Vector2(cx + sin(ph) * amp * side * (0.25 + j * 0.25), 4.0), Vector2(0, 54.0), 2, 6)
			if Spells.every(e, "b", 3.4, dt):
				Spells2._heart(b, P, 0.0, 14, 6.0, 46.0, 0, 3, 0.4)
			if Spells.every(e, "c", 3.2, dt):
				Spells.fan(b, P, Spells.aim(b, P), 2, 0.5, 70.0, 5, 4)
		"iku3":  # 电符「雷鼓弹」：四面雷鼓浮在身边，咚、咚、咚地轮着敲，每敲一下荡开一圈；最后一起敲，落雷
			var beat: float = 0.3
			if Spells.every(e, "_a", beat, dt):
				var k: int = _n(e, "k") % 9
				if k < 6:
					var d := P + Vector2.from_angle(TAU * (k * 3 % 4) / 4.0 + t * 0.5) * Vector2(46.0, 24.0)
					b.fx.burst(d, Color(0.8, 0.75, 1.0), 7, 15.0)
					var a0 := randf() * TAU
					for i in 20:
						Spells.shot(b, d, a0 + TAU * i / 20.0, 62.0, 1 if i % 4 == 0 else 0, 4 if k % 2 else 5)
				elif k == 6:
					for x in [clampf(pp.x, 10.0, W - 10.0), fposmod(pp.x + 66.0, W), fposmod(pp.x + 133.0, W)]:
						b.bullets.laser(Vector2(x, -4.0), PI / 2.0, 700.0, 9.0, 0.95, 0.4, 6)
			if Spells.every(e, "b", 1.1, dt):
				for bl in Spells.fan(b, P, Spells.aim(b, P), 7, 1.2, 68.0, 2, 3):
					bl.w = randf_range(-0.12, 0.12)

static func _n(e, key: String) -> int:
	var k: int = e.tm.get(key, 0)
	e.tm[key] = k + 1
	return k
