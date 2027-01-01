class_name SpellsElite2
## 第一、二章精英的第二张候补符卡（v0.56）。写法和 spells_elite.gd 一样；第一章的弹要少一些、慢一些。

const IDS := ["rumia3", "dai3", "let3", "wri3", "mys3", "kog3", "mei3", "pat3", "koa3", "saku5", "med3", "you3", "chen3", "kom3", "aya3", "nit3", "hin3"]

static func run(e, id: String, dt: float, b) -> void:
	var t: float = e.pt
	var P: Vector2 = e.pos
	var W: float = G.FIELD_W
	var H: float = b.field_h
	var pp: Vector2 = b.player.position
	match id:
		"rumia3":  # 月符「月亮光」：两道月光从左右慢慢合拢，停在你两边；月光之间撒下星屑
			if Spells.every(e, "_a", 4.6, dt):
				for s in [-1.0, 1.0]:
					var l = b.bullets.laser(P, PI / 2.0 + s * 1.35, 620.0, 9.0, 1.0, 2.6, 7, -s * 0.42, e)
					l.has_stop = true
					l.stop_a = PI / 2.0 + s * 0.3
			if Spells.every(e, "b", 0.7, dt):
				Spells.ring(b, P, 17, 48.0, randf() * TAU, 0, 1)
			if Spells.every(e, "c", 1.5, dt):
				Spells.fan(b, P, PI / 2.0 + randf_range(-0.12, 0.12), 4, 0.62, 58.0, 4, 7)
			if Spells.every(e, "z3", 0.24, dt):   # 月亮旁边的星屑
				for zm in 2:
					Spells.shot(b, P, t * 1.3 + TAU * zm / 2.0, 46.0, 4, 7 if zm else 6)
		"dai3":  # 妖精「湖面捉迷藏」：她的影子在湖面上东一下西一下地冒出来，每冒一次开一朵小花
			if Spells.every(e, "_a", 0.52, dt):
				var k: int = _n(e, "k")
				var at := Vector2(randf_range(22.0, W - 22.0), randf_range(36.0, H * 0.34))
				b.fx.burst(at, Color(0.6, 1.0, 0.7), 9, 16.0)
				var off := randf() * TAU
				for i in 16:
					var a := off + TAU * i / 16.0
					var bl = b.bullets.add(at + Vector2.from_angle(a) * 7.0, Vector2.from_angle(a) * (50.0 if i % 2 else 40.0), 2 if i % 2 else 0, [2, 3, 5][k % 3])
					Spells.hold(bl, 0.45)
			if Spells.every(e, "b", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 4, 0.75, 68.0, 1, 2)
		"let3":  # 冬符「花之凋零」：冰花一层层开满，停一下，花瓣一片一片往下掉
			if Spells.every(e, "sno", 3.1, dt):   # 堆好的雪人
				Spells.stamp(b, Vector2(randf_range(38.0, W - 38.0), P.y + 4.0), ["..44..", "..44..", ".6666.", ".6116.", ".6776.", "666666", "666666", ".6666."], Vector2(randf_range(-9.0, 9.0), 38.0), 6.0, 0.4)
			if Spells.every(e, "_a", 2.7, dt):
				var k: int = _n(e, "k")
				var off := randf() * TAU
				var c := P + Vector2([0.0, -44.0, 44.0][k % 3], 12.0)
				c.x = clampf(c.x, 40.0, W - 40.0)
				for i in 25:
					var a := off + TAU * i / 25.0
					var r := 16.0 + 26.0 * absf(sin((a - off) * 2.5))   # 五瓣
					var bl = b.bullets.add(c + Vector2.from_angle(a) * r, Vector2.from_angle(a) * 6.0, 2 if i % 3 else 0, 6 if k % 2 else 5)
					Spells.hold(bl, 0.6 + randf() * 0.9)
					if bl != null:
						bl.acc = Vector2(randf_range(-5.0, 5.0), 24.0)
						bl.maxs = 56.0
			if Spells.every(e, "b", 1.0, dt):
				Spells.ring(b, P, 12, 46.0, t * 0.6, 0, 1)
			if Spells.every(e, "c", 2.0, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.45, 68.0, 1, 1)
		"wri3":  # 蠢符「夜虫龙卷」：虫群绕着她卷成龙卷风，越转越散；风眼左右晃
			if Spells.every(e, "a", 0.12, dt):
				var a := t * 2.4
				for i in 6:   # 六股风，萤火一明一暗
					var bl = Spells.shot(b, P + Vector2.from_angle(a + TAU * i / 6.0) * 12.0, a + TAU * i / 6.0 + 0.7, 56.0, 0 if i % 2 else 2, 7 if i % 2 else 2)
					bl.w = -0.38
			if Spells.every(e, "b", 1.6, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.7, 62.0, 5, 2)
			if Spells.every(e, "c", 2.4, dt):
				Spells.ring(b, P, 10, 36.0, randf() * TAU, 1, 0)
		"mys3":  # 毒符「毒蛾的鳞粉」：毒蛾一只只横着飞过去，一路抖下鳞粉；鳞粉落得很慢，看准空档换位置
			if Spells.every(e, "big", 2.8, dt):   # 一只大毒蛾，扇着翅膀往下飘
				Spells.stamp(b, Vector2(randf_range(40.0, W - 40.0), P.y + 6.0), ["44...44", "4744474", ".44644.", "..464..", ".44644.", ".4.6.4."], Vector2(randf_range(-12.0, 12.0), 38.0), 6.0, 0.4)
			if Spells.every(e, "_a", 1.25, dt):
				var k: int = _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var f = b.bullets.add(Vector2(-6.0 if s > 0 else W + 6.0, randf_range(48.0, H * 0.36)), Vector2(s * 58.0, 5.0), 5, 4)
				if f != null:
					f.tag = "moth"
					f.go_spread = randf_range(0.0, 0.3)   # 下一次抖粉的时间
			for f: BulletLayer.Bullet in b.bullets.list.duplicate():
				if f.tag == "moth" and not f.dead and f.age > f.go_spread:
					f.go_spread += 0.36
					var bl = b.bullets.add(f.pos, Vector2(randf_range(-7.0, 7.0), 13.0), 0, 3 if randf() < 0.5 else 4)
					if bl != null:
						bl.acc = Vector2(0, 12.0)
						bl.maxs = 42.0
			if Spells.every(e, "b", 1.15, dt):
				Spells.ring(b, P, 20, 46.0, randf() * TAU, 5, 3)
			if Spells.every(e, "c", 2.1, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 66.0, 1, 0)
		"kog3":  # 光晕「唐伞惊吓闪光」：伞面先悄悄撑开停住，然后「哇！」地一下全弹出去
			if Spells.every(e, "_a", 2.3, dt):
				var k: int = _n(e, "k")
				var tilt := randf_range(-0.25, 0.25)
				for i in 9:   # 伞骨
					var a := PI / 2.0 + tilt + (i - 4) * 0.36
					for j in 5:
						var bl = b.bullets.add(P + Vector2.from_angle(a) * (12.0 + j * 8.0), Vector2.from_angle(a) * (52.0 + j * 5.0), 1 if j == 4 else 0, [1, 5][k % 2] if j < 4 else 4)
						Spells.hold(bl, 0.95)
				b.fx.burst(P, Color(0.8, 0.7, 1.0), 12, 26.0)
			if Spells.every(e, "_b", 2.3, dt):   # 伞骨之间补一圈雨点
				Spells.ring(b, P, 24, 40.0, randf() * TAU, 2, 1)
			if Spells.every(e, "c", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 2, 0.35, 66.0, 4, 3)
			if Spells.every(e, "z2", 0.2, dt):   # 伞外面的雨
				var zb = b.bullets.add(Vector2(randf_range(4.0, G.FIELD_W - 4.0), -4.0), Vector2(randf_range(-9.0, 9.0), 46.0), 2, 1 if randf() < 0.6 else 5)
				zb.w = 0.0
		"mei3":  # 虹符「彩虹的风铃」：七种颜色的弹帘顺着转、倒着转，像风铃一样来回摆
			if Spells.every(e, "a", 0.17, dt):
				var k: int = _n(e, "k")
				var a := sin(t * 0.55) * 3.6
				for i in 6:
					Spells.shot(b, P, a + TAU * i / 6.0, 58.0, 2, k % 7)
				if k % 2 == 0:
					for i in 4:
						Spells.shot(b, P, -a * 0.8 + TAU * i / 4.0, 44.0, 0, (k / 2 + 3) % 7)
			if Spells.every(e, "c", 2.4, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.6, 76.0, 1, 0)
		"pat3":  # 水符「水精公主」：水泡一串串冒出来，细细的水柱从泡泡之间射过
			if Spells.every(e, "_a", 2.0, dt):
				var a0 := Spells.aim(b, P) + randf_range(-0.12, 0.12)
				for i in 7:   # 一道朝着你，其余散在两边
					b.bullets.laser(P, a0 + (i - 3) * 0.4, 620.0, 6.0, 0.95, 0.5, 1 if i % 2 else 5, 0.0, e)
			if Spells.every(e, "b", 0.14, dt):
				var bl = Spells.shot(b, P + Vector2(randf_range(-18, 18), 0), PI / 2.0 + randf_range(-1.25, 1.25), randf_range(34.0, 58.0), 1, 1 if randf() < 0.6 else 5)
				bl.w = randf_range(-0.15, 0.15)
			if Spells.every(e, "c", 0.95, dt):
				Spells.ring(b, P, 22, 54.0, randf() * TAU, 0, 5)
				Spells.fan(b, P, Spells.aim(b, P), 2, 0.22, 74.0, 2, 1)
		"koa3":  # 催书「逾期未还的书」：借书单飞出去，在半路停住，又一齐飞回书架；来回两趟都要躲
			if Spells.every(e, "_a", 1.4, dt):
				var k: int = _n(e, "k")
				var off := randf() * TAU
				for i in 24:
					var f = Spells.shot(b, P, off + TAU * i / 24.0, 125.0 if i % 2 else 92.0, 6, [0, 4, 2][k % 3])
					if f != null:
						f.w = 0.35 if k % 2 else -0.35
						f.drag = 0.5
						f.tag = "loan"
			for f: BulletLayer.Bullet in b.bullets.list:
				if f.tag == "loan" and f.age > 2.3:
					f.tag = ""
					f.w = 0.0
					f.drag = 0.0
					f.life = 5.0
					f.vel = (P - f.pos).normalized() * 62.0
			if Spells.every(e, "b", 1.3, dt):
				Spells.fan(b, P, Spells.aim(b, P), 4, 0.8, 72.0, 1, 0)
			if Spells.every(e, "c", 0.11, dt):
				Spells.shot(b, P, t * 2.3, 54.0, 0, 3)
				Spells.shot(b, P, -t * 1.7, 46.0, 0, 6)
		"saku5":  # 幻在「钟表的残骸」：十二个钟点上各浮着一把刀，指针扫到哪个，哪个就飞出来
			if Spells.every(e, "_a", 0.2, dt):
				var k: int = _n(e, "k")
				for h in 2:   # 时针和分针，反着转
					var a := -PI / 2.0 + TAU * ((k if h == 0 else -k * 5) % 12) / 12.0
					var at := P + Vector2.from_angle(a) * 34.0
					var to := Spells.aim(b, at) if k % 4 == 0 and h == 0 else a
					for j in 3:
						var bl = b.bullets.add(at, Vector2.from_angle(to + (j - 1) * 0.3) * 74.0, 3, 1 if h == 0 else 6)
						Spells.hold(bl, 0.35)
			if Spells.every(e, "_t", 4.0, dt):   # 齿轮散架：一圈停在半空的刀，过一会儿才落
				for i in 9:
					var at := Vector2(14.0 + i * (W - 28.0) / 8.0, randf_range(50.0, 84.0))
					var bl = b.bullets.add(at, Vector2(0, 70.0), 3, 0)
					Spells.hold(bl, 0.8 + 0.08 * (i if randf() < 0.5 else 8 - i))
			if Spells.every(e, "b", 1.3, dt):
				Spells.ring(b, P, 14, 48.0, t, 0, 3)
		"med3":  # 毒符「忧郁之毒」：一团团毒雾飘过来就赖着不走，慢慢变淡；铃兰的弹从缝里穿过来
			if Spells.every(e, "_a", 1.15, dt):
				var a := Spells.aim(b, P) + randf_range(-0.9, 0.9)
				var d := randf_range(120.0, 210.0)
				for i in 9:
					var f = b.bullets.add(P, (Vector2.from_angle(a) * d + Vector2.from_angle(TAU * i / 9.0) * (22.0 if i else 0.0)) * 0.9, 1 if i % 3 == 0 else 0, 4 if i % 2 else 3)
					if f != null:
						f.drag = 0.95
						f.life = 5.0
			if Spells.every(e, "b", 0.95, dt):
				Spells.ring(b, P, 23, 50.0, randf() * TAU, 8, 6)
			if Spells.every(e, "c", 1.9, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.4, 76.0, 0, 6)
		"you3":  # 狱界剑「二百由旬之一闪」：先亮一道剑光，砍过去之后，剑痕上的弹向两边裂开
			if Spells.every(e, "_a", 1.7, dt):
				var k: int = _n(e, "k")
				var mid := Vector2(clampf(pp.x + randf_range(-30, 30), 30.0, W - 30.0), clampf(pp.y - randf_range(50.0, 110.0), 70.0, H - 70.0))
				var a := (0.5 if k % 2 else PI - 0.5) + randf_range(-0.22, 0.22)
				var dir := Vector2.from_angle(a)
				b.bullets.laser(mid - dir * 170.0, a, 340.0, 7.0, 0.85, 0.22, 6)
				for i in 15:
					var q := mid + dir * (i - 7) * 21.0
					if q.x < 2.0 or q.x > W - 2.0 or q.y < 24.0:
						continue
					for s in [-1.0, 1.0]:
						var bl = b.bullets.add(Vector2(-99, -99), dir.orthogonal() * s * (34.0 + (i % 3) * 8.0), 2, 3 if s > 0 else 6)
						Spells.hold(bl, 1.25)
						Spells2.lay(e, bl, q, 0.9)
			Spells2.lay_tick(e, dt)
			if Spells.every(e, "b", 1.1, dt):
				Spells.ring(b, P, 16, 52.0, t * 0.7, 0, 3)
			if Spells.every(e, "c", 2.0, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 78.0, 1, 2)
		"chen3":  # 仙符「凤凰展翅」：一对翅膀左右张开又扇下来，羽毛一根接一根
			if Spells.every(e, "_a", 2.3, dt):
				var k: int = _n(e, "k")
				for s in [-1.0, 1.0]:
					for i in 10:
						var u := i / 9.0
						var at := P + Vector2(s * (10.0 + u * 74.0), -26.0 * sin(u * PI * 0.8) + u * 14.0)
						at.x = clampf(at.x, 3.0, W - 3.0)
						for j in 2 - i % 2:
							var bl = b.bullets.add(at, Vector2.from_angle(PI / 2.0 + s * (0.42 - u * 0.5)) * (62.0 - j * 14.0), 2, [0, 3][(j + k) % 2])
							Spells.hold(bl, 0.3 + (u if k % 2 else 1.0 - u) * 0.55)
			if Spells.every(e, "b", 0.9, dt):
				Spells.ring(b, P, 12, 48.0, randf() * TAU, 0, 5)
			if Spells.every(e, "c", 2.4, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.4, 76.0, 1, 0)
		"kom3":  # 古雨「黄泉中有旅途之雨」：雨丝斜着下，风向慢慢变；雨里夹着渡钱
			if Spells.every(e, "a", 0.072, dt):
				var tilt := sin(t * 0.5) * 0.42
				var x := randf_range(-50.0, W + 50.0)
				if absf(x - W * (0.5 + 0.34 * sin(t * 0.37 + 1.0))) > 17.0:   # 雨里总有一道稀的地方，慢慢移动
					b.bullets.add(Vector2(x, 2.0), Vector2.from_angle(PI / 2.0 + tilt) * randf_range(58.0, 86.0), 2, 1 if randf() < 0.7 else 5)
			if Spells.every(e, "b", 1.5, dt):
				for bl in Spells.fan(b, P, Spells.aim(b, P), 5, 0.9, 62.0, 1, 3):
					bl.w = randf_range(-0.1, 0.1)
			if Spells.every(e, "c", 1.9, dt):
				Spells.ring(b, P, 22, 42.0, randf() * TAU, 0, 4)
			if Spells.every(e, "coin", 2.3, dt):   # 渡钱：外圆内方的一枚
				var v := Vector2.from_angle(Spells.aim(b, P) + randf_range(-0.7, 0.7)) * 46.0
				for i in 14:
					b.bullets.add(P + Vector2.from_angle(TAU * i / 14.0) * 14.0, v, 0, 7)
				for q in [Vector2(-4, -4), Vector2(4, -4), Vector2(-4, 4), Vector2(4, 4)]:
					b.bullets.add(P + q, v, 0, 7)
		"aya3":  # 岐符「天之八衢」：八条路笔直伸出去，走到岔口一齐拐弯；从路口中间穿过去
			if Spells.every(e, "_a", 1.2, dt):
				var k: int = _n(e, "k")
				var off := (k % 3) * TAU / 24.0 + randf_range(-0.05, 0.05)
				for i in 8:
					for j in 6:
						var f = Spells.shot(b, P, off + TAU * i / 8.0, 112.0 - j * 13.0, 2, 0 if k % 2 else 2)
						if f != null:
							f.tag = "fork"
							f.go_spread = PI / 2.0 if (i + j) % 2 else -PI / 2.0
			for f: BulletLayer.Bullet in b.bullets.list:
				if f.tag == "fork" and f.age > 1.15:
					f.tag = ""
					f.vel = f.vel.normalized().rotated(f.go_spread * 0.72) * 56.0
			if Spells.every(e, "b", 1.25, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.34, 88.0, 6, 6)
			if Spells.every(e, "c", 1.6, dt):
				Spells.ring(b, P, 16, 44.0, randf() * TAU, 0, 5)
		"nit3":  # 河童「妖怪黄瓜」：一根根大黄瓜横七竖八地滚下来，滚到半路啪地断成两截
			if Spells.every(e, "_a", 0.95, dt):
				var a := randf_range(0.0, PI)
				var at := Vector2(randf_range(26.0, W - 26.0), 16.0)
				var v := Vector2(randf_range(-9.0, 9.0), 56.0)
				var half := randf_range(0.9, 1.9)
				for i in 9:
					var u := (i - 4) * 6.0
					for s in [-1.0, 1.0]:
						if absf(i - 4) == 4 and s > 0:
							continue
						var f = b.bullets.add(at + Vector2.from_angle(a) * u + Vector2.from_angle(a).orthogonal() * s * (4.0 if absf(i - 4) < 4 else 0.0), v, 0, 2)
						if f != null:
							f.tag = "cuke"
							f.spd = half
							f.hold = Vector2.from_angle(a) * (16.0 if i >= 4 else -16.0)
			for f: BulletLayer.Bullet in b.bullets.list:
				if f.tag == "cuke" and f.age > f.spd:
					f.tag = ""
					f.vel += f.hold
					f.hold = Vector2.ZERO
			if Spells.every(e, "b", 1.0, dt):
				Spells.ring(b, P, 16, 52.0, t * 0.8, 2, 1)
			if Spells.every(e, "c", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 4, 0.8, 72.0, 1, 5)
		"hin3":  # 创符「流放人偶」：人偶一只接一只顺着弯弯的河漂下来，袖子里往两边洒厄运
			if Spells.every(e, "dl", 2.6, dt):   # 穿和服的纸人偶，端端正正地漂下来
				Spells.stamp(b, Vector2(randf_range(40.0, W - 40.0), P.y + 6.0), ["..6..", ".666.", "..6..", "00000", ".000.", ".000.", "00000"], Vector2(randf_range(-10.0, 10.0), 38.0), 6.0, 0.4)
			if Spells.every(e, "_a", 0.7, dt):
				var k: int = _n(e, "k")
				var f = b.bullets.add(Vector2(W * (0.28 if k % 2 else 0.72), 8.0), Vector2(0, 44.0), 1, 0 if k % 2 else 4)
				if f != null:
					f.tag = "doll"
					f.go_spread = 0.5
			for f: BulletLayer.Bullet in b.bullets.list.duplicate():
				if f.tag == "doll" and not f.dead:
					f.vel.x = cos(f.age * 1.5) * 44.0 * (1.0 if f.col == 0 else -1.0)
					if f.age > f.go_spread and f.pos.y < H * 0.72:
						f.go_spread += 0.62
						for s in [-1.0, 1.0]:
							b.bullets.add(f.pos, Vector2(s * 26.0, 18.0), 0, 3 if f.col == 0 else 4)
			if Spells.every(e, "b", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 72.0, 2, 2)
			if Spells.every(e, "c", 1.6, dt):
				for bl in Spells.ring(b, P, 14, 46.0, randf() * TAU, 0, 2):
					bl.w = 0.25

static func _n(e, key: String) -> int:
	var k: int = e.tm.get(key, 0)
	e.tm[key] = k + 1
	return k
