class_name BorrowB
## 借符的后二十种（前十二种在 borrow.gd）。h 是 Borrow 节点：h.its 放自己画的东西，h.t / h.dur 是剩余和总时间，h.lv 是格数，h.mul 是伤害加成。

static func _tg(h, p: Vector2):
	return h.b.shots.nearest(p, h.b.enemies.list)

static func _hit(h, p: Vector2, r: float, d: float) -> void:
	for e in h._alive():
		if e.pos.distance_to(p) < r + e.radius:
			e.hurt(d, h.b)

static func _sweep(h, p: Vector2, r: float) -> void:
	for bl in h.b.bullets.list:
		if not bl.dead and bl.pos.distance_squared_to(p) < r * r:
			h._eat(bl)

static func start(h) -> void:
	var b = h.b
	var k: int = h.lv
	var pp: Vector2 = b.player.position
	var es: Array = h._alive()
	match h.kind:
		"tide":
			for i in 1 + 2 * k:
				h.its.append({"y": b.field_h + 10.0 + i * 74.0, "hit": {}, "ph": i * 1.3})
			h._go(1.9 + 0.36 * 2 * k)
			Au.sfx("water", 2.0)
		"dolls":
			for i in 3 + 5 * k:
				h.its.append({"p": Vector2(12.0 + (i % 8) * 25.0 + (i / 8) * 9.0, b.field_h + 8.0 + (i / 8) * 26.0), "w": 0.0, "cd": randf() * 0.4})
			h._inv(1.6)
		"jizo":
			for i in k:
				h.its.append({"w": 0.1 + i * 0.5, "p": pp + Vector2(0, -60), "y": -40.0, "on": 0.0})
			h._inv(1.2 + 0.4 * k)
		"regalia":
			h._go([0.0, 2.2, 3.2, 4.4][k])
			for e in es:
				e.hurt([0.0, 210.0, 380.0, 640.0][k] * h.mul, b)
				b.fx.burst(e.pos, Color(0.8, 1.0, 0.95), 16, 34.0)
			for i in 3 + 3 * k:
				b.shots.spawn("orb", pp, Vector2.from_angle(TAU * i / (3 + 3 * k)) * 170.0, 46.0 * h.mul, {"homing": 6.0, "radius": 6.0, "life": 3.0, "src": "bomb"})
			h.ang = randf_range(-0.5, 0.5)
			Au.sfx("eknife", 4.0, 0.0, 0.7)
		"heads":
			for i in 1 + 2 * k:
				h.its.append({"p": pp, "a": TAU * i / (1 + 2 * k), "cd": 0.3 + i * 0.05})
			h._go([0.0, 3.0, 3.8, 4.6][k])
		"tower":
			for i in 2 * k:
				var x := randf_range(16.0, G.FIELD_W - 16.0)
				if not es.is_empty() and i % 2 == 0:
					x = es[(i / 2) % es.size()].pos.x
				h.its.append({"w": 0.1 + i * 0.26, "x": clampf(x, 12.0, G.FIELD_W - 12.0), "on": 0.0})
			h._inv(1.2 + 0.5 * k)
		"desire":
			for i in 3 + 3 * k:
				h.its.append({"p": pp + Vector2.from_angle(TAU * i / (3 + 3 * k)) * 14.0, "v": Vector2.from_angle(TAU * i / (3 + 3 * k)) * 90.0, "hit": {}, "r": 8.0})
			h._go([0.0, 3.2, 4.2, 5.4][k])
		"shell":
			h._go([0.0, 3.0, 4.0, 5.2][k])
			Au.sfx("shield_break", 0.0, 0.0, 0.7)
		"pillar":
			for i in 3 + 4 * k:
				h.its.append({"w": i * 0.16, "p": Vector2(-60, 0), "on": false, "hit": {}, "tr": 0.0})
			h._go(0.16 * (3 + 4 * k) + 0.5)
			Au.sfx("drum", 2.0, 0.0, 0.8)
		"hand":
			for i in k:
				h.its.append({"w": i * 1.25, "t": 0.0, "p": pp + Vector2(0, -90), "e": null, "done": false})
			h._go(1.25 * k + 0.45)
			Au.sfx("warn", 0.0, 0.0, 0.7)
		"centipede":
			for i in k:
				h.its.append({"p": pp, "a": -PI / 2.0 + (i - (k - 1) / 2.0) * 0.9, "tr": [], "n": 9, "hit": {}, "s": i * 2.1})
			h._go([0.0, 3.4, 4.4, 5.4][k])
			Au.sfx("drum", 2.0, 0.0, 1.3)
		"rainbow":
			for i in 7:
				h.its.append({"r": -i * 26.0, "c": pp, "n": 0})
			h._go([0.0, 2.6, 3.4, 4.2][k])
			Au.sfx("bell", 2.0, 0.0, 1.4)
		"horde":
			for i in 6 + 6 * k:
				var kd: int = [0, 1, 0, 2, 1, 0][i % 6]
				h.its.append({"p": Vector2(12.0 + fposmod(i * 73.0, G.FIELD_W - 24.0), b.field_h + 14.0 + i * 13.0), "k": kd, "s": randf() * TAU, "hit": {}})
			h._go(1.8 + 0.3 * k)
			Au.sfx("drum", 3.0)
		"judge":
			for e in es:
				h.its.append({"e": e, "p": e.pos})
			h._go(1.5)
			Au.sfx("bell", 2.0, 0.0, 0.7)
		"rings":
			for i in 1 + k * 2:
				h.its.append({"p": pp, "v": Vector2.from_angle(-PI / 2.0 + (i - k) * 0.42) * 260.0, "hit": {}, "n": 3 + k})
			h._inv(1.6 + 0.3 * k)
		"pot":
			h._go([0.0, 2.8, 3.8, 5.0][k])
			h.its.append({"p": es[0].pos if not es.is_empty() else pp + Vector2(0, -150)})
		"reverse":
			h._go([0.0, 2.6, 3.6, 4.8][k])
		"lily":
			var seen := []
			for i in 1 + k:
				var p := Vector2(randf_range(40, 160), randf_range(50, 150))
				if i < es.size():
					p = es[i].pos
				elif not es.is_empty():
					p = es[i % es.size()].pos + Vector2.from_angle(randf() * TAU) * 30.0
				h.its.append({"p": p, "w": i * 0.35, "t": 0.0, "a": randf() * TAU, "e": es[i % es.size()] if not es.is_empty() else null})
			h._inv(1.5 + 0.3 * k)
		"scroll":
			h._go([0.0, 3.2, 4.4, 5.8][k])

static func tick(h, dt: float) -> void:
	var b = h.b
	var k: int = h.lv
	var m: float = h.mul
	var pp: Vector2 = b.player.position
	var el: float = h.dur - h.t
	match h.kind:
		"tide":
			for x in h.its:
				x.y -= 230.0 * dt
				for e in h._alive():
					if absf(e.pos.y - x.y) < 12.0 + e.radius and not x.hit.has(e.id):
						x.hit[e.id] = true
						e.slow_t = maxf(e.slow_t, 1.5)
						e.hurt([0.0, 170.0, 185.0, 200.0][k] * m, b)
						b.fx.burst(e.pos, Color(0.5, 0.8, 1.0), 10, 26.0)
				for bl: BulletLayer.Bullet in b.bullets.list:
					if not bl.dead and absf(bl.pos.y - x.y) < 13.0:
						h._eat(bl)
			h.its = h.its.filter(func(x): return x.y > -20.0)
		"dolls":
			for x in h.its:
				var e = _tg(h, x.p)
				x.p.y -= 105.0 * dt
				if e != null:
					x.p.x = move_toward(x.p.x, e.pos.x, 34.0 * dt)
				x.cd -= dt
				if x.cd <= 0.0 and x.p.y < b.field_h - 8.0:
					x.cd = 0.4
					b.shots.spawn("needle", x.p, Vector2(0, -300) if e == null else (e.pos - x.p).normalized() * 300.0, 6.0 * m, {"rot": true, "life": 1.6, "src": "bomb"})
				_sweep(h, x.p, 12.0)
				if e != null and e.pos.distance_to(x.p) < 14.0 + e.radius:   # 刺到了就炸开
					x.w = 1.0
					_hit(h, x.p, 26.0, 40.0 * m)
					b.bullets.clear_near(x.p, 30.0, b.fx)
					b.fx.burst(x.p, Color(1, 0.8, 0.5), 10, 26.0)
					Au.sfx("smoke", -4.0, 0.05, 1.4)
			h.its = h.its.filter(func(x): return x.w <= 0.0 and x.p.y > -10.0)
		"jizo":
			for x in h.its:
				if x.w > 0.0:
					x.w -= dt
					if x.w <= 0.0:
						var e = _tg(h, Vector2(100, 90))
						x.p = e.pos if e != null else pp + Vector2(randf_range(-40, 40), -120)
					continue
				if x.on <= 0.0:
					x.y += 460.0 * dt
					if x.y >= x.p.y:
						x.y = x.p.y
						x.on = 3.0
						_hit(h, x.p, 62.0, 440.0 * m)
						b.bullets.clear_near(x.p, 70.0, b.fx)
						b.fx.burst(x.p, Color(0.85, 0.8, 0.75), 30, 66.0)
						b.shake = maxf(b.shake, 0.3)
						Au.sfx("drum", 5.0, 0.0, 0.7)
				else:   # 立在那里挡弹
					x.on -= dt
					_sweep(h, x.p, 26.0)
					if x.on <= 0.0:
						x.w = -9.0
			h.its = h.its.filter(func(x): return x.w > -5.0)
		"regalia":   # 镜：身边的敌弹照回去
			for bl: BulletLayer.Bullet in b.bullets.list:
				if not bl.dead and bl.pos.distance_squared_to(pp) < 36.0 * 36.0:
					h._eat(bl)
					if b.shots.list.size() < 160:
						b.shots.spawn("moon", bl.pos, -bl.vel.normalized() * 230.0 if bl.vel.length() > 1.0 else Vector2(0, -230), 15.0 * m, {"homing": 6.0, "life": 2.5, "src": "bomb"})
		"heads":
			for i in h.its.size():
				var x: Dictionary = h.its[i]
				var es: Array = h._alive()
				var e = es[i % es.size()] if not es.is_empty() else null
				x.a += dt * 1.8
				var goal: Vector2 = (e.pos if e != null else pp + Vector2(0, -90)) + Vector2.from_angle(x.a) * 40.0
				x.p = x.p.lerp(goal, minf(1.0, dt * 5.0))
				_sweep(h, x.p, 14.0)
				x.cd -= dt
				if x.cd <= 0.0 and e != null and el > 0.4:
					x.cd = 0.5
					x["z"] = 0.14
					x["q"] = e.pos
					e.hurt([0.0, 31.0, 25.0, 25.0][k] * m, b)
				x["z"] = maxf(0.0, x.get("z", 0.0) - dt)
		"tower":
			for x in h.its:
				if x.w > 0.0:
					x.w -= dt
					if x.w <= 0.0:
						x.on = 1.3
						for e in h._alive():
							if absf(e.pos.x - x.x) < 17.0 + e.radius:
								e.hurt(150.0 * m, b)
						b.shake = maxf(b.shake, 0.14)
						Au.sfx("thunder", -2.0, 0.0, 1.2)
					continue
				x.on -= dt
				for e in h._alive():   # 塔身带电，离得远也会被电到一点
					e.hurt((240.0 if absf(e.pos.x - x.x) < 17.0 + e.radius else 40.0) * m * dt, b)
				for bl: BulletLayer.Bullet in b.bullets.list:
					if not bl.dead and absf(bl.pos.x - x.x) < 17.0:
						h._eat(bl)
			h.its = h.its.filter(func(x): return x.w > 0.0 or x.on > 0.0)
		"desire":
			for x in h.its:
				var e = _tg(h, x.p)
				if e != null and el > 0.4:
					x.v = x.v.lerp((e.pos - x.p).normalized() * 130.0, minf(1.0, dt * 2.4))
				x.p += x.v * dt
				for bl: BulletLayer.Bullet in b.bullets.list:
					if not bl.dead and bl.pos.distance_squared_to(x.p) < pow(x.r + 7.0, 2):
						h._eat(bl)
						x.r = minf(18.0, x.r + 0.6)   # 吃得越多越大
						if h.eaten == 70:
							G.heal(1)
							b.fx.text(pp + Vector2(0, -26), "+1 心", Color(1, 0.5, 0.6))
				for en in h._alive():
					if en.pos.distance_to(x.p) < x.r + en.radius and b.t_now >= x.hit.get(en.id, 0.0):
						x.hit[en.id] = b.t_now + 0.3
						en.hurt((13.0 + x.r) * [0.0, 1.0, 0.65, 0.52][k] * m, b)
		"judge":
			if h.step == 0 and el >= 1.0:
				h.step = 1
				for x in h.its:
					if x.e.dead:
						continue
					var low: bool = x.e.hp < x.e.max_hp * 0.5
					b.fx.text(x.e.pos + Vector2(0, -20), "有罪！" if low else "忏悔吧", Color(1, 0.85, 0.5))
					x.e.hurt([0.0, 460.0, 850.0, 1330.0][k] * (1.5 if low else 1.0) * m, b)
					b.fx.burst(x.p, Color(1, 0.9, 0.5), 24, 40.0)
				b.shake = maxf(b.shake, 0.35)
				Au.sfx("drum", 5.0, 0.0, 0.6)
			for x in h.its:
				if not x.e.dead:
					x.p = x.e.pos
			for bl: BulletLayer.Bullet in b.bullets.list:
				if not bl.dead:
					bl.pos -= bl.vel * dt * 0.6   # 开庭的时候，敌弹也不敢动
		"shell":
			for bl: BulletLayer.Bullet in b.bullets.list:   # 碎在龟甲上的弹，变成獭灵
				if not bl.dead and bl.pos.distance_squared_to(pp) < 56.0 * 56.0:
					h._eat(bl)
					if h.eaten % 2 == 0 and b.shots.list.size() < 170:
						b.shots.spawn("moon", bl.pos, (bl.pos - pp).normalized() * 200.0, 20.0 * m, {"homing": 6.0, "life": 2.5, "src": "bomb"})
			h.acc += dt
			if h.acc >= 0.22:   # 龟甲的六个角轮流开火
				h.acc = 0.0
				h.step += 1
				for q in [0, 2, 4]:
					var sp := pp + Vector2.from_angle(b.t_now * 0.9 + TAU * (q + h.step % 2) / 6.0) * 52.0
					b.shots.spawn("moon", sp, (sp - pp).normalized() * 210.0, [0.0, 13.0, 16.0, 19.0][k] * m, {"homing": 6.0, "life": 2.5, "src": "bomb"})
		"pillar":
			for x in h.its:
				if x.w > 0.0:
					x.w -= dt
					continue
				if not x.on:   # 对准一个敌人的脚下；没有敌人就从自己两边起
					x.on = true
					var es: Array = h._alive()
					var gx: float = es[randi() % es.size()].pos.x + randf_range(-9.0, 9.0) if not es.is_empty() and randf() < 0.75 else pp.x + randf_range(-60.0, 60.0)
					x.p = Vector2(clampf(gx, 12.0, G.FIELD_W - 12.0), b.field_h + 34.0)
					Au.sfx("shield_break", -12.0)
				x.p.y -= 430.0 * dt
				for bl: BulletLayer.Bullet in b.bullets.list:
					if not bl.dead and absf(bl.pos.x - x.p.x) < 15.0 and absf(bl.pos.y - x.p.y) < 34.0:
						h._eat(bl)
				for en in h._alive():
					if not x.hit.has(en.id) and absf(en.pos.x - x.p.x) < 11.0 + en.radius and absf(en.pos.y - x.p.y) < 32.0 + en.radius:
						x.hit[en.id] = true
						en.hurt([0.0, 88.0, 80.0, 84.0][k] * m, b)
						b.fx.burst(en.pos, Color(1.0, 0.8, 0.45), 8, 22.0)
			h.its = h.its.filter(func(x): return x.w > 0.0 or not x.on or x.p.y > -50.0)
		"hand":
			for x in h.its:
				if x.w > 0.0:
					x.w -= dt
					continue
				if x.done:
					x.t += dt
					continue
				x.t += dt
				if x.t < 0.7:   # 张着手跟着敌人走
					if x.e == null or x.e.dead or x.e.gone:
						x.e = _tg(h, x.p)
					var goal: Vector2 = x.e.pos if x.e != null else pp + Vector2(0, -90)
					x.p = x.p.lerp(goal, 1.0 - exp(-9.0 * dt))
				_sweep(h, x.p, 62.0 * (1.0 - 0.35 * clampf((x.t - 0.5) / 0.4, 0.0, 1.0)))
				for bl: BulletLayer.Bullet in b.bullets.list:   # 指缝里漏过来的，也别碰到自己
					if not bl.dead and bl.pos.distance_squared_to(pp) < 34.0 * 34.0:
						h._eat(bl)
				if x.t >= 0.9:
					x.done = true
					x.t = 0.0
					_hit(h, x.p, 40.0, ([0.0, 300.0, 270.0, 290.0][k] + minf(120.0, h.eaten * 1.2)) * m)
					b.fx.burst(x.p, Color(1.0, 0.6, 0.9), 22, 46.0)
					Au.sfx("shield_break", 0.0, 0.0, 0.7)
					b.shake = maxf(b.shake, 0.16)
		"centipede":
			for x in h.its:
				var e = _tg(h, x.p)
				var goal: float = ((e.pos if e != null else pp + Vector2(0, -80)) - x.p).angle()
				x.a = rotate_toward(x.a, goal, dt * 4.6)
				var head: float = x.a + sin(b.t_now * 7.0 + x.s) * 0.75
				x.p += Vector2.from_angle(head) * 175.0 * dt
				x.p = Vector2(clampf(x.p.x, 4.0, G.FIELD_W - 4.0), clampf(x.p.y, 10.0, b.field_h - 4.0))
				x.tr.push_front(x.p)
				if x.tr.size() > 90:
					x.tr.resize(90)
				for bl: BulletLayer.Bullet in b.bullets.list:   # 头和身子碰到的弹都吃掉
					if bl.dead:
						continue
					if bl.pos.distance_squared_to(x.p) < 22.0 * 22.0:
						h._eat(bl)
						x.n = mini(24, x.n + 1)
						continue
					for q in range(3, mini(x.n * 3, x.tr.size()), 6):
						if bl.pos.distance_squared_to(x.tr[q]) < 90.0:
							h._eat(bl)
							x.n = mini(24, x.n + 1)
							break
				for en in h._alive():
					if en.pos.distance_to(x.p) < 14.0 + en.radius and b.t_now >= x.hit.get(en.id, 0.0):
						x.hit[en.id] = b.t_now + 0.2
						en.hurt([0.0, 42.0, 34.0, 37.0][k] * (0.6 + x.n * 0.07) * m, b)
						b.fx.spark(x.p, Color(1, 0.7, 0.3))
		"rainbow":
			for i in h.its.size():
				var x: Dictionary = h.its[i]
				x.r += 105.0 * dt
				if x.r <= 4.0:
					x.c = pp
					continue
				for bl: BulletLayer.Bullet in b.bullets.list:
					if not bl.dead and absf(bl.pos.distance_to(x.c) - x.r) < 5.0:
						h._eat(bl)
						if h.eaten % 3 == 0 and b.shots.list.size() < 170:
							b.shots.spawn("star", bl.pos, (bl.pos - x.c).normalized() * 190.0, 15.0 * m, {"homing": 5.0, "life": 2.6, "src": "bomb"})
				for e in h._alive():
					if absf(e.pos.distance_to(x.c) - x.r) < 5.0 + e.radius and x.n < 60 and b.t_now >= x.get("z%d" % e.id, 0.0):
						x["z%d" % e.id] = b.t_now + 1.0
						e.hurt([0.0, 48.0, 58.0, 68.0][k] * m, b)
				if x.r > 330.0 and h.t > 1.0:   # 荡出去了，从身边再起一道
					x.r = 0.0
			h.acc += dt
			if h.acc >= 0.16 and h.t > 0.4:
				h.acc = 0.0
				b.shots.spawn("star", Vector2(randf_range(6.0, G.FIELD_W - 6.0), pp.y - 20.0), Vector2(0, -230), [0.0, 13.0, 16.0, 19.0][k] * m, {"homing": 5.0, "life": 2.6, "src": "bomb"})
		"horde":
			for x in h.its:
				x.p.y -= [250.0, 215.0, 190.0][x.k] * dt
				x.p.x = clampf(x.p.x + sin(x.p.y * 0.05 + x.s) * 40.0 * dt, 6.0, G.FIELD_W - 6.0)
				var rr: float = [12.0, 11.0, 20.0][x.k]
				_sweep(h, x.p, rr)
				for e in h._alive():
					if e.pos.distance_to(x.p) < rr + e.radius and not x.hit.has(e.id):
						x.hit[e.id] = true
						e.hurt([0.0, 128.0, 142.0, 160.0][k] * (1.7 if x.k == 2 else 1.0) * m, b)
						b.fx.burst(x.p, Color(1, 0.7, 0.6), 6, 22.0)
			h.its = h.its.filter(func(x): return x.p.y > -24.0)
		"rings":
			for x in h.its:
				x.p += x.v * dt
				if (x.p.x < 10.0 and x.v.x < 0.0) or (x.p.x > G.FIELD_W - 10.0 and x.v.x > 0.0):
					x.v.x = -x.v.x
					x.n -= 1
				if (x.p.y < 26.0 and x.v.y < 0.0) or (x.p.y > b.field_h - 10.0 and x.v.y > 0.0):
					x.v.y = -x.v.y
					x.n -= 1
					var e = _tg(h, x.p)   # 撞到上下边就朝敌人弹过去
					if e != null:
						x.v = (e.pos - x.p).normalized().rotated(randf_range(-0.15, 0.15)) * 260.0
				for e in h._alive():
					if e.pos.distance_to(x.p) < 14.0 + e.radius and b.t_now >= x.hit.get(e.id, 0.0):
						x.hit[e.id] = b.t_now + 0.25
						e.hurt([0.0, 85.0, 90.0, 80.0][k] * m, b)
						b.fx.spark(x.p, Color(0.9, 0.9, 0.8))
				_sweep(h, x.p, 16.0)
			h.its = h.its.filter(func(x): return x.n > 0)
		"pot":
			var e = _tg(h, h.its[0].p) if not h.its.is_empty() else null
			if h.its.is_empty():
				return
			var c: Vector2 = h.its[0].p
			if e != null:
				c = c.lerp(e.pos, minf(1.0, dt * 4.0))
				h.its[0].p = c
			for bl: BulletLayer.Bullet in b.bullets.list:   # 壶壁：弹出不去
				if not bl.dead and absf(bl.pos.distance_to(c) - 46.0) < 9.0:
					h._eat(bl)
			h.acc += dt
			if h.acc >= 0.3:
				h.acc = 0.0
				for i in 6:
					var p := c + Vector2.from_angle(b.t_now * 1.5 + TAU * i / 6.0) * 46.0
					b.shots.spawn("needle", p, (c - p).normalized() * 240.0, [0.0, 11.0, 14.0, 16.0][k] * m, {"rot": true, "life": 0.5, "src": "bomb"})
		"reverse":
			h.acc += dt
			for bl: BulletLayer.Bullet in b.bullets.list:   # 掉头的弹
				if not bl.dead and bl.pos.distance_squared_to(pp) < 62.0 * 62.0:
					bl.dead = true
					h.eaten += 1
					if b.shots.list.size() < 170:
						b.shots.spawn("star", bl.pos, Vector2(0, -230) if bl.vel.length() < 1.0 else -bl.vel.normalized() * 250.0, 19.0 * m, {"homing": 5.0, "life": 2.5, "src": "bomb"})
			if h.acc >= 0.2:   # 白鹭的羽毛
				h.acc = 0.0
				for sg in [-1.0, 1.0]:
					b.shots.spawn("moon", pp + Vector2(sg * 12.0, -4), Vector2(sg * 90.0, -230.0), [0.0, 18.0, 22.0, 28.0][k] * m, {"homing": 5.0, "life": 2.5, "src": "bomb"})
		"lily":
			for x in h.its:
				if x.w > 0.0:
					x.w -= dt
					continue
				x.t += dt
				x.a += dt * 0.7
				if x.e != null and not x.e.dead:
					x.p = x.p.lerp(x.e.pos, minf(1.0, dt * 3.0))
				var r := 62.0 * minf(1.0, x.t * 1.6)
				_hit(h, x.p, r * 0.6, [0.0, 80.0, 100.0, 120.0][k] * m * dt)
				for bl: BulletLayer.Bullet in b.bullets.list:
					if not bl.dead and bl.pos.distance_to(x.p) < r:
						h._eat(bl)
			h.its = h.its.filter(func(x): return x.t < 3.0)
		"scroll":
			var y := pp.y - 34.0
			var w := _scroll_w(h)
			for bl: BulletLayer.Bullet in b.bullets.list:
				if not bl.dead and absf(bl.pos.y - y) < 8.0 and absf(bl.pos.x - pp.x) < w:
					h._eat(bl)
			h.acc += dt
			if h.acc >= 0.16 and el > 0.3:
				h.acc = 0.0
				for i in 3:
					b.shots.spawn("star", Vector2(clampf(pp.x + randf_range(-w, w), 4.0, G.FIELD_W - 4.0), y), Vector2(0, -260), [0.0, 10.5, 12.5, 14.5][k] * m, {"homing": 4.0, "life": 2.5, "src": "bomb"})
			b.player.invuln = maxf(b.player.invuln, 0.1)

static func _scroll_w(h) -> float:
	return [0.0, 60.0, 80.0, 105.0][h.lv] * minf(1.0, minf((h.dur - h.t) * 4.0, h.t * 4.0))

static func draw(h) -> void:
	var b = h.b
	var pp: Vector2 = b.player.position
	match h.kind:
		"tide":
			for x in h.its:
				var ps := PackedVector2Array()
				for i in 21:
					ps.append(Vector2(i * G.FIELD_W / 20.0, x.y + 4.0 * sin(i * 0.9 + b.t_now * 6.0 + x.ph)))
				h.draw_polyline(ps, Color(0.4, 0.75, 1.0, 0.35), 16.0)
				h.draw_polyline(ps, Color(0.7, 0.92, 1.0, 0.6), 6.0)
				h.draw_polyline(ps, Color(1, 1, 1, 0.9), 1.5)
		"dolls":
			var tx := G.tex("doll")
			for x in h.its:
				h.draw_texture(tx, x.p - tx.get_size() / 2.0)
		"jizo":
			var tx := G.tex("mob_jizo")
			for x in h.its:
				if x.w > 0.0:
					continue
				var a: float = 1.0 if x.on <= 0.0 else minf(1.0, x.on * 2.0)
				h.draw_set_transform(Vector2(x.p.x, x.y), 0.0, Vector2(2.6, 2.6))
				h.draw_texture(tx, -tx.get_size() / 2.0, Color(1, 1, 1, 0.92 * a))
				h.draw_set_transform(Vector2.ZERO)
		"regalia":
			var el: float = h.dur - h.t
			if el < 0.45:   # 剑：一道横贯全场的斩光
				var u := Vector2.from_angle(h.ang)
				var c := Vector2(G.FIELD_W / 2.0, b.field_h * 0.3)
				h.draw_line(c - u * 240.0, c + u * 240.0, Color(0.6, 1.0, 0.95, 1.0 - el * 2.2), 9.0 * (1.0 - el * 2.0))
				h.draw_line(c - u * 240.0, c + u * 240.0, Color(1, 1, 1, 1.0 - el * 2.2), 2.5)
			var a := minf(1.0, h.t * 3.0)
			h.draw_circle(pp, 36.0, Color(0.7, 0.9, 1.0, 0.13 * a))
			h.draw_arc(pp, 36.0, 0, TAU, 40, Color(1.0, 0.9, 0.55, 0.85 * a), 2.5)
			h.draw_arc(pp, 32.0, b.t_now * 2.0, b.t_now * 2.0 + 1.4, 12, Color(1, 1, 1, 0.9 * a), 1.5)
		"heads":
			var tx := G.tex("c_sekihead")
			for x in h.its:
				if x.get("z", 0.0) > 0.0:
					h.draw_line(x.p, x.q, Color(1, 0.35, 0.35, 0.5), 5.0)
					h.draw_line(x.p, x.q, Color(1, 0.9, 0.85, 0.95), 1.8)
				h.draw_texture(tx, x.p - tx.get_size() / 2.0)
		"tower":
			for x in h.its:
				if x.w > 0.0:
					continue
				var a := minf(1.0, x.on * 3.0)
				h.draw_rect(Rect2(x.x - 15.0, -4, 30, b.field_h + 8), Color(0.75, 0.55, 1.0, 0.16 * a))
				for i in int(b.field_h / 22.0) + 1:   # 铁塔的斜撑
					var y := i * 22.0
					h.draw_line(Vector2(x.x - 9, y), Vector2(x.x + 9, y + 22), Color(0.85, 0.8, 1.0, 0.8 * a), 1.5)
					h.draw_line(Vector2(x.x + 9, y), Vector2(x.x - 9, y + 22), Color(0.85, 0.8, 1.0, 0.8 * a), 1.5)
				for s in [-9.0, 9.0]:
					h.draw_line(Vector2(x.x + s, 0), Vector2(x.x + s, b.field_h), Color(0.95, 0.9, 1.0, 0.95 * a), 2.0)
				var ps := PackedVector2Array()
				for i in 12:
					ps.append(Vector2(x.x + randf_range(-14, 14), i * b.field_h / 11.0))
				h.draw_polyline(ps, Color(0.8, 0.7, 1.0, 0.8 * a), 1.5)
		"desire":
			for i in h.its.size():
				var x: Dictionary = h.its[i]
				var c := Color(0.75, 0.6, 1.0) if i % 2 else Color(0.55, 0.9, 0.85)
				var a := minf(1.0, h.t * 2.0)
				var back: Vector2 = -x.v.normalized()
				h.draw_colored_polygon(PackedVector2Array([x.p + back.orthogonal() * x.r * 0.8, x.p + back * x.r * 2.4, x.p - back.orthogonal() * x.r * 0.8]), Color(c, 0.4 * a))
				h.draw_circle(x.p, x.r, Color(c, 0.75 * a))
				h.draw_circle(x.p, x.r * 0.6, Color(1, 1, 1, 0.75 * a))
				for s in [-1.0, 1.0]:
					h.draw_circle(x.p - back * x.r * 0.35 + back.orthogonal() * s * x.r * 0.3, 1.3, Color(0.2, 0.1, 0.3, a))
		"judge":
			var el: float = h.dur - h.t
			var a := minf(1.0, minf(el * 4.0, h.t * 4.0))
			h.draw_rect(Rect2(0, 0, G.FIELD_W, b.field_h), Color(0.1, 0.05, 0.15, 0.3 * a))
			for x in h.its:
				var p: Vector2 = x.p
				var top := p.y - 90.0 + 74.0 * clampf((el - 0.8) * 5.0, 0.0, 1.0)   # 悔悟棒落下来
				h.draw_line(Vector2(p.x, -6), p, Color(1, 0.9, 0.5, 0.25 * a), 22.0)
				h.draw_rect(Rect2(p.x - 7, top - 40, 14, 44), Color(0.72, 0.5, 0.28, a))
				h.draw_rect(Rect2(p.x - 5, top - 38, 10, 40), Color(0.93, 0.8, 0.55, a))
				h.draw_line(Vector2(p.x, top - 34), Vector2(p.x, top - 4), Color(0.4, 0.2, 0.15, a), 1.5)
		"rings":
			for x in h.its:
				h.draw_arc(x.p, 11.0, 0, TAU, 24, Color(0.45, 0.42, 0.4), 6.0)
				h.draw_arc(x.p, 11.0, 0, TAU, 24, Color(0.85, 0.82, 0.72), 2.5)
				for i in 6:
					var u := Vector2.from_angle(b.t_now * 9.0 + TAU * i / 6.0)
					h.draw_line(x.p + u * 13.0, x.p + u * 17.0, Color(0.95, 0.92, 0.8), 2.0)
		"pot":
			if h.its.is_empty():
				return
			var c: Vector2 = h.its[0].p
			var a := minf(1.0, minf(h.t * 3.0, (h.dur - h.t) * 4.0))
			h.draw_circle(c, 46.0, Color(0.5, 0.4, 1.0, 0.12 * a))
			h.draw_arc(c, 46.0, 0, TAU, 48, Color(0.7, 0.65, 1.0, 0.7 * a), 2.0)
			for i in 6:
				var p := c + Vector2.from_angle(b.t_now * 1.5 + TAU * i / 6.0) * 46.0
				h.draw_circle(p, 6.0, Color(1, 0.35, 0.4, 0.5 * a) if i % 2 else Color(0.4, 0.5, 1, 0.5 * a))
				h.draw_circle(p, 3.0, Color(1, 1, 1, a))
		"reverse":
			var a := minf(1.0, minf(h.t * 3.0, (h.dur - h.t) * 4.0))
			h.draw_circle(pp, 62.0, Color(0.8, 0.85, 1.0, 0.08 * a))
			h.draw_arc(pp, 62.0, -b.t_now * 2.0, -b.t_now * 2.0 + 4.4, 40, Color(0.9, 0.95, 1.0, 0.7 * a), 2.0)
			for i in 7:   # 单边的翅膀
				var u := Vector2.from_angle(-0.95 + i * 0.22 + 0.06 * sin(b.t_now * 5.0))
				h.draw_line(pp + u * 6.0, pp + u * (40.0 - i * 3.0), Color(1, 1, 1, 0.75 * a), 4.0)
		"lily":
			for x in h.its:
				if x.w > 0.0:
					continue
				var a := minf(1.0, (3.0 - x.t) * 2.0)
				var r := 62.0 * minf(1.0, x.t * 1.6)
				for i in 6:
					var u := Vector2.from_angle(x.a + TAU * i / 6.0)
					var v := u.orthogonal()
					h.draw_colored_polygon(PackedVector2Array([x.p, x.p + u * r * 0.5 + v * r * 0.2, x.p + u * r, x.p + u * r * 0.5 - v * r * 0.2]), Color(1.0, 0.75, 0.9, 0.42 * a))
					h.draw_line(x.p, x.p + u * r * 0.92, Color(1, 0.97, 1, 0.75 * a), 1.5)
				h.draw_circle(x.p, 5.0, Color(1, 0.9, 0.5, 0.8 * a))
		"shell":
			var a := minf(1.0, minf((h.dur - h.t) * 4.0, h.t * 3.0))
			var ps := PackedVector2Array()
			for i in 7:
				ps.append(pp + Vector2.from_angle(b.t_now * 0.9 + TAU * i / 6.0) * 54.0)
			h.draw_colored_polygon(ps.slice(0, 6), Color(0.4, 0.9, 0.55, 0.1 * a))
			h.draw_polyline(ps, Color(0.6, 1.0, 0.7, 0.9 * a), 2.5)
			for i in 6:
				h.draw_line(pp + (ps[i] - pp) * 0.5, ps[i], Color(0.95, 0.85, 0.5, 0.7 * a), 1.5)
				h.draw_line(pp + (ps[i] - pp) * 0.5, pp + (ps[i + 1] - pp) * 0.5, Color(0.6, 1.0, 0.7, 0.6 * a), 1.5)
				h.draw_circle(ps[i], 3.0, Color(1, 0.95, 0.7, a))
		"pillar":
			for x in h.its:
				if x.w > 0.0 or not x.on:
					continue
				var p: Vector2 = x.p
				h.draw_rect(Rect2(p.x - 10.0, p.y - 26.0, 20.0, 90.0), Color(1.0, 0.8, 0.5, 0.18))
				h.draw_rect(Rect2(p.x - 9.0, p.y - 30.0, 18.0, 62.0), Color(0.28, 0.16, 0.14))
				h.draw_rect(Rect2(p.x - 7.6, p.y - 29.0, 15.2, 60.0), Color(0.68, 0.48, 0.33))
				h.draw_rect(Rect2(p.x + 3.0, p.y - 29.0, 4.6, 60.0), Color(0.5, 0.34, 0.26))
				h.draw_rect(Rect2(p.x - 4.6, p.y - 25.0, 1.4, 50.0), Color(0.82, 0.62, 0.45))
				h.draw_rect(Rect2(p.x - 7.6, p.y - 30.0, 15.2, 4.0), Color(0.9, 0.74, 0.55))
				h.draw_rect(Rect2(p.x - 9.4, p.y - 17.0, 18.8, 4.4), Color(0.89, 0.77, 0.51))
				for s in [-1.0, 0.0, 1.0]:
					h.draw_colored_polygon(PackedVector2Array([p + Vector2(s * 6.0 - 1.6, -13.0), p + Vector2(s * 6.0 + 1.6, -13.0), p + Vector2(s * 6.0 + 2.6, -7.0), p + Vector2(s * 6.0 - 0.4, -2.0), p + Vector2(s * 6.0 - 2.0, -8.0)]), Color(1, 1, 1))
				h.draw_rect(Rect2(p.x - 7.6, p.y + 14.0, 15.2, 2.6), Color(0.85, 0.25, 0.25))
		"hand":
			for x in h.its:
				if x.w > 0.0:
					continue
				var a := clampf(x.t * 4.0, 0.0, 1.0) if not x.done else clampf(1.0 - x.t * 3.0, 0.0, 1.0)
				if a <= 0.0:
					continue
				var q := 1.0 if x.done else clampf((x.t - 0.6) / 0.3, 0.0, 1.0)   # 捏紧了多少
				var c: Vector2 = x.p
				var palm := c + Vector2(0, 27.0)
				h.draw_colored_polygon(PackedVector2Array([palm + Vector2(-11, 10), palm + Vector2(11, 10), palm + Vector2(14, 44), palm + Vector2(-14, 44)]), Color(0.3, 0.12, 0.3, a))
				h.draw_colored_polygon(PackedVector2Array([palm + Vector2(-9.4, 10), palm + Vector2(9.4, 10), palm + Vector2(12.4, 43), palm + Vector2(-12.4, 43)]), Color(0.9, 0.87, 0.96, a))
				for f in 5:   # 指头：三节，越捏越往手心弯；最左边的是大拇指
					var fa: float = [-2.75, -2.08, -1.62, -1.16, -0.7][f]
					var fw: float = [12.0, 11.0, 11.6, 11.0, 9.6][f]
					var p := palm + Vector2.from_angle(fa) * 19.0
					var d := fa
					for side in 2:   # 先描边，再填白
						var q0 := p
						var d0 := d
						for j in 3:
							var np: Vector2 = q0 + Vector2.from_angle(d0) * ([13.0, 15.0, 17.0, 15.0, 12.0][f] - j * 1.6) * (1.0 - 0.3 * q)
							var w1: float = fw - j * 1.0 - (0.0 if side == 0 else 2.6)
							var col: Color = Color(0.3, 0.12, 0.3, a) if side == 0 else Color(0.97, 0.95, 1.0, a)
							h.draw_line(q0, np, col, w1)
							h.draw_circle(q0, w1 / 2.0, col)
							h.draw_circle(np, w1 / 2.0, col)
							if side == 1:
								var ort := Vector2.from_angle(d0 + PI / 2.0) * w1 * 0.42
								h.draw_line(q0.lerp(np, 0.55) - ort, q0.lerp(np, 0.75) + ort, Color(0.74, 0.7, 0.86, a), 1.0)
							q0 = np
							d0 += (1.2 * q + 0.1) * (1.0 if f < 2 else -1.0 if f > 2 else 0.9)
				h.draw_circle(palm, 22.4, Color(0.3, 0.12, 0.3, a))
				h.draw_circle(palm, 21.0, Color(0.96, 0.94, 1.0, a))
				for j in 5:
					h.draw_line(palm + Vector2(-17.0, -11.0 + j * 7.0), palm + Vector2(17.0, -6.0 + j * 6.0), Color(0.74, 0.7, 0.86, a), 1.2)
				h.draw_arc(c, 58.0 * (1.0 - 0.35 * q), 0, TAU, 40, Color(1.0, 0.6, 0.9, 0.5 * a), 1.4)
		"centipede":
			for x in h.its:
				var a := minf(1.0, h.t * 3.0)
				for q in range(mini(x.n * 3, x.tr.size()) - 1, 2, -3):
					var p: Vector2 = x.tr[q]
					var u: Vector2 = (x.tr[q - 3] - p).normalized() if q >= 3 else Vector2.UP
					var sw := sin(b.t_now * 16.0 + q) * 0.4
					for s in [-1.0, 1.0]:
						h.draw_line(p, p + u.rotated(s * (1.5 + sw)) * 9.0, Color(1.0, 0.7, 0.3, a), 1.5)
					h.draw_circle(p, 5.4, Color(0.2, 0.16, 0.26, a))
					h.draw_circle(p, 4.2, Color(0.42, 0.34, 0.56, a))
					h.draw_circle(p - Vector2(1.2, 1.2), 1.4, Color(0.75, 0.68, 0.9, a))
				var u2: Vector2 = (x.p - x.tr[mini(3, x.tr.size() - 1)]).normalized() if x.tr.size() > 1 else Vector2.UP
				for s in [-1.0, 1.0]:
					h.draw_line(x.p, x.p + u2.rotated(s * 0.6) * 13.0, Color(1.0, 0.7, 0.3, a), 1.5)
				h.draw_circle(x.p, 7.4, Color(0.35, 0.1, 0.14, a))
				h.draw_circle(x.p, 6.2, Color(0.86, 0.3, 0.3, a))
				for s in [-1.0, 1.0]:
					h.draw_circle(x.p + u2 * 2.0 + u2.orthogonal() * s * 2.6, 1.5, Color(1, 1, 0.9, a))
		"rainbow":
			for i in h.its.size():
				var x: Dictionary = h.its[i]
				if x.r <= 4.0:
					continue
				var a := minf(1.0, h.t * 2.0)
				var c: Color = h.RAINBOW[i]
				h.draw_arc(x.c, x.r, 0, TAU, 64, Color(c, 0.3 * a), 9.0)
				h.draw_arc(x.c, x.r, 0, TAU, 64, Color(c, 0.95 * a), 3.0)
				h.draw_arc(x.c, x.r + 1.5, 0, TAU, 64, Color(1, 1, 1, 0.6 * a), 0.8)
		"horde":
			for x in h.its:
				var tx := G.tex(["mob_wolfling", "mob_otterling", "mob_bigeagle"][x.k])
				var sz := tx.get_size() / G.TEX_SCALE
				h.draw_texture_rect(tx, Rect2(x.p - sz / 2.0, sz), false, Color(1, 1, 1, 0.9))
				for q in 2:
					h.draw_circle(x.p + Vector2((q * 2 - 1) * 4.0, sz.y / 2.0 + 4.0 + q * 3.0), 2.0, Color(1, 0.85, 0.75, 0.5))
		"scroll":
			var w := _scroll_w(h)
			var y := pp.y - 34.0
			for i in 5:   # 五色的经卷
				h.draw_line(Vector2(pp.x - w, y - 6 + i * 3), Vector2(pp.x + w, y - 6 + i * 3), Color.from_hsv(fmod(i * 0.17 + b.t_now * 0.2, 1.0), 0.45, 1.0, 0.75), 3.0)
			for s in [-1.0, 1.0]:
				h.draw_rect(Rect2(pp.x + s * w - 2.5, y - 10, 5, 20), Color(0.95, 0.85, 0.55))
			for i in int(w / 7.0):
				var xx := pp.x - w + fposmod(i * 14.0 + b.t_now * 30.0, w * 2.0)
				h.draw_line(Vector2(xx, y - 3), Vector2(xx + 3, y + 3), Color(1, 1, 1, 0.8), 1.0)
