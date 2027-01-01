class_name SpellsHeian
## 第三个 Extra 关「夜空」（v0.71）：二岩猯藏的变化胜负，和封兽鵺的「正体不明」。
## 鵺的飞碟是真的能打下来的敌人（a_ufo_*）：打掉一架会清掉它身边的敌弹。

const IDS := ["mam1", "mam2", "mam3", "mam4", "nue1", "nue2", "nue3", "nue4", "nue5", "nue6", "nue7", "nue8", "nue9", "nue10"]
const RABBIT := ["..##..##...", "..##..##...", "..##..##...", "..######...", ".########..", ".##.##.##..", ".########..", "..######.##", ".##########", "..##..##..."]
const FROG := ["..##...##..", ".####.####.", ".####.####.", "###########", "###########", ".#########.", "##.#####.##", "##..###..##", "###.....###"]

static func _n(e, key: String) -> int:
	var k: int = e.tm.get(key, 0)
	e.tm[key] = k + 1
	return k

## 用敌弹拼出来的动物，整只从屏幕边上一列一列地跑出来（s：1 从左往右，-1 从右往左）
static func _beast(e, b, art: Array, y0: float, s: float, spd: float, step: float, col: int) -> void:
	var w: int = art[0].length()
	for y in art.size():
		var row: String = art[y]
		for x in w:
			if row[x] != "#":
				continue
			# 只留轮廓：四周都有点的不放
			if y > 0 and y < art.size() - 1 and x > 0 and x < w - 1 and row[x - 1] == "#" and row[x + 1] == "#" and art[y - 1][x] == "#" and art[y + 1][x] == "#":
				continue
			var at := (w - 1 - x) * step / spd + 0.05
			var bl = b.bullets.add(Vector2(-9, -9), Vector2(s * spd, 0.0), 0, col)
			Spells.hold(bl, at)
			Spells2.lay(e, bl, Vector2(-5.0 if s > 0.0 else G.FIELD_W + 5.0, y0 + (y - art.size() / 2.0) * step), at)

## 过一会儿变成别的东西：[敌弹, 还有几秒, 怎么变]
static func _turn(e, bl, sec: float, f: Callable) -> void:
	if bl != null:
		e.tm.get_or_add("turn", []).append([bl, sec, f])

static func _turns(e, dt: float) -> void:
	var l: Array = e.tm.get("turn", [])
	for x in l:
		x[1] -= dt
		if x[1] <= 0.0 and not x[0].dead:
			x[2].call(x[0])
	e.tm["turn"] = l.filter(func(x): return x[1] > 0.0 and not x[0].dead)

## 放一架飞碟：从左边或右边飞过去
static func _ufo(e, b, kind: String, y: float, spd: float) -> void:
	var s := 1.0 if _n(e, "side") % 2 == 0 else -1.0
	var u = b.enemies.spawn(kind, {"type": "fly", "pos": Vector2(-14.0 if s > 0.0 else G.FIELD_W + 14.0, y), "vel": Vector2(s * spd, 0.0)}, b.get_meta("hp_mult"))
	u.owner = e
	e.tm.get_or_add("ufos", []).append({"u": u, "s": randf_range(0.2, 0.5), "k": 0})

## 每架飞碟按颜色出弹；被打下来的清掉身边的弹
static func _ufos(e, dt: float, b, slow := 1.0) -> void:
	var l: Array = e.tm.get("ufos", [])
	for d in l:
		var u = d.u
		if u.dead:
			b.bullets.clear_near(u.pos, 44.0, b.fx)
			continue
		d.s -= dt / slow
		if d.s > 0.0 or u.pos.x < 6.0 or u.pos.x > G.FIELD_W - 6.0:
			continue
		d.k += 1
		match u.kind:
			"a_ufo_r":   # 红：一圈一圈散开
				d.s = 0.62
				Spells.ring(b, u.pos, 9, 52.0, d.k * 0.35, 0, 0)
			"a_ufo_b":   # 蓝：正下方一道光，两边洒水
				d.s = 1.15
				b.bullets.laser(u.pos, PI / 2.0, 520.0, 7.0, 0.8, 0.35, 1)
				Spells.fan(b, u.pos, PI / 2.0, 6, 1.9, 48.0, 2, 1)
			"a_ufo_g":   # 绿：会在两边弹回来的星星
				d.s = 0.7
				for bl in Spells.fan(b, u.pos, PI / 2.0 + sin(d.k * 1.3) * 0.5, 5, 2.4, 60.0, 4, 2):
					if bl != null:
						bl.bounce = 1
	e.tm["ufos"] = l.filter(func(d): return not d.u.dead and not d.u.gone)

## 叶子变成的东西
static func _poof(b, at: Vector2, kind: int) -> void:
	b.fx.burst(at, Color(0.7, 1.0, 0.6), 10, 18.0)
	var a := Spells.aim(b, at)
	match kind:
		0:
			Spells.ring(b, at, 11, 52.0, randf() * TAU, 5, 3)
		1:
			Spells.fan(b, at, a, 6, 0.55, 82.0, 6, 0)
		2:
			Spells.fan(b, at, a, 4, 1.5, 48.0, 7, 5)
		3:
			for q in 3:
				Spells.shot(b, at, a, 48.0 + q * 16.0, 1, 7)

static func run(e, id: String, dt: float, b) -> void:
	var t: float = e.pt
	var P: Vector2 = e.pos
	var W: float = G.FIELD_W
	var H: float = b.field_h
	var pp: Vector2 = b.player.position
	_turns(e, dt)
	match id:
		# ---------------------------------------------------------------- 二岩猯藏
		"mam1":  # 一回胜负「灵长类弹幕变化」：一圈叶子飞到半路，砰的一声变成小人，朝着人走过来
			if Spells.every(e, "a", 1.25, dt):
				var k: int = _n(e, "k")
				for bl in Spells.ring(b, P, 14, 66.0, randf() * TAU, 2, 2):
					_turn(e, bl, 0.95 + randf() * 0.25, func(x):
						x.shape = 7
						x.r = 3.0
						x.col = [0, 3, 6][k % 3]
						x.vel = Vector2.from_angle((b.player.position - x.pos).angle() + randf_range(-0.75, 0.75)) * randf_range(40.0, 60.0)
						b.fx.spark(x.pos, Color(0.7, 1.0, 0.6)))
			if Spells.every(e, "b", 0.17, dt):
				for m in 2:
					Spells.shot(b, P, t * (1.1 if m else -1.1) + PI * m, 56.0, 2, 2)
		"mam2":  # 五回胜负「鸟兽戏画」：弹幕拼成的兔子和青蛙，从两边跑过去；头顶不停掉叶子
			if Spells.every(e, "_a", 2.5, dt):
				var k: int = _n(e, "k")
				var y: float = H * [0.42, 0.72, 0.56][k % 3] + randf_range(-14.0, 14.0)
				_beast(e, b, RABBIT, y, 1.0, 46.0, 8.5, 6)
				_beast(e, b, FROG, y + (H * 0.26 if y < H * 0.6 else -H * 0.26), -1.0, 42.0, 8.5, 2)
				Au.sfx("smoke", -6.0)
			Spells2.lay_tick(e, dt)
			if Spells.every(e, "b", 0.34, dt):
				var bl = b.bullets.add(Vector2(randf_range(4.0, W - 4.0), -4.0), Vector2(randf_range(-8.0, 8.0), randf_range(40.0, 54.0)), 2, 7)
				bl.w = randf_range(-0.15, 0.15)
			if Spells.every(e, "c", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.9, 72.0, 6, 0)
		"mam3":  # 「猯藏化弹幕十变化」：六片叶子摆成一圈，轮流变：一圈蝴蝶、一排札、几个小人、一颗大球
			if Spells.every(e, "_a", 2.6, dt):
				var c := Vector2(clampf(pp.x + randf_range(-20.0, 20.0), 50.0, W - 50.0), H * 0.34)
				var off := randf() * TAU
				for i in 6:
					var at := c + Vector2.from_angle(off + TAU * i / 6.0) * 44.0
					var kind := (i + _n(e, "k")) % 4
					for m in 5:   # 叶子先摆好，亮一会儿
						var bl = b.bullets.add(at + Vector2.from_angle(TAU * m / 5.0) * 5.0, Vector2(0, 0.1), 2, 2)
						Spells.hold(bl, 9.0)
						_turn(e, bl, 0.9 + i * 0.2, func(x):
							x.dead = true
							if m == 0:
								_poof(b, at, kind))
			if Spells.every(e, "b", 0.2, dt):
				for m in 3:
					Spells.shot(b, P, t * 0.8 + TAU * m / 3.0, 50.0, 0, 6)
		"mam4":  # 貉符「满月下的腹鼓舞」：天上一轮满月，砰、砰、砰——每敲一下，月光一圈圈荡开，缺口跟着换边
			if Spells.every(e, "leaf", 2.9, dt):   # 狸猫头上顶着的那片叶子
				Spells.stamp(b, Vector2(randf_range(38.0, W - 38.0), P.y + 4.0), ["...2...", "..222..", ".22222.", "2222222", ".22222.", "...2...", "...2..."], Vector2(randf_range(-9.0, 9.0), 40.0), 6.0, 0.4)
			var c := Vector2(W / 2.0, H * 0.27)
			e.target = Vector2(W / 2.0, H * 0.27)
			if not e.tm.has("moon"):
				e.tm["moon"] = []
				for i in 26:
					var bl = b.bullets.add(c + Vector2.from_angle(TAU * i / 26.0) * 33.0, Vector2(0, 0.1), 0, 7)
					Spells.hold(bl, 999.0)
			if Spells.every(e, "drum", 0.36, dt):
				var k: int = _n(e, "k")
				if k % 5 < 3:   # 砰砰砰，歇两拍
					var gap: float = PI / 2.0 + [-0.5, 0.0, 0.5, 0.25, -0.25][(k / 5) % 5]
					for i in 30:
						var a := TAU * i / 30.0 + (k % 2) * TAU / 60.0
						if absf(angle_difference(a, gap)) > 0.17:
							Spells.shot(b, c + Vector2.from_angle(a) * 34.0, a, 60.0, 0 if k % 5 else 1, 7 if k % 2 else 6)
					b.shake = maxf(b.shake, 0.05)
					Au.sfx("kill", -10.0, 0.0, 0.5)
			if Spells.every(e, "b", 0.95, dt):   # 小狸猫跟着蹦
				for s in [-1.0, 1.0]:
					var bl = b.bullets.add(Vector2(W / 2.0 + s * randf_range(60.0, 90.0), -4.0), Vector2(-s * randf_range(14.0, 30.0), randf_range(44.0, 56.0)), 7, 2)
					bl.bounce = 1
		# ---------------------------------------------------------------- 封兽鵺
		"nue1":  # 妖云「平安时代的黑云」：黑云一团一团压下来，云里打雷，雷落在人站的地方附近
			if Spells.every(e, "a", 0.95, dt):
				var c := Vector2(randf_range(16.0, W - 16.0), randf_range(8.0, 24.0))
				var v := Vector2(randf_range(-8.0, 8.0), randf_range(36.0, 46.0))
				for i in 13:   # 云先聚起来，再压下来
					var a := TAU * i / 13.0
					Spells.hold(b.bullets.add(c + Vector2(cos(a) * 25.0, sin(a) * 10.0) + Vector2(randf_range(-3, 3), randf_range(-3, 3)), v, 1 if i % 3 == 0 else 0, 4), 0.7)
				for i in 4:
					Spells.hold(b.bullets.add(c + Vector2((i - 1.5) * 10.0, 0.0), v, 0, 6), 0.7)
			if Spells.every(e, "_b", 2.3, dt):
				for x in [clampf(pp.x + randf_range(-16.0, 16.0), 8.0, W - 8.0), randf_range(8.0, W - 8.0)]:
					b.bullets.laser(Vector2(x, 0.0), PI / 2.0 + randf_range(-0.12, 0.12), 540.0, 8.0, 1.0, 0.3, 7)
			if Spells.every(e, "c", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 4, 0.8, 74.0, 6, 0)
		"nue2":  # 真相不明「愤怒的红色UFO袭来」：红飞碟排着队飞过去，一路撒红圈。打下来能清出一块空地
			if Spells.every(e, "_a", 1.9, dt):
				_ufo(e, b, "a_ufo_r", H * randf_range(0.16, 0.42), 38.0)
			_ufos(e, dt, b)
			if Spells.every(e, "b", 0.15, dt):
				for m in 2:
					Spells.shot(b, P, PI / 2.0 + sin(t * 1.2 + PI * m) * 1.3, 66.0, 2, 3)
		"nue3":  # 鵺符「鵺的蛇行表演」：几条蛇扭着身子爬过来，从正面和两边
			if Spells.every(e, "_a", 1.35, dt):
				var k: int = _n(e, "k")
				var l: Array = e.tm.get_or_add("snakes", [])
				for m in 3:
					l.append({"at": P, "a": Spells.aim(b, P) + (m - 1) * 0.75 + randf_range(-0.15, 0.15), "t": 0.0, "n": 0, "col": 2, "ph": m * 2.0})
				var s := 1.0 if k % 2 else -1.0
				l.append({"at": Vector2(W / 2.0 - s * (W / 2.0 + 3.0), H * randf_range(0.3, 0.8)), "a": 0.0 if s > 0.0 else PI, "t": 0.0, "n": 0, "col": 4, "ph": 0.0})
			for s in e.tm.get("snakes", []):
				s.t += dt
				while s.n < 18 and s.t > s.n * 0.075:
					s.n += 1
					var a: float = s.a + sin(s.n * 0.62 + s.ph) * 0.42
					var bl = Spells.shot(b, s.at, a, 62.0, 1 if s.n == 1 else 0, 0 if s.n == 1 else s.col)
					if bl != null:   # 边走边扭回来
						bl.w = -cos(s.n * 0.62 + s.ph) * 0.35
			e.tm["snakes"] = e.tm.get("snakes", []).filter(func(s): return s.n < 18)
			if Spells.every(e, "b", 0.9, dt):
				Spells.ring(b, P, 12, 46.0, randf() * TAU, 2, 6)
		"nue4":  # 真相不明「哀愁的蓝色UFO袭来」：蓝飞碟慢吞吞地飞，隔一会儿往下照一道光
			if Spells.every(e, "_a", 2.6, dt):
				_ufo(e, b, "a_ufo_b", H * randf_range(0.14, 0.3), 27.0)
			_ufos(e, dt, b)
			if Spells.every(e, "b", 1.2, dt):
				Spells.ring(b, P, 16, 50.0, randf() * TAU, 6, 5)
		"nue5":  # 鵺符「弹幕奇美拉」：先射出几道光，光一灭，沿着光的地方长出一排弹，往两边爬开
			if Spells.every(e, "_a", 1.7, dt):
				var k: int = _n(e, "k")
				var base := Spells.aim(b, P)
				for m in 4:
					var a := base + (m - 1.5) * 0.55 + randf_range(-0.08, 0.08)
					b.bullets.laser(P, a, 540.0, 5.0, 0.7, 0.25, [0, 7, 2, 1][m])
					var u := Vector2.from_angle(a)
					for i in range(3, 24):
						var q := P + u * i * 15.0
						if q.x < 2.0 or q.x > W - 2.0 or q.y > H - 2.0 or q.y < 10.0:
							continue
						var bl = b.bullets.add(Vector2(-9, -9), u.orthogonal() * (30.0 if (i + k) % 2 else -30.0) + u * 6.0, 2, [0, 7, 2, 1][m])
						Spells.hold(bl, 1.0)
						Spells2.lay(e, bl, q, 0.9)
			Spells2.lay_tick(e, dt)
			if Spells.every(e, "b", 0.22, dt):
				Spells.shot(b, P, t * 1.9, 48.0, 0, 6)
				Spells.shot(b, P, -t * 1.9, 48.0, 0, 6)
		"nue6":  # 真相不明「忠义的绿色UFO袭来」：绿飞碟撒星星，星星碰到两边会弹回来
			if Spells.every(e, "uf", 2.6, dt):   # 小弹排成的绿飞碟
				Spells.stamp(b, P + Vector2(randf_range(-30.0, 30.0), 10.0), ["...6...", "..666..", ".22222.", "2727272", ".22222."], Vector2.from_angle(Spells.aim(b, P) + randf_range(-0.6, 0.6)) * 50.0, 6.0, 0.4)
			if Spells.every(e, "_a", 2.1, dt):
				_ufo(e, b, "a_ufo_g", H * randf_range(0.14, 0.36), 34.0)
			_ufos(e, dt, b)
			if Spells.every(e, "b", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.6, 78.0, 3, 6)
			if Spells.every(e, "c", 0.34, dt):   # 她自己也在撒绿色的小星
				var k: int = _n(e, "k")
				for m in 3:
					Spells.shot(b, P, k * 0.29 + m * TAU / 3.0, 50.0, 4, 2 if m else 7)
		"nue7":  # 鵺符「Undefined Darkness」：四周黑下来，只看得清身边。弹都很慢，早点看、早点让
			if not e.tm.has("night"):
				e.tm["night"] = true
				var n := NightLayer.new()
				b.add_child(n)
				b.move_child(n, b.bullets.get_index() + 1)
				n.setup(b)
				n.until = func(): return e.dead or e.phases[e.phase_i].pat != "nue7"
			if Spells.every(e, "a", 1.1, dt):
				var k: int = _n(e, "k")
				for bl in Spells.ring(b, P, 20, 38.0, randf() * TAU, 1 if k % 2 else 0, 4 if k % 2 else 0):
					if bl != null:
						bl.w = 0.1 if k % 4 < 2 else -0.1
			if Spells.every(e, "b", 0.42, dt):
				b.bullets.add(Vector2(randf_range(4.0, W - 4.0), -4.0), Vector2(randf_range(-6.0, 6.0), randf_range(34.0, 44.0)), 5, [1, 0, 2][randi() % 3])
			if Spells.every(e, "c", 2.4, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.7, 50.0, 1, 6)
		"nue8":  # 真相不明「恐怖的虹色UFO袭来」：红、蓝、绿的飞碟一起来
			if Spells.every(e, "_a", 1.75, dt):
				var k: int = _n(e, "k")
				_ufo(e, b, ["a_ufo_r", "a_ufo_g", "a_ufo_b"][k % 3], H * randf_range(0.13, 0.4), 34.0)
			_ufos(e, dt, b, 1.15)
			if Spells.every(e, "b", 0.13, dt):
				var k2: int = _n(e, "k2")
				for m in 2:
					Spells.shot(b, P, k2 * 0.61 + PI * m, 54.0 - m * 8.0, 4 if m else 0, [0, 7, 2, 5, 1, 4][k2 % 6])
		"nue9":  # 「平安京的恶梦」：四面八方的影子朝中间聚过来，转着圈擦身而过
			if Spells.every(e, "a", 1.2, dt):
				var k: int = _n(e, "k")
				var c := Vector2(W / 2.0, H * 0.62)
				var s := 1.0 if k % 2 else -1.0
				var off := randf() * TAU
				for i in 22:
					var q := c + Vector2.from_angle(off + TAU * i / 22.0) * 158.0
					if q.distance_to(pp) < 42.0:
						continue
					var bl = b.bullets.add(q, (c - q).normalized().rotated(s * 0.42) * 46.0, 5 if k % 2 else 1, [4, 0][k % 2])
					bl.life = 6.5
					Spells.hold(bl, 0.7)
			if Spells.every(e, "b", 1.1, dt):
				Spells.ring(b, P, 15, 54.0, randf() * TAU, 2, 6)
			if Spells.every(e, "c", 2.0, dt):
				Spells.fan(b, P, Spells.aim(b, P), 4, 0.5, 80.0, 6, 0)
		"nue10":  # 恨弓「源三位赖政之弓」：先瞄准，再放箭；箭飞过的地方留下一串羽毛，慢慢往两边落。体力越少，箭越多
			var lv := 1 + (1 if e.hp < e.max_hp * 0.7 else 0) + (1 if e.hp < e.max_hp * 0.35 else 0)
			if Spells.every(e, "_a", 1.75, dt):
				var l: Array = e.tm.get_or_add("bow", [])
				for m in lv:
					var from := Vector2(W * [0.5, 0.12, 0.88][m], 18.0) if m > 0 else P
					var a := Spells.aim(b, from)
					b.bullets.laser(from, a, 560.0, 2.5, 0.85, 0.05, 6)
					l.append({"at": from, "a": a, "t": 0.85 + m * 0.12})
			for x in e.tm.get("bow", []):
				x.t -= dt
				if x.t <= 0.0:
					var u := Vector2.from_angle(x.a)
					for i in 9:   # 一支箭：尖头，后面一根杆
						var q: Vector2 = Vector2(-abs(i - 4) * 5.0, (i - 4) * 4.0).rotated(x.a) if i != 4 else Vector2.ZERO
						b.bullets.add(x.at + q, u * 168.0, 3, 0)
					for i in 3:
						b.bullets.add(x.at - u * (8.0 + i * 8.0), u * 168.0, 2, 6)
					for i in range(2, 26):   # 羽毛
						var q2: Vector2 = x.at + u * i * 17.0
						if q2.x < 2.0 or q2.x > W - 2.0 or q2.y > H - 2.0:
							continue
						var bl = b.bullets.add(Vector2(-9, -9), u.orthogonal() * (26.0 if i % 2 else -26.0) + Vector2(0, 16.0), 2, 2 if i % 2 else 6)
						Spells.hold(bl, i * 0.1 + 0.3)
						Spells2.lay(e, bl, q2, i * 0.1)
					Au.sfx("wind", -2.0, 0.0, 1.6)
			e.tm["bow"] = e.tm.get("bow", []).filter(func(x): return x.t > 0.0)
			Spells2.lay_tick(e, dt)
			if Spells.every(e, "b", 1.3, dt):
				var k: int = _n(e, "k")
				for bl in Spells.ring(b, P, 14, 48.0, randf() * TAU, 5, 4 if k % 2 else 3):
					if bl != null:
						bl.w = 0.14 if k % 2 else -0.14
