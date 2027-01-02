class_name Spells
## 精英 / Boss 的弹幕（v0.9 重做：更密、更华丽，每张符卡一个躲法主题）。
## 形状 0小圆 1大圆 2米粒 3小刀 4星弹 5蝴蝶 6札弹；颜色 0红 1蓝 2绿 3粉 4紫 5青 6白

static func every(e, key: String, iv: float, dt: float) -> bool:
	return Pat.every(e, key, iv, dt)

static func shot(b, pos: Vector2, ang: float, spd: float, shape: int, col: int):
	return b.bullets.add(pos, Vector2.from_angle(ang) * spd, shape, col)

static func ring(b, pos: Vector2, n: int, spd: float, off: float, shape: int, col: int) -> Array:
	var out := []
	for i in n:
		out.append(shot(b, pos, off + TAU * i / n, spd, shape, col))
	return out

## 方形的弹圈：每边 n 颗，速度按到中心的距离放大，张开后仍是正方形
static func square(b, pos: Vector2, n: int, spd: float, rot: float, shape: int, col: int) -> void:
	for side in 4:
		for i in n:
			var v := Vector2(1.0, -1.0 + 2.0 * i / n).rotated(rot + PI / 2.0 * side)
			b.bullets.add(pos + v * 8.0, v * spd, shape, col)

static func fan(b, pos: Vector2, base: float, n: int, spread: float, spd: float, shape: int, col: int) -> Array:
	var out := []
	for i in n:
		var a := base if n == 1 else base - spread / 2.0 + spread * i / (n - 1)
		out.append(shot(b, pos, a, spd, shape, col))
	return out

## 一朵整圈张开的花：petals 瓣，花尖快、花谷慢，越飞越大越清楚
static func flower(b, pos: Vector2, petals: int, n: int, spd: float, off: float, shape: int, col: int, deep := 0.45) -> void:
	for i in n:
		var a := TAU * i / n
		shot(b, pos, a + off, spd * (1.0 - deep + deep * absf(cos(a * petals / 2.0))), shape, col)

## 一圈摆成正多边形的弹，越飞越大形状不变：sides 条边、一共 n 颗
static func poly(b, pos: Vector2, sides: int, n: int, spd: float, off: float, shape: int, col: int) -> void:
	for i in n:
		var a := TAU * i / n
		shot(b, pos, a + off, spd * cos(PI / sides) / cos(fmod(a, TAU / sides) - PI / sides), shape, col)

## 照字画弹：rows 每个数字是一颗小弹的颜色，点是空的；整块一起按 vel 飘走
static func stamp(b, c: Vector2, rows: Array, vel: Vector2, step := 6.5, wait := 0.0) -> void:
	for y in rows.size():
		var r: String = rows[y]
		for x in r.length():
			if r[x] == ".":
				continue
			var bl = b.bullets.add(c + Vector2(x - (r.length() - 1) / 2.0, y - (rows.size() - 1) / 2.0) * step, vel, 0, int(r[x]))
			if wait > 0.0:
				hold(bl, wait)

static func aim(b, from: Vector2) -> float:
	return (b.player.position - from).angle()

## 给固定弹道加一点随机：方向 ±ang 弧度，速度 ±spd 比例
static func jitter(arr: Array, ang := 0.06, spd := 0.08) -> Array:
	for bl in arr:
		if bl != null:
			bl.vel = bl.vel.rotated(randf_range(-ang, ang)) * (1.0 + randf_range(-spd, spd))
	return arr

## 从水平方向扫过来的激光该亮多久：扫到屏幕底边离远侧 56 像素的地方就停，那一侧一直是安全区。
## 注意激光在预警时就已经在转，所以要减掉 warn。
static func sweep_life(b, P: Vector2, dir: float, rot: float, warn: float, lag := 0.0) -> float:
	var far := Vector2(56.0 if dir > 0.0 else G.FIELD_W - 56.0, b.field_h - 14.0)
	var a := (far - P).angle()
	return maxf(0.4, ((a if dir > 0.0 else PI - a) + lag) / rot - warn)

## 从一侧水平方向扫向另一侧的一组激光，远侧留出安全区。
## dir = 1 从右往左扫，-1 从左往右扫；n 道激光前后相隔 gap 弧度
static func sweep_lasers(b, e, dir: float, n: int, gap: float, rot: float, col: int, warn := 1.2, width := 6.0) -> void:
	var P: Vector2 = e.pos
	for i in n:
		var a0 := (0.0 if dir > 0.0 else PI) - dir * gap * i
		b.bullets.laser(e.pos, a0, 520.0, width, warn, sweep_life(b, P, dir, rot, warn, gap * i), (col + i * 2) % 7, dir * rot, e)

## 先静止 d 秒再出发
static func hold(bl, d: float) -> void:
	if bl == null:
		return
	bl.hold = bl.vel
	bl.vel = Vector2.ZERO
	bl.delay = d

## 爱丽丝的人偶：保持 n 个；被打掉的每 6 秒复活一个
static func _dolls(b, e, n: int, radius: float, dt: float, who := "a_doll") -> void:
	var alive := 0
	for en: EnemyLayer.Enemy in b.enemies.list:
		if en.owner == e and not en.dead and not en.gone:
			alive += 1
	if not e.tm.has("dolls"):
		e.tm["dolls"] = true
		for i in n:
			b.enemies.spawn(who, {"type": "orbit", "owner": e, "ang": TAU * i / n, "r": radius}, b.get_meta("hp_mult"))
		return
	if alive < n:
		e.tm["_rs"] = e.tm.get("_rs", 0.0) + dt
		if e.tm["_rs"] >= 6.0:
			e.tm["_rs"] = 0.0
			var ang := randf() * TAU
			b.enemies.spawn(who, {"type": "orbit", "owner": e, "ang": ang, "r": radius}, b.get_meta("hp_mult"))
			b.fx.burst(e.pos + Vector2.from_angle(ang) * radius, Color(1.0, 0.85, 0.5), 14, 24.0)
	else:
		e.tm["_rs"] = 0.0

static func run(e, id: String, dt: float, b) -> void:
	var t: float = e.pt
	var P: Vector2 = e.pos
	match id:
		# ---------------------------------------------------------------- 第一章
		"rumia0":
			if every(e, "a", 0.8, dt):
				ring(b, P, 22, 50.0, t * 0.7, 2, 4)
				ring(b, P, 22, 36.0, -t * 0.7 + 0.14, 2, 1)
			if every(e, "b", 1.5, dt):
				fan(b, P, aim(b, P), 7, 0.9, 80.0, 0, 0)
		"rumia1":  # 夜符「夜雀之歌」：左右交替扫出的弧形米弹，像鸟群展翅
			if every(e, "bird", 2.7, dt):   # 一只张开翅膀的夜雀
				stamp(b, P + Vector2(randf_range(-30.0, 30.0), 8.0), ["1.....1", "11...11", "1117111", ".11111.", "..111..", "...1..."], Vector2.from_angle(aim(b, P) + randf_range(-0.5, 0.5)) * 48.0, 6.0, 0.4)
			if every(e, "a", 0.08, dt):   # 弹量是原来的一半；弯得更缓、飞得更远，能到达屏幕下半
				var ph := fmod(t * 0.8, 1.0)
				var side := 1.0 if int(t * 0.8) % 2 == 0 else -1.0
				var a := PI / 2.0 + side * (1.25 - ph * 2.0)
				var bl = shot(b, P, a, 58.0 + ph * 30.0, 2, 1 if side > 0 else 4)
				bl.w = -side * 0.2
			if every(e, "b", 1.3, dt):
				fan(b, P, aim(b, P), 3, 0.35, 70.0, 1, 0)
			if Spells.every(e, "z3", 0.2, dt):   # 夜雀的羽毛，两股绕着往外飘
				for zm in 2:
					Spells.shot(b, P, t * 1.3 + TAU * zm / 2.0, 48.0, 2, 5 if zm else 6)
			if Spells.every(e, "z1", 1.6, dt):   # 黑暗里的蝴蝶
				Spells.ring(b, P, 16, 40.0, t, 5, 1)
		"dai0":
			if every(e, "a", 0.11, dt):
				for k in 6:
					shot(b, P, t * 1.1 + k * TAU / 6.0, 52.0, 2, 2)
			if every(e, "b", 1.1, dt):
				fan(b, P, aim(b, P), 5, 0.5, 82.0, 0, 6)
		"dai1":  # 妖精「绿野之风」：瞬移 → 三层延迟花环；顶部飘落旋转的叶弹
			if every(e, "tp", 2.6, dt):
				var green := Color(0.45, 1.0, 0.55)
				var old := P
				b.fx.burst(P, green, 30, 46.0)
				b.fx.burst(P, Color(0.8, 1.0, 0.85), 10, 22.0)
				e.pos = Vector2(randf_range(40, 160), randf_range(45, 95))
				e.target = e.pos
				P = e.pos
				for k in 14:   # 瞬移的绿色残光
					b.fx.spark(old.lerp(P, k / 13.0), green)
				b.fx.burst(P, green, 30, 46.0)
				b.fx.burst(P, Color(0.8, 1.0, 0.85), 10, 22.0)
				Au.sfx("smoke", -4.0)
				var off := randf() * TAU
				for layer in 3:
					for bl in ring(b, P, 20 + layer * 6, 34.0 + layer * 14.0, off + layer * 0.1, 0 if layer < 2 else 4, [2, 6, 2][layer]):
						hold(bl, 0.35 + layer * 0.12)
			if every(e, "leaf", 0.065, dt):
				var bl2 = b.bullets.add(Vector2(randf_range(0, G.FIELD_W), -4), Vector2(randf_range(-20, 20), 52.0), 2, 2)
				bl2.w = randf_range(-0.8, 0.8)
		"cirno1":  # 冰符「冰瀑」：两侧冰柱往外甩出再向中间折回，正前方留一条缝
			if every(e, "a", 0.06, dt):
				for side in [-1.0, 1.0]:
					var bl = b.bullets.add(P + Vector2(side * 8, 0), Vector2(side * randf_range(55, 80), randf_range(-10, 10)), 2, 5)
					bl.acc = Vector2(-side * 22.0, 58.0)
					bl.maxs = 95.0
			if every(e, "b", 1.4, dt):
				fan(b, P, aim(b, P), 5, 0.6, 70.0, 1, 1)
			if Spells.every(e, "z1", 1.3, dt):   # 冰柱上掉下来的冰花
				Spells.ring(b, P, 18, 42.0, t * 0.6, 10, 5)
		"cirno2":  # 冻符「完美冻结」：彩色乱弹 → 全部冻成白色 → 缓慢随机散开
			var c := fmod(t, 6.0)
			if c < 2.0:
				if every(e, "a", 0.022, dt):
					shot(b, P, randf() * TAU, randf_range(45.0, b.field_h * 0.4), 0 if randf() < 0.75 else 1, randi() % 6).tag = "pf"   # 速度按屏幕高度取，长屏也能铺满
			elif c < 3.6:
				if not e.tm.get("frozen", false):
					e.tm["frozen"] = true
					b.shake = 0.15
					b.fx.burst(P, Color(0.9, 1, 1), 30, 120.0)
					for bl: BulletLayer.Bullet in b.bullets.list:
						if bl.tag == "pf":
							bl.vel = Vector2.ZERO
							bl.col = 6
				if c > 2.1 and every(e, "c", 0.34, dt):   # 冻住的时候也不闲着：一圈霜花从她身边荡开
					ring(b, P, 14, 48.0, t * 1.7, 2, 6)
				if c > 2.3 and every(e, "b", 0.4, dt):
					fan(b, P, aim(b, P), 7, 0.8, 92.0, 2, 1)
			elif e.tm.get("frozen", false):
				e.tm["frozen"] = false
				for bl: BulletLayer.Bullet in b.bullets.list:
					if bl.tag == "pf":
						bl.vel = Vector2.from_angle(randf() * TAU) * 6.0
						bl.acc = bl.vel.normalized() * randf_range(20, 45)
						bl.maxs = 60.0
						bl.tag = ""
			if c > 3.6 and every(e, "d", 0.5, dt):   # 解冻以后，冰晶一圈一圈地落下来
				ring(b, P, 18, 46.0, t * 1.3, 2, 5)
		"cirno3":  # 雪符「钻石风暴」：Boss 周围随机炸开冰晶；星形雪花环缓缓旋转
			if every(e, "a", 0.04, dt):
				var p: Vector2 = P + Vector2.from_angle(randf() * TAU) * randf_range(0, 32)
				for i in 3:
					shot(b, p, randf() * TAU, randf_range(40, 105), 2 if randf() < 0.6 else 0, 5 if randf() < 0.7 else 6)
			if every(e, "b", 0.85, dt):
				ring(b, P, 14, 44.0, t * 0.6, 4, 5)
		# ---------------------------------------------------------------- 第二章
		"saku0":
			if every(e, "a", 0.66, dt):
				e.tm["z"] = -e.tm.get("z", 1.0)
				fan(b, P, aim(b, P) + 0.12 * e.tm["z"], 5, 0.7, 90.0, 3, 1)
			if every(e, "b", 2.5, dt):   # 一只越走越大的钟：十二个刻度，一长一短两根针
				var ck: int = e.tm.get("ck", 0)
				e.tm["ck"] = ck + 1
				for i in 12:
					shot(b, P, TAU * i / 12.0, 55.0, 3, 6)
					if i % 3 == 0:
						shot(b, P, TAU * i / 12.0, 50.0, 3, 7)
				for i in 5:
					shot(b, P, -PI / 2.0 + ck * 1.9, 14.0 + i * 7.5, 2, 7)
				for i in 3:
					shot(b, P, -PI / 2.0 + ck * 0.52, 14.0 + i * 7.5, 2, 0)
		"alice1":  # 咒符「上海人偶」：人偶绕着爱丽丝转并各自开火（打掉后 6 秒复活）；爱丽丝抛出会炸开的人偶弹
			_dolls(b, e, 4, 36.0, dt)
			if every(e, "a", 1.5, dt):
				ring(b, P, 16, 40.0, t * 0.7, 2, 5)
			if every(e, "b", 1.9, dt):   # 抛出人偶弹：飞一段后炸成一圈小弹
				for bl in fan(b, P, aim(b, P), 5, 1.5, 62.0, 7, int(t) % 6):
					bl.split = 1.1
					bl.split_n = 8
					bl.split_spread = TAU * 7.0 / 8.0
		"alice2":  # 战符「小小军势」：一排排札弹列队行军，缺口像蛇一样左右摆动
			if every(e, "a", 0.75, dt):
				var step: int = [-2, -1, 1, 2][randi() % 4]   # 缺口每排必定挪位，不能一条直线穿过去
				var g: int = e.tm.get("g", 5) + step
				if g < 1 or g > 8:
					g -= step * 2
				e.tm["g"] = g
				e.tm["row"] = e.tm.get("row", 0) + 1
				var xo := randf_range(-0.4, 0.4)          # 每排横向错开一点
				var sp := randf_range(41.0, 47.0)         # 每排下落速度略有不同
				for i in range(-1, 12):
					if i == g or i == g + 1:
						continue
					b.bullets.add(Vector2((i + 0.5 + xo) / 11.0 * G.FIELD_W, -4), Vector2(0, sp), 6, 1 if int(e.tm["row"]) % 2 == 0 else 5)
			if every(e, "b", 1.6, dt):
				fan(b, P, aim(b, P), 3, 0.4, 84.0, 3, 3)
			if Spells.every(e, "z1", 1.3, dt):   # 站在后面的人偶
				Spells.ring(b, P, 18, 42.0, t * 0.7, 7, 3)
		"alice3":  # 诅咒「魔彩光的上海人偶」：五个人偶各自射出缓缓转动的彩色激光
			if every(e, "dol", 2.8, dt):   # 戴着蝴蝶结的人偶
				stamp(b, P + Vector2(randf_range(-30.0, 30.0), 10.0), ["0.0.0", ".777.", "76667", ".666.", ".111.", "11111", "1.1.1"], Vector2.from_angle(aim(b, P) + randf_range(-0.55, 0.55)) * 44.0, 6.0, 0.4)
			_dolls(b, e, 5, 42.0, dt)
			if not e.tm.has("_las"):
				e.tm["_las"] = 1.0
			if every(e, "_las", 4.2, dt):
				var ci := 0
				for en: EnemyLayer.Enemy in b.enemies.list:
					if en.owner == e and not en.dead:
						b.bullets.laser(en.pos, (en.pos - P).angle(), 320.0, 4.5, 1.2, 1.8, ci % 7, 0.22, en)
						ci += 1
			if every(e, "a", 0.11, dt):
				shot(b, P, t * 1.9, 52.0, 2, int(t * 3.0) % 6)
				shot(b, P, t * 1.9 + PI, 52.0, 2, int(t * 3.0 + 3) % 6)
		"patb1":  # 火符「火神之光」：五条火焰旋臂
			if every(e, "a", 0.085, dt):
				for k in 5:
					var bl = shot(b, P, t * 1.5 + k * TAU / 5.0, 54.0, 2, 0)
					bl.w = 0.45
			if every(e, "b", 1.7, dt):
				fan(b, P, aim(b, P), 3, 0.3, 78.0, 1, 3)
		"patb3":  # 日符「皇家烈焰」：一圈圈向外加速的烈焰 + 缓慢转动的日冕激光
			if every(e, "a", 0.8, dt):
				e.tm["n"] = e.tm.get("n", 0) + 1
				var n3: int = e.tm["n"]
				for bl in ring(b, P, 26, 14.0, n3 * 0.12, 0 if n3 % 2 == 0 else 1, 0 if n3 % 2 == 0 else 7):
					bl.acc = bl.vel.normalized() * 34.0
					bl.maxs = 74.0
			if not e.tm.has("_c"):
				e.tm["_c"] = 2.0
			if every(e, "_c", 6.5, dt):
				e.tm["lr"] = -e.tm.get("lr", -0.12)
				var off6 := randf() * TAU
				for i in 6:
					b.bullets.laser(P, off6 + i * TAU / 6.0, 420.0, 6.0, 1.5, 2.4, 7, e.tm["lr"], e)
		"mei0":
			if every(e, "a", 0.45, dt):
				e.tm["n"] = e.tm.get("n", 0) + 1
				var n: int = e.tm["n"]
				ring(b, P, 22, 56.0, n * 0.16, 0 if n % 2 == 0 else 2, n % 6)
			if every(e, "b", 1.7, dt):
				fan(b, P, aim(b, P), 3, 0.3, 90.0, 1, 0)
		"mei1":  # 华符「芳华绚烂」：八瓣彩虹风车 + 绽开成小花的大玉
			if every(e, "a", 0.075, dt):
				var arm := 6 if G.run.chapter > 1 else 4   # 蕾米莉亚线第一章就会遇到，稍微放稀一点
				for k in arm:
					var bl = shot(b, P, t * 1.15 + k * TAU / arm, 50.0, 2, k % 6)
					bl.w = 0.32
			if every(e, "b", 1.5, dt):
				for bl in ring(b, P, 8, 55.0, randf() * TAU, 1, 3):
					bl.split = 0.9
					bl.split_n = 7 if G.run.chapter > 1 else 5
					bl.split_spread = TAU * (bl.split_n - 1.0) / bl.split_n
		"pat0":
			if every(e, "a", 0.8, dt):   # 火水木金土，每样一个形状
				var k2: int = e.tm.get("el", 0)
				var o := randf() * TAU
				e.tm["el"] = (k2 + 1) % 5
				match k2:
					0:   # 火：一把火舌，中间长两边短
						for i in 11:
							for j in 2:
								shot(b, P, aim(b, P) + (i - 5) * 0.15, 84.0 - absf(i - 5) * 4.0 - j * 11.0, 2, 0)
					1:   # 水：每颗大水珠旁边跟着两滴小的
						ring(b, P, 12, 40.0, o, 1, 1)
						ring(b, P, 12, 44.0, o + 0.17, 0, 5)
						ring(b, P, 12, 44.0, o - 0.17, 0, 5)
					2:   # 木：两层叶子，一层往左卷一层往右卷
						for s in [-1.0, 1.0]:
							for bl in ring(b, P, 20, 54.0, o, 2, 2):
								bl.w = s * 0.24
					3:   # 金：八个尖的星芒
						for i in 32:
							shot(b, P, o + TAU * i / 32.0, [66.0, 58.0, 53.0, 58.0][i % 4], 4, 6)
					4:   # 土：一块方砖
						square(b, P, 7, 44.0, o, 6, 7)
		"pat1":  # 火水符「燃素之雨」：漫天火雨 + 缓缓膨胀上浮的水泡
			if every(e, "a", 0.04, dt):
				var bl = b.bullets.add(Vector2(randf_range(0, G.FIELD_W), -4), Vector2(randf_range(-12, 12), randf_range(55, 95)), 2, 0)
				bl.w = randf_range(-0.2, 0.2)
			if every(e, "b", 1.0, dt):
				for bl in ring(b, P, 18, 12.0, randf() * TAU, 1, 1):
					bl.acc = bl.vel.normalized() * 30.0
					bl.maxs = 52.0
			if every(e, "_c", 5.0, dt):
				# 两道激光从外八字合拢成竖直平行（预警阶段就停稳），保持 1.8 秒后消失
				for s in [-1.0, 1.0]:
					var lz = b.bullets.laser(P + Vector2(s * 36.0, 0), PI / 2.0 - s * 0.6, 420.0, 7.0, 1.4, 1.8, 4, s * 0.6)
					lz.stop_a = PI / 2.0
					lz.has_stop = true
		"saku1":  # 幻象「月神之钟」：正反两圈飞刀旋转 + 停住后瞄准自机的刀环
			if every(e, "a", 0.42, dt):
				ring(b, P, 18, 62.0, t * 0.9, 3, 1)
				ring(b, P, 18, 62.0, -t * 0.9 + 0.17, 3, 5)
			if every(e, "b", 1.9, dt):
				for bl in ring(b, P, 24, 80.0, randf() * TAU, 3, 6):
					bl.tag = "sa"
					bl.go_spread = randf_range(-0.12, 0.12)
		"saku2":  # 幻世「The World」：撒刀 → 真·时间停止 → 布置刀阵 → 时间恢复
			var c2 := fmod(t, 6.6)
			if c2 < 2.2:
				e.tm["placed"] = 0
				if every(e, "a", 0.05, dt):
					shot(b, P, randf() * TAU, randf_range(50, 100), 3, 6).tag = "tw"
			elif not e.tm.get("stopped", false) and c2 < 2.5:
				e.tm["stopped"] = true
				b.timestop = 2.2
				b.banner = "幻世「The World」"
				b.banner_t = 1.2
				Au.sfx("stop")
				for bl: BulletLayer.Bullet in b.bullets.list:
					if bl.tag == "tw":
						bl.vel = Vector2.ZERO
						bl.col = 1
			elif e.tm.get("stopped", false) and b.timestop > 0.0:
				var k3: int = e.tm.get("placed", 0)
				if k3 < 4 and every(e, "ring", 0.4, dt):
					e.tm["placed"] = k3 + 1
					var easy: bool = e.def.has("ease")   # 蕾米莉亚第一章遇到的咲夜：刀阵离得远一点，缺口大一点
					var rad := (54.0 if easy else 44.0) + k3 * 11.0
					var gap := randi() % 10
					var off2 := randf() * TAU
					for i in 10:
						if i == gap or i == (gap + 1) % 10 or (easy and i == (gap + 2) % 10):
							continue
						var a3 := off2 + TAU * i / 10.0
						b.bullets.add(b.player.position + Vector2.from_angle(a3) * rad, Vector2.from_angle(a3 + PI) * 0.01, 3, 5, "tw")
			elif e.tm.get("stopped", false):
				e.tm["stopped"] = false
				for bl: BulletLayer.Bullet in b.bullets.list:
					if bl.tag == "tw":
						bl.vel = (b.player.position - bl.pos).normalized().rotated(randf_range(-0.12, 0.12)) * 62.0 * G.DIFF_SPEED
						bl.tag = ""
				var n2 := 16 if e.def.has("ease") else 22   # 时间一动，她手里又撒出两圈
				ring(b, P, n2, 64.0, randf() * TAU, 3, 6)
				ring(b, P, n2, 48.0, randf() * TAU, 3, 1)
		"saku3":  # 幻符「杀人玩偶」：三层刀环同时停住，再一齐射向自机
			if every(e, "a", 1.7, dt):
				var off3 := randf() * TAU
				for layer in 3:
					for bl in ring(b, P, 13 if G.run.chapter == 1 else 16, 48.0 + layer * 16.0, off3 + layer * 0.1, 3, [1, 5, 6][layer]):
						bl.tag = "sa"
						bl.go_spread = randf_range(-0.75, 0.75)   # 太集中的话会从四面八方同时扎过来，没有路
			if every(e, "b", 0.9, dt):
				fan(b, P, aim(b, P), 3, 0.3, 84.0, 3, 0)
			if every(e, "c", 1.2, dt):   # 刀环之间漏下来的银光
				ring(b, P, 18, 40.0, t * 0.7, 2, 6)
		# ---------------------------------------------------------------- 蕾米莉亚线
		"saku4":  # 奇术「误导」：两侧甩出的弧形飞刀绕向身后，正面的刀先虚晃一下再改向
			if every(e, "a", 0.11, dt):
				var ph4 := fmod(t * 0.9, 1.0)
				for s4 in [-1.0, 1.0]:
					var kb = shot(b, P, PI / 2.0 + s4 * (1.7 - ph4 * 0.7), 66.0 + ph4 * 18.0, 3, 1 if s4 > 0 else 5)
					kb.w = -s4 * 0.42
			if every(e, "b", 1.8, dt):
				for bl in fan(b, P, aim(b, P) + (0.7 if randf() < 0.5 else -0.7), 9, 1.0, 84.0, 3, 6):
					bl.tag = "sa"
					bl.go_spread = randf_range(-0.22, 0.22)
			if every(e, "c", 1.9, dt):
				var o4 := randf() * TAU
				ring(b, P, 20, 48.0, o4, 0, 0)
				ring(b, P, 20, 38.0, o4 + TAU / 40.0, 2, 4)
		"koa0":
			if every(e, "a", 0.7, dt):
				ring(b, P, 14, 44.0, t * 0.6, 1, 0)
				ring(b, P, 14, 60.0, -t * 0.6, 2, 4)
			if every(e, "b", 1.5, dt):
				fan(b, P, aim(b, P), 5, 0.6, 84.0, 0, 6)
		"koa1":  # 书架「整理不完的藏书」：左右两边轮流推出一排排书页，中间撒下大玉
			if every(e, "row", 0.62, dt):
				e.tm["sd"] = -e.tm.get("sd", 1.0)
				var sd: float = e.tm["sd"]
				var gp := randi() % 9
				for i in 11:
					if i == gp or i == gp + 1:
						continue
					var bk = b.bullets.add(Vector2(-4 if sd > 0 else G.FIELD_W + 4, 30.0 + i * (b.field_h - 60.0) / 11.0 + randf_range(-6, 6)), Vector2(sd * 46.0, 9.0), 6, [0, 1, 4, 2][int(t * 2.0) % 4])
					bk.acc = Vector2(0, 5.0)
			if every(e, "a", 1.1, dt):
				ring(b, P, 12, 42.0, randf() * TAU, 1, 0)
			if every(e, "b", 0.5, dt):
				jitter(fan(b, P, aim(b, P), 2, 0.3, 80.0, 2, 3))
		"fla1":  # 禁忌「莱瓦汀」：一柄大火剑扫过下方，沿途洒下停一会儿才散开的火星；每轮换边
			if not e.tm.has("_las"):
				e.tm["_las"] = 0.8
			if every(e, "_las", 5.2, dt):
				e.tm["ld"] = -e.tm.get("ld", -1.0)
				var dl: float = e.tm["ld"]
				e.tm["sw"] = b.bullets.laser(P, 0.0 if dl > 0.0 else PI, 560.0, 15.0, 1.0, sweep_life(b, P, dl, 0.62, 1.0), 0, dl * 0.62, e)
				b.bullets.laser(P, 0.0 if dl > 0.0 else PI, 560.0, 5.0, 1.0, sweep_life(b, P, dl, 0.62, 1.0), 3, dl * 0.62, e)
			var sw = e.tm.get("sw")
			if sw != null and sw.t > sw.warn and sw.t < sw.warn + sw.life and every(e, "em", 0.075, dt):
				var dv := Vector2.from_angle(sw.a)
				for i in 2:
					var em = b.bullets.add(P + dv * randf_range(30.0, 380.0), dv.orthogonal() * -signf(sw.rot) * randf_range(16.0, 40.0), 0 if randf() < 0.7 else 1, 0 if randf() < 0.6 else 3)
					hold(em, 0.5)
			if every(e, "a", 1.25, dt):
				ring(b, P, 20, 48.0, t * 0.8, 2, 0)
				ring(b, P, 12, 36.0, -t * 0.6, 0, 3)
			if every(e, "b", 2.4, dt):
				fan(b, P, aim(b, P), 5, 0.7, 78.0, 1, 0)
		"fla2":  # 禁忌「四重存在」：三个分身和本体一起转圈，各放一种弹幕（打掉的分身 6 秒后回来）
			_dolls(b, e, 3, 46.0, dt, "a_flan")
			var idx := 0
			for en: EnemyLayer.Enemy in b.enemies.list:
				if en.owner == e and not en.dead and not en.gone:
					idx += 1
					var ek: String = "c%d" % en.id
					match en.id % 3:
						0:
							if every(e, ek, 0.16, dt):
								shot(b, en.pos, t * 2.2 + idx, 54.0, 2, 1)
								shot(b, en.pos, t * 2.2 + idx + PI, 54.0, 2, 1)
						1:
							if every(e, ek, 1.3, dt):
								ring(b, en.pos, 16, 46.0, randf() * TAU, 0, 2)
						2:
							if every(e, ek, 1.5, dt):
								fan(b, en.pos, aim(b, en.pos), 5, 0.8, 72.0, 0, 3)
			if every(e, "a", 0.9, dt):
				ring(b, P, 18, 50.0, t * 0.7, 1, 0)
			if every(e, "b", 0.13, dt):
				shot(b, P, -t * 1.7, 58.0, 4, 4)
		"fla3":  # QED「495年的波纹」：屏幕各处荡开的波纹，碰到左右两边会弹回来一次，越到后面越密
			var iv3 := 0.95 if e.hp > e.max_hp * 0.5 else 0.7
			if every(e, "a", iv3, dt):
				var pw := Vector2(randf_range(20, G.FIELD_W - 20), randf_range(30, b.field_h * 0.62))
				for k in 6:   # 别在自机身边冒出来
					if pw.distance_to(b.player.position) > 85.0:
						break
					pw = Vector2(randf_range(20, G.FIELD_W - 20), randf_range(30, b.field_h * 0.45))
				e.tm["n"] = e.tm.get("n", 0) + 1
				b.fx.burst(pw, Color(1, 0.5, 0.6), 12, 24.0)
				for bl in ring(b, pw, 24, 42.0, randf() * TAU, 0 if e.tm["n"] % 3 else 2, int(e.tm["n"]) % 6):
					bl.bounce = 1
					hold(bl, 0.35)
			if every(e, "b", 2.0, dt):
				ring(b, P, 26, 50.0, t, 5, 0)
		# ---------------------------------------------------------------- 妹红线
		"mys0":
			if every(e, "flw", 2.5, dt):   # 夜里开的花，里外两层
				var fo := randf() * TAU
				flower(b, P, 6, 36, 50.0, fo, 2, 4)
				flower(b, P, 6, 18, 34.0, fo + PI / 6.0, 0, 5)
			if every(e, "a", 0.55, dt):
				e.tm["z"] = -e.tm.get("z", 1.0)
				for bl in fan(b, P, PI / 2.0 + 0.35 * e.tm["z"], 11, 2.0, 62.0, 2, 3):
					bl.w = 0.25 * e.tm["z"]
			if every(e, "b", 1.6, dt):
				fan(b, P, aim(b, P), 5, 0.5, 86.0, 0, 6)
		"mys1":  # 声符「枭的夜鸣声」：一圈圈声波荡开，波纹之间留着错开的缺口
			if every(e, "a", 0.5, dt):
				e.tm["n"] = e.tm.get("n", 0) + 1
				var gm: float = e.tm["n"] * 0.9
				for i in 34:
					if i % 17 >= 14:
						continue
					var bw = shot(b, P, gm + TAU * i / 34.0, 48.0, 0 if int(e.tm["n"]) % 2 else 2, 3 if int(e.tm["n"]) % 2 else 4)
					bw.w = 0.12 if int(e.tm["n"]) % 2 else -0.12
			if every(e, "b", 1.9, dt):
				for bl in fan(b, P, aim(b, P), 3, 0.8, 60.0, 5, 5):
					bl.split = 1.0
					bl.split_n = 5
					bl.split_spread = 1.6
		"kei1":  # 国符「三种神器」：剑（扇形激光）、镜（对开的双层光环）、玉（弯曲的勾玉流）轮番上阵
			var ck := fmod(t, 7.5)
			if ck < 2.5:
				if every(e, "_sw", 2.4, dt):
					var a1 := aim(b, P) + randf_range(-0.1, 0.1)
					for i in 5:
						b.bullets.laser(P, a1 + (i - 2) * 0.42 + 0.21, 520.0, 7.0, 1.0, 0.7, 6 if i % 2 else 5, 0.0, e)
				if every(e, "s", 0.45, dt):
					fan(b, P, PI / 2.0 + sin(t * 3.0) * 0.4, 9, 2.4, 62.0, 3, 6)
			elif ck < 5.0:
				if every(e, "m", 0.6, dt):
					ring(b, P, 14, 52.0, t * 0.9, 1, 2)
					ring(b, P, 16, 36.0, -t * 0.9, 0, 6)
			else:
				if every(e, "j", 0.09, dt):
					for s5 in [-1.0, 1.0]:
						var mg = shot(b, P, PI / 2.0 + s5 * (0.4 + fmod(t * 1.7, 1.5)), 64.0, 1, 3 if s5 > 0 else 2)
						mg.w = -s5 * 0.5
			if Spells.every(e, "z1", 1.3, dt):   # 神器上的光
				Spells.ring(b, P, 18, 42.0, t * 0.5, 4, 7)
		"kei2":  # 旧史「旧秘境史」：像写书一样一列列写下文字，写满后整页散开
			if every(e, "col", 0.55, dt):
				var c3: int = e.tm.get("c", 0)
				e.tm["c"] = (c3 + 1) % 8
				var cx := G.FIELD_W - (c3 + 0.5) * G.FIELD_W / 8.0 + randf_range(-3, 3)
				var hole := randi_range(2, 9)
				var wait := (8 - c3) * 0.36 + 0.5
				for i in 13:
					if absi(i - hole) <= 1:
						continue
					var tx = b.bullets.add(Vector2(cx, 24.0 + i * (b.field_h - 40.0) / 13.0), Vector2((-1.0 if c3 % 2 else 1.0) * 22.0, 34.0), 6, [2, 6, 5, 1][c3 % 4])
					hold(tx, wait + i * 0.03)
			if every(e, "a", 1.7, dt):
				ring(b, P, 14, 46.0, randf() * TAU, 0, 0)
		"kei3":  # 虚史「幻想乡传说」：两颗光球绕着慧音转，交错的红蓝弹幕里不断炸开大玉
			if every(e, "a", 0.17, dt):
				for s6 in [-1.0, 1.0]:
					var q: Vector2 = P + Vector2.from_angle(t * 1.3 * s6 + (0.0 if s6 > 0 else PI)) * 34.0
					for k in 2:
						shot(b, q, s6 * t * 1.25 + k * TAU / 2.0, 54.0, 2, 0 if s6 > 0 else 1)
			if every(e, "b", 2.2, dt):
				for bl in ring(b, P, 6, 50.0, randf() * TAU, 1, 2):
					bl.split = 1.1
					bl.split_n = 6
					bl.split_spread = TAU * 5.0 / 6.0
			if every(e, "c", 1.3, dt):   # 史书的残页，慢慢铺到下面
				ring(b, P, 20, 38.0, t * 0.45, 6, 6)
			if every(e, "_l", 7.5, dt):
				sweep_lasers(b, e, 1.0 if randf() < 0.5 else -1.0, 2, 0.75, 0.3, 2, 1.6, 4.0)
		"chen0":
			if every(e, "flw", 2.4, dt):   # 四瓣的梅花爪印，里外两层
				var fo := randf() * TAU
				flower(b, P, 4, 32, 54.0, fo, 2, 2)
				flower(b, P, 4, 16, 37.0, fo + PI / 4.0, 0, 0)
			if every(e, "tp", 2.2, dt):   # 四处乱窜，落点甩出一圈
				b.fx.burst(P, Color(1, 0.6, 0.3), 16, 26.0)
				e.target = Vector2(randf_range(35, 165), randf_range(45, 100))
				ring(b, P, 26, 56.0, randf() * TAU, 2, 0)
			if every(e, "a", 0.35, dt):
				fan(b, P, aim(b, P) + randf_range(-0.3, 0.3), 3, 0.5, 74.0, 0, 3)
		"chen1":  # 式符「飞翔晴明」：在屏幕上画出五芒星，停一下再向外飞散
			if every(e, "star", 1.7, dt):
				var ctr := Vector2(randf_range(50, 150), randf_range(60, 130))
				var rot := randf() * TAU
				var col: int = [0, 3, 2, 5][randi() % 4]
				for k in 5:
					var p0 := ctr + Vector2.from_angle(rot + k * TAU * 2.0 / 5.0) * 40.0
					var p1 := ctr + Vector2.from_angle(rot + (k + 1) * TAU * 2.0 / 5.0) * 40.0
					for i in 9:
						var ps := p0.lerp(p1, i / 9.0)
						var bs = b.bullets.add(ps, (ps - ctr).normalized().rotated(0.35) * (22.0 + ps.distance_to(ctr) * 0.9), 0 if i % 3 else 4, col)
						hold(bs, 0.5 + k * 0.08)
			if every(e, "a", 0.8, dt):
				ring(b, P, 14, 48.0, t * 0.8, 2, 6)
		"you0":
			if every(e, "a", 0.6, dt):
				e.tm["z"] = -e.tm.get("z", 1.0)
				for k in 3:
					fan(b, P, aim(b, P) + 0.25 * e.tm["z"], 7, 1.1, 56.0 + k * 14.0, 2, 2)
			if every(e, "b", 1.9, dt):
				ring(b, P, 22, 44.0, randf() * TAU, 1, 6)
		"you1":  # 人符「现世斩」：一道道斩击划过屏幕，刀痕上的光弹停一下再散落
			if every(e, "cut", 1.15, dt):
				var pc: Vector2 = b.player.position + Vector2(randf_range(-40, 40), randf_range(-70, 20))
				var ac := randf_range(-0.7, 0.7) + (PI if randf() < 0.5 else 0.0)
				var dc := Vector2.from_angle(ac)
				b.bullets.laser(pc - dc * 260.0, ac, 520.0, 7.0, 0.95, 0.22, 6)
				for i in 15:
					var q2 := pc + dc * (i - 7) * 17.0
					var bc = b.bullets.add(q2, dc.orthogonal() * (1.0 if i % 2 else -1.0) * randf_range(26.0, 44.0), 2, 2 if i % 2 else 5)
					hold(bc, 1.35)
					if q2.distance_to(b.player.position) < 26.0:   # 别直接画在自机身上
						bc.dead = true
			if every(e, "a", 0.9, dt):
				ring(b, P, 20, 52.0, t * 0.7, 0, 2)
			if every(e, "b", 2.3, dt):
				fan(b, P, aim(b, P), 4, 0.4, 88.0, 3, 6)
		"yyk1":  # 亡乡「亡我乡」：缓缓转动的灵光扇，光柱之间飘着一圈圈蝴蝶
			if not e.tm.has("_las"):
				e.tm["_las"] = 1.0
			if every(e, "_las", 5.6, dt):
				e.tm["ld"] = -e.tm.get("ld", -1.0)
				var ab := randf() * TAU
				for k in 6:
					b.bullets.laser(P, ab + k * TAU / 6.0, 520.0, 6.0, 1.4, 2.6, [3, 4, 1][k % 3], 0.24 * e.tm["ld"], e)
			if every(e, "a", 0.8, dt):
				var ld2: float = e.tm.get("ld", 1.0)
				for bl in ring(b, P, 18, 46.0, t * 0.5, 5, 3):
					bl.w = -0.18 * ld2
			if every(e, "b", 0.22, dt):
				jitter([shot(b, P, aim(b, P) + randf_range(-0.9, 0.9), 60.0, 2, 4)])
		"yyk2":  # 蝶符「凤蝶纹的死枪」：成群的蝴蝶先向两侧展开，再收拢成一支支长枪
			if every(e, "a", 1.5, dt):
				for s7 in [-1.0, 1.0]:
					for i in 12:
						var bf = shot(b, P, PI / 2.0 + s7 * (0.5 + i * 0.13), 88.0 - i * 2.0, 5, 3 if s7 > 0 else 1)
						bf.w = -s7 * (0.55 + i * 0.03)
						bf.drag = 0.25
			if every(e, "spear", 2.1, dt):
				var asp := aim(b, P)
				for i in 9:
					var sp2 = shot(b, P, asp, 60.0 + i * 9.0, 2, 4)
					sp2 = shot(b, P, asp - 0.5, 60.0 + i * 9.0, 2, 4)
					sp2 = shot(b, P, asp + 0.5, 60.0 + i * 9.0, 2, 4)
			if every(e, "c", 0.9, dt):
				ring(b, P, 16, 40.0, -t * 0.7, 0, 6)
		"yyk3":  # 「反魂蝶」：大玉缓缓铺开，五条蝶流不停旋转；体力过半后樱花也开始飘落
			if every(e, "a", 0.17, dt):
				for k in 5:
					var bfl = shot(b, P, t * 0.85 + k * TAU / 5.0, 50.0, 5, [3, 4, 1, 3, 4][k])
					bfl.w = 0.2
			if every(e, "b", 2.0, dt):
				ring(b, P, 14, 34.0, randf() * TAU, 1, 3)
			if every(e, "c", 3.4, dt):
				for bl in ring(b, P, 30, 70.0, randf() * TAU, 5, 6):
					bl.tag = "sa"
					bl.go_spread = randf_range(-0.8, 0.8)
			if e.hp < e.max_hp * 0.5 and every(e, "p", 0.13, dt):
				var pe = b.bullets.add(Vector2(randf_range(0, G.FIELD_W), -4), Vector2(randf_range(-14, 14), randf_range(38, 58)), 0, 3)
				pe.w = randf_range(-0.4, 0.4)
		# ---------------------------------------------------------------- 莲子线
		"kog0":
			if every(e, "a", 1.3, dt):   # 伞面一样张开的两层弧
				var ka := aim(b, P)
				fan(b, P, ka, 13, 2.2, 58.0, 0, 1)
				fan(b, P, ka, 12, 2.0, 74.0, 2, 5)
			if every(e, "b", 0.5, dt):
				jitter(fan(b, P, PI / 2.0 + randf_range(-0.8, 0.8), 3, 0.4, 66.0, 0, 5))
		"kog1":  # 伞符「大颗的泪雨」：泪滴先向上抛起，再变成雨落下来
			if every(e, "a", 0.1, dt):
				for s8 in [-1.0, 1.0]:
					var bd8 = b.bullets.add(P, Vector2(s8 * randf_range(4.0, 80.0), randf_range(-52.0, -20.0)), 0, 1 if s8 > 0 else 5)
					bd8.acc = Vector2(0, 42.0)
					bd8.maxs = 92.0
			if every(e, "b", 1.8, dt):
				ring(b, P, 14, 44.0, randf() * TAU, 1, 1)
			if every(e, "c", 0.95, dt):   # 伞面转起来甩出去的水珠
				for bl in ring(b, P, 20, 40.0, t * 0.8, 2, 5):
					bl.w = 0.22
			if every(e, "um", 2.4, dt):   # 茄子色的大伞撑开来飘下去
				stamp(b, Vector2(randf_range(34.0, G.FIELD_W - 34.0), P.y + 4.0), ["...4...", ".44444.", "4444444", "4.4.4.4", "...6...", "...6...", ".0.6...", ".00...."], Vector2(randf_range(-9.0, 9.0), 40.0), 6.5, 0.4)
		"kom0":
			if every(e, "a", 1.0, dt):   # 撒钱：三排钱币一样的圆弹，快慢不同
				var kb := aim(b, P)
				for k in 3:
					jitter(fan(b, P, kb, 7, 1.5, 48.0 + k * 17.0, 0, 6 if k == 1 else 4), 0.05)
			if every(e, "b", 2.1, dt):
				ring(b, P, 24, 50.0, randf() * TAU, 2, 0)
		"kom1":  # 死神「彼岸归航」：镰刀弧光来回收割，从两侧漂来的灵魂慢慢合拢
			if every(e, "a", 1.4, dt):
				var kd: float = -e.tm.get("d", 1.0)
				e.tm["d"] = kd
				for k in 2:
					for i in 16:
						var sc = shot(b, P, PI / 2.0 + kd * (1.3 - i * 0.16), 46.0 + i * 3.4 + k * 14.0, 2, 0)
						sc.w = -kd * 0.12
			if every(e, "b", 0.34, dt):
				var ky := randf_range(70.0, b.field_h - 30.0)
				var ks := 1.0 if randf() < 0.5 else -1.0
				b.bullets.add(Vector2(G.FIELD_W / 2.0 - ks * (G.FIELD_W / 2.0 + 4.0), ky), Vector2(ks * randf_range(22.0, 34.0), 8.0), 1, 2 if randf() < 0.5 else 6)
			if Spells.every(e, "z1", 1.2, dt):   # 船上带着的灵魂
				Spells.ring(b, P, 18, 42.0, t * 0.6, 13, 6 if fmod(t, 2.4) < 1.2 else 1)
		"smi1":  # 枪符「3D打印枪」：一把把枪打印出来，瞄准后连射；中间夹着彩色的弹环
			if every(e, "pis", 2.9, dt):   # 刚打印好的手枪
				stamp(b, P + Vector2(randf_range(-30.0, 30.0), 10.0), ["66666666", "66666666", ".665.6..", ".66.....", ".66....."], Vector2.from_angle(aim(b, P) + randf_range(-0.55, 0.55)) * 50.0, 6.0, 0.4)
			if every(e, "gun", 1.9, dt):
				for s9 in [-1.0, 0.0, 1.0]:
					var gp: Vector2 = P + Vector2(s9 * 55.0, 16.0 + randf_range(-8, 8))
					b.fx.burst(gp, Color(0.8, 0.6, 1.0), 10, 14.0)
					var ga := aim(b, gp) + randf_range(-0.12, 0.12)
					b.bullets.laser(gp, ga, 520.0, 3.0, 0.7, 0.12, 4)
					for i in 6:
						hold(shot(b, gp, ga, 72.0 + i * 9.0, 3, 6 if i % 2 else 4), 0.75)
			if every(e, "a", 0.75, dt):
				e.tm["c"] = e.tm.get("c", 0) + 1
				ring(b, P, 21, 48.0, t * 0.6, 0, [4, 3, 1][int(e.tm["c"]) % 3])
				if int(e.tm["c"]) % 2 == 0:   # 打印剩下的碎屑
					ring(b, P, 16, 36.0, -t * 0.4, 6, 5)
		"smi2":  # 念力「念动力 电波塔」：两座电波塔一圈圈放出电波，被念力举起的碎片一起砸落
			if every(e, "a", 1.05, dt):
				for s1 in [-1.0, 1.0]:
					var tp := Vector2(G.FIELD_W / 2.0 + s1 * 72.0, 62.0)
					b.fx.burst(tp, Color(1, 0.4, 0.5), 8, 18.0)
					ring(b, tp, 22, 50.0, t * 0.5 * s1, 2, 0 if s1 > 0 else 1)
			if every(e, "b", 2.6, dt):
				for i in 14:
					var up = b.bullets.add(Vector2(randf_range(8, G.FIELD_W - 8), randf_range(16.0, 90.0)), Vector2(randf_range(-10, 10), randf_range(64, 92)), 1 if i % 3 == 0 else 4, 6 if i % 2 else 4)
					hold(up, 0.9 + i * 0.03)
			if every(e, "c", 1.5, dt):
				fan(b, P, aim(b, P), 5, 0.7, 76.0, 3, 5)
		"smi3":  # 「幻视吧！异世界的狂气」：卡牌旋涡正反两层，符文大阵不断收缩后散开
			if every(e, "a", 0.17, dt):
				for k in 4:
					var c1 = shot(b, P, t * 0.95 + k * TAU / 4.0, 56.0, 6, 4)
					c1.w = 0.22
					var c2 = shot(b, P, -t * 0.8 + k * TAU / 4.0, 46.0, 6, 0)
					c2.w = -0.22
			if every(e, "rune", 3.0, dt):
				var rc := Vector2(randf_range(50, 150), randf_range(70, 150))
				for i in 28:
					var ra := TAU * i / 28.0
					hold(b.bullets.add(rc + Vector2.from_angle(ra) * 34.0, Vector2.from_angle(ra + (0.9 if i % 2 else -0.9)) * 46.0, 4 if i % 2 else 0, 6 if i % 2 else 3), 0.8)
			if every(e, "c", 2.2, dt):
				fan(b, P, aim(b, P), 3, 0.5, 70.0, 1, 1)
		"aya0":
			if every(e, "flw", 3.2, dt):   # 三片风刃，里外两层
				var fo := randf() * TAU
				flower(b, P, 3, 33, 58.0, fo, 2, 2)
				flower(b, P, 3, 16, 39.0, fo + PI / 3.0, 0, 6)
			if every(e, "tp", 1.9, dt):   # 高速横移，沿途甩下弹幕
				e.target = Vector2(170.0 if P.x < 100.0 else 30.0, randf_range(45, 95))
			if every(e, "a", 0.18, dt):
				fan(b, P, PI / 2.0 + sin(t * 4.0) * 0.4, 3, 0.9, 62.0, 2, 0 if int(t * 2) % 2 else 6)
			if every(e, "b", 1.5, dt):
				fan(b, P, aim(b, P), 7, 0.9, 88.0, 2, 3)
		"aya1":  # 风神「天狗颪」：从山顶刮下来的风，叶刃随风向整片偏转
			if every(e, "wind", 2.4, dt):
				e.tm["wd"] = 1.0 if randf() < 0.5 else -1.0
				ring(b, P, 24, 62.0, randf() * TAU, 1, 6)
			if every(e, "a", 0.12, dt):
				var wd: float = e.tm.get("wd", 1.0)
				var lf = b.bullets.add(Vector2(randf_range(-30, G.FIELD_W + 30), -4), Vector2(wd * 16.0, randf_range(62, 88)), 2, 2 if randf() < 0.6 else 6)
				lf.w = -wd * 0.12
			if every(e, "b", 0.9, dt):
				fan(b, P, aim(b, P), 9, 1.7, 58.0, 2, 0)
			if Spells.every(e, "z1", 1.3, dt):   # 卷起来的叶子
				Spells.ring(b, P, 20, 42.0, t * 0.6, 8, 2)
		"nit0":
			if every(e, "flw", 2.6, dt):   # 水花，里外两层
				var fo := randf() * TAU
				flower(b, P, 8, 40, 48.0, fo, 0, 5)
				flower(b, P, 8, 20, 33.0, fo + PI / 8.0, 0, 1)
			if every(e, "a", 0.14, dt):   # 两股水流左右摆动
				for s2 in [-1.0, 1.0]:
					shot(b, P + Vector2(s2 * 14.0, 6), PI / 2.0 + s2 * 0.35 + sin(t * 2.2) * 0.6, 72.0, 0, 1 if s2 > 0 else 5)
			if every(e, "b", 1.6, dt):
				ring(b, P, 20, 46.0, randf() * TAU, 2, 5)
		"nit1":  # 光学「光学迷彩」：先放出看得见的弹环，再从藏身处洒出两组交错的水花
			if every(e, "tp", 2.6, dt):
				b.fx.burst(P, Color(0.5, 0.9, 1.0), 22, 34.0)
				e.pos = Vector2(randf_range(40, 160), randf_range(45, 105))
				e.target = e.pos
				b.fx.burst(e.pos, Color(0.5, 0.9, 1.0), 22, 34.0)
				for k in 3:
					ring(b, e.pos, 20, 40.0 + k * 13.0, k * 0.16, 2 if k % 2 else 0, [1, 5, 6][k])
			if every(e, "a", 0.45, dt):
				for bl in fan(b, P, aim(b, P) + sin(t * 2.0) * 0.5, 5, 1.0, 64.0, 0, 5):
					bl.w = 0.2 * sin(t * 3.0)
			if every(e, "b", 1.9, dt):
				for bl in fan(b, P, PI / 2.0, 4, 2.2, 52.0, 1, 1):
					bl.split = 1.0
					bl.split_n = 6
					bl.split_spread = 2.4
		"san1":  # 秘术「灰色奇术」：一颗颗五芒星画好后，五条边各自飞散
			if every(e, "star", 1.3, dt):
				var ctr2: Vector2 = P + Vector2(randf_range(-46, 46), randf_range(-6, 40))
				var rt2 := randf() * TAU
				for k in 5:
					var a0 := ctr2 + Vector2.from_angle(rt2 + k * TAU * 2.0 / 5.0) * 46.0
					var a1b := ctr2 + Vector2.from_angle(rt2 + (k + 1) * TAU * 2.0 / 5.0) * 46.0
					var dirk := Vector2.from_angle(rt2 + k * TAU / 5.0 + randf_range(-0.1, 0.1))
					for i in 10:
						var psn := a0.lerp(a1b, i / 10.0)
						hold(b.bullets.add(psn, dirk * 40.0 + (psn - ctr2) * 0.55, 2, [0, 1, 2, 6, 3][k]), 0.35 + k * 0.09 + i * 0.008)
			if every(e, "a", 1.0, dt):
				ring(b, P, 18, 44.0, t * 0.6, 0, 2)
			if every(e, "fan", 1.9, dt):   # 御币一挥，几张符朝你飞来
				fan(b, P, aim(b, P), 5, 0.75, 66.0, 6, 6)
		"san2":  # 奇迹「白昼的客星」：客星在高处亮起，光束洒向四方，星屑从天而降
			if every(e, "sun", 3.4, dt):
				var su := Vector2(randf_range(40, 160), 34.0)
				var sa := randf_range(0.0, 0.5)
				b.fx.burst(su, Color(1, 1, 0.7), 26, 40.0)
				for k in 6:
					b.bullets.laser(su, sa + k * 0.52, 520.0, 6.0, 1.2, 0.8, 7 if k % 2 else 6, 0.06 if randf() < 0.5 else -0.06)
				for bl in ring(b, su, 26, 52.0, randf() * TAU, 4, 7):
					hold(bl, 1.2)
			if every(e, "a", 0.15, dt):
				b.bullets.add(Vector2(randf_range(4, G.FIELD_W - 4), -4), Vector2(randf_range(-12, 12), randf_range(48, 74)), 4, [7, 6, 5][randi() % 3])
			if every(e, "b", 1.1, dt):
				fan(b, P, aim(b, P), 7, 1.3, 62.0, 2, 2)
		"san3":  # 准备「召请建御名方神」：左右两道符札旋臂夹出通路，神风一阵阵改变方向；御柱从天而降
			if every(e, "a", 0.13, dt):
				for k in 3:
					var o1 = shot(b, P, t * 1.1 + k * TAU / 3.0, 58.0, 6, 2)
					o1.w = 0.15
					var o2 = shot(b, P, -t * 1.1 + PI + k * TAU / 3.0, 50.0, 2, 6)
					o2.w = -0.15
			if every(e, "pil", 2.8, dt):
				var px0: float = clampf(b.player.position.x + randf_range(-20, 20), 15.0, G.FIELD_W - 15.0)
				for k in 2:
					b.bullets.laser(Vector2(px0 if k == 0 else fposmod(px0 + randf_range(60, 130), G.FIELD_W), -4), PI / 2.0, 520.0, 13.0, 1.3, 0.45, 0)
			if every(e, "b", 1.8, dt):
				ring(b, P, 16, 42.0, randf() * TAU, 1, 1)
		# ---------------------------------------------------------------- 第三章
		"tewi0":
			if every(e, "a", 0.45, dt):
				e.tm["z"] = -e.tm.get("z", 1.0)
				fan(b, P, aim(b, P) + 0.3 * e.tm["z"], 6, 0.5, 86.0, 2, 3)
			if every(e, "b", 2.0, dt):
				jitter(ring(b, P, 48, 50.0, randf() * TAU, 4, 3))
		"tewi1":  # 兔符「因幡的素兔」：会在墙上反弹的大玉 + 星弹花环
			if every(e, "a", 0.6, dt):
				for bl in ring(b, P, 12, 58.0, t * 0.8, 1, 3):
					bl.bounce = 1
			if every(e, "b", 0.4, dt):
				shot(b, P, aim(b, P), 92.0, 0, 6)
			if every(e, "c", 1.4, dt):
				ring(b, P, 20, 40.0, -t, 4, 6)
		"rei0":
			if every(e, "a", 0.9, dt):
				fan(b, P, aim(b, P), 7, 0.8, 84.0, 2, 0)
			if every(e, "b", 1.8, dt):
				var wo := randf() * TAU
				for i in 48:   # 一圈抖动的电波
					shot(b, P, wo + TAU * i / 48.0, 46.0 + 9.0 * sin(TAU * i / 6.0), 0, 4 if i % 6 < 3 else 3)
		"rei1":  # 幻波「赤眼催眠」：旋转的红色激光 + 停顿后重新瞄准的幻觉弹环
			if not e.tm.has("_las"):
				e.tm["_las"] = 1.0
			if every(e, "_las", 6.0, dt):   # 两道激光从一侧扫过下方约 3/5 就消失，每轮换边
				e.tm["ld"] = -e.tm.get("ld", -1.0)
				sweep_lasers(b, e, e.tm["ld"], 2, 0.5, 0.5, 0, 1.1, 7.0)
			if every(e, "a", 1.6, dt):
				var n2 := 0
				for bl in ring(b, P, 22, 76.0, t, 0, 4):
					n2 += 1
					bl.col = 0 if n2 % 2 == 0 else 4
					bl.tag = "sa"
					bl.go_spread = randf_range(-0.4, 0.4)
				for bl in ring(b, P, 15, 40.0, -t, 1, 0):   # 里面一圈慢慢散开的红眼睛
					if bl != null:
						bl.w = 0.1
		"kagu1":  # 难题「佛御石之钵」：三条激光互成 120°（风车），一起转约 65° 后消失，每轮换方向、起始角随机；
			# 稀疏的固定弹道与激光反向旋转，另有少量缓慢的自机狙
			if not e.tm.has("_las"):
				e.tm["_las"] = 0.8
			if every(e, "_las", 7.0, dt):
				e.tm["ld"] = -e.tm.get("ld", -1.0)
				var rs: float = 0.46 * e.tm["ld"]
				var life3 := deg_to_rad(82.0) / absf(rs) - 1.2   # 预警的 1.2 秒也在转，要算进去
				var a0 := randf() * TAU
				for k in 3:
					b.bullets.laser(P, a0 + k * TAU / 3.0, 520.0, 6.0, 1.2, life3, (k * 2) % 7, rs, e)
			if every(e, "a", 0.3, dt):
				var ld: float = e.tm.get("ld", 1.0)
				for k in 6:   # 六条弹臂，三白三金，像钵上的光
					shot(b, P, -ld * t * 0.55 + k * TAU / 6.0, 46.0 if k % 2 == 0 else 41.0, 2, 6 if k % 2 == 0 else 7)
			if every(e, "b", 1.7, dt):
				fan(b, P, aim(b, P), 2, 0.18, 40.0, 0, 3)
		"kagu2":  # 难题「火鼠的皮衣」：旋转的火球一边飞一边向两侧洒下火星
			if every(e, "a", 0.4, dt):
				for k in 3:
					var bl = shot(b, P, t * 0.9 + k * TAU / 3.0, 40.0, 1, 0)
					bl.emit = 0.3
			if every(e, "b", 1.6, dt):
				fan(b, P, aim(b, P), 5, 0.5, 86.0, 2, 3)
		"kagu3":  # 难题「蓬莱的玉枝」：七色枝条不断分叉，长成一棵光之树
			if every(e, "a", 0.85, dt):
				var kn: int = e.tm.get("k", 0)
				e.tm["k"] = kn + 1
				var bare := 1 + randi() % 5   # 每棵树有一根枝条是空的，那里能走；左右轮流歪一点
				for i in 7:
					if i == bare:
						continue
					var a5 := PI / 2.0 + (i - 3) * 0.32 + (0.12 if kn % 2 else -0.12)
					var bl = shot(b, P, a5, 52.0, 0, [0, 1, 2, 3, 4, 5, 7][i])
					bl.split = 0.55
					bl.split_n = 2
					bl.split_spread = 0.55
					bl.split_depth = 2
			if every(e, "b", 0.26, dt):   # 旋臂叠在树枝上太密，只留四条
				for i in 4:
					shot(b, P, t * 1.4 + i * TAU / 4.0, 45.0, 4, (i + int(t)) % 7)
		# ---------------------------------------------------------------- 终章
		"ran0":
			if every(e, "a", 0.7, dt):
				e.tm["z"] = -e.tm.get("z", 1.0)
				jitter(ring(b, P, 36, 56.0, t * 0.5 * e.tm["z"], 2, 3))
			if every(e, "b", 1.4, dt):
				fan(b, P, aim(b, P), 10, 0.9, 92.0, 6, 0)
		"ran1":  # 式神「十二神将之宴」：十二个式神绕着蓝旋转，各自向外开火
			if every(e, "a", 0.15, dt):
				for i in 12:
					var a6: float = t * 0.9 + i * TAU / 12.0
					jitter([shot(b, P + Vector2.from_angle(a6) * 28.0, a6 + 0.5, 58.0, 6, i % 6)])
			if every(e, "b", 1.8, dt):
				jitter(ring(b, P, 72, 34.0, randf() * TAU, 0, 6))
		"sui0":  # 萃香的热身：甩出去的酒葫芦炸成一圈，中间夹着锁链一样的长串
			if every(e, "a", 2.3, dt):
				for i in 3:
					var gq = shot(b, P, aim(b, P) + (i - 1) * 0.75, 62.0, 1, 3)
					gq.split = 0.95
					gq.split_n = 13
					gq.split_spread = TAU * 12.0 / 13.0
			if every(e, "b", 1.15, dt):
				e.tm["z"] = -e.tm.get("z", 1.0)
				for i in 7:
					for k in 5:
						shot(b, P, t * 0.35 * e.tm["z"] + i * TAU / 7.0 + k * 0.05 * e.tm["z"], 44.0 + k * 8.0, 0, 4 if k % 2 else 6)
		"sui1":  # 「百万鬼夜行」：萃（四面八方聚拢到一点）→ 疏（穿过中心散向全场），小鬼们排队从两边走过
			if every(e, "a", 2.1, dt):
				var tw: float = -e.tm.get("tw", 0.32)
				e.tm["tw"] = tw
				var off := randf() * TAU
				for r9 in 3:
					var n9 := 30 + r9 * 6
					for i in n9:
						var a9 := off + r9 * 0.1 + TAU * i / n9
						var gb = shot(b, P + Vector2.from_angle(a9) * (76.0 + r9 * 20.0), a9 + PI + tw, 47.0 + r9 * 10.0, [2, 0, 5][r9], [3, 4, 0][r9])
						gb.hold = gb.vel
						gb.vel = Vector2.ZERO
						gb.delay = 0.55
				b.fx.burst(P, Color(1.0, 0.7, 0.4), 24, 110.0)
				Au.sfx("phase", -12.0)
			if every(e, "b", 0.55, dt):   # 鬼火的队伍：一排排从左右两侧横着走过
				var row: int = e.tm.get("row", 0)
				e.tm["row"] = row + 1
				var sd := 1.0 if (row / 5) % 2 == 0 else -1.0
				var y9: float = b.field_h * (0.52 + 0.1 * ((row / 5) % 4))
				var og = b.bullets.add(Vector2(-6.0 if sd > 0 else G.FIELD_W + 6.0, y9), Vector2(sd * 38.0, 0), 1, 0 if row % 2 else 3)
				og.w = sd * 0.05
			if every(e, "c", 1.6, dt):
				fan(b, P, aim(b, P), 5, 0.7, 82.0, 4, 6)
		"yuk1":  # 境符「四重结界」：四面八方推来的弹墙，每面墙留一个缺口；中心不断放蝴蝶
			if every(e, "wall", 1.1, dt):
				var side2: int = e.tm.get("side", 0)
				e.tm["side"] = (side2 + 1) % 4
				var gap2 := randi_range(2, 11)
				for i in 14:
					if abs(i - gap2) <= 1:
						continue
					var f := (i + 0.5) / 14.0
					match side2:
						0: b.bullets.add(Vector2(f * G.FIELD_W, -4), Vector2(0, 42), 6, 4)
						1: b.bullets.add(Vector2(-4, f * b.field_h * 0.8), Vector2(42, 0), 6, 1)
						2: b.bullets.add(Vector2(G.FIELD_W + 4, f * b.field_h * 0.8), Vector2(-42, 0), 6, 1)
						3: b.bullets.add(Vector2(f * G.FIELD_W, -4), Vector2(0, 30), 6, 3)
			if every(e, "b", 1.0, dt):
				ring(b, P, 16, 50.0, t * 0.8, 5, 4)
			if every(e, "sq", 4.4, dt):   # 四层方形结界，一层套一层地转着向外张开
				for k in 4:
					square(b, P, 6, 26.0 + 9.0 * k, t * 0.5 + k * PI / 8.0, 6, [4, 1, 3, 0][k])
		"yuk2":  # 结界「光与暗的网目」：左右交叉的激光织成网，网眼里飞出蝴蝶
			if every(e, "_las", 3.4, dt):
				# 每轮随机角度和偏移，从屏幕上下全范围织出整张网；网会缓慢平移
				var ang := randf_range(0.42, 0.72)
				var gap := 74.0
				var off := randf() * gap
				var light: bool = e.tm.get("light", true)
				e.tm["light"] = not light
				var drift := randf_range(-0.04, 0.04)
				var y: float = -b.field_h + off
				while y < b.field_h:
					b.bullets.laser(Vector2(-2, y), ang, 700.0, 5.0, 1.2, 1.4, 6 if light else 4, drift)
					b.bullets.laser(Vector2(G.FIELD_W + 2, y + gap * 0.5), PI - ang, 700.0, 5.0, 1.2, 1.4, 4 if light else 6, -drift)
					y += gap
			if every(e, "a", 0.4, dt):
				fan(b, P, aim(b, P) + randf_range(-0.3, 0.3), 3, 0.5, 66.0, 5, 4 if randf() < 0.5 else 1)
			if every(e, "r", 1.7, dt):   # 光与暗：黑白两圈米粒反向错开
				ring(b, P, 18, 44.0, t, 2, 6)
				ring(b, P, 18, 36.0, -t, 2, 4)
		"yuk3":  # 「弹幕结界」：围绕自机出现的弹环向内收拢（留缺口）；紫的双螺旋蝴蝶
			if every(e, "a", 2.2, dt):
				var pp: Vector2 = b.player.position
				var gap3 := randi() % 32
				var off5 := randf() * TAU
				for i in 32:
					if abs(i - gap3) <= 1 or abs(i - gap3) >= 31:
						continue
					var a7 := off5 + TAU * i / 32.0
					var bl = b.bullets.add(pp + Vector2.from_angle(a7) * 130.0, Vector2.from_angle(a7 + PI) * 42.0, 0, 4 if i % 2 == 0 else 1)
					hold(bl, 0.5)
			var arms: int = 1 if e.hp > e.max_hp * 0.5 else 2   # 体力过半后螺旋翻倍
			if every(e, "b", 0.12, dt):
				for k in arms:
					shot(b, P, t * 2.0 + PI * k, 58.0, 5, 4)
					shot(b, P, -t * 2.0 + PI + PI * k, 58.0, 5, 3)
			if every(e, "c", 3.0, dt):   # 大弹慢慢铺开的底阵
				ring(b, P, 12, 30.0, t * 0.7, 1, 1)
				ring(b, P, 24, 38.0, t * 0.7, 0, 6)
		_:
			if SpellsEx.IDS.has(id):
				SpellsEx.run(e, id, dt, b)
			elif SpellsElite.IDS.has(id):
				SpellsElite.run(e, id, dt, b)
			elif SpellsElite2.IDS.has(id):
				SpellsElite2.run(e, id, dt, b)
			elif SpellsMid.IDS.has(id):
				SpellsMid.run(e, id, dt, b)
			elif SpellsMoon.IDS.has(id):
				SpellsMoon.run(e, id, dt, b)
			elif SpellsBack.IDS.has(id):
				SpellsBack.run(e, id, dt, b)
			elif SpellsTemple.IDS.has(id):
				SpellsTemple.run(e, id, dt, b)
			elif SpellsUnder.IDS.has(id):
				SpellsUnder.run(e, id, dt, b)
			elif SpellsTsuku.IDS.has(id):
				SpellsTsuku.run(e, id, dt, b)
			elif SpellsSenkai.IDS.has(id):
				SpellsSenkai.run(e, id, dt, b)
			elif SpellsCastle.IDS.has(id):
				SpellsCastle.run(e, id, dt, b)
			elif SpellsYama.IDS.has(id):
				SpellsYama.run(e, id, dt, b)
			elif SpellsCave.IDS.has(id):
				SpellsCave.run(e, id, dt, b)
			elif SpellsBeast.IDS.has(id):
				SpellsBeast.run(e, id, dt, b)
			elif SpellsJinkei.IDS.has(id):
				SpellsJinkei.run(e, id, dt, b)
			elif SpellsKikei.IDS.has(id):
				SpellsKikei.run(e, id, dt, b)
			elif SpellsElite3.IDS.has(id):
				SpellsElite3.run(e, id, dt, b)
			elif SpellsSange.IDS.has(id):
				SpellsSange.run(e, id, dt, b)
			elif SpellsPris.IDS.has(id):
				SpellsPris.run(e, id, dt, b)
			elif SpellsYori.IDS.has(id):
				SpellsYori.run(e, id, dt, b)
			elif id == "forge":   # 符卡工房里玩家自己拼的
				Forge.step(b.trial.card, e.tm, e.pt, dt, b, e.pos)
			elif SpellsHeian.IDS.has(id):
				SpellsHeian.run(e, id, dt, b)
			elif SpellsHell.IDS.has(id):
				SpellsHell.run(e, id, dt, b)
			elif SpellsBoss2.IDS.has(id):
				SpellsBoss2.run(e, id, dt, b)
			elif SpellsOkina.IDS.has(id):
				SpellsOkina.run(e, id, dt, b)
			elif SpellsTrial.IDS.has(id):
				SpellsTrial.run(e, id, dt, b)
			else:
				Spells2.run(e, id, dt, b)
