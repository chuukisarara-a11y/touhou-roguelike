class_name Spells2
## 章末 Boss 的候补符卡（v0.27）：BOSSES 里 "alt": n 的符卡，每局有一半机会换掉第 n 张。
## 写法和 spells.gd 一样：每张一个躲法主题，弹幕铺到下半屏，留安全区，带一点随机。

static func run(e, id: String, dt: float, b) -> void:
	var t: float = e.pt
	var P: Vector2 = e.pos
	var W: float = G.FIELD_W
	match id:
		"cirno4":  # 雹符「冰雹暴风」：弯着飞的冰粒卷成暴风，大冰雹撞到两边会弹回来
			if Spells.every(e, "a", 0.13, dt):
				for k in 4:
					var bl = Spells.shot(b, P, t * 1.3 + k * TAU / 4.0, 62.0, 2, 5 if k % 2 else 1)
					bl.w = 0.42
			if Spells.every(e, "b", 0.62, dt):
				var hs := -1.0 if randf() < 0.5 else 1.0
				var hl = b.bullets.add(Vector2(randf_range(30, W - 30), -4), Vector2(hs * randf_range(26, 48), randf_range(40, 56)), 1, 6)
				hl.bounce = 3
			if Spells.every(e, "c", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.8, 76.0, 4, 5)
			if Spells.every(e, "flake", 1.9, dt):   # 六角的大雪花
				var fv := Vector2.from_angle(Spells.aim(b, P) + randf_range(-0.9, 0.9)) * 48.0
				var fo := randf() * TAU
				b.bullets.add(P, fv, 0, 6)
				for i in 6:
					var fu := Vector2.from_angle(fo + TAU * i / 6.0)
					for q in [fu * 8.0, fu * 16.0, fu * 25.0, fu * 17.0 + fu.rotated(1.05) * 8.0, fu * 17.0 + fu.rotated(-1.05) * 8.0]:
						b.bullets.add(P + q, fv, 0, 5)
			if Spells.every(e, "z1", 1.1, dt):   # 跟着风转的冰晶
				Spells.ring(b, P, 18, 42.0, -t * 0.7, 10, 5)
		"alice4":  # 苍符「博爱的法兰西人偶」：人偶弹散开后一分为三，再一分为三，像三色旗一样铺开
			if Spells.every(e, "a", 1.5, dt):
				var fo := randf() * TAU
				var fk: int = e.tm.get("fk", 0)
				e.tm["fk"] = fk + 1
				for bl in Spells.ring(b, P, 11, 50.0, fo, 7, [1, 6, 0][fk % 3]):
					bl.split = 0.95
					bl.split_n = 3
					bl.split_spread = 0.95
					bl.split_depth = 1
			if Spells.every(e, "b", 0.3, dt):
				for k in 2:
					Spells.shot(b, P, -t * 1.1 + k * PI, 52.0, 6, 1 if k else 0)
			if Spells.every(e, "c", 2.3, dt):
				Spells.jitter(Spells.fan(b, P, Spells.aim(b, P), 5, 0.7, 74.0, 2, 6))
			if Spells.every(e, "z1", 1.4, dt):   # 跟着跳舞的人偶
				Spells.ring(b, P, 16, 40.0, t * 0.5, 7, 3)
		"patb4":  # 火水木金土符「贤者之石」：五颗贤者之石绕着帕秋莉转，各放各的颜色
			var rad := 34.0 + 10.0 * sin(t * 0.8)
			for k in 5:
				var sp: Vector2 = P + Vector2.from_angle(t * 0.7 + k * TAU / 5.0) * rad
				if Spells.every(e, "sp%d" % k, 0.07, dt):
					b.fx.spark(sp, BulletLayer.COLORS[[0, 1, 2, 6, 7][k]])
				var iv: float = [0.34, 0.95, 0.36, 1.15, 1.25][k]
				if Spells.every(e, "st%d" % k, iv, dt):
					match k:
						0: Spells.jitter([Spells.shot(b, sp, Spells.aim(b, sp) + randf_range(-0.7, 0.7), 78.0, 2, 0)])
						1:
							for bl in Spells.ring(b, sp, 13, 34.0, randf() * TAU, 1, 1):
								bl.maxs = 60.0
								bl.acc = bl.vel * 0.5
						2:
							for s in [-1.0, 1.0]:
								var lf = Spells.shot(b, sp, PI / 2.0 + s * (0.3 + randf() * 1.1), 60.0, 2, 2)
								lf.w = -s * 0.35
						3: Spells.ring(b, sp, 16, 66.0, t, 3, 6)
						4: Spells.ring(b, sp, 18, 42.0, -t, 4, 7)
		"fla4":  # 禁弹「星弧破碎」：七色的弧一条条亮起来，停一下就碎成流星往下坠
			if Spells.every(e, "a", 1.75, dt):
				var tilt := randf_range(-0.35, 0.35)
				b.fx.burst(P, Color(1, 0.7, 0.9), 16, 40.0)
				for layer in 5:
					var rr := 22.0 + layer * 9.0
					for i in 8:
						var an := PI / 2.0 + tilt + (i - 3.5) * 0.4
						var v := Vector2.from_angle(an) * randf_range(8.0, 22.0) + Vector2(randf_range(-26, 26), randf_range(16, 34))
						var bl = b.bullets.add(P + Vector2.from_angle(an) * rr, v, 0 if layer % 2 else 4, [0, 3, 4, 1, 5, 2][layer])
						Spells.hold(bl, 0.45 + layer * 0.07)
						bl.acc = Vector2(0, 20.0)
						bl.maxs = 88.0
			if Spells.every(e, "b", 1.7, dt):
				Spells.ring(b, P, 18, 46.0, t * 0.9, 4, 0)
			if Spells.every(e, "z1", 1.3, dt):   # 碎掉的星星
				Spells.ring(b, P, 16, 36.0, -t * 0.6, 4, [1, 7, 3, 5][int(t) % 4])
		"kei4":  # 产灵「最初的金字塔」：三角形的光阵一座座张开，三个顶点再各放一圈
			if Spells.every(e, "a", 1.45, dt):
				var rot := randf() * TAU
				var tp := []
				for k in 3:
					tp.append(Vector2.from_angle(rot + k * TAU / 3.0) * 26.0)
				var kc: int = e.tm.get("kc", 0)
				e.tm["kc"] = kc + 1
				for size in [1.0, 0.62]:
					for k in 3:
						for i in 10:
							var off: Vector2 = tp[k].lerp(tp[(k + 1) % 3], i / 10.0) * size
							Spells.hold(b.bullets.add(P + off, off * 2.6, 2 if size == 1.0 else 0, [0, 1, 7][kc % 3] if size == 1.0 else 6), 0.4)
				for k in 3:
					for bl in Spells.ring(b, P + tp[k], 9, 48.0, rot, 1, [0, 1, 7][kc % 3]):
						Spells.hold(bl, 0.75)
			if Spells.every(e, "b", 0.24, dt):
				Spells.jitter([Spells.shot(b, P, Spells.aim(b, P) + randf_range(-0.6, 0.6), 66.0, 6, 3)])
		"yyk4":  # 死符「醉人之生、死之梦幻」：红蓝两群蝴蝶各自绕着大圈飞舞，灵魂从下方慢慢升起
			if Spells.every(e, "a", 0.5, dt):
				var yk: int = e.tm.get("yk", 0)
				e.tm["yk"] = yk + 1
				var ys := 1.0 if yk % 2 else -1.0
				for bl in Spells.ring(b, P, 15, 58.0, t * 0.6 * ys, 5, 3 if ys > 0 else 1):
					bl.w = ys * 0.3
			if Spells.every(e, "b", 0.85, dt):
				var sx := randf_range(8, W - 8)
				if absf(sx - b.player.position.x) > 26.0:   # 不从脚底下冒出来
					var so = b.bullets.add(Vector2(sx, b.field_h + 8.0), Vector2(randf_range(-6, 6), -30.0), 1, 6)
					so.w = randf_range(-0.12, 0.12)
			if Spells.every(e, "c", 2.4, dt):
				Spells.fan(b, P, Spells.aim(b, P), 7, 1.1, 70.0, 2, 4)
			if Spells.every(e, "z1", 1.1, dt):   # 落下来的樱花
				Spells.ring(b, P, 16, 38.0, -t * 0.5, 8, 3)
		"rem1":  # 天罚「大卫之星」：两个三角的光线叠成六芒星，六个角上各开出一圈蓝弹，圈与圈之间就是路
			if Spells.every(e, "star", 3.0, dt):
				var so := randf() * TAU / 6.0
				var c1 := Vector2(clampf(P.x + randf_range(-24, 24), 70.0, W - 70.0), P.y + 62.0)
				for tri in 2:
					for k in 3:
						var a0 := so + tri * PI / 3.0 + k * TAU / 3.0
						var p1 := c1 + Vector2.from_angle(a0) * 74.0
						var p2 := c1 + Vector2.from_angle(a0 + TAU / 3.0) * 74.0
						b.bullets.laser(p1, (p2 - p1).angle(), p1.distance_to(p2), 5.0, 0.9, 1.1, 0 if tri else 3)
						for bl in Spells.ring(b, p1, 12, 40.0, randf() * TAU, 4 if tri else 0, 1):
							Spells.hold(bl, 1.0 + tri * 0.25)
				b.fx.burst(c1, Color(1, 0.4, 0.5), 20, 74.0)
			if Spells.every(e, "a", 0.42, dt):
				Spells.ring(b, P, 11, 54.0, t * 0.9, 2, 5)
			if Spells.every(e, "b", 1.8, dt):
				Spells.jitter(Spells.fan(b, P, Spells.aim(b, P), 5, 0.9, 66.0, 1, 0))
		"rem2":  # 红符「绯红射击」：大中小三种红弹一股脑喷过来，先慢后快；喷的方向轮流偏左偏右
			if Spells.every(e, "a", 1.25, dt):
				var rk: int = e.tm.get("k", 0)
				e.tm["k"] = rk + 1
				var base := Spells.aim(b, P) + (0.34 if rk % 2 else -0.34) + randf_range(-0.1, 0.1)
				b.fx.burst(P, Color(1, 0.25, 0.35), 18, 34.0)
				for way in 5:
					var wa := base + (way - 2) * 0.62
					Spells.shot(b, P, wa, 92.0, 1, 0)
					for k in 3:
						Spells.jitter([Spells.shot(b, P, wa + randf_range(-0.1, 0.1), 80.0 - k * 7.0, 4, 3)], 0.05)
					for k in 5:
						Spells.jitter([Spells.shot(b, P, wa + randf_range(-0.17, 0.17), 72.0 - k * 7.0, 0, 0 if k % 2 else 6)], 0.08)
			if Spells.every(e, "b", 0.75, dt):
				Spells.ring(b, P, 16, 42.0, -t * 0.8, 2, 4)
		"rem3":  # 「红色的幻想乡」：大红弹慢慢飞过，沿路洒下一排排停住的小弹；过一会儿小弹一起漂起来
			if Spells.every(e, "a", 1.9, dt):
				var sk: int = e.tm.get("sk", 0)
				e.tm["sk"] = sk + 1
				var so2 := randf() * TAU
				for k in 11:
					var an := so2 + k * TAU / 11.0
					Spells.shot(b, P, an, 88.0, 1, 0)
					for i in 9:
						var q := P + Vector2.from_angle(an) * (26.0 + i * 25.0)
						if q.x < 0.0 or q.x > W or q.y > b.field_h or q.y < 0.0:
							continue
						var sb = b.bullets.add(P + Vector2.from_angle(an) * 6.0, Vector2.from_angle(an + (PI / 2.0 if (i + sk) % 2 else -PI / 2.0) + randf_range(-0.5, 0.5)) * 27.0, 0, 0 if i % 3 else 3)
						Spells.hold(sb, 1.0 + i * 0.28)
						Spells2.lay(e, sb, q, 0.12 + i * 0.28)
			Spells2.lay_tick(e, dt)
			if Spells.every(e, "b", 1.55, dt):
				Spells.jitter(Spells.fan(b, P, Spells.aim(b, P), 3, 0.42, 74.0, 1, 0))
			if Spells.every(e, "c", 0.24, dt):
				Spells.shot(b, P, t * 1.7, 58.0, 2, 4)
				Spells.shot(b, P, t * 1.7 + PI, 58.0, 2, 4)
		"rem4":  # 神枪「冈格尼尔之枪」：先亮出瞄准线，一杆红枪沿着线掷过来，枪过之处红弹向两边绽开
			if Spells.every(e, "s", 1.7, dt):
				var ga := Spells.aim(b, P)
				b.bullets.laser(P, ga, 520.0, 9.0, 0.75, 0.3, 0)
				b.fx.burst(P, Color(1, 0.2, 0.3), 24, 30.0)
				var nrm := Vector2.from_angle(ga + PI / 2.0)
				for i in 13:
					var gp := P + Vector2.from_angle(ga) * (24.0 + i * 27.0)
					if not Rect2(-6, -6, W + 12, b.field_h + 12).has_point(gp):
						continue
					for s in [-1.0, 1.0]:
						var gb = b.bullets.add(gp + nrm * s * 5.0, (nrm * s).rotated(randf_range(-0.3, 0.3)) * (24.0 + (i % 3) * 9.0), 5 if i % 3 == 0 else 0, 0 if i % 2 else 3)
						Spells.hold(gb, 0.95 + i * 0.02)
			if Spells.every(e, "a", 0.6, dt):
				Spells.ring(b, P, 18, 46.0, t * 0.55, 2, 4)
			if Spells.every(e, "b", 0.19, dt):
				Spells.shot(b, P, -t * 1.5, 60.0, 0, 6)
		"suw1":  # 开宴「二拜二拍一拜」：两次鞠躬从上面压下来，两次拍手从两边合过来，最后一拜炸开；节拍是固定的
			if Spells.every(e, "beat", 0.7, dt):
				var bk: int = e.tm.get("bk", 0) % 8
				e.tm["bk"] = bk + 1
				if bk == 0 or bk == 1:   # 拜：一整排压下来，中间留门
					var gate: float = randf_range(46.0, W - 46.0) if bk == 0 else clampf(e.tm.gate + randf_range(-32.0, 32.0), 34.0, W - 34.0)   # 第二拜的门离第一拜不远，来得及走
					e.tm["gate"] = gate
					for i in 25:
						var x := 4.0 + i * 8.0
						if absf(x - gate) > 27.0:
							b.bullets.add(Vector2(x, -4.0), Vector2(0, 74.0), 6, 0 if bk else 6)
				elif bk == 3 or bk == 4:   # 拍手：两边各一只弹做的手掌，合到中线前散开
					var cy: float = clampf(b.player.position.y + randf_range(-46, 26), 130.0, b.field_h - 40.0) if bk == 3 else e.tm.cy - 74.0   # 第二拍拍在上面，往下躲就好
					e.tm["cy"] = cy
					for s in [-1.0, 1.0]:
						for i in 9:
							for k in 2:
								var hb = b.bullets.add(Vector2(W / 2.0 + s * (102.0 + k * 9.0), cy + (i - 4) * 11.0), Vector2(-s * 66.0, (i - 4) * 5.0), 1 if i % 4 == 0 else 0, 4 if bk == 3 else 3)
								Spells.hold(hb, 0.35)
					Au.sfx("door", -8.0)
				elif bk == 6:   # 最后一拜
					b.fx.burst(P, Color(1, 0.9, 0.6), 30, 60.0)
					for lay in 3:
						Spells.ring(b, P, 18, 44.0 + lay * 15.0, randf() * TAU, [1, 4, 2][lay], [2, 6, 2][lay])
			if Spells.every(e, "a", 0.21, dt):
				Spells.shot(b, P, t * 1.6, 56.0, 2, 2)
				Spells.shot(b, P, t * 1.6 + PI, 56.0, 2, 2)
		"suw2":  # 神具「洩矢的铁轮」：一只只铁轮滚出来，撞到墙会弹回来；从轮子之间穿过去
			if Spells.every(e, "w", 0.8, dt):
				var wk: int = e.tm.get("wk", 0)
				e.tm["wk"] = wk + 1
				var wa := PI / 2.0 + (1.0 if wk % 2 else -1.0) * randf_range(0.35, 1.05)
				var wv := Vector2.from_angle(wa) * 62.0
				var rr: float = [15.0, 21.0][wk % 2]
				for i in int(rr * 0.9):
					var wb = b.bullets.add(P + Vector2.from_angle(TAU * i / int(rr * 0.9)) * rr, wv, 0, 6 if i % 2 else 5)
					wb.bounce = 2
				for i in 5:
					var ib = b.bullets.add(P + Vector2.from_angle(TAU * i / 5.0 + t) * rr * 0.45, wv, 3, 1)
					ib.bounce = 2
			if Spells.every(e, "a", 0.7, dt):
				Spells.ring(b, P, 15, 48.0, t * 0.7, 2, 2)
			if Spells.every(e, "b", 1.9, dt):
				Spells.jitter(Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 72.0, 1, 2))
		"suw3":  # 土著神「小小青蛙不输风雨」：斜着的雨一阵左一阵右，雨点落到半空溅起水花；三只大青蛙弹跳着跟过来
			var wind := sin(t * 0.55) * 26.0
			if Spells.every(e, "r", 0.055, dt):
				var rb = b.bullets.add(Vector2(randf_range(-20, W + 20), -4.0), Vector2(wind, randf_range(82, 104)), 2, 5 if randf() < 0.6 else 1)
				if randf() < 0.18:
					rb.split = randf_range(1.6, 2.9)
					rb.split_n = 4
					rb.split_spread = 3.6
			if Spells.every(e, "f", 1.6, dt):
				for k in 3:
					var fb = Spells.shot(b, P, -PI / 2.0 + (k - 1) * 0.75 + randf_range(-0.15, 0.15), 72.0, 1, 2)
					fb.acc = Vector2(0, 64.0)
					fb.maxs = 92.0
					for i in 6:
						var sb = b.bullets.add(P + Vector2.from_angle(TAU * i / 6.0) * 9.0, fb.vel, 0, 2)
						sb.acc = fb.acc
						sb.maxs = 92.0
			if Spells.every(e, "a", 1.15, dt):
				Spells.ring(b, P, 16, 44.0, randf() * TAU, 4, 6)
		"suw4":  # 源符「厌川的翡翠」：两条翡翠色的河从两边流进来，河面起伏，河与河之间是浅滩
			if Spells.every(e, "frog", 3.0, dt):   # 一只大青蛙
				Spells.stamp(b, P + Vector2(randf_range(-30.0, 30.0), 10.0), ["22...22", "2622262", "2222222", "2222222", "2000002", ".22222.", "22...22"], Vector2.from_angle(Spells.aim(b, P) + randf_range(-0.55, 0.55)) * 46.0, 6.0, 0.4)
			if Spells.every(e, "a", 0.085, dt):
				for s in [-1.0, 1.0]:
					var ry: float = b.field_h * (0.36 if s < 0 else 0.66) + 34.0 * sin(t * 0.9 + (0.0 if s < 0 else 2.0))
					var jb = b.bullets.add(Vector2(W / 2.0 - s * 104.0, ry + randf_range(-13, 13)), Vector2(s * 74.0, 0), 4 if randf() < 0.25 else 0, 2 if randf() < 0.7 else 5)
					jb.w = 0.12 * sin(t * 1.4)
			if Spells.every(e, "g", 1.5, dt):
				b.fx.burst(P, Color(0.4, 1.0, 0.6), 16, 34.0)
				for bl in Spells.ring(b, P, 13, 58.0, randf() * TAU, 1, 2):
					bl.w = 0.25
			if Spells.every(e, "c", 1.0, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 1.0, 70.0, 2, 6)
			if Spells.every(e, "z1", 1.3, dt):   # 翡翠的碎片
				Spells.ring(b, P, 18, 42.0, -t * 0.6, 10, 2)
		# ---- 第一章的另一个 Boss（v0.38）：比第二章松一些
		"let0":
			if Spells.every(e, "a", 0.85, dt):
				Spells.ring(b, P, 16, 46.0, t * 0.6, 0, 6)
			if Spells.every(e, "b", 1.5, dt):
				for k in 3:
					Spells.jitter(Spells.fan(b, P, Spells.aim(b, P), 5, 0.9, 52.0 + k * 13.0, 2, 1 if k % 2 else 5))
			if Spells.every(e, "sn", 3.4, dt):   # 一朵六角的雪花
				for m in 6:
					var sa := t * 0.4 + TAU * m / 6.0
					for i in 4:
						Spells.shot(b, P, sa, 18.0 + i * 9.0, 10, 5)
					for s in [-1.0, 1.0]:
						Spells.shot(b, P, sa + s * 0.24, 38.0, 10, 1)
						Spells.shot(b, P, sa + s * 0.15, 31.0, 10, 1)
		"let1":  # 寒符「延长的冬日」：一团团寒气停在半空，过一会儿才慢慢散开，散得很慢
			if Spells.every(e, "c", 1.15, dt):
				var lc := Vector2(randf_range(20, W - 20), randf_range(44, b.field_h * 0.48))
				b.fx.burst(lc, Color(0.8, 0.92, 1.0), 12, 24.0)
				for i in 22:
					var a1 := TAU * i / 11.0 + (0.28 if i >= 11 else 0.0)
					var l1 = b.bullets.add(lc + Vector2.from_angle(a1) * (7.0 if i < 11 else 15.0), Vector2.from_angle(a1) * (27.0 if i < 11 else 40.0), 0, 6 if i < 11 else 5)
					Spells.hold(l1, 0.9)
			if Spells.every(e, "a", 1.0, dt):
				Spells.ring(b, P, 15, 50.0, -t * 0.7, 2, 1)
			if Spells.every(e, "b", 2.2, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 66.0, 1, 6)
		"let2":  # 白符「波状光」：几条光带一起左右摇着落下来，顺着两条光带中间走
			if Spells.every(e, "a", 0.13, dt):
				for k in 5:
					var lx := W / 2.0 + (k - 2) * 47.0 + 13.0 * sin(t * 1.1)
					var l2 = b.bullets.add(Vector2(lx, -4.0), Vector2(10.0 * cos(t * 1.1), 62.0), 2, 6 if k % 2 else 5)
					l2.maxs = 80.0
			if Spells.every(e, "b", 1.5, dt):
				Spells.ring(b, P, 11, 46.0, randf() * TAU, 1, 1)
		"wri0":
			if Spells.every(e, "a", 0.17, dt):
				for s in [-1.0, 1.0]:
					for k in 3:
						var w0 = Spells.shot(b, P, s * t * 1.3 + k * TAU / 3.0, 54.0, 0, 2 if s > 0 else 6)
						w0.w = s * 0.25
			if Spells.every(e, "b", 1.5, dt):
				Spells.jitter(Spells.fan(b, P, Spells.aim(b, P), 5, 0.8, 68.0, 2, 2))
		"wri1":  # 灯符「萤火现象」：萤火虫散在半空歇着，一只接一只亮起来，亮完就炸成一小圈光
			if Spells.every(e, "f", 1.35, dt):
				for i in 7:
					var fq := Vector2(randf_range(8, W - 8), randf_range(P.y - 10.0, b.field_h * 0.5))
					var w1 = b.bullets.add(fq, Vector2(randf_range(-16, 16), randf_range(20, 32)), 1, 2)
					w1.w = randf_range(-0.7, 0.7)
					w1.split = 1.5 + i * 0.16
					w1.split_n = 7
					w1.split_spread = TAU * 6.0 / 7.0
					Spells.hold(w1, 0.35)
			if Spells.every(e, "a", 1.1, dt):
				Spells.ring(b, P, 14, 48.0, t, 2, 5)
		"wri2":  # 蠢符「小虫风暴」：两大群虫从左右上角绕着弯扑下来，虫群中间总留着空
			if Spells.every(e, "a", 0.13, dt):
				for s in [-1.0, 1.0]:
					var wa: float = 0.45 + 0.38 * sin(t * 0.9 + (1.6 if s > 0 else 0.0))
					var w2 = Spells.shot(b, Vector2(W / 2.0 - s * (W / 2.0 + 2.0), 24.0 + randf_range(-9, 9)), PI / 2.0 - s * wa + randf_range(-0.1, 0.1), randf_range(58, 66), 2, 2 if s > 0 else 4)
					w2.w = s * 0.1
			if Spells.every(e, "r", 1.6, dt):
				Spells.ring(b, P, 22, 48.0, randf() * TAU, 0, 7)
			if Spells.every(e, "b", 2.8, dt):   # 三团虫子：中间一只大的，八只小的围着
				for k in 3:
					var v := Vector2.from_angle(Spells.aim(b, P) + (k - 1) * 0.55) * 62.0
					b.bullets.add(P, v, 1, 2)
					for i in 8:
						b.bullets.add(P + Vector2.from_angle(TAU * i / 8.0) * 10.0, v, 0, 7)
		"hin0":
			if Spells.every(e, "a", 0.2, dt):
				for k in 5:
					Spells.shot(b, P, sin(t * 0.45) * 3.4 + k * TAU / 5.0, 56.0, 2, 0 if k % 2 else 2)
			if Spells.every(e, "b", 1.7, dt):
				Spells.ring(b, P, 14, 44.0, t, 1, 4)
		"hin1":  # 厄符「厄运」：她转着圈把厄甩出来，两层旋涡一正一反，厄团走得慢，绕开它走
			if Spells.every(e, "a", 0.21, dt):
				for k in 5:
					var h1 = Spells.shot(b, P, t * 1.5 + k * TAU / 5.0, 58.0, 0, 4)
					h1.w = -0.3
				for k in 3:
					var h2 = Spells.shot(b, P, -t * 1.1 + k * TAU / 3.0, 50.0, 2, 0)
					h2.w = 0.26
			if Spells.every(e, "c", 1.7, dt):
				var hc := Spells.aim(b, P) + randf_range(-0.5, 0.5)
				for i in 8:
					b.bullets.add(P + Vector2.from_angle(TAU * i / 8.0) * 9.0, Vector2.from_angle(hc) * 40.0, 1, 4 if i % 2 else 2)
		"hin2":  # 疵符「破裂的护符」：护符整齐地落下来，落到一半裂成碎片；下落时先看清落点
			if Spells.every(e, "o", 1.35, dt):
				var hk2: int = e.tm.get("hk", 0)
				e.tm["hk"] = hk2 + 1
				for i in 6:
					var h3 = b.bullets.add(Vector2(16.0 + i * 33.6 + (16.8 if hk2 % 2 else 0.0), 12.0), Vector2(0, 60.0), 6, 0 if hk2 % 2 else 2)
					h3.split = 2.0 + 0.22 * ((i * 2 + hk2) % 5)
					h3.split_n = 5
					h3.split_spread = 2.0
					Spells.hold(h3, 0.3)
			if Spells.every(e, "a", 0.95, dt):
				Spells.ring(b, P, 15, 48.0, t * 0.9, 2, 4)
		"med0":
			if Spells.every(e, "a", 0.8, dt):
				Spells.ring(b, P, 15, 46.0, t * 0.7, 0, 4)
			if Spells.every(e, "b", 0.24, dt):
				Spells.shot(b, P, PI / 2.0 + sin(t * 1.4) * 1.1, 62.0, 2, 3)
				Spells.shot(b, P, PI / 2.0 - sin(t * 1.4) * 1.1, 62.0, 2, 6)
		"med1":  # 毒符「神经之毒」：毒雾先灌满半边，过几秒换另外半边；看着雾的边走
			if Spells.every(e, "bell", 2.4, dt):   # 一朵铃兰，从没有毒雾的那边慢慢落下
				Spells.stamp(b, Vector2(W / 2.0 - e.tm.get("d", 1.0) * randf_range(20.0, 70.0), P.y + 4.0), [".22..", "...2.", "..666", ".6666", ".6666", "66666", "6.6.6"], Vector2(randf_range(-5.0, 5.0), 36.0), 6.0, 0.4)
			if Spells.every(e, "sw", 3.4, dt):
				e.tm["d"] = -e.tm.get("d", 1.0)
			var md: float = e.tm.get("d", 1.0)
			if Spells.every(e, "a", 0.085, dt):
				var m1 = b.bullets.add(Vector2(W / 2.0 + md * randf_range(14.0, W / 2.0), randf_range(8, 26)), Vector2(randf_range(-4, 4), randf_range(48, 62)), 1 if randf() < 0.22 else 0, 4)
				m1.w = randf_range(-0.06, 0.06)
			if Spells.every(e, "r", 1.2, dt):
				Spells.ring(b, P, 15, 50.0, randf() * TAU, 2, 3)
			if Spells.every(e, "f", 1.9, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.6, 62.0, 1, 2)
		"med2":  # 雾符「毒气花园」：一串串铃兰从上面垂下来，铃铛一个个掉落，落地前又开一次
			if Spells.every(e, "l", 0.95, dt):
				var ln: int = e.tm.get("ln", 0)
				e.tm["ln"] = ln + 1
				var bx: float = 16.0 + [2, 0, 4, 1, 3][ln % 5] * (W - 32.0) / 4.0
				for i in 5:   # 弯弯的花茎，挂着五个铃铛
					var bq := Vector2(bx + 9.0 * sin(i * 0.8), 20.0 + i * 12.0)
					for s in [-1.0, 1.0]:
						Spells.hold(b.bullets.add(bq + Vector2(s * 5.0, 0), Vector2(s * (5.0 + i * 2.0), 54.0), 2, 2), 0.8 + (4 - i) * 0.12)
					var m2 = b.bullets.add(bq, Vector2(0, 58.0), 1, 6)
					Spells.hold(m2, 0.8 + (4 - i) * 0.12)
					if i % 2 == 0:
						m2.split = 2.6
						m2.split_n = 4
						m2.split_spread = 2.4
			if Spells.every(e, "a", 1.15, dt):
				Spells.ring(b, P, 14, 46.0, -t, 0, 4)
		"kag0":  # 影狼的热身：一声声长嚎，弧形的声波缺口一直在转
			if Spells.every(e, "a", 0.55, dt):
				var kg := t * 0.9
				for i in 22:
					if absf(wrapf(TAU * i / 22.0 - kg, -PI, PI)) < 0.45:
						continue
					Spells.shot(b, P, TAU * i / 22.0, 54.0, 0, 0)
			if Spells.every(e, "b", 1.6, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.9, 74.0, 2, 6)
		"kag1":  # 牙符「月下的犬齿」：两排獠牙从左右咬过来，中间缺了一颗，从那里钻出去
			if Spells.every(e, "j", 2.3, dt):
				var jy: float = clampf(b.player.position.y + randf_range(-36, 30), b.field_h * 0.45, b.field_h - 34.0)
				var jk: int = e.tm.get("jk", 0)
				e.tm["jk"] = jk + 1
				for s in [-1.0, 1.0]:
					for tooth in 5:
						for r in 4:   # 每颗牙是一个横着的三角
							for c in 4 - r:
								var ty: float = jy + (tooth - 2) * 44.0 + (22.0 if s > 0 else 0.0) + (c - (3 - r) / 2.0) * 6.5
								if ty < 60.0 or ty > b.field_h - 4.0 or absf(ty - jy) < 21.0:   # 中间缺一颗牙，从那里钻出去
									continue
								var k1 = b.bullets.add(Vector2(W / 2.0 - s * (W / 2.0 + 10.0 - r * 7.0), ty), Vector2(s * 54.0, 0), 0, 6 if r else 0)
								Spells.hold(k1, 0.6)
			if Spells.every(e, "a", 0.8, dt):
				Spells.ring(b, P, 15, 50.0, t * 0.8, 2, 0)
		"kag2":  # 变身「三角齿」：月光一闪，三枚三角形的利齿排成扇形扑过来，扑空后又散成碎片
			if Spells.every(e, "t", 1.5, dt):
				var ta: float = Spells.aim(b, P)
				b.fx.burst(P, Color(1, 0.9, 0.6), 14, 40.0)
				for f in [-1, 0, 1]:
					var fa: float = ta + f * 0.62
					var fd := Vector2.from_angle(fa)
					var fs := fd.rotated(PI / 2.0)
					for r in 5:
						for c in r + 1:
							var k2 = b.bullets.add(P + fd * (34.0 - r * 7.5) + fs * (c - r / 2.0) * 8.0, fd * 72.0, 0, 0 if r % 2 else 6)
							Spells.hold(k2, 0.55)
							if r == 4:
								k2.split = 2.1 + c * 0.1
								k2.split_n = 2
								k2.split_spread = 2.0
			if Spells.every(e, "a", 0.9, dt):
				for lay in 2:
					Spells.ring(b, P, 13, 42.0 + lay * 12.0, -t * 0.7 + lay * 0.24, 2, 3 if lay else 4)
		"koi0":
			if Spells.every(e, "a", 0.95, dt):
				_heart(b, P, Spells.aim(b, P) + PI * 0.5 + PI, 20, 3.0, 40.0, 0, 3, 0.0)
			if Spells.every(e, "b", 0.24, dt):
				for k in 3:
					Spells.shot(b, P, t * 0.9 + k * TAU / 3.0, 56.0, 2, 2)
		"koi1":  # 本能「本我的解放」：爱心一颗接一颗从她那里涨开，越涨越大，从心尖旁边溜过去
			if Spells.every(e, "h", 0.95, dt):
				var hk: int = e.tm.get("hk", 0)
				e.tm["hk"] = hk + 1
				_heart(b, P, hk * 0.9, 30, 5.0, 56.0, 0 if hk % 2 else 2, 3 if hk % 2 else 0, 0.3)
			if Spells.every(e, "a", 1.5, dt):
				Spells.ring(b, P, 18, 44.0, randf() * TAU, 0, 1)
			if Spells.every(e, "b", 2.1, dt):
				Spells.jitter(Spells.fan(b, P, Spells.aim(b, P), 5, 1.0, 62.0, 1, 3))
		"koi2":  # 抑制「超我」：大大的爱心轮廓突然出现，又一起收回她身边，穿过去再散开
			if Spells.every(e, "h", 1.9, dt):
				var hr := randf_range(-0.35, 0.35)
				for lay in 2:
					for i in 40:
						var hp: Vector2 = _heart_pt(TAU * i / 40.0).rotated(hr) * (124.0 + lay * 26.0)
						var hq: Vector2 = P + Vector2(0, 26.0) + hp
						if hq.distance_to(b.player.position) < 42.0 or hq.x < -20.0 or hq.x > W + 20.0 or hq.y < -10.0:
							continue
						var h4 = b.bullets.add(hq, (P + Vector2(0, 26.0) - hq).normalized() * (54.0 + lay * 8.0), 0 if lay else 2, 1 if lay else 5)
						Spells.hold(h4, 0.9)
				Au.sfx("phase", -12.0)
			if Spells.every(e, "a", 0.32, dt):
				for k in 4:
					Spells.shot(b, P, -t * 0.8 + k * TAU / 4.0, 54.0, 2, 3)
			if Spells.every(e, "b", 2.4, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.7, 60.0, 1, 1)
		"wak1":  # 水符「尾鳍拍击」：尾巴左一下右一下，拍起一大片水花，水珠落下来时中间会空出一块
			if Spells.every(e, "s", 1.15, dt):
				var wk: int = e.tm.get("wk", 0)
				e.tm["wk"] = wk + 1
				var ws := 1.0 if wk % 2 else -1.0
				b.fx.burst(P + Vector2(ws * 14.0, 10.0), Color(0.6, 0.85, 1.0), 14, 30.0)
				for i in 15:
					var wb = b.bullets.add(P + Vector2(ws * 12.0, 8.0), Vector2(ws * (4.0 + i * 8.5) + randf_range(-5, 5), -58.0 + absf(i - 7.0) * 3.0 + randf_range(-8, 8)), 0 if i % 3 else 1, 5 if i % 2 else 1)
					wb.acc = Vector2(-ws * 5.0, 62.0)
					wb.maxs = 88.0
			if Spells.every(e, "a", 1.0, dt):
				Spells.ring(b, P, 20, 46.0, t * 0.8, 12, 6)
			if Spells.every(e, "z2", 1.0, dt):   # 水面上的圈
				Spells.ring(b, P, 14, 36.0, -t * 0.5, 0, 1)
		"wak2":  # 鳞符「鳞之波」：一排排鳞片像波浪一样起伏着落下来，浪谷就是路
			if Spells.every(e, "a", 0.62, dt):
				var ph := t * 0.62
				for i in 18:
					var x := 6.0 + i * 11.0
					var dg := absf(wrapf(x / W - (0.5 + 0.31 * sin(ph)), -0.5, 0.5))
					if dg < 0.165:
						continue
					b.bullets.add(Vector2(x, 16.0 + 14.0 * sin(i * 0.7 + t * 2.0)), Vector2(0, 58.0), 2, 5 if i % 2 else 2)
			if Spells.every(e, "b", 1.8, dt):
				for bl in Spells.ring(b, P, 22, 48.0, randf() * TAU, 12, 1):
					bl.w = 0.3
		"wak3":  # 鳞符「逆鳞的惊涛」：两边的大浪轮流涌过来，浪头高低不同；趁浪没到，从另一边绕过去
			if Spells.every(e, "w", 2.6, dt):
				var ek3: int = e.tm.get("wk", 0)
				e.tm["wk"] = ek3 + 1
				var s3 := 1.0 if ek3 % 2 else -1.0
				var top: float = b.field_h * randf_range(0.30, 0.42)
				var hole: float = clampf(b.player.position.y + randf_range(-60, 40), top + 40.0, b.field_h - 30.0)
				var ny := int((b.field_h - top) / 13.0)
				for i in ny:
					var y := top + i * 13.0
					if absf(y - hole) < 32.0:
						continue
					for k in 2:
						var bw = b.bullets.add(Vector2(W / 2.0 - s3 * (W / 2.0 + 4.0), y), Vector2(s3 * 62.0, 0), 1 if (i + k) % 4 == 0 else 0, 1 if k else 5)
						Spells.hold(bw, 0.05 + k * 0.17 + 0.2 * absf(sin(i * 0.6)))   # 浪头高低不同：晚一点出发
						bw.acc = Vector2(0, 2.0)
			if Spells.every(e, "a", 1.0, dt):
				Spells.ring(b, P, 18, 50.0, t * 0.9, 2, 2)
			if Spells.every(e, "sp", 0.3, dt):   # 浪花：从两边溅进来，划个弧落下去
				var ss := 1.0 if randf() < 0.5 else -1.0
				var sb = b.bullets.add(Vector2(W / 2.0 - ss * (W / 2.0 + 3.0), randf_range(20.0, b.field_h * 0.35)), Vector2(ss * randf_range(24.0, 60.0), -14.0), 0, 5)
				sb.acc = Vector2(0, 26.0)
				sb.maxs = 60.0
			if Spells.every(e, "f", 2.3, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 72.0, 1, 6)
		"nar1":  # 魔符「顷刻菩提」：叶子一瞬间铺满半空，静一下，再慢慢张开
			if Spells.every(e, "jizo", 2.9, dt):   # 戴斗笠的小地藏
				Spells.stamp(b, Vector2(randf_range(38.0, W - 38.0), P.y + 4.0), ["..7..", ".777.", "77777", ".666.", ".666.", "00000", "66666", "66666"], Vector2(randf_range(-9.0, 9.0), 40.0), 6.0, 0.4)
			if Spells.every(e, "r", 1.9, dt):
				var nk: int = e.tm.get("nk", 0)
				e.tm["nk"] = nk + 1
				for lay in 3:
					var off := randf() * TAU
					for i in 14:
						var na := off + TAU * i / 14.0
						var q: Vector2 = P + Vector2.from_angle(na) * (24.0 + lay * 24.0)
						var nb = b.bullets.add(q, Vector2.from_angle(na + (0.35 if (nk + lay) % 2 else -0.35)) * (46.0 + lay * 6.0), 2, [2, 3, 2][lay])
						Spells.hold(nb, 0.75 + lay * 0.12)
				Au.sfx("phase", -12.0)
			if Spells.every(e, "b", 1.4, dt):
				Spells.jitter(Spells.fan(b, P, Spells.aim(b, P), 3, 0.6, 66.0, 1, 0))
			if Spells.every(e, "a", 0.3, dt):
				for s in [-1.0, 1.0]:
					Spells.shot(b, P, PI / 2.0 + s * (0.5 + 0.8 * absf(sin(t * 0.7))), 60.0, 0, 6)
			if Spells.every(e, "z3", 0.26, dt):   # 慢慢张开的新叶
				for zm in 2:
					Spells.shot(b, P, t * 1.2 + TAU * zm / 2.0, 48.0, 8, 2 if zm else 3)
		"nar2":  # 魔符「弹丸魔像」：弹幕拼成的石像迈着步子走过来，走到半路散架
			if Spells.every(e, "g", 3.3, dt):
				var gx := clampf(P.x + randf_range(-46, 46), 44.0, W - 44.0)
				var gv := Vector2(clampf((b.player.position.x - gx) * 0.12, -9.0, 9.0), 40.0)
				var shape := ["..##..", "..##..", "######", "#.##.#", "#.##.#", "..##..", ".#..#.", ".#..#."]
				for r in shape.size():
					for c in 6:
						if shape[r][c] == "#":
							var gb = b.bullets.add(Vector2(gx + (c - 2.5) * 10.0, P.y - 20.0 + r * 10.0), gv, 1 if r < 2 else 0, 3 if r < 2 else 6)
							gb.split = 3.0 + (7 - r) * 0.05
							gb.split_n = 2
							gb.split_spread = 1.7
							Spells.hold(gb, 0.4)
				b.shake = maxf(b.shake, 0.1)
			if Spells.every(e, "a", 0.95, dt):
				Spells.ring(b, P, 15, 52.0, -t * 0.7, 2, 0)
		"nar3":  # 地藏「罪业救赎」：六尊地藏排成一排，一尊接一尊放出光环；谁亮了就知道下一圈从哪来
			if Spells.every(e, "j", 0.6, dt):
				var jk2: int = e.tm.get("jk", 0)
				e.tm["jk"] = jk2 + 1
				var order := [0, 3, 1, 4, 2, 5]
				var gx2: float = 18.0 + order[jk2 % 6] * (W - 36.0) / 5.0
				var gp := Vector2(gx2, 40.0 + 12.0 * (order[jk2 % 6] % 2))
				b.fx.burst(gp, Color(1, 0.85, 0.5), 12, 20.0)
				for bl in Spells.ring(b, gp, 13, 50.0, randf() * TAU, 1 if jk2 % 3 == 0 else 0, [0, 3, 2, 5, 1, 4][order[jk2 % 6]]):
					Spells.hold(bl, 0.35)
			if Spells.every(e, "b", 2.4, dt):
				Spells.jitter(Spells.fan(b, P, Spells.aim(b, P), 5, 0.9, 64.0, 6, 6))
			if Spells.every(e, "c", 1.5, dt):   # 莲台：外圈一层花瓣，慢慢沉到地面
				Spells.ring(b, P, 22, 38.0, t * 0.5, 8, 3)
		"yuu1":  # 花符「幻想乡的开花」：半空里一朵朵花打开，花瓣转着圈散开；花心周围先别靠近
			if Spells.every(e, "f", 0.95, dt):
				var fk2: int = e.tm.get("fk", 0)
				e.tm["fk"] = fk2 + 1
				var fp := Vector2(randf_range(24, W - 24), randf_range(40, b.field_h * 0.42))
				var fcol: int = [0, 3, 4, 6][fk2 % 4]
				b.fx.burst(fp, Color(1, 0.75, 0.85), 10, 18.0)
				for i in 20:
					var fa := TAU * i / 20.0
					var fl = b.bullets.add(fp + Vector2.from_angle(fa) * 7.0, Vector2.from_angle(fa) * (30.0 + 24.0 * absf(sin(fa * 2.5))), 2, fcol)
					fl.w = 0.28 * (1.0 if fk2 % 2 else -1.0)
					Spells.hold(fl, 0.55)
				b.bullets.add(fp, Vector2(0, 46.0), 1, 3)
			if Spells.every(e, "a", 1.3, dt):
				Spells.ring(b, P, 14, 54.0, t, 0, 2)
		"yuu2":  # 幻想「花鸟风月、啸风弄月」：两朵大花一左一右地转，花瓣铺满整个画面
			if Spells.every(e, "sun", 2.9, dt):   # 一朵大向日葵
				Spells.stamp(b, Vector2(randf_range(38.0, W - 38.0), P.y + 4.0), ["..777..", ".77777.", "7700077", "7700077", "7700077", ".77777.", "..777..", "...2...", "..22..."], Vector2(randf_range(-9.0, 9.0), 40.0), 6.0, 0.4)
			if Spells.every(e, "a", 0.2, dt):
				for s in [-1.0, 1.0]:
					var fc: Vector2 = P + Vector2(s * 34.0, 6.0)
					for k in 3:
						var pb = Spells.shot(b, fc, s * t * 0.95 + k * TAU / 3.0, 54.0, 2, 3 if k % 2 else 0)
						pb.w = -s * 0.14
			if Spells.every(e, "r", 1.55, dt):
				for s in [-1.0, 1.0]:
					Spells.ring(b, P + Vector2(s * 34.0, 6.0), 9, 46.0, randf() * TAU, 1, 3)
			if Spells.every(e, "b", 0.5, dt):   # 鸟
				var bx := randf_range(6, W - 6)
				b.bullets.add(Vector2(bx, -4), Vector2(randf_range(-10, 10), 62.0), 5, 5)
		"yuu3":  # 起源「Master Spark」：先瞄准，再轰过来的粗光柱；光柱两边飘着花瓣
			if Spells.every(e, "_m", 3.9, dt):
				b.bullets.laser(P, Spells.aim(b, P), 560.0, 34.0, 1.45, 1.0, 6)
				b.banner = "极粗的光炮！"
				b.banner_t = 0.9
				Au.sfx("charge", -2.0, 0.0, 0.7)
				e.target = P
			if Spells.every(e, "a", 0.24, dt):
				for k in 4:
					var yb = Spells.shot(b, P, t * 1.05 + k * TAU / 4.0, 52.0, 2, 3 if k % 2 else 2)
					yb.w = 0.22
			if Spells.every(e, "p", 0.42, dt):
				var px2 = b.bullets.add(Vector2(randf_range(4, W - 4), -4), Vector2(randf_range(-12, 12), 50.0), 0, 3)
				px2.w = randf_range(-0.25, 0.25)
			if Spells.every(e, "r", 1.9, dt):
				Spells.ring(b, P, 16, 58.0, randf() * TAU, 1, 0)
			if Spells.every(e, "z1", 1.2, dt):   # 光柱旁边开的花
				for zb in Spells.ring(b, P, 22, 42.0, t, 8, 3 if fmod(t, 2.4) < 1.2 else 7):
					zb.w = 0.18
		"sek1":  # 飞符「飞行之头」：头离开身体绕着飞，一边飞一边开火；身体自己放弹圈
			Spells._dolls(b, e, 1, 46.0, dt, "a_head")
			if Spells.every(e, "a", 0.85, dt):
				Spells.ring(b, P, 24, 50.0, t * 0.6, 2, 0)
			if Spells.every(e, "b", 0.26, dt):
				for s in [-1.0, 1.0]:
					Spells.shot(b, P, PI / 2.0 + s * (0.3 + 0.9 * absf(sin(t * 0.8))), 62.0, 0, 1)
			if Spells.every(e, "z1", 1.4, dt):   # 夜里的鬼火
				Spells.ring(b, P, 18, 38.0, -t * 0.5, 9, 4)
		"sek2":  # 首符「闭目射击」：眼睛一睁开，两道细光交叉着射过来；光灭后沿路裂开红弹
			if Spells.every(e, "l", 1.9, dt):
				var la := Spells.aim(b, P)
				for s in [-1.0, 1.0]:
					var eo: Vector2 = P + Vector2(s * 26.0, -4.0)
					var ea: float = (b.player.position - eo).angle() + s * randf_range(0.0, 0.1)
					b.bullets.laser(eo, ea, 520.0, 5.0, 0.95, 0.4, 0)
					b.bullets.laser(eo, ea + s * 0.55, 520.0, 5.0, 0.95, 0.4, 3)
				for i in 9:
					var rs = Spells.shot(b, P, la + (i - 4) * 0.2 + 0.1, 60.0, 1 if i % 2 else 0, 0)
					Spells.hold(rs, 1.35)
			if Spells.every(e, "a", 0.75, dt):
				Spells.ring(b, P, 16, 48.0, -t * 0.9, 2, 4)
		"sek3":  # 飞头「倍增之头」：四颗头排成一圈，每一颗都会开火；先打掉几颗再说
			if Spells.every(e, "hd", 2.6, dt):   # 第五颗头自己飞出来，头上扎着蝴蝶结
				Spells.stamp(b, Vector2(P.x, P.y + 10.0), ["11...11", ".11111.", ".00000.", "0066600", "0616160", "0.666.0"], Vector2.from_angle(Spells.aim(b, P) + randf_range(-0.6, 0.6)) * 46.0, 6.0, 0.4)
			Spells._dolls(b, e, 4, 42.0, dt, "a_head")
			if Spells.every(e, "a", 1.05, dt):
				for lay in 2:
					Spells.ring(b, P, 19, 44.0 + lay * 13.0, t * 0.5 + lay * 0.22, 1 if lay else 2, 0 if lay else 1)
			if Spells.every(e, "f", 1.9, dt):
				Spells.jitter(Spells.fan(b, P, Spells.aim(b, P), 5, 0.8, 68.0, 0, 6))
		"yos1":  # 毒爪「剧毒抹消」：左右两只手轮流挥下来，每次三道爪痕，爪痕之间能站人
			if Spells.every(e, "c", 1.25, dt):
				var ck: int = e.tm.get("ck", 0)
				e.tm["ck"] = ck + 1
				var cs := 1.0 if ck % 2 else -1.0
				var ca: float = Spells.aim(b, P) + randf_range(-0.08, 0.08)
				for f in 3:
					for i in 9:
						var cb = Spells.shot(b, P + Vector2(cs * 12.0, 0), ca + (f - 1) * 0.42 + cs * 0.34, 44.0 + i * 5.5, 2 if i < 7 else 0, 4)
						cb.w = -cs * 0.3
						Spells.hold(cb, i * 0.035)
			if Spells.every(e, "a", 1.1, dt):
				Spells.ring(b, P, 15, 46.0, randf() * TAU, 0, 2)
		"yos2":  # 回复「借由欲望的恢复」：散出去的欲望又被她吸回去；弹从四周往她那里收，顺着缝往外让
			if Spells.every(e, "in", 1.9, dt):
				var n0 := randf() * TAU
				for i in 44:   # 两层：近的先回来，远的后回来
					var ia := n0 + TAU * i / 22.0 + (0.14 if i >= 22 else 0.0)
					var iv0 := 112.0 if i >= 22 else 82.0
					if i % 11 < 2:
						continue
					var ib2 = b.bullets.add(P + Vector2.from_angle(ia) * 14.0, Vector2.from_angle(ia) * iv0, 1 if i % 4 == 0 else 0, 0 if i % 2 else 3)
					ib2.acc = -Vector2.from_angle(ia) * iv0 * 0.29   # 飞到远处再折回来
					ib2.maxs = iv0
					ib2.life = 7.0
			if Spells.every(e, "a", 0.36, dt):
				for k in 4:
					Spells.shot(b, P, t * 0.8 + k * TAU / 4.0, 52.0, 2, 4)
			if Spells.every(e, "b", 2.6, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.7, 60.0, 1, 2)
		"yos3":  # 欲灵「贪分欲吞噬者」：白色的欲灵从下面慢慢飘上来，她一张嘴就往下喷毒雾
			if Spells.every(e, "fuda", 2.9, dt):   # 额头上那张符
				Spells.stamp(b, Vector2(randf_range(38.0, W - 38.0), P.y + 4.0), ["77777", "7.0.7", "70007", "7.0.7", "7.0.7", "70.07", "77777"], Vector2(randf_range(-9.0, 9.0), 40.0), 6.0, 0.4)
			if Spells.every(e, "g", 0.8, dt):
				var ux := randf_range(8, W - 8)
				if absf(ux - b.player.position.x) > 28.0:   # 不从脚底下冒出来
					var ub = b.bullets.add(Vector2(ux, b.field_h + 8.0), Vector2(0, -32.0), 1, 6)
					ub.w = randf_range(-0.1, 0.1)
			if Spells.every(e, "a", 0.17, dt):
				var ym := sin(t * 1.1) * 0.95
				Spells.shot(b, P, PI / 2.0 + ym + randf_range(-0.1, 0.1), randf_range(56, 78), 0, 4)
				Spells.shot(b, P, PI / 2.0 - ym + randf_range(-0.1, 0.1), randf_range(56, 78), 0, 2)
			if Spells.every(e, "r", 1.5, dt):
				Spells.ring(b, P, 24, 48.0, randf() * TAU, 13, 4)
		"wak4":  # 潮符「湖中的潮汐波」：潮水涌下来，到底了又退回去；涨潮退潮走的是同一条缝
			if Spells.every(e, "w", 2.1, dt):
				var tg: float = clampf(b.player.position.x + randf_range(-70, 70), 26.0, W - 26.0)
				var tv := randf_range(98.0, 114.0)
				for lay in 2:
					for i in 19:
						var tx := 3.0 + i * 10.8
						if absf(tx - tg) < 21.0:
							continue
						var tb = b.bullets.add(Vector2(tx, 6.0 - lay * 9.0 + 7.0 * sin(i * 0.8 + t)), Vector2(0, tv), 0 if lay else (1 if i % 4 == 0 else 0), 5 if lay else 1)
						tb.acc = Vector2(0, -19.0)
						tb.maxs = tv
			if Spells.every(e, "a", 0.95, dt):
				Spells.ring(b, P, 15, 48.0, t * 0.7, 2, 2)
		"nar4":  # 魔符「活体巨大弹宠物」：一大团子弹抱成球，扭来扭去地游过来，过一会儿才散开
			if Spells.every(e, "p", 3.0, dt):
				var pk: int = e.tm.get("pk", 0)
				e.tm["pk"] = pk + 1
				var pc := Vector2(clampf(P.x + (46.0 if pk % 2 else -46.0), 30.0, W - 30.0), P.y + 6.0)
				var pa: float = (b.player.position - pc).angle() + (0.45 if pk % 2 else -0.45)
				for lay in 3:
					var pn: int = [5, 11, 17][lay]
					for i in pn:
						var pb4 = b.bullets.add(pc + Vector2.from_angle(TAU * i / pn) * (8.0 + lay * 9.0), Vector2.from_angle(pa) * 46.0, 1 if lay == 2 else 0, [6, 3, 4][lay])
						pb4.w = -0.24 if pk % 2 else 0.24   # 每一颗都转得一样，所以整团保持形状
						pb4.split = 4.4 + lay * 0.15
						pb4.split_n = 2
						pb4.split_spread = 2.2
						Spells.hold(pb4, 0.5)
				Au.sfx("phase", -12.0)
			if Spells.every(e, "a", 0.9, dt):
				for bl in Spells.ring(b, P, 14, 50.0, t * 0.8, 2, 0):
					bl.w = 0.2
		"yuu4":  # 花符「朝着你开的花田」：一排花一朵朵打开，全都转过头来看着你，然后整朵飞过来
			if Spells.every(e, "f", 0.78, dt):
				var yk: int = e.tm.get("yk", 0)
				e.tm["yk"] = yk + 1
				var yp := Vector2(20.0 + [0, 3, 1, 4, 2][yk % 5] * (W - 40.0) / 4.0, 34.0 + 16.0 * (yk % 2) + randf_range(-5, 5))
				var yv := Vector2.from_angle((b.player.position - yp).angle() + randf_range(-0.12, 0.12)) * 62.0
				for i in 12:
					Spells.hold(b.bullets.add(yp + Vector2.from_angle(TAU * i / 12.0) * 13.0, yv, 0, 3 if yk % 2 else 6), 0.9)
				Spells.hold(b.bullets.add(yp, yv, 1, 0), 0.9)
				b.fx.burst(yp, Color(1, 0.85, 0.6), 10, 18.0)
			if Spells.every(e, "a", 0.3, dt):
				for k in 3:
					Spells.shot(b, P, t * 0.9 + k * TAU / 3.0, 52.0, 2, 2)
			if Spells.every(e, "r", 2.2, dt):
				Spells.ring(b, P, 18, 46.0, randf() * TAU, 2, 3)
		"sek4":  # 飞头「无头骑士之夜」：细线先照出马要跑的路，接着整队踏下来，蹄印向两边溅开
			Spells._dolls(b, e, 2, 40.0, dt, "a_head")
			if Spells.every(e, "h", 1.7, dt):
				var hk: int = e.tm.get("hk", 0)
				e.tm["hk"] = hk + 1
				var hx: float = clampf(b.player.position.x + (0.0 if hk % 2 else randf_range(-60, 60)), 16.0, W - 16.0)
				b.bullets.laser(Vector2(hx, 0), PI / 2.0, 560.0, 4.0, 0.85, 0.12, 4)
				for i in 8:
					var hb = b.bullets.add(Vector2(hx + (5.0 if i % 2 else -5.0), 4.0), Vector2(0, 112.0), 1, 4 if i % 2 else 0)
					Spells.hold(hb, 0.85 + i * 0.11)
					hb.split = 1.5 + i * 0.21
					hb.split_n = 2
					hb.split_spread = 2.6
			if Spells.every(e, "a", 0.95, dt):
				Spells.ring(b, P, 20, 50.0, -t * 0.6, 2, 1)
			if Spells.every(e, "fog", 0.34, dt):   # 马蹄扬起来的夜雾，左右两边慢慢往下飘
				for s in [-1.0, 1.0]:
					var fb = b.bullets.add(Vector2(W / 2.0 + s * randf_range(30.0, W / 2.0 - 4.0), -4.0), Vector2(-s * 6.0, randf_range(30.0, 42.0)), 13 if randf() < 0.5 else 0, 4)
					fb.w = s * 0.08
		"yos4":  # 毒爪「不死杀人鬼」：弹倒在地上一动不动，过一会儿又一颗颗爬起来往前走
			if Spells.every(e, "d", 1.7, dt):
				for i in 26:
					var dq := Vector2(randf_range(4, W - 4), randf_range(P.y, b.field_h * 0.62))
					if dq.distance_to(b.player.position) < 52.0:
						continue
					var db = b.bullets.add(dq, Vector2(randf_range(-26, 26), randf_range(38, 58)), 2 if i % 3 else 0, 4 if i % 3 else 2)
					Spells.hold(db, 1.1 + i * 0.05)
			if Spells.every(e, "c", 1.9, dt):
				var xa: float = Spells.aim(b, P)
				for s in [-1.0, 1.0]:
					for f in 2:
						for i in 8:
							var xb = Spells.shot(b, P + Vector2(s * 16.0, 0), xa - s * (0.12 + f * 0.36), 46.0 + i * 5.5, 0, 4 if f else 0)
							Spells.hold(xb, i * 0.035)
			if Spells.every(e, "a", 1.3, dt):
				Spells.ring(b, P, 14, 48.0, t, 2, 0)
		"eik1":  # 罪符「彷徨的大罪」：写着罪状的纸片四处游荡，走过的地方落下小弹；停一停，又转过来找你
			if Spells.every(e, "s", 1.5, dt):
				var ek: int = e.tm.get("ek", 0)
				e.tm["ek"] = ek + 1
				var ez := 1.0 if ek % 2 else -1.0
				for bl in Spells.ring(b, P, 9, 60.0, randf() * TAU, 6, 6):
					bl.w = ez * randf_range(0.35, 0.8)
					bl.emit = 0.42
			if Spells.every(e, "g", 2.6, dt):
				for bl in Spells.ring(b, P, 10, 66.0, randf() * TAU, 1, 0):
					bl.tag = "sa"
					bl.go_spread = randf_range(-0.5, 0.5)
			if Spells.every(e, "a", 0.16, dt):
				for k in 3:
					Spells.shot(b, P, -t * 1.1 + k * TAU / 3.0, 54.0, 2, 1 if k else 4)
		"eik2":  # 审判「十王审判」：天上坐着十位王，每次有三位落下判决的光柱；没有被点名的地方是安全的
			if Spells.every(e, "j", 2.3, dt):
				var cols := range(10)
				var n := 0
				var pc := clampi(int(b.player.position.x / 20.0), 0, 9)
				var pick := [pc]   # 有一道总是点你的名，不能站着不动
				while pick.size() < 4 and n < 30:
					n += 1
					var c: int = cols[randi() % 10]
					if not pick.has(c) and absi(c - pc) > 1:
						pick.append(c)
				for c in pick:
					var lx: float = c * 20.0 + 10.0
					b.bullets.laser(Vector2(lx, 0.0), PI / 2.0, 620.0, 11.0, 1.05, 0.55, 3 if c == pc else 1)
				for c in 10:   # 每位王再扔下一叠判词
					for k in 2:
						var jb = b.bullets.add(Vector2(c * 20.0 + 10.0, 6.0), Vector2(randf_range(-7, 7), 52.0 + k * 16.0 + (c % 3) * 7.0), 6, 0 if pick.has(c) else 6)
						Spells.hold(jb, 0.3 + 0.07 * c)
			if Spells.every(e, "a", 0.72, dt):
				Spells.ring(b, P, 17, 47.0, t * 0.8, 2, 4)
		"eik3":  # 审判「最后审判」：黑白分明。画面从中间分成两半，一半下着判决的雨，另一半只有零星的弹；隔几秒对调
			var iv := 3.6
			var jk := int(t / iv)
			var js := 1.0 if (jk + e.id) % 2 else -1.0   # 有罪的那一侧
			var jf := fmod(t, iv)
			if jk != e.tm.get("jk", -1):
				e.tm["jk"] = jk
				b.fx.text(Vector2(W / 2.0 + js * W * 0.25, 120.0), "有罪", Color(1, 0.4, 0.45))
				b.fx.text(Vector2(W / 2.0 - js * W * 0.25, 120.0), "无罪", Color(0.75, 0.9, 1.0))
				b.bullets.laser(Vector2(W / 2.0 + js * W * 0.25, 0.0), PI / 2.0, 620.0, 5.0, 0.95, 1.6, 0)
				Au.sfx("bell", -10.0, 0.0, 1.5)
			if jf > 0.9 and jf < 2.9 and Spells.every(e, "r", 0.075, dt):
				var rx := W / 2.0 + js * randf_range(10.0, W / 2.0 - 2.0)
				b.bullets.add(Vector2(rx, -4.0), Vector2(0, randf_range(92, 112)), 6 if randf() < 0.5 else 2, 0)
			if Spells.every(e, "l", 0.3, dt):
				b.bullets.add(Vector2(W / 2.0 - js * randf_range(6.0, W / 2.0 - 2.0), -4.0), Vector2(0, randf_range(48, 62)), 0, 6)
			if Spells.every(e, "a", 1.15, dt):
				for lay in 2:
					Spells.ring(b, P, 15, 44.0 + lay * 13.0, t * 0.6 + lay * 0.2, 1 if lay else 2, 4 if lay else 1)
		"eik4":  # 审判「净颇梨审判」：镜子里照出你自己。你往左它往右，它用你的打法来打你
			var mir = null
			for en: EnemyLayer.Enemy in b.enemies.list:
				if en.owner == e and not en.dead and not en.gone:
					mir = en
			if mir == null:
				e.tm["mw"] = e.tm.get("mw", 5.0) + dt
				if e.tm.mw >= 5.0:
					e.tm["mw"] = 0.0
					var me = b.enemies.spawn("a_mirror", {"type": "mirror", "tx": W - b.player.position.x, "ty": 108.0, "stay": 999.0}, b.get_meta("hp_mult"))
					me.tex = Outfit.tex("c_", G.run.char)
					me.owner = e
			elif mir.mphase == 1:
				if Spells.every(e, "m", 0.34, dt):
					for i in 3:
						Spells.shot(b, mir.pos, PI / 2.0 + (i - 1) * 0.2, 86.0, 2, 3)
				if Spells.every(e, "h", 1.6, dt):
					for i in 8:
						var hb = Spells.shot(b, mir.pos, TAU * i / 8.0 + t, 52.0, 1, 0)
						hb.tag = "sa" if i % 2 else ""
			if Spells.every(e, "a", 0.21, dt):
				for k in 4:
					var gl = Spells.shot(b, P, t * 0.9 + k * TAU / 4.0, 50.0, 4, 5 if k % 2 else 6)
					gl.w = 0.2
			if Spells.every(e, "b", 1.8, dt):
				Spells.ring(b, P, 26, 56.0, randf() * TAU, 6, 1)
		"sat1":  # 想起「恐怖的回忆」：几道红光钉在画面上，光一灭，沿着光的位置裂开两排弹
			if Spells.every(e, "l", 2.4, dt):
				var la := Spells.aim(b, P) + randf_range(-0.12, 0.12)
				var gap := randf_range(0.42, 0.5)
				var ls := []
				for i in 5:
					var a := la + (i - 2) * gap
					ls.append(a)
					b.bullets.laser(P, a, 520.0, 7.0, 0.85, 0.7, 0)
				for a in ls:
					var dir := Vector2.from_angle(a)
					for k in 12:
						var q: Vector2 = P + dir * (34.0 + k * 34.0)
						if q.x < -6.0 or q.x > W + 6.0 or q.y > b.field_h + 6.0:
							break
						for s in [-1.0, 1.0]:
							var sb = b.bullets.add(q, dir.rotated(s * PI / 2.0) * 30.0 + dir * 10.0, 2 if k % 2 else 0, 0 if k % 2 else 3)
							Spells.hold(sb, 1.6)
							sb.acc = dir * 12.0
							sb.maxs = 60.0
			if Spells.every(e, "a", 0.95, dt):
				Spells.ring(b, P, 16, 48.0, randf() * TAU, 1, 4)
		"sat2":  # 想起「夜雾的幻影杀人鬼」：从蕾米莉亚心里读出来的咲夜。刀阵飞出来，停在半空，再一齐转头
			if Spells.every(e, "k", 2.2, dt):
				var kk: int = e.tm.get("kk", 0)
				e.tm["kk"] = kk + 1
				for lay in 3:
					for bl in Spells.ring(b, P, 12, 52.0 + lay * 34.0, kk * 0.13 + lay * 0.17, 3, [1, 6, 5][lay]):
						bl.tag = "sa"
						bl.go_spread = randf_range(-0.38, 0.38)
				Au.sfx("eknife", 2.0)
			if Spells.every(e, "a", 0.12, dt):
				var sw := sin(t * 0.8) * 1.1
				for s in [-1.0, 1.0]:
					Spells.shot(b, P, PI / 2.0 + s * (0.35 + absf(sw)), 74.0, 3, 1)
			if Spells.every(e, "r", 1.3, dt):
				Spells.ring(b, P, 17, 45.0, randf() * TAU, 0, 4)
		"sat3":  # 想起「二重黑死蝶」：蝴蝶成双地飞出去，到了半路又折回来，从另一边再飞过一次
			if Spells.every(e, "f", 1.0, dt):
				var fk: int = e.tm.get("fk", 0)
				e.tm["fk"] = fk + 1
				var fz := 1.0 if fk % 2 else -1.0
				for bl in Spells.ring(b, P, 18, 74.0, fz * t * 0.5, 5, 4 if fk % 2 else 0):
					bl.w = fz * 0.42
				for bl in Spells.ring(b, P, 12, 92.0, -fz * t * 0.4, 5, 1):   # 会折返的一层
					bl.acc = -bl.vel * 0.36
					bl.maxs = 92.0
			if Spells.every(e, "a", 0.15, dt):
				for s in [-1.0, 1.0]:
					Spells.shot(b, P, PI / 2.0 + s * (t * 0.9), 54.0, 2, 3 if s > 0 else 4)
			if Spells.every(e, "c", 2.4, dt):
				Spells.jitter(Spells.fan(b, P, Spells.aim(b, P), 7, 0.9, 72.0, 1, 4))
		"sat4":  # 心花「害怕相机的蔷薇」：蔷薇一朵朵打开，花瓣停住发抖，再散落
			if Spells.every(e, "rose", 2.9, dt):   # 一颗大大的心
				Spells.stamp(b, P + Vector2(randf_range(-30.0, 30.0), 10.0), [".33.33.", "3333333", "3333333", ".33333.", "..333..", "...3..."], Vector2.from_angle(Spells.aim(b, P) + randf_range(-0.55, 0.55)) * 44.0, 6.0, 0.4)
			if Spells.every(e, "r", 1.5, dt):
				var rk: int = e.tm.get("rk", 0)
				e.tm["rk"] = rk + 1
				var ro := randf() * TAU
				for i in 40:
					var a := TAU * i / 40.0
					var pet := absf(sin(a * 2.5))
					var rb = Spells.shot(b, P, ro + a, 30.0 + 34.0 * pet, 2, 0 if pet > 0.45 else 3)
					rb.w = 0.16 * (1.0 if rk % 2 else -1.0)
			if Spells.every(e, "g", 0.3, dt):   # 花茎和刺
				for s in [-1.0, 1.0]:
					var gb = Spells.shot(b, P, PI / 2.0 + s * (0.55 + 0.45 * sin(t * 0.7)), 66.0, 6, 2)
					gb.w = -s * 0.25
			if Spells.every(e, "f", 3.4, dt):   # 闪光灯：花瓣吓得停住，再朝你散开
				b.fx.burst(P, Color(1, 1, 1), 24, 70.0)
				for bl in Spells.ring(b, P, 16, 78.0, randf() * TAU, 4, 6):
					bl.tag = "sa"
					bl.go_spread = randf_range(-0.7, 0.7)
		"eir1":  # 天丸「壶中的天地」：弹幕围成一只壶把你关在里面，壶壁再朝里收拢；弹道都偏开中心
			if Spells.every(e, "pot", 4.0, dt):
				var c0: Vector2 = b.player.position
				c0 = Vector2(clampf(c0.x, 70.0, W - 70.0), clampf(c0.y, 150.0, b.field_h - 78.0))
				var z := -1.0 if randf() < 0.5 else 1.0
				for lay in 2:
					var rr := 88.0 + lay * 15.0
					for i in 26:
						var a := TAU * (i + lay * 0.5) / 26.0
						var p0 := c0 + Vector2.from_angle(a) * rr
						if p0.distance_to(b.player.position) < 34.0:   # 不贴着自机冒出来
							continue
						var bl = b.bullets.add(p0, Vector2.from_angle(a + PI + z * (0.42 if lay == 0 else -0.42)) * 30.0, 4 if lay == 0 else 2, 1 if lay == 0 else 0)
						Spells.hold(bl, 0.95 + lay * 0.75)
				b.fx.burst(c0, Color(0.6, 0.7, 1.0), 20, 90.0)
			if Spells.every(e, "a", 0.17, dt):
				for k in 4:
					Spells.shot(b, P, t * 1.15 + k * TAU / 4.0, 56.0, 2, 6 if k % 2 else 3)
			if Spells.every(e, "b", 1.9, dt):
				Spells.jitter(Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 62.0, 1, 4))
		"eir2":  # 天咒「阿波罗13」：火箭一枚枚升空，到了半路点燃下一级，炸成一圈；背后是红蓝两色的轨道
			if Spells.every(e, "r", 1.35, dt):
				for s in [-1.0, 1.0]:
					var rk = Spells.shot(b, P, PI / 2.0 + s * randf_range(0.25, 0.95), 74.0, 1, 0 if s < 0 else 1)
					rk.split = randf_range(0.9, 1.7)
					rk.split_n = 15
					rk.split_spread = TAU * 14.0 / 15.0
					rk.emit = 0.24
			if Spells.every(e, "a", 0.8, dt):
				var ek: int = e.tm.get("ek", 0)
				e.tm["ek"] = ek + 1
				var ez := 1.0 if ek % 2 else -1.0
				for bl in Spells.ring(b, P, 27, 48.0, ez * t * 0.45, 2, 0 if ek % 2 else 1):
					bl.w = ez * 0.16
			if Spells.every(e, "b", 2.2, dt):
				Spells.fan(b, P, Spells.aim(b, P), 4, 0.36, 84.0, 4, 6)
		"eir3":  # 秘术「天文密葬法」：一条条旋臂画出星图，停一下，整张星图一起散开
			if Spells.every(e, "g", 2.9, dt):
				var gk: int = e.tm.get("gk", 0)
				e.tm["gk"] = gk + 1
				var gz := 1.0 if gk % 2 else -1.0
				var go := randf() * TAU
				for arm in 9:
					for i in 10:
						var ga := go + arm * TAU / 9.0 + gz * i * 0.21
						var gp := P + Vector2.from_angle(ga) * (20.0 + i * 16.0)
						if gp.x < 2.0 or gp.x > W - 2.0 or gp.distance_to(b.player.position) < 34.0:
							continue
						var gb = b.bullets.add(gp, Vector2.from_angle(ga + gz * (1.15 - i * 0.05)) * (30.0 + i * 1.6), 4 if i % 3 == 0 else 0, [1, 5, 6, 4][gk % 4] if i % 3 else 6)
						Spells.hold(gb, 1.35 - i * 0.05)
				b.fx.burst(P, Color(0.6, 0.75, 1.0), 26, 70.0)
			if Spells.every(e, "a", 0.13, dt):
				Spells.shot(b, P, -t * 1.9, 60.0, 2, 0)
				Spells.shot(b, P, -t * 1.9 + PI, 60.0, 2, 0)
			if Spells.every(e, "b", 2.1, dt):
				Spells.jitter(Spells.fan(b, P, Spells.aim(b, P), 5, 0.75, 72.0, 5, 3))
		"eir4":  # 觉神「神代的记忆」：光柱从永琳身上往下分叉，长成一棵倒过来的树
			if Spells.every(e, "tree", 3.3, dt):
				var tips := [[P, PI / 2.0 + randf_range(-0.12, 0.12)]]
				for lv in 4:
					var nx := []
					var ln: float = [46.0, 58.0, 66.0, 260.0][lv]
					for q in tips:
						var tb: Vector2 = q[0] + Vector2.from_angle(q[1]) * ln
						b.bullets.laser(q[0], q[1], ln + 2.0, 6.0 - lv, 0.95 + lv * 0.16, 1.0, [1, 5, 2, 2][lv])
						if lv < 3:
							for s in [-1.0, 1.0]:
								nx.append([tb, q[1] + s * randf_range(0.26, 0.5) * (1.0 if lv < 2 else 0.7)])
							for bl in Spells.ring(b, tb, 7, 40.0, randf() * TAU, 0, [1, 5, 2][lv]):
								Spells.hold(bl, 1.1 + lv * 0.16)
					tips = nx
			if Spells.every(e, "a", 0.55, dt):
				Spells.ring(b, P, 14, 46.0, t * 0.8, 2, 2)
			if Spells.every(e, "b", 2.4, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.4, 66.0, 1, 3)
		"eir5":  # 禁药「蓬莱之药」：药瓶里冒出一层层彩色的泡泡，越飞越大圈，一圈正转一圈反转
			if Spells.every(e, "a", 0.5, dt):
				var hk: int = e.tm.get("hk", 0)
				e.tm["hk"] = hk + 1
				var hz := 1.0 if hk % 2 else -1.0
				for bl in Spells.ring(b, P, 25, 50.0, hk * 0.37, [0, 4, 2][hk % 3], [0, 3, 4, 1, 5, 2][hk % 6]):
					bl.w = hz * 0.24
			if Spells.every(e, "big", 2.6, dt):
				for bl in Spells.ring(b, P, 12, 34.0, randf() * TAU, 1, 6):
					bl.split = 1.9
					bl.split_n = 3
					bl.split_spread = 0.9
			if Spells.every(e, "b", 1.2, dt):
				Spells.jitter(Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 80.0, 6, 0))
		"kagu4":  # 难题「龙颈之玉」：五色的宝玉一字排开，光柱落下之前宝玉先炸开
			if Spells.every(e, "a", 2.7, dt):
				var shift := randf_range(-16.0, 16.0)
				var order := range(5)
				order.shuffle()
				for k in 5:
					var jp := Vector2(20.0 + k * 40.0 + shift, 40.0 + 16.0 * sin(k * 1.3 + t))
					var jc: int = [0, 1, 2, 7, 4][k]
					var wt: float = 0.8 + order[k] * 0.2
					b.fx.burst(jp, BulletLayer.COLORS[jc], 12, 20.0)
					b.bullets.laser(jp, PI / 2.0 + randf_range(-0.1, 0.1), 520.0, 7.0, wt + 0.3, 0.7, jc)
					for bl in Spells.ring(b, jp, 13, 46.0, randf() * TAU, 2, jc):
						Spells.hold(bl, wt)
					Spells.hold(b.bullets.add(jp, Vector2.from_angle(Spells.aim(b, jp)) * 60.0, 1, jc), wt)
			if Spells.every(e, "b", 0.2, dt):
				for k in 2:
					Spells.shot(b, P, t * 1.5 + k * PI, 50.0, 4, int(t * 2.0) % 7)
		"smi4":  # 超能力「念力传送」：人突然不见，留下一圈卡牌；卡牌停一会儿，再朝你飞来
			if Spells.every(e, "tp", 1.7, dt):
				var pc := Color(0.75, 0.55, 1.0)
				b.fx.burst(P, pc, 24, 40.0)
				for i in 14:
					var card = Spells.shot(b, P, TAU * i / 14.0 + t, 62.0, 6, 4 if i % 2 else 5)
					card.tag = "sa"
					card.spd = 66.0
					card.go_spread = randf_range(-0.75, 0.75)
				var nx := randf_range(34, W - 34)
				if absf(nx - P.x) < 36.0:
					nx = W - nx
				e.pos = Vector2(nx, randf_range(46, 100))
				e.target = e.pos
				P = e.pos
				b.fx.burst(P, pc, 24, 40.0)
				Au.sfx("smoke", -4.0)
				var o := randf() * TAU
				for layer in 3:
					for bl in Spells.ring(b, P, 14, 38.0 + layer * 12.0, o + layer * 0.15, [4, 0, 2][layer], [3, 6, 4][layer]):
						Spells.hold(bl, 0.35)
			if Spells.every(e, "b", 0.16, dt):
				b.bullets.add(Vector2(randf_range(4, W - 4), -4), Vector2(randf_range(-8, 8), randf_range(44, 62)), 0, 4)
		"san4":  # 开海「摩西之奇迹」：海水从两边落下，中间分开一条会移动的路；早苗跟着路走
			var c := W / 2.0 + 54.0 * sin(t * 0.5) * minf(1.0, t / 3.0)
			e.target = Vector2(c, 66.0)
			if Spells.every(e, "sea", 0.2, dt):
				var half := maxf(28.0, 60.0 - t * 14.0)
				var row: int = e.tm.get("row", 0)
				e.tm["row"] = row + 1
				var x := 3.0 + (row % 2) * 6.0
				while x < W:
					if absf(x - c) > half:
						b.bullets.add(Vector2(x, -4), Vector2(0, 66), 2, 5 if (row / 4) % 2 else 1)
					x += 12.0
				for s in [-1.0, 1.0]:   # 路的两边是翻起的白浪
					b.bullets.add(Vector2(c + s * half, -4), Vector2(0, 66), 0, 6)
			if Spells.every(e, "b", 1.5, dt):
				Spells.jitter(Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 58.0, 4, 2))
			if Spells.every(e, "c", 3.2, dt):
				Spells.ring(b, P, 16, 40.0, randf() * TAU, 1, 2)
		"yuk4":  # 幻巢「飞光虫之巢」：隙间一道道张开，飞光虫成群涌出，拐着弯扑过来
			if not e.tm.has("nests"):
				e.tm["nests"] = []
			var nests: Array = e.tm["nests"]
			if Spells.every(e, "n", 0.68, dt):
				var np := Vector2(randf_range(14, W - 14), randf_range(24, 130))
				nests.append([np, 0.0, 1.0 if randf() < 0.5 else -1.0, randi() % 2])
				b.fx.burst(np, Color(0.8, 0.5, 1.0), 16, 24.0)
			for n in nests:
				n[1] += dt
				if n[1] > 0.55 and fmod(n[1], 0.07) < dt:
					var na: float = Spells.aim(b, n[0]) - n[2] * 0.75 + randf_range(-0.08, 0.08)
					var bug = Spells.shot(b, n[0], na, 84.0, 2, 3 if n[3] else 1)
					bug.w = n[2] * 0.62
				elif n[1] <= 0.55 and fmod(n[1], 0.06) < dt:   # 出虫之前先亮一会儿
					b.fx.spark(n[0] + Vector2(randf_range(-8, 8), randf_range(-3, 3)), Color(0.85, 0.6, 1.0))
			e.tm["nests"] = nests.filter(func(n): return n[1] < 1.25)
			if Spells.every(e, "a", 0.85, dt):
				Spells.ring(b, P, 16, 44.0, t * 0.7, 5, 4)
			if Spells.every(e, "c", 2.6, dt):
				Spells.ring(b, P, 10, 30.0, randf() * TAU, 1, 6)
		# ---------------------------------------------------------------- 精英的候补符卡（v0.28）
		"rumia2":  # 暗符「境界线」：左右两排光弹交叉划下，像一条条合拢又分开的线
			if Spells.every(e, "a", 0.95, dt):
				var rk: int = e.tm.get("k", 0)
				e.tm["k"] = rk + 1
				for s in [-1.0, 1.0]:
					for i in 11:
						var bl = Spells.shot(b, P, PI / 2.0 + s * (0.12 + i * 0.13), 74.0 - i * 2.4, 2, [1, 2, 0][rk % 3])
						bl.w = -s * 0.34
			if Spells.every(e, "b", 1.9, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.7, 62.0, 1, 0)
			if Spells.every(e, "c", 1.4, dt):
				Spells.ring(b, P, 12, 34.0, randf() * TAU, 0, 4)
		"dai2":  # 妖精「湖上的轮舞」：一圈圈花瓣先张开，再打着旋落到湖面上
			if Spells.every(e, "a", 1.1, dt):
				var do2 := randf() * TAU
				var dk: int = e.tm.get("k", 0)
				e.tm["k"] = dk + 1
				for k in 6:
					for i in 5:
						var bl = Spells.shot(b, P, do2 + k * TAU / 6.0 + (i - 2) * 0.1, 58.0 - absf(i - 2) * 9.0, 2 if i != 2 else 4, 2 if dk % 2 else 5)
						bl.w = 0.5 if dk % 2 else -0.5
						bl.acc = Vector2(0, 14.0)
			if Spells.every(e, "b", 0.34, dt):
				Spells.jitter([Spells.shot(b, P, PI / 2.0 + sin(t * 1.7) * 1.1, 58.0, 0, 6)])
			if Spells.every(e, "c", 1.8, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.7, 74.0, 2, 5)
		"mei2":  # 彩符「极彩台风」：七色的雨点先被卷起来，再斜着刮下来
			if Spells.every(e, "hat", 3.0, dt):   # 帽子上那颗星
				Spells.stamp(b, P + Vector2(randf_range(-30.0, 30.0), 10.0), ["...7...", "..777..", "7777777", ".77777.", ".77777.", "77...77"], Vector2.from_angle(Spells.aim(b, P) + randf_range(-0.55, 0.55)) * 46.0, 6.0, 0.4)
			if Spells.every(e, "a", 0.065, dt):
				var ca := t * 4.2
				var cr := 16.0 + 10.0 * sin(t * 1.1)
				for k in 2:
					var cv := Vector2.from_angle(ca + k * PI)
					var bl = b.bullets.add(P + cv * cr, cv.rotated(1.1) * randf_range(26.0, 44.0), 2, int(t * 5.0 + k * 3) % 7)
					bl.acc = Vector2(sin(t * 0.7) * 14.0, 26.0)
					bl.maxs = 74.0
			if Spells.every(e, "b", 2.1, dt):
				Spells.ring(b, P, 14, 44.0, randf() * TAU, 1, int(t) % 7)
			if Spells.every(e, "c", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.6, 76.0, 4, 5)
		"pat2":  # 木符「风灵的角笛」：绿色的风从两边交替吹来，中间留着能钻过去的空隙
			if Spells.every(e, "a", 1.2, dt):
				var ws := 1.0 if int(e.tm.get("s", 0)) % 2 else -1.0
				e.tm["s"] = int(e.tm.get("s", 0)) + 1
				var hole := randi_range(4, 16)
				for i in 21:
					if i >= hole - 1 and i <= hole + 2:
						continue
					var bl = b.bullets.add(Vector2(-4.0 if ws > 0 else W + 4.0, 24.0 + i * (b.field_h - 60.0) / 21.0), Vector2(ws * randf_range(50, 58), randf_range(10, 20)), 2, 2)
					bl.w = ws * 0.06
			if Spells.every(e, "b", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.9, 64.0, 2, 5)
			if Spells.every(e, "c", 2.4, dt):
				Spells.ring(b, P, 18, 38.0, randf() * TAU, 0, 2)
			if Spells.every(e, "d", 0.26, dt):   # 角笛吹出来的叶子
				for m in 2:
					Spells.shot(b, P, t * 1.4 + PI * m, 50.0, 8, 2 if m else 7)
		"tewi2":  # 兔符「开运大纹」：两组弧线正反交错，在中间织出吉祥的花纹
			if Spells.every(e, "a", 0.16, dt):
				for s in [-1.0, 1.0]:
					for k in 3:
						var bl = Spells.shot(b, P, s * t * 0.9 + k * TAU / 3.0, 56.0, 0, 3 if s > 0 else 6)
						bl.w = s * 0.38
			if Spells.every(e, "b", 1.6, dt):
				for bl in Spells.fan(b, P, Spells.aim(b, P), 3, 0.7, 70.0, 1, 3):
					bl.bounce = 1
		"rei2":  # 散符「真实之月」：圆圆的弹幕飞到一半突然消失，过一会儿在前面重新出现
			if Spells.every(e, "a", 1.05, dt):
				var mo := randf() * TAU
				var mk: int = e.tm.get("k", 0)
				e.tm["k"] = mk + 1
				for bl in Spells.ring(b, P, 24, 72.0, mo, 1 if mk % 2 else 0, 0 if mk % 2 else 4):
					bl.life = 0.75
				var moons: Array = e.tm.get_or_add("m", [])
				moons.append([P, mo, 0.0, mk % 2])
			var ms: Array = e.tm.get("m", [])
			for m in ms:
				m[2] += dt
				if m[2] >= 1.45:   # 重新出现：错开半格，先停一下再走
					for i in 24:
						var mv := Vector2.from_angle(m[1] + (i + 0.5) * TAU / 24.0)
						var mp: Vector2 = m[0] + mv * 92.0
						if mp.distance_to(b.player.position) > 30.0:
							Spells.hold(b.bullets.add(mp, mv * 52.0, 1 if m[3] else 0, 6), 0.35)
			e.tm["m"] = ms.filter(func(m): return m[2] < 1.45)
			if Spells.every(e, "b", 0.3, dt):
				Spells.jitter([Spells.shot(b, P, Spells.aim(b, P) + randf_range(-0.5, 0.5), 66.0, 2, 0)])
			if Spells.every(e, "moon", 2.6, dt):   # 真正的那一轮：一弯月牙整个飘下来
				var mv := Vector2.from_angle(Spells.aim(b, P) + randf_range(-0.8, 0.8)) * 44.0
				for i in 13:
					var ma := PI * 0.5 + PI * i / 12.0
					b.bullets.add(P + Vector2.from_angle(ma) * 19.0, mv, 0, 7)
					if i > 0 and i < 12:
						b.bullets.add(P + Vector2(cos(ma) * 10.0, sin(ma) * 19.0), mv, 0, 7)
		"koa2":  # 魔符「恶作剧的代价」：扔出去的大玉在墙上弹来弹去，一路洒下小弹
			if Spells.every(e, "a", 1.35, dt):
				for s in [-1.0, 1.0]:
					var bl = b.bullets.add(P, Vector2(s * randf_range(56, 74), randf_range(30, 40)), 1, 0)
					bl.bounce = 4
					bl.split = randf_range(2.2, 2.8)
					bl.split_n = 8
					bl.split_spread = TAU * 7.0 / 8.0
			if Spells.every(e, "b", 0.95, dt):
				Spells.ring(b, P, 16, 46.0, t * 0.8, 2, 4)
				Spells.ring(b, P, 16, 36.0, -t * 0.6, 14, 3)
			if Spells.every(e, "c", 1.9, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.4, 72.0, 6, 3)
			if Spells.every(e, "d", 0.34, dt):
				Spells.shot(b, P, t * 2.4, 52.0, 6, 0)
				Spells.shot(b, P, t * 2.4 + PI, 52.0, 6, 6)
		"mys2":  # 夜雀「午夜的合唱指挥」：左右两个声部轮流唱，音符排成波浪落下来
			if Spells.every(e, "a", 0.55, dt):
				var yk2: int = e.tm.get("k", 0)
				e.tm["k"] = yk2 + 1
				var hs := 1.0 if yk2 % 2 else -1.0
				for i in 9:
					var bl = b.bullets.add(Vector2(W / 2.0 + hs * (4.0 + i * 11.5), 10.0 + 9.0 * sin(i * 0.9 + t)), Vector2(-hs * 9.0, 56.0), 2 if i % 2 else 0, 3 if hs > 0 else 4)
					Spells.hold(bl, i * 0.045)
			if Spells.every(e, "b", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 1.0, 66.0, 5, 1)
			if Spells.every(e, "z1", 1.2, dt):   # 合唱的尾音
				Spells.ring(b, P, 18, 42.0, t * 0.6, 11, 6 if fmod(t, 2.4) < 1.2 else 3)
		"chen2":  # 鬼符「青鬼赤鬼」：红蓝两团鬼火滚下来，到一半炸成花
			if Spells.every(e, "a", 1.9, dt):
				for s in [-1.0, 1.0]:
					var cc: Vector2 = P + Vector2(s * 34.0, 6.0)
					var gv := Vector2(s * randf_range(4, 20), randf_range(46, 58))
					for i in 10:
						var gb = b.bullets.add(cc + Vector2.from_angle(i * TAU / 10.0) * 13.0, gv, 1 if i % 2 == 0 else 0, 0 if s > 0 else 1)
						gb.split = randf_range(1.9, 2.1)
						gb.split_n = 2
						gb.split_spread = 2.0 + 0.2 * i
			if Spells.every(e, "b", 0.85, dt):
				Spells.ring(b, P, 14, 48.0, -t * 0.9, 2, 4)
		"you2":  # 剑伎「樱花闪闪」：妖梦横着一闪而过，刀痕变成樱花慢慢飘散
			if Spells.every(e, "d", 1.75, dt):
				var yx := W - 26.0 if P.x < W / 2.0 else 26.0
				var np2 := Vector2(yx, randf_range(48, 110))
				b.fx.burst(P, Color(1, 0.8, 0.9), 18, 30.0)
				for i in 22:
					var q := P.lerp(np2, i / 21.0)
					for k in 2:
						Spells.hold(b.bullets.add(q, Vector2.from_angle(PI / 2.0 + randf_range(-0.9, 0.9)) * randf_range(34, 66), 5 if k else 0, 3 if k else 6), 0.4 + i * 0.012)
				e.pos = np2
				e.target = np2
				Au.sfx("smoke", -4.0)
			if Spells.every(e, "b", 1.2, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.6, 76.0, 3, 5)
		"kog2":  # 化符「遗忘之伞的夜行列车」：一列列伞从两边穿过去，车与车之间留着站台
			if Spells.every(e, "tr", 1.3, dt):
				var ts := 1.0 if randf() < 0.5 else -1.0
				var ty := randf_range(110.0, b.field_h - 40.0)
				var tc: int = [1, 4, 5][randi() % 3]
				b.fx.burst(Vector2(6.0 if ts > 0 else W - 6.0, ty), Color(0.6, 0.8, 1.0), 12, 20.0)
				for i in 13:
					for r2 in 2:
						var tb = b.bullets.add(Vector2(-4.0 if ts > 0 else W + 4.0, ty + r2 * 13.0), Vector2(ts * 78.0, -4.0 if ts > 0 else 4.0), 6 if i % 4 else 1, tc)
						Spells.hold(tb, 0.5 + i * 0.13)
			if Spells.every(e, "a", 0.9, dt):
				Spells.ring(b, P, 15, 46.0, t * 0.7, 2, 5)
			if Spells.every(e, "b", 1.8, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 64.0, 1, 1)
		"kom2":  # 投钱「过夜的钱不留」：一把把铜钱抛上去，叮叮当当落下来
			if Spells.every(e, "a", 0.8, dt):
				var cx2 := randf_range(-0.5, 0.5)
				for i in 13:
					var cb = Spells.shot(b, P, -PI / 2.0 + cx2 + (i - 6) * 0.15, 56.0 + randf_range(-10, 10), 0 if i % 3 else 1, 2 if i % 2 else 6)
					cb.acc = Vector2(0, 58.0)
					cb.maxs = 92.0
			if Spells.every(e, "b", 1.3, dt):
				for i in 6:
					Spells.hold(Spells.shot(b, P, Spells.aim(b, P), 82.0, 0, 0), i * 0.09)
			if Spells.every(e, "c", 2.2, dt):
				Spells.ring(b, P, 24, 40.0, randf() * TAU, 13, 4)
			if Spells.every(e, "z4", 1.2, dt):   # 滚了一地的钱
				Spells.ring(b, P, 16, 46.0, t * 0.6, 12, 7)
		"aya2":  # 疾风「风神少女」：左右飞快地来回，身后留下一道道风刃
			if Spells.every(e, "crow", 2.8, dt):   # 一只大乌鸦跟着她
				Spells.stamp(b, P + Vector2(randf_range(-30.0, 30.0), 10.0), ["4.....4", "44.4.44", "4444444", ".44744.", "..444..", "...0..."], Vector2.from_angle(Spells.aim(b, P) + randf_range(-0.55, 0.55)) * 52.0, 6.0, 0.4)
			var ax := W / 2.0 + 74.0 * sin(t * 1.5)
			e.pos = Vector2(move_toward(P.x, ax, 220.0 * dt), 58.0 + 12.0 * sin(t * 3.0))
			e.target = e.pos
			if Spells.every(e, "a", 0.13, dt):
				var av := signf(cos(t * 1.5))
				for k in 2:
					var bl = Spells.shot(b, P, PI / 2.0 + av * (0.5 + k * 0.5), 60.0 + k * 10.0, 2, 2 if k else 5)
					bl.w = -av * 0.22
			if Spells.every(e, "b", 1.35, dt):
				Spells.fan(b, P, Spells.aim(b, P), 7, 1.2, 70.0, 3, 6)
			if Spells.every(e, "c", 0.9, dt):   # 卷起来的旋风：一圈叶子，方向跟着她换
				for bl in Spells.ring(b, P, 14, 44.0, t, 12, 2):
					bl.w = signf(cos(t * 1.5)) * 0.3
		"nit2":  # 洪水「泥泞泛滥」：两股水流从两边涌下来，在中间交汇、漫开
			if Spells.every(e, "a", 0.09, dt):
				for s in [-1.0, 1.0]:
					var wb = b.bullets.add(Vector2(W / 2.0 + s * 92.0, 20.0), Vector2(-s * (14.0 + 22.0 * absf(sin(t * 0.8))), 64.0).rotated(randf_range(-0.12, 0.12)), 0, 1 if s > 0 else 5)
					wb.w = s * 0.1
			if Spells.every(e, "b", 1.7, dt):
				Spells.ring(b, P, 16, 42.0, randf() * TAU, 1, 1)
			if Spells.every(e, "c", 1.2, dt):
				Spells.jitter(Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 70.0, 2, 6))
		"ran2":  # 幻神「饭纲权现降临」：四色的弹环一重接一重，方形的结界夹在中间
			if Spells.every(e, "a", 0.65, dt):
				var rk2: int = e.tm.get("k", 0)
				e.tm["k"] = rk2 + 1
				var rc: int = [0, 1, 6, 4][rk2 % 4]
				if rk2 % 4 == 3:
					Spells.square(b, P, 7, 34.0, t, 6, rc)
				else:
					for bl in Spells.ring(b, P, 20, 40.0 + 10.0 * (rk2 % 4), t * 0.5, [2, 1, 0][rk2 % 4], rc):
						bl.w = 0.16 if rk2 % 2 else -0.16
			if Spells.every(e, "b", 0.2, dt):
				for k in 2:
					Spells.shot(b, P, t * 1.9 + k * PI, 62.0, 2, 0 if k else 1)
			if Spells.every(e, "c", 2.6, dt):
				Spells.fan(b, P, Spells.aim(b, P), 7, 0.9, 72.0, 5, 3)
		"sui2":  # 萃鬼「天手力男投」：把石头萃成一大块抡圆了扔过来，落地碎成一地
			if Spells.every(e, "a", 2.3, dt):
				var ra := Spells.aim(b, P) + randf_range(-0.25, 0.25)
				b.fx.burst(P, Color(1, 0.7, 0.4), 26, 40.0)
				b.shake = maxf(b.shake, 0.15)
				for layer in 3:
					var nl := [1, 7, 13][layer] as int
					for i in nl:
						var ro := Vector2.from_angle(i * TAU / nl) * layer * 11.0
						var rb = b.bullets.add(P + ro, Vector2.from_angle(ra) * 84.0, 1, 0 if layer == 2 else 6)
						Spells.hold(rb, 0.7)
						rb.split = 2.6 + randf() * 0.25
						rb.split_n = 3
						rb.split_spread = TAU * 2.0 / 3.0
			if Spells.every(e, "b", 0.11, dt):
				Spells.shot(b, P, t * 2.3, 54.0, 2, 4)
				Spells.shot(b, P, -t * 2.3 + PI, 54.0, 2, 3)
			if Spells.every(e, "c", 1.5, dt):
				Spells.ring(b, P, 14, 40.0, randf() * TAU, 0, 0)

		# ---- Last Word（异变等级 3 以上，第三章和终章的 Boss 最后多放一张）
		"lwkag":  # 「蓬莱的树海」：五色的玉枝从天上长下来，长成之后向两边散成一片
			if Spells.every(e, "_a", 3.0, dt):
				var n: int = 5 if e.hp > e.max_hp * 0.5 else 6
				var off := randf_range(-12.0, 12.0)
				var c0 := randi() % 5
				for k in n:
					var x: float = W * (k + 0.5) / n + off
					var lean := randf_range(-0.22, 0.22)
					var steps := int(b.field_h * 0.9 / 13.0)
					for i in steps:
						var q := Vector2(x + sin(i * 0.33 + k) * 7.0 + lean * i * 5.0, 4.0 + i * 13.0)
						if q.x < 2.0 or q.x > W - 2.0:
							continue
						var at := 0.05 + i * 0.045
						var s := -1.0 if i % 2 else 1.0
						var bl = b.bullets.add(Vector2(-9, -9), Vector2(s * randf_range(9.0, 13.0), 12.0), 1 if i % 6 == 0 else 0, [0, 3, 5, 2, 4][(k + c0) % 5])
						Spells.hold(bl, at + maxf(0.35, 1.75 - i * 0.02))
						bl.acc = Vector2(s * 7.0, 11.0)
						bl.maxs = 46.0
						lay(e, bl, q, at)
			lay_tick(e, dt)
			if Spells.every(e, "b", 1.5, dt):
				Spells.ring(b, P, 18, 48.0, randf() * TAU, 4, 6)
		"lweir":  # 「天网蛛网捕蝶之法」：张开一张蛛网，网丝收紧之后，关在里面的蝴蝶四散飞走
			if Spells.every(e, "_a", 3.1, dt):
				var c := Vector2(randf_range(60.0, W - 60.0), b.field_h * randf_range(0.3, 0.42))
				var a0 := randf() * TAU
				for k in 8:
					b.bullets.laser(c, a0 + k * TAU / 8.0, 460.0, 4.5, 1.2, 1.3, 6 if k % 2 else 5)
				for rr in 4:
					var rad := 34.0 + rr * 34.0
					for k in 8:   # 网丝：两根辐条之间的横丝，中间留一格
						var p0 := c + Vector2.from_angle(a0 + k * TAU / 8.0) * rad
						var p1 := c + Vector2.from_angle(a0 + (k + 1) * TAU / 8.0) * rad
						var m := 2 + rr
						for i in m:
							var q2 := p0.lerp(p1, (i + 1.0) / (m + 1.0))
							if q2.x < 1.0 or q2.x > W - 1.0 or q2.y > b.field_h or q2.distance_to(b.player.position) < 24.0:
								continue
							var wb = b.bullets.add(q2, (q2 - c).normalized() * (20.0 + rr * 4.0), 0, 6 if rr % 2 else 5)
							Spells.hold(wb, 1.5 + rr * 0.25)
							wb.acc = Vector2(0, 9.0)
							wb.maxs = 48.0
				for i in 22:   # 蝴蝶
					var fb = b.bullets.add(c, Vector2.from_angle(a0 + TAU * i / 22.0) * (46.0 if i % 2 else 34.0), 5, 3 if i % 2 else 4)
					Spells.hold(fb, 2.3)
					fb.w = 0.3 if i % 2 else -0.3
			if Spells.every(e, "b", 0.9, dt):
				Spells.fan(b, P, Spells.aim(b, P) + randf_range(-0.15, 0.15), 7, 1.1, 64.0, 2, 1)
		"lwyuk":  # 「深弹幕结界 -梦幻泡影-」：两层结界沿着四周合拢，再错着身穿过去；中间总有一小块空地，但会挪动
			if Spells.every(e, "_a", 2.4, dt):
				var ly: int = e.tm.get("k", 0)
				e.tm["k"] = ly + 1
				var ctr := Vector2(W / 2.0 + sin(ly * 1.3) * 26.0, b.field_h * 0.62 + cos(ly * 0.9) * 26.0)
				var half: bool = e.hp < e.max_hp * 0.5
				var sw := (0.5 if ly % 2 else -0.5)
				for lay2 in (3 if half else 2):
					var n2 := 44
					var s2: float = sw * (-1.0 if lay2 == 1 else 1.0) * (0.55 if lay2 == 2 else 1.0)
					for i in n2:
						var an := TAU * i / n2 + ly * 0.7
						var q3 := ctr + Vector2(cos(an) * 122.0, sin(an) * b.field_h * 0.42)
						q3 = Vector2(clampf(q3.x, 3.0, W - 3.0), clampf(q3.y, 3.0, b.field_h - 3.0))
						if q3.distance_to(b.player.position) < 30.0:
							continue
						var at2 := 0.02 + i * 0.022
						var dir := (ctr - q3).normalized().rotated(s2)
						var yb = b.bullets.add(Vector2(-9, -9), dir * 24.0, [0, 6, 2][ly % 3], [4, 1, 0, 3][(ly + lay2 * 2) % 4])
						Spells.hold(yb, 1.25 + lay2 * 0.4)
						yb.acc = dir * 16.0
						yb.maxs = 56.0
						lay(e, yb, q3, at2)
			lay_tick(e, dt)
			if Spells.every(e, "b", 0.17, dt):   # 梦幻泡影：蝴蝶左右打着旋飘下来
				for k in 2:
					var yf = Spells.shot(b, P, t * 1.7 * (1.0 if k else -1.0) + k * PI, 44.0, 5, 4 if k else 3)
					yf.w = 0.12 if k else -0.12
			if Spells.every(e, "c", 4.0, dt):   # 泡影：几个大泡，飘到一半破掉
				for bb in Spells.ring(b, P, 9, 38.0, randf() * TAU, 1, 6):
					bb.split = randf_range(1.8, 2.6)
					bb.split_n = 4
					bb.split_spread = TAU * 0.75

		# ---- Last Word（异变等级 6 以上，第二章的 Boss）
		"lwsak":  # 「收缩的世界」：同一把刀的过去和未来一起停在路上，然后一口气收拢着飞出去
			if Spells.every(e, "_a", 1.4, dt):
				var tk: int = e.tm.get("k", 0)
				e.tm["k"] = tk + 1
				var n := 15
				var base := Spells.aim(b, P) + (PI / n if tk % 2 else 0.0) + randf_range(-0.04, 0.04)
				for i in n:
					var an := base + TAU * i / n
					for j in 9:
						var q := P + Vector2.from_angle(an) * (22.0 + j * 27.0)
						if q.x < 2.0 or q.x > W - 2.0 or q.y < 2.0 or q.y > b.field_h - 2.0 or q.distance_to(b.player.position) < 22.0:
							continue
						var at := 0.04 + j * 0.05
						var kb = b.bullets.add(Vector2(-9, -9), Vector2.from_angle(an + (0.12 if tk % 2 else -0.12)) * (92.0 - j * 6.0), 3, 1 if tk % 2 else 5)
						Spells.hold(kb, 1.15)
						lay(e, kb, q, at)
			lay_tick(e, dt)
			if Spells.every(e, "b", 0.95, dt):
				Spells.ring(b, P, 20, 40.0, randf() * TAU, 0, 6)
		"lwrem":  # 红魔「绯红恶魔」：红色的光柱从地上冲起来，柱子散成蝙蝠一样的红蝶
			if Spells.every(e, "_a", 2.5, dt):
				var step := W / 4.0
				var x0 := randf_range(8.0, step - 8.0)
				for k in 4:
					var x := x0 + k * step
					b.bullets.laser(Vector2(x, b.field_h + 6.0), -PI / 2.0, b.field_h + 40.0, 13.0, 1.1, 0.5, 0)
					for i in 9:
						var q := Vector2(x, 34.0 + i * b.field_h / 9.6)
						var s := -1.0 if (i + k) % 2 else 1.0
						var rb = b.bullets.add(Vector2(-9, -9), Vector2(s * randf_range(20.0, 30.0), randf_range(8.0, 20.0)), 5 if i % 2 else 0, 0 if i % 3 else 3)
						rb.w = -s * 0.12
						Spells.hold(rb, 1.65)
						lay(e, rb, q, 1.45)
			lay_tick(e, dt)
			if Spells.every(e, "b", 1.5, dt):
				Spells.ring(b, P, 12, 44.0, t * 0.8, 1, 0)
			if Spells.every(e, "c", 0.2, dt):
				Spells.shot(b, P, t * 2.0, 62.0, 2, 4)
				Spells.shot(b, P, t * 2.0 + PI, 62.0, 2, 0)
		"lwfla":  # 秘弹「之后就一个人都没有了吗？」：看不见的手沿着四周跑，一路洒下往里飘的弹
			var peri: float = 2.0 * (W + b.field_h)
			for k in 3:
				if Spells.every(e, "r%d" % k, 0.085, dt):
					var u := fposmod((t * (150.0 + 14.0 * k) * (-1.0 if k == 1 else 1.0)) + peri * k / 3.0, peri)
					var q := Vector2(u, 0)
					if u > W:
						q = Vector2(W, u - W)
					if u > W + b.field_h:
						q = Vector2(W - (u - W - b.field_h), b.field_h)
					if u > 2.0 * W + b.field_h:
						q = Vector2(0, b.field_h - (u - 2.0 * W - b.field_h))
					if q.distance_to(b.player.position) < 34.0:
						continue
					var c := Vector2(W / 2.0, b.field_h * 0.55) + Vector2(sin(t * 0.7) * 44.0, cos(t * 0.5) * 60.0)
					var fb = b.bullets.add(q, (c - q).normalized().rotated(0.35 * (-1.0 if k == 1 else 1.0)) * 26.0, [0, 2, 4][k], [0, 3, 5][k])
					fb.acc = fb.vel * 0.35
					fb.maxs = 58.0
					Spells.hold(fb, 0.5)
			if Spells.every(e, "c", 2.4, dt):
				Spells.ring(b, P, 20, 50.0, randf() * TAU, 1, 0)
		"lwpat":  # 日月符「皇家钻戒」：日食的光环，缺口上那颗钻石一亮，光环就散开
			if Spells.every(e, "_a", 1.75, dt):
				var c := Vector2(randf_range(62.0, W - 62.0), b.field_h * randf_range(0.26, 0.5))
				var a0 := randf() * TAU
				var rad := 46.0
				for i in 44:
					var an := a0 + TAU * i / 44.0
					var q := c + Vector2.from_angle(an) * rad
					if q.distance_to(b.player.position) < 22.0 or q.x < 2.0 or q.x > W - 2.0:
						continue
					var rb = b.bullets.add(Vector2(-9, -9), Vector2.from_angle(an) * (30.0 if i % 2 else 46.0), 0 if i % 2 else 2, 0 if i % 2 else 1)
					Spells.hold(rb, 1.35)
					lay(e, rb, q, 0.03 + i * 0.018)
				var dp := c + Vector2.from_angle(a0) * rad   # 钻石
				b.bullets.laser(dp, a0, 420.0, 5.0, 1.3, 0.35, 6)
				b.bullets.laser(dp, a0 + PI, 420.0, 5.0, 1.3, 0.35, 6)
				for ly in 3:
					for i in 10:
						var db = b.bullets.add(Vector2(-9, -9), Vector2.from_angle(a0 + TAU * i / 10.0 + ly * 0.2) * (34.0 + ly * 14.0), 4 if ly else 1, 6)
						Spells.hold(db, 1.5)
						lay(e, db, dp, 0.75)
			lay_tick(e, dt)
			if Spells.every(e, "b", 0.2, dt):
				Spells.shot(b, P, t * 1.2, 52.0, 1, 0)
				Spells.shot(b, P, -t * 1.2 + PI, 52.0, 1, 1)
		"lwsat":  # 脑符「脑指纹」：一枚指纹印在屏幕上，纹路一圈圈转动，从断开的地方钻过去
			if Spells.every(e, "_a", 3.0, dt):
				var pk: int = e.tm.get("k", 0)
				e.tm["k"] = pk + 1
				var c := Vector2(W / 2.0 + randf_range(-28, 28), b.field_h * randf_range(0.46, 0.62))
				for r in 6:
					var rx := 20.0 + r * 21.0
					var ry := rx * 1.35
					var m := int(rx * 0.44) + 4
					var gap := randf() * TAU
					for i in m:
						var an := gap + 0.5 + (TAU - 1.0) * i / (m - 1.0)
						var q := c + Vector2(cos(an) * rx, sin(an) * ry + sin(an * 3.0) * 4.0)
						if q.x < 1.0 or q.x > W - 1.0 or q.y < 20.0 or q.y > b.field_h - 2.0 or q.distance_to(b.player.position) < 24.0:
							continue
						var s := 1.0 if (r + pk) % 2 else -1.0
						var tb = b.bullets.add(Vector2(-9, -9), Vector2(-sin(an) * rx, cos(an) * ry).normalized() * s * (22.0 + r * 3.0), 0, 3 if r % 2 else 4)
						tb.w = s * 0.55
						tb.acc = (q - c).normalized() * 9.0
						tb.maxs = 52.0
						Spells.hold(tb, 1.25 + r * 0.08)
						lay(e, tb, q, 0.04 + r * 0.09 + i * 0.006)
			lay_tick(e, dt)
			if Spells.every(e, "b", 1.35, dt):
				for hb in Spells.fan(b, P, Spells.aim(b, P), 7, 1.3, 56.0, 5, 3):
					hb.w = randf_range(-0.15, 0.15)
		"lwyyk":  # 「西行寺无余涅槃」：扇子一层层展开，蝴蝶顺着扇骨飞出去，再慢慢合上
			if Spells.every(e, "_f", 3.4, dt):
				var fk: int = e.tm.get("k", 0)
				e.tm["k"] = fk + 1
				var s := 1.0 if fk % 2 else -1.0
				for k in 9:   # 扇骨
					b.bullets.laser(P, PI / 2.0 + (k - 4) * 0.33, 460.0, 4.0, 1.2, 0.9, 3 if k % 2 else 4, s * 0.09)
			if Spells.every(e, "a", 0.42, dt):
				var ak: int = e.tm.get("ak", 0)
				e.tm["ak"] = ak + 1
				for bl in Spells.fan(b, P, PI / 2.0 + sin(t * 0.8) * 0.3, 19, 3.0, 46.0 + (ak % 3) * 9.0, 5, [3, 4, 1][ak % 3]):
					bl.w = 0.16 if ak % 2 else -0.16
			if Spells.every(e, "p", 0.2, dt):   # 飘落的樱花
				var pb = b.bullets.add(Vector2(randf() * W, -4), Vector2(randf_range(-10, 10), randf_range(34, 50)), 0, 3)
				pb.w = randf_range(-0.35, 0.35)
			if Spells.every(e, "c", 1.8, dt):
				Spells.ring(b, P, 11, 36.0, randf() * TAU, 1, 6)
		"lweik":  # 审判「有罪或无罪」：先看判哪一边有罪（红线那边），站到无罪的一边去
			if Spells.every(e, "sc", 3.8, dt):   # 一架天平，慢慢落下来
				Spells.stamp(b, P + Vector2(0, 30), ["....7....", ".7777777.", ".7..7..7.", "7.7.7.7.7", "666.7.111", "....7....", "..77777.."], Vector2.from_angle(Spells.aim(b, P)) * 40.0, 6.5, 0.4)
			if Spells.every(e, "_a", 2.9, dt):
				var side := 0 if randf() < 0.5 else 1
				e.tm["side"] = side
				e.tm["rain"] = 0.0
				Au.sfx("bell", -10.0, 0.0, 1.5)
				for k in 5:   # 预警线之后变成光柱
					b.bullets.laser(Vector2(side * W / 2.0 + 10.0 + k * 20.0, -6.0), PI / 2.0, b.field_h + 20.0, 11.0, 1.4, 0.55, 0)
				for i in 9:   # 无罪的一边：几颗慢慢落下的白弹
					var q := Vector2((1 - side) * W / 2.0 + 8.0 + (i % 5) * 21.0 + randf_range(-5, 5), -4.0 - i * 10.0)
					var wb = b.bullets.add(Vector2(q.x, -4.0), Vector2(0, randf_range(42, 60)), 1 if i % 4 == 0 else 0, 6)
					Spells.hold(wb, i * 0.16)
			if Spells.every(e, "b", 1.25, dt):
				var ek: int = e.tm.get("k", 0)
				e.tm["k"] = ek + 1
				for bl in Spells.ring(b, P, 27, 48.0, t * 0.4, 6, 4 if ek % 2 else 6):
					bl.w = 0.12 if ek % 2 else -0.12
			if Spells.every(e, "c", 0.32, dt):   # 悔悟棒：绕着转的一串
				for k in 4:
					Spells.shot(b, P, t * 1.5 + k * TAU / 4.0, 58.0, 2, 1)
		"lwsan":  # 大奇迹「八坂之神风」：一股股大风卷着弹打转，风向说变就变
			var gk := int(t / 2.6)
			var dirw := 1.0 if gk % 2 else -1.0
			if Spells.every(e, "a", 0.13, dt):
				for k in 7:
					var gb = Spells.shot(b, P, t * 1.4 * dirw + k * TAU / 7.0, 66.0, 2, 2 if k % 2 else 5)
					gb.w = dirw * 0.55
			if Spells.every(e, "_g", 2.6, dt):   # 阵风：两边各一排斜着刮过来
				var y0 := randf_range(0.0, 30.0)
				var fromx := -4.0 if gk % 2 else W + 4.0
				for i in 17:
					var wb = b.bullets.add(Vector2(fromx, y0 + i * b.field_h / 17.0), Vector2(18.0 if fromx < 0 else -18.0, 10.0), 1 if i % 3 == 0 else 0, 6)
					wb.acc = Vector2(26.0 if fromx < 0 else -26.0, 6.0)
					wb.maxs = 74.0
			if Spells.every(e, "c", 1.4, dt):
				for sb in Spells.ring(b, P, 16, 42.0, randf() * TAU, 4, 2):
					sb.w = -dirw * 0.3
		"lwsuw":  # 祟神「赤口大人」：白蛇一条条游过来，扭着身子横穿屏幕，再散成一片
			if Spells.every(e, "fl", 2.6, dt):   # 荷叶一样的圈
				Spells.flower(b, P, 6, 42, 50.0, t * 0.7, 0, 2)
			if Spells.every(e, "_a", 1.75, dt):
				var sk: int = e.tm.get("k", 0)
				e.tm["k"] = sk + 1
				var s := 1.0 if sk % 2 else -1.0
				var y1: float = clampf(b.player.position.y - randf_range(30.0, 150.0), 90.0, b.field_h - 70.0)
				var ph := randf() * TAU
				for i in 27:
					var q := Vector2(W / 2.0 - s * (W / 2.0 - 3.0) + s * i * 7.6, y1 + sin(i * 0.42 + ph) * 17.0 + i * 0.9)
					if q.x < 1.0 or q.x > W - 1.0:
						continue
					var at := 0.05 + i * 0.04
					var up := -1.0 if i % 4 == 0 else 1.0
					var nb = b.bullets.add(Vector2(-9, -9), Vector2(s * 10.0, up * randf_range(16.0, 24.0)), 1 if i == 25 else 0, 6 if i % 6 else 0)
					nb.acc = Vector2(0, up * 14.0)
					nb.maxs = 52.0
					Spells.hold(nb, at + 0.75)
					if q.distance_to(b.player.position) > 20.0:
						lay(e, nb, q, at)
			lay_tick(e, dt)
			if Spells.every(e, "b", 1.0, dt):
				Spells.ring(b, P, 15, 48.0, t, 2, 2)
			if Spells.every(e, "c", 1.9, dt):
				Spells.jitter(Spells.fan(b, P, Spells.aim(b, P), 6, 0.9, 66.0, 0, 0))

		# ---- Last Word（异变等级 9 以上，第一章的 Boss）
		"lwcir":  # 冰王「冰霜之王」：一朵朵大雪花在半空结成，结好之后六根枝一起碎开
			if Spells.every(e, "_a", 1.7, dt):
				var ck: int = e.tm.get("k", 0)
				e.tm["k"] = ck + 1
				var c := Vector2(W * (0.28 if ck % 2 else 0.72) + randf_range(-16, 16), b.field_h * randf_range(0.24, 0.5))
				var a0 := randf() * TAU
				for k in 6:
					var d := Vector2.from_angle(a0 + k * TAU / 6.0)
					for j in 6:
						var pts := [c + d * (9.0 + j * 9.0)]
						if j == 2 or j == 4:   # 小枝
							for s in [-1.0, 1.0]:
								pts.append(c + d * (9.0 + j * 9.0) + d.rotated(s * 1.05) * 10.0)
						for q in pts:
							if q.x < 2.0 or q.x > W - 2.0 or q.distance_to(b.player.position) < 22.0:
								continue
							var cb = b.bullets.add(Vector2(-9, -9), (d * 26.0).rotated(randf_range(-0.5, 0.5)) + Vector2(0, 14.0), 2 if pts.size() == 1 else 0, 5 if j % 2 else 6)
							cb.acc = Vector2(0, 14.0)
							cb.maxs = 62.0
							Spells.hold(cb, 1.0 + j * 0.05)
							lay(e, cb, q, 0.04 + j * 0.07)
			lay_tick(e, dt)
			if Spells.every(e, "b", 0.9, dt):
				Spells.ring(b, P, 16, 52.0, t * 0.7, 0, 1)
			if Spells.every(e, "c", 2.2, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.7, 72.0, 1, 5)
		"lwwak":  # 歌符「人鱼之歌」：一道道歌声像水波一样起伏着落下来，每道留一个缺口；气泡从两边飘进来
			if Spells.every(e, "_a", 1.4, dt):
				var vk: int = e.tm.get("k", 0)
				e.tm["k"] = vk + 1
				var gap := randf_range(34.0, W - 34.0)
				for i in 23:
					var x := 4.0 + i * (W - 8.0) / 22.0
					if absf(x - gap) < 25.0:
						continue
					var vb = b.bullets.add(Vector2(x, 0.0), Vector2(0, 40.0), 0, 5 if vk % 2 else 3)
					Spells.hold(vb, 0.05 + 0.55 * (0.5 + 0.5 * sin(x * 0.075 + vk * 1.7)))
			if Spells.every(e, "b", 0.8, dt):
				var s := 1.0 if randf() < 0.5 else -1.0
				var bb = b.bullets.add(Vector2(W / 2.0 - s * (W / 2.0 + 4.0), randf_range(0.35, 0.8) * b.field_h), Vector2(s * randf_range(24, 36), randf_range(-14, -4)), 1, 1)
				bb.w = -s * 0.12
			if Spells.every(e, "c", 1.5, dt):
				for rb in Spells.ring(b, P, 14, 46.0, randf() * TAU, 2, 4):
					rb.w = 0.2
		"lwali":  # 「猎奇剧团里的怪人」：一圈看不见的人偶围着舞台转，轮流开花
			if Spells.every(e, "a", 0.21, dt):
				var ak: int = e.tm.get("k", 0)
				e.tm["k"] = ak + 1
				var rad := 38.0 + 22.0 * sin(t * 0.6)
				var dp := P + Vector2.from_angle(ak * TAU * 3.0 / 8.0 + t * 0.3) * rad
				b.fx.spark(dp, Color(1, 0.8, 0.9))
				Spells.ring(b, dp, 10, 44.0, ak * 0.37, 2 if ak % 2 else 0, [0, 1, 3, 2][ak % 4])
			if Spells.every(e, "b", 2.6, dt):
				for bl in Spells.ring(b, P, 10, 50.0, randf() * TAU, 1, 6):
					bl.split = 1.3
					bl.split_n = 4
					bl.split_spread = 1.6
		"lwnar":  # 魔符「慈爱的地藏」：六尊地藏顶着雪排队走过，身后的雪越下越大
			if Spells.every(e, "_a", 1.9, dt):
				var nk: int = e.tm.get("k", 0)
				e.tm["k"] = nk + 1
				var s := 1.0 if nk % 2 else -1.0
				var y: float = randf_range(0.2, 0.62) * b.field_h
				for i in 4:   # 一尊：大弹做身子，上面一顶斗笠
					var c := Vector2(W / 2.0 - s * (W / 2.0 - 4.0), y + i * 3.0)
					var v := Vector2(s * 44.0, 7.0)
					var parts := [[Vector2.ZERO, 1, 6], [Vector2(0, 11), 1, 6], [Vector2(-10, -7), 2, 3], [Vector2(0, -10), 2, 3], [Vector2(10, -7), 2, 3]]
					for p in parts:
						var nb = b.bullets.add(c + p[0] * Vector2(0.9, 1.0), v, p[1], p[2])
						Spells.hold(nb, 0.5 + i * 0.95)
			if Spells.every(e, "s", 0.075, dt):   # 雪
				var sb = b.bullets.add(Vector2(randf() * W, -4.0), Vector2(randf_range(-12, 12), randf_range(34, 58)), 0, 6)
				sb.w = randf_range(-0.3, 0.3)
			if Spells.every(e, "c", 1.4, dt):
				Spells.ring(b, P, 16, 48.0, t * 0.5, 2, 2)
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 66.0, 1, 0)
		"lwyuu":  # 花符「四季同开的花田」：春夏秋冬四种花轮流开，花瓣数各不相同，边开边转
			if Spells.every(e, "a", 0.7, dt):
				var yk: int = e.tm.get("k", 0)
				e.tm["k"] = yk + 1
				var pet: int = [5, 8, 3, 6][yk % 4]
				var c: Vector2 = P if yk % 2 else Vector2(randf_range(40.0, W - 40.0), randf_range(50.0, b.field_h * 0.34))
				b.fx.burst(c, Color(1, 0.8, 0.9), 14, 26.0)
				var a0 := randf() * TAU
				var n := pet * 7
				for i in n:
					var an := TAU * i / n
					var r := 0.45 + 0.55 * absf(cos(an * pet / 2.0))
					if c.distance_to(b.player.position) < 50.0:
						continue
					var fb = b.bullets.add(c + Vector2.from_angle(a0 + an) * 5.0, Vector2.from_angle(a0 + an) * 58.0 * r, 2 if i % 7 else 5, [3, 2, 0, 6][yk % 4])
					fb.w = 0.14 if yk % 4 < 2 else -0.14
			if Spells.every(e, "c", 1.8, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.75, 72.0, 1, 3)
		"lwkei":  # 「日出国之天子」：太阳升到半空，光芒向四面八方转动，日冕一圈圈扩散
			var sun := Vector2(W / 2.0, 70.0)
			if Spells.every(e, "_a", 3.2, dt):
				var kk: int = e.tm.get("k", 0)
				e.tm["k"] = kk + 1
				var off := randf() * TAU
				for k in 11:
					b.bullets.laser(sun, off + k * TAU / 11.0, 460.0, 6.0, 1.2, 1.2, 0 if k % 2 else 7, 0.12 if kk % 2 else -0.12)
				b.fx.burst(sun, Color(1, 0.6, 0.3), 26, 40.0)
			if Spells.every(e, "b", 0.7, dt):
				var rk: int = e.tm.get("r", 0)
				e.tm["r"] = rk + 1
				Spells.ring(b, sun, 26, 46.0, rk * 0.11, 1 if rk % 3 == 0 else 0, 0 if rk % 2 else 7)
			if Spells.every(e, "c", 0.16, dt):
				for m in 2:
					Spells.shot(b, P, -t * 1.8 + PI * m, 58.0, 6, 7 if m else 0)
			if Spells.every(e, "d", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.6, 68.0, 1, 3)
		"lwsek":  # 飞头「第七个头」：七颗头绕着大圈飞，一边飞一边往回看
			if Spells.every(e, "fc", 3.4, dt):   # 她自己的脸：红发、蝴蝶结，朝你飘过来
				Spells.stamp(b, P + Vector2(0, 30), ["11..0..11", ".1100011.", "..00000..", ".0000000.", ".0.666.0.", ".06.6.60.", ".0666660.", "..66066.."], Vector2.from_angle(Spells.aim(b, P)) * 42.0, 6.5, 0.4)
			for k in 7:
				var an := t * 0.55 + k * TAU / 7.0
				var hp := Vector2(W / 2.0 + cos(an) * 78.0, 92.0 + sin(an) * 56.0)
				if Spells.every(e, "_s%d" % k, 0.06, dt):
					b.fx.spark(hp, Color(1, 0.3, 0.3))
				if Spells.every(e, "h%d" % k, 1.85 + k * 0.07, dt):
					Spells.fan(b, hp, Spells.aim(b, hp) + randf_range(-0.2, 0.2), 3, 0.42, 66.0, 2, 0)
				if Spells.every(e, "t%d" % k, 0.42, dt):
					var tb = b.bullets.add(hp, Vector2.from_angle(an + PI / 2.0) * 20.0 + Vector2(0, 24.0), 0, 1 if k % 2 else 4)
					tb.acc = Vector2(0, 7.0)
					tb.maxs = 54.0
			if Spells.every(e, "c", 2.0, dt):
				Spells.ring(b, P, 16, 44.0, randf() * TAU, 1, 0)
		"lwsmi":  # 纸符「ESP 卡手里剑」：一排排卡片背面朝上摆好，翻开的一瞬间朝你飞过来
			if Spells.every(e, "_a", 1.8, dt):
				var mk: int = e.tm.get("k", 0)
				e.tm["k"] = mk + 1
				var y: float = randf_range(40.0, b.field_h * 0.42)
				for i in 7:
					var c := Vector2(14.0 + i * (W - 28.0) / 6.0, y + sin(i * 1.1 + mk) * 14.0)
					if c.distance_to(b.player.position) < 36.0:
						continue
					var da := Spells.aim(b, c) + randf_range(-0.35, 0.35)
					for p in [Vector2(-5, -7), Vector2(5, -7), Vector2(-5, 0), Vector2(5, 0), Vector2(-5, 7), Vector2(5, 7)]:
						var mb = b.bullets.add(Vector2(-9, -9), Vector2.from_angle(da) * 74.0, 6, (i + mk) % 5)
						Spells.hold(mb, 1.0 + i * 0.07)
						lay(e, mb, c + p, 0.04 + i * 0.05)
			lay_tick(e, dt)
			if Spells.every(e, "b", 0.15, dt):
				for k in 2:
					Spells.shot(b, P, t * 1.6 + k * PI, 54.0, 0, 4 if k else 5)
			if Spells.every(e, "c", 1.9, dt):
				Spells.ring(b, P, 18, 46.0, randf() * TAU, 4, 3)
		"lwyos":  # 欲符「赚钱欲灵招来」：坟头一座座冒出鬼火，鬼火窜上去，再散着落下来
			if Spells.every(e, "cn", 4.2, dt):   # 一枚大铜钱，外圆内方
				Spells.stamp(b, P + Vector2(0, 30), ["..777..", ".7...7.", "7.000.7", "7.0.0.7", "7.000.7", ".7...7.", "..777.."], Vector2.from_angle(Spells.aim(b, P)) * 44.0, 7.0, 0.4)
			if Spells.every(e, "_a", 0.75, dt):
				var g := Vector2(randf_range(16.0, W - 16.0), b.field_h * randf_range(0.3, 0.6))
				if g.distance_to(b.player.position) > 46.0:
					b.fx.burst(g, Color(0.5, 0.8, 1.0), 14, 22.0)
					for i in 11:
						var gb = b.bullets.add(g, Vector2((i - 5) * 8.5, -52.0 + absi(i - 5) * 4.0), 1 if i % 5 == 0 else 0, 1 if i % 2 else 5)
						gb.acc = Vector2(0, 46.0)
						gb.maxs = 66.0
						Spells.hold(gb, 0.45)
			if Spells.every(e, "b", 1.1, dt):
				var ok: int = e.tm.get("k", 0)
				e.tm["k"] = ok + 1
				for rb in Spells.ring(b, P, 18, 48.0, randf() * TAU, 2, 4 if ok % 2 else 2):
					rb.w = 0.2 if ok % 2 else -0.2
			if Spells.every(e, "c", 1.9, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.8, 68.0, 6, 0)

## 让一颗弹在 at 秒后出现在 q（「红色的幻想乡」：大弹经过时才洒下来）
static func lay(e, bl, q: Vector2, at: float) -> void:
	if not e.tm.has("lay"):
		e.tm["lay"] = []
	e.tm["lay"].append([bl, q, at])

static func lay_tick(e, dt: float) -> void:
	if not e.tm.has("lay"):
		return
	for x in e.tm["lay"]:
		x[2] -= dt
		if x[2] <= 0.0 and x[0] != null:
			x[0].pos = x[1]
	e.tm["lay"] = e.tm["lay"].filter(func(x): return x[2] > 0.0)

## 爱心的形状，最宽处约为 1（心尖朝下）
static func _heart_pt(a: float) -> Vector2:
	return Vector2(16.0 * pow(sin(a), 3.0), -(13.0 * cos(a) - 5.0 * cos(2.0 * a) - 2.0 * cos(3.0 * a) - cos(4.0 * a))) / 16.0

## 一颗会涨大的爱心：n 颗弹，一开始半径 r，往外涨的速度 spd
static func _heart(b, pos: Vector2, rot: float, n: int, r: float, spd: float, shape: int, col: int, wait: float) -> void:
	for i in n:
		var p := _heart_pt(TAU * i / n).rotated(rot)
		var bl = b.bullets.add(pos + p * r, p * spd, shape, col)
		if wait > 0.0:
			Spells.hold(bl, wait)
