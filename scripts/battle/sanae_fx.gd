class_name SanaeFx
extends Node2D
## 早苗（v0.116）：信仰与两位神明、专属攻符「九字切」「遗忘之祭仪」、三套符卡和专属秘符。
##
## 信仰：擦弹、捡东西、打倒敌人都会涨，在脚下一笔一笔画出一颗五角星；画满就自动请一位神明出手。
## 那一刻站在左半边，来的是诹访子（青蛙跳出去吃掉敌弹）；站在右半边，来的是神奈子（御柱砸下来）。

const COL := Color(0.55, 1.0, 0.72)
const BLUE := Color(0.55, 0.78, 1.0)
const GOLD := Color(1.0, 0.93, 0.6)
const NEED := 74.0

var b
var on := false        # 自机是早苗（弹幕试炼里不算）
var faith := 0.0
var graze_n := 0.0     # 这一秒里擦弹已经涨了多少
var call_n := 0        # 这场请了几次神
var call_t := 0.0      # 请神的光还亮多久
var call_side := 0
var wind_t := 0.0      # 乘风者
var eaten := 0         # 妖力掠夺者：消掉了几发
var ask_t := 0.0       # 摩西之路：还开着多久
var ask_x := 0.0
var frogs := []        # {pos, from, to, t, dur, hop, dmg, r, big}
var kujis := []        # {pos, r, t, n, dmg, br, hold, hit}
var rites := []        # 忘却之祭仪：{pos, a, r, t, stay, eat, dmg, br, fly, tg, hit}
var falls := []        # 从天上掉下来的东西 / 客星：{x, y, t, dmg, w, star, hit}
var gale_t := 0.0      # 神之风
var gale_max := 1.0
var gale_dps := 0.0
var gale_cd := 0.0
var gale_eat := 0
var snakes := []       # 大蛇：{pts, vel, t, dmg, r, col, hit}
var frog_tex: Texture2D

func setup(battle) -> void:
	b = battle
	on = G.run.char == "sanae" and b.trial == null
	frog_tex = G.tex("sn_frog")
	if on:
		G.youmu_k = 0.0
		faith = need() * 0.2

func need() -> float:
	return NEED * (0.8 if G.has("sn_frogcard") else 1.0)

func gain(n: float) -> void:
	if on:
		faith = minf(need(), faith + n)

func _m() -> float:
	return G.dmg_now() * G.reso_mult("pillar") * (1.4 if G.has("pl_yasaka") else 1.0) * (0.5 if G.has("sniper") else 1.0)

func tick(dt: float) -> void:
	var play: bool = b.state == "play"
	if on:
		_tick_faith(dt, play)
	_tick_frogs(dt)
	_tick_kujis(dt)
	_tick_rites(dt)
	_tick_falls(dt)
	if gale_t > 0.0:
		_tick_gale(dt)
	_tick_snakes(dt)
	if ask_t > 0.0:
		_tick_sea(dt)
	queue_redraw()

# ---------------------------------------------------------------- 信仰
func _tick_faith(dt: float, play: bool) -> void:
	graze_n = maxf(0.0, graze_n - dt * 5.0)
	call_t = maxf(0.0, call_t - dt)
	wind_t = maxf(0.0, wind_t - dt)
	G.youmu_k = 0.3 * faith / need() if G.has("sn_fruit") else 0.0
	if not play or b.enemies.alive() == 0:
		return
	gain(dt * (1.4 + (3.0 if G.has("sn_pray") and b.player.focus_t > 0.3 else 0.0)))
	if faith >= need():
		faith = 0.0
		miracle()

## 站在哪一边：-1 左（诹访子），1 右（神奈子）
func side() -> int:
	return -1 if b.player.position.x < G.FIELD_W / 2.0 else 1

func miracle() -> void:
	call_side = side()
	call_t = 1.1
	call_n += 1
	b.feat["miracle"] = b.feat.get("miracle", 0) + 1
	var both := G.has("sn_penta")
	var who := "神明一起来了" if both else "诹访子大人！" if call_side < 0 else "神奈子大人！"
	b.fx.text(b.player.position + Vector2(0, -22), who, COL if call_side < 0 else BLUE)
	Au.sfx("phase", -6.0, 0.0, 1.25)
	if both or call_side < 0:
		_suwako(0.75 if both and call_side > 0 else 1.0)
	if both or call_side > 0:
		_kanako(0.75 if both and call_side < 0 else 1.0)
	if G.has("sn_wind"):
		wind_t = 5.0
	if G.has("sn_sea"):
		ask_t = 2.6
		ask_x = b.player.position.x
	if G.has("sn_rice"):
		b.items.drop_power(b.player.position + Vector2(0, -60), 2)
		b.items.drop_coins(b.player.position + Vector2(0, -60), 2)
	if G.has("sn_fall"):
		for i in 16:
			falls.append({"x": randf_range(10.0, G.FIELD_W - 10.0), "y": -12.0 - i * 13.0, "dmg": 17.0 * _m(), "kind": i % 4, "aim": i % 2 == 0})
	if G.has("sn_lot"):
		_lot()
	if call_n >= 8:
		G.ach("sanae8")

## 暴乱神签连掷：每次请神顺便抽一支
func _lot() -> void:
	var r := randf()
	var s := ""
	if r < 0.12:
		if G.run.shield < 3:
			G.run.shield += 1
		s = "大吉：护身结界 +1"
	elif r < 0.45:
		b.add_bomb(0.25)
		s = "吉：符卡充能"
	elif r < 0.8:
		b.bullet_slow_t = maxf(b.bullet_slow_t, 2.5)
		s = "小吉：敌弹变慢"
	else:
		b.items.drop_coins(b.player.position + Vector2(0, -50), 5)
		s = "凶……捡到了几枚钱"
	b.fx.text(b.player.position + Vector2(0, -34), s, GOLD)

## 坤神招来：青蛙一跳一跳，专往敌弹密的地方落
func _suwako(k: float) -> void:
	var n := 5 + (3 if G.has("sn_kon") else 0)
	for i in n:
		_frog(b.player.position, 2, 20.0 * (1.35 if G.has("sn_kon") else 1.0), 27.0 * _m() * k, i * 0.05, i, n)

func _frog(p: Vector2, hops: int, r: float, dmg: float, wait := 0.0, i := 0, n := 5, atk := false) -> void:
	frogs.append({"pos": p, "from": p, "to": p, "t": -wait, "dur": 0.0, "hop": hops, "dmg": dmg, "r": r, "i": i, "n": n, "atk": atk})

func _frog_spot(f: Dictionary) -> Vector2:
	# 从身边找一颗敌弹当落脚点；没有弹就往敌人那边跳。符卡放出来的（atk）直奔敌人
	if f.atk and f.hop <= 2:
		var es: Array = b.enemies.list.filter(func(e): return not e.dead and e.pos.y > -4.0)
		if not es.is_empty():
			var e2 = es[f.i % es.size()]
			var to: Vector2 = e2.pos + Vector2.from_angle(f.i * 2.4) * 9.0
			return to if f.hop == 1 else f.pos.lerp(to, 0.55)
	var near := []
	for bl: BulletLayer.Bullet in b.bullets.list:
		if not bl.dead and bl.delay <= 0.0 and bl.pos.distance_squared_to(f.pos) < 78.0 * 78.0 and bl.pos.y > 8.0:
			near.append(bl)
	if not near.is_empty():
		var bl = near[(f.i * 7 + f.hop * 3) % near.size()]
		return bl.pos + bl.vel * 0.3
	var a: float = -PI / 2.0 + (f.i - (f.n - 1) / 2.0) * 0.42
	var tg = b.shots.nearest(f.pos, b.enemies.list)
	if tg != null and tg.pos.distance_to(f.pos) < 90.0:
		return tg.pos
	return f.pos + Vector2.from_angle(a) * 48.0

func _tick_frogs(dt: float) -> void:
	for f in frogs:
		f.t += dt
		if f.t < 0.0:
			continue
		if f.dur <= 0.0:   # 起跳
			f.from = f.pos
			f.to = _frog_spot(f)
			f.to = Vector2(clampf(f.to.x, 6.0, G.FIELD_W - 6.0), clampf(f.to.y, 10.0, b.field_h - 10.0))
			f.dur = 0.3
			f.t = 0.0
		f.pos = f.from.lerp(f.to, minf(1.0, f.t / f.dur))
		if f.t < f.dur:
			continue
		f.hop -= 1
		f.dur = 0.0
		var last: bool = f.hop <= 0
		_eat(f.pos, f.r * (1.35 if last else 0.9))
		b.dmg_src = "miracle"
		for e: EnemyLayer.Enemy in b.enemies.list:
			if not e.dead and e.pos.distance_to(f.pos) < f.r + e.radius + (8.0 if last else 0.0):
				e.hurt(f.dmg * (1.0 if last else 0.6), b)
		b.fx.burst(f.pos, COL, 12 if last else 6, f.r * (1.6 if last else 1.0))
		Au.sfx("graze", -4.0, 0.1, 0.7)
	frogs = frogs.filter(func(f): return f.hop > 0)

## 请神时消掉的敌弹：妖力掠夺者会把它们变成星星打回去
func _eat(p: Vector2, r: float) -> int:
	var n := 0
	for bl: BulletLayer.Bullet in b.bullets.list:
		if not bl.dead and bl.pos.distance_squared_to(p) < r * r:
			bl.dead = true
			b.bullets._van(bl)
			_ate(bl.pos)
			n += 1
	return n

func _ate(p: Vector2) -> void:
	eaten += 1
	if G.has("sn_spoil") and eaten % 2 == 0:
		_star(p, 10.0 * _m(), "sn_spoil")

func _star(p: Vector2, dmg: float, src: String, a := INF) -> void:
	b.shots.spawn("star", p, Vector2.from_angle(a if a != INF else -PI / 2.0 + randf_range(-0.9, 0.9)) * 190.0, dmg, {"homing": 8.0, "life": 2.4, "src": src})

## 乾神招来：御柱朝敌人砸下来，留在原地挡弹
func _kanako(k: float) -> void:
	var es: Array = b.enemies.list.filter(func(e): return not e.dead and e.pos.y > 0.0)
	var n := 3 + (3 if G.has("sn_ken") else 0)
	for i in n:
		var x := randf_range(16.0, G.FIELD_W - 16.0)
		var y := randf_range(40.0, 130.0)
		if not es.is_empty() and i < maxi(3, n - 1):
			var e = es[i % es.size()]
			x = clampf(e.pos.x + (0.0 if i < es.size() else randf_range(-10.0, 10.0)), 8.0, G.FIELD_W - 8.0)
			y = e.pos.y
		b.shots.add_zone(x, 8.0, 0.35 + i * 0.12, 50.0 * _m() * k, y)

## 海水分开之日：以刚才站的地方为中心，劈开一条竖直的路
func _tick_sea(dt: float) -> void:
	ask_t -= dt
	var w := 21.0 * minf(1.0, (2.6 - ask_t) * 5.0)
	for bl: BulletLayer.Bullet in b.bullets.list:
		if not bl.dead and absf(bl.pos.x - ask_x) < w:
			bl.dead = true
			b.bullets._van(bl)
			_ate(bl.pos)

# ---------------------------------------------------------------- 由别处调用的钩子
func on_graze() -> void:
	if on and graze_n < 6.0:
		graze_n += 1.0
		gain(1.0)

func on_item(kind: String) -> void:
	if on:
		gain((0.7 if kind != "coin" else 0.4) + (1.0 if kind == "coin" and G.has("sn_sell") else 0.0))

func on_kill() -> void:
	gain(0.8)

func on_wave() -> void:
	if G.has("sn_first"):
		gain(need() * 0.4)

func rate() -> float:
	return 1.0 / 0.72 if wind_t > 0.0 else 1.0

# ---------------------------------------------------------------- 九字切：横竖九道光
func kuji(pos: Vector2, dmg: float, lv: int, br: int, again := true) -> void:
	kujis.append({"pos": pos, "r": 27.0 if lv < 2 else 33.0, "t": 0.0, "n": 0, "dmg": dmg, "br": br, "hold": 1.3 if br == 0 else 0.12, "again": again and br == 1, "lv": lv, "eat": (6 if lv < 2 else 9) + (6 if br == 0 else 0)})

func _tick_kujis(dt: float) -> void:
	for q in kujis:
		q.t += dt
		b.dmg_src = "kuji"
		while q.n < 9 and q.t >= q.n * 0.045:
			var flat: bool = q.n % 2 == 0      # 五横四竖，轮着来
			var off: float = ((q.n / 2) - (2.0 if flat else 1.5)) / 2.0 * q.r * 0.86
			for e: EnemyLayer.Enemy in b.enemies.list:
				if e.dead:
					continue
				var d: Vector2 = e.pos - q.pos
				var along: float = absf(d.x if flat else d.y)
				var cross: float = absf((d.y if flat else d.x) - off)
				if along < q.r + e.radius and cross < 6.0 + e.radius:
					e.hurt(q.dmg, b)
			if q.n % 3 == 0:
				Au.sfx("eknife", -12.0, 0.05, 1.7 + q.n * 0.05)
			q.n += 1
			if q.n == 9:
				if q.again:   # 连切：再找另一个敌人划一遍
					var es: Array = b.enemies.list.filter(func(e): return not e.dead and e.pos.y > 0.0 and e.pos.distance_to(q.pos) > q.r)
					var p2: Vector2 = q.pos if es.is_empty() else es[randi() % es.size()].pos
					_later.append([p2, q.dmg * 0.6, q.lv])
				b.fx.burst(q.pos, COL, 8, q.r)
		if q.n >= 9 and q.eat > 0:   # 划完以后，格子里的敌弹散掉几发
			for bl: BulletLayer.Bullet in b.bullets.list:
				if q.eat <= 0:
					break
				if not bl.dead and absf(bl.pos.x - q.pos.x) < q.r and absf(bl.pos.y - q.pos.y) < q.r and bl.delay <= 0.0:
					q.eat -= 1
					bl.dead = true
					b.bullets._van(bl)
	kujis = kujis.filter(func(q): return q.t < 0.4 + q.hold)
	for x in _later:
		kuji(x[0], x[1], x[2], -1, false)
	_later.clear()
var _later := []

# ---------------------------------------------------------------- 忘却之祭仪：身边转着的大五角星，挡一会儿弹，再飞出去
func rite(dmg: float, lv: int, br: int) -> void:
	rites.append({"pos": b.player.position, "a": randf() * TAU, "r": 4.0, "big": 25.0 if lv < 2 else 29.0, "t": 0.0, "stay": 1.3 + (1.0 if br == 1 else 0.0), "eat": 14 + (14 if br == 1 else 0), "dmg": dmg, "br": br, "vel": Vector2.ZERO, "hit": {}, "fly": 0.0})
	Au.sfx("shield", -12.0, 0.05, 1.5)

func _tick_rites(dt: float) -> void:
	for q in rites:
		q.t += dt
		q.a += dt * (2.2 if q.fly <= 0.0 else 7.0)
		q.r = move_toward(q.r, q.big, dt * 70.0)
		if q.t < q.stay:
			q.pos = b.player.position
		else:
			if q.fly <= 0.0:
				var tg = b.shots.nearest(q.pos, b.enemies.list)
				q.vel = (Vector2.UP if tg == null else (tg.pos - q.pos).normalized()) * 210.0
				Au.sfx("eknife", -8.0, 0.05, 0.8)
			q.fly += dt
			q.pos += q.vel * dt
		if q.eat > 0:   # 星的边上碰到敌弹就擦掉
			for bl: BulletLayer.Bullet in b.bullets.list:
				if bl.dead or bl.delay > 0.0:
					continue
				var d: float = bl.pos.distance_to(q.pos)
				if absf(d - q.r) < 4.5 + bl.r or q.fly > 0.0 and d < q.r:
					bl.dead = true
					b.bullets._van(bl)
					q.eat -= 1
					if q.eat <= 0:
						break
		b.dmg_src = "own_rite"
		for e: EnemyLayer.Enemy in b.enemies.list:
			if not e.dead and e.pos.distance_to(q.pos) < q.r + e.radius and b.t_now >= q.hit.get(e.id, 0.0):
				q.hit[e.id] = b.t_now + 0.14
				e.hurt(q.dmg * (1.0 if q.fly > 0.0 else 0.5), b)
				q.vel *= 0.72   # 碰到敌人慢下来，多磨几下
				if q.br == 0 and not q.has("burst") and q.fly > 0.0:   # 奇迹五角星：五个角飞出去
					q["burst"] = true
					for i in 5:
						_star(q.pos + Vector2.from_angle(q.a + TAU * i / 5.0) * q.r, q.dmg * 1.1, "own_rite", q.a + TAU * i / 5.0)
	rites = rites.filter(func(q): return q.fly < 1.5 and q.pos.y > -40.0)

# ---------------------------------------------------------------- 第一套符卡：呼唤神风的星之仪式 / 神之风 / 八坂之神风
func bomb_gale(k: int, m: float) -> void:
	gale_t = [0.0, 2.4, 3.2, 4.2][k] * (1.5 if G.has("sna_koan") else 1.0)
	gale_max = gale_t
	gale_dps = [0.0, 210.0, 255.0, 310.0][k] * m
	gale_cd = 0.0
	b.player.invuln = maxf(b.player.invuln, gale_t + 0.6)
	Au.sfx("laser", -4.0, 0.0, 0.6)

func _tick_gale(dt: float) -> void:
	gale_t -= dt
	gale_cd -= dt
	b.shake = maxf(b.shake, 0.05)
	var c: Vector2 = b.player.position
	var reach: float = (gale_max - gale_t) * 420.0
	for bl: BulletLayer.Bullet in b.bullets.list:   # 敌弹被卷起来，绕着往外甩出去
		if bl.dead:
			continue
		var d: Vector2 = bl.pos - c
		if d.length() < reach:
			bl.pos += (d.normalized() * 190.0 + d.orthogonal().normalized() * 260.0 + Vector2(0, -120.0)) * dt
			bl.vel = d.normalized() * 60.0
			bl.delay = 0.0
			if bl.pos.x < -4.0 or bl.pos.x > G.FIELD_W + 4.0 or bl.pos.y < -4.0 or bl.age > 9.0 or randf() < dt * 2.5:
				bl.dead = true
				b.bullets._van(bl)
				gale_eat += 1
				if G.has("sna_master") and gale_eat % 2 == 0:
					_star(bl.pos.clamp(Vector2(4, 4), Vector2(G.FIELD_W - 4.0, b.field_h - 4.0)), 15.0 * _m(), "sna_master")
	if gale_cd <= 0.0:
		gale_cd = 0.1
		b.dmg_src = "bomb"
		for e: EnemyLayer.Enemy in b.enemies.list:
			if not e.dead and e.pos.y > -10.0:
				e.hurt(gale_dps * 0.1, b)

# ---------------------------------------------------------------- 第二套符卡：白昼的客星 / 客星璀璨之夜 / 客星辉煌之夜
func bomb_nova(k: int, m: float) -> void:
	var n := int([0, 7, 11, 17][k] * (1.4 if G.has("snb_more") else 1.0))
	for i in n:
		falls.append({"star": true, "x": 0.0, "wait": 0.15 + i * 0.16, "t": 0.0, "dmg": 62.0 * m, "i": i, "w": 15.0 + 2.0 * k, "set": false})
		for j in 2:   # 旁边再落两束细的，随便落在哪里
			falls.append({"star": true, "x": 0.0, "wait": 0.2 + i * 0.16 + j * 0.07, "t": 0.0, "dmg": 20.0 * m, "i": i, "w": 5.0 + k, "set": false, "thin": true})
	b.player.invuln = maxf(b.player.invuln, 1.2 + n * 0.12)
	if G.has("snb_kana"):   # 召请建御名方神：同时砸下四根御柱
		_kanako(1.0)

func _tick_falls(dt: float) -> void:
	for f in falls:
		if f.has("star"):
			_tick_nova(f, dt)
			continue
		f.y += (230.0 + f.kind * 14.0) * dt
		if f.aim and f.y > 0.0:
			var tg = b.shots.nearest(Vector2(f.x, f.y), b.enemies.list)
			if tg != null:
				f.x = move_toward(f.x, tg.pos.x, 95.0 * dt)
		var p := Vector2(f.x, f.y)
		b.dmg_src = "sn_fall"
		for e: EnemyLayer.Enemy in b.enemies.list:
			if not e.dead and e.pos.distance_to(p) < 7.0 + e.radius:
				e.hurt(f.dmg, b)
				b.fx.burst(p, GOLD, 6, 14.0)
				f["dead"] = true
				break
		for bl: BulletLayer.Bullet in b.bullets.list:
			if not bl.dead and bl.pos.distance_squared_to(p) < 81.0:
				bl.dead = true
				b.bullets._van(bl)
	falls = falls.filter(func(f): return not f.has("dead") and (f.has("star") or f.y < b.field_h + 10.0))

func _tick_nova(f: Dictionary, dt: float) -> void:
	f.t += dt
	if f.t < f.wait:
		return
	if not f.set:
		f.set = true
		var es: Array = b.enemies.list.filter(func(e): return not e.dead and e.pos.y > -4.0)
		f.x = randf_range(10.0, G.FIELD_W - 10.0) if es.is_empty() or f.has("thin") else clampf(es[f.i % es.size()].pos.x + randf_range(-7.0, 7.0), 6.0, G.FIELD_W - 6.0)
	if f.t >= f.wait + 0.2 and not f.has("hit"):
		f["hit"] = true
		b.dmg_src = "bomb"
		for e: EnemyLayer.Enemy in b.enemies.list:
			if not e.dead and absf(e.pos.x - f.x) < f.w + e.radius:
				e.hurt(f.dmg, b)
		for bl in b.bullets.list if not f.has("thin") else []:   # 细的只伤敌人，不消弹
			if not bl.dead and absf(bl.pos.x - f.x) < f.w:
				bl.dead = true
				b.bullets._van(bl)
		if not f.has("thin"):
			b.shake = maxf(b.shake, 0.12)
			Au.sfx("eknife", -2.0, 0.08, 0.8)
	if f.t > f.wait + 0.5:
		f["dead"] = true

# ---------------------------------------------------------------- 第三套符卡：操纵蛤蟆 / 云泳大蛇 / 神代大蛇
func bomb_beast(k: int, m: float) -> void:
	b.player.invuln = maxf(b.player.invuln, [0.0, 2.2, 3.4, 4.4][k])
	if k == 1 or k == 3:
		var n := 9 if k == 1 else 7
		for i in n:
			_frog(b.player.position, 4 if i % 2 == 0 else 3, 28.0, 52.0 * m, i * 0.06, i, n, true)
	if k >= 2:
		_snake(m, [0.0, 0.0, 3.4, 4.4][k], 8.5 if k == 2 else 11.0, 72.0 if k == 2 else 54.0, Color(0.96, 0.98, 1.0), 0.0)
	if G.has("snc_green"):
		_snake(m, 3.0, 6.0, 24.0, Color(0.5, 0.95, 0.55), 0.5)

func _snake(m: float, t: float, r: float, dmg: float, col: Color, late: float) -> void:
	var p := Vector2(b.player.position.x, b.field_h + 14.0)
	var pts := []
	for i in 26:
		pts.append(p + Vector2(0, i * 3.0))
	snakes.append({"pts": pts, "vel": Vector2(0, -250), "t": t + late, "wait": late, "dmg": dmg * m, "r": r, "col": col, "hit": {}, "age": 0.0})
	Au.sfx("laser", -6.0, 0.0, 0.5)

func _tick_snakes(dt: float) -> void:
	for q in snakes:
		q.age += dt
		if q.age < q.wait:
			continue
		q.t -= dt
		var head: Vector2 = q.pts[0]
		var tg = b.shots.nearest(head, b.enemies.list)
		if q.t < 0.0:   # 时间到了，往天上游走
			q.vel = q.vel.lerp(Vector2(0, -330), minf(1.0, dt * 4.0))
		elif tg != null and q.age - q.wait > 0.25:
			var want: Vector2 = (tg.pos + Vector2.from_angle(q.age * 5.0) * 26.0 - head).normalized() * 270.0
			q.vel = q.vel.lerp(want, minf(1.0, dt * 5.5))
		head += q.vel * dt + q.vel.orthogonal().normalized() * sin(q.age * 11.0) * 60.0 * dt
		q.pts[0] = head
		for i in range(1, q.pts.size()):   # 身子跟着头走
			var d: Vector2 = q.pts[i] - q.pts[i - 1]
			if d.length() > 5.0:
				q.pts[i] = q.pts[i - 1] + d.normalized() * 5.0
		b.dmg_src = "bomb"
		for e: EnemyLayer.Enemy in b.enemies.list:
			if e.dead or b.t_now < q.hit.get(e.id, 0.0):
				continue
			for i in range(0, q.pts.size(), 3):
				if e.pos.distance_to(q.pts[i]) < q.r + e.radius:
					q.hit[e.id] = b.t_now + 0.14
					e.hurt(q.dmg, b)
					if G.has("snc_bind"):
						e.slow_t = maxf(e.slow_t, 1.5)
						b.bullet_slow_t = maxf(b.bullet_slow_t, 0.5)
					break
		for bl: BulletLayer.Bullet in b.bullets.list:
			if bl.dead:
				continue
			for i in range(0, q.pts.size(), 3):
				if bl.pos.distance_squared_to(q.pts[i]) < pow(q.r + 7.0, 2):
					bl.dead = true
					b.bullets._van(bl)
					break
	snakes = snakes.filter(func(q): return q.t > -1.6)

func busy() -> bool:
	return gale_t > 0.0 or not snakes.is_empty() or falls.any(func(f): return f.has("star"))

# ---------------------------------------------------------------- 绘制
func hud_line() -> Array:
	return ["信仰", faith / need(), COL if side() < 0 else BLUE, 5]

static func star_pts(c: Vector2, r: float, a: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in 6:   # 一笔画的五角星
		p.append(c + Vector2.from_angle(a + TAU * (i * 2 % 5) / 5.0) * r)
	return p

## 实心小星星
func _solid(c: Vector2, r: float, a: float, col: Color) -> void:
	var p := PackedVector2Array()
	for i in 10:
		p.append(c + Vector2.from_angle(a + TAU * i / 10.0) * (r if i % 2 == 0 else r * 0.45))
	draw_colored_polygon(p, col)

func _draw() -> void:
	if b == null:
		return
	var pp: Vector2 = b.player.position
	if on and b.state == "play":
		_draw_faith(pp)
	if ask_t > 0.0:   # 分开的海
		var w := 21.0 * minf(1.0, (2.6 - ask_t) * 5.0) * minf(1.0, ask_t * 4.0)
		draw_rect(Rect2(ask_x - w, 0, w * 2.0, b.field_h), Color(0.4, 0.8, 1.0, 0.10))
		for sg in [-1.0, 1.0]:
			var pl := PackedVector2Array()
			var y := 0.0
			while y <= b.field_h:
				pl.append(Vector2(ask_x + sg * (w + 2.0 * sin(y * 0.12 + b.t_now * 7.0)), y))
				y += 8.0
			draw_polyline(pl, Color(0.75, 0.95, 1.0, 0.7), 2.0)
	if gale_t > 0.0:
		_draw_gale(pp)
	for f in falls:
		if f.has("star"):
			_draw_nova(f)
		elif f.y > -8.0:
			_solid(Vector2(f.x, f.y), 6.0, b.t_now * 5.0 + f.kind, [GOLD, COL, BLUE, Color(1, 0.75, 0.85)][f.kind])
	for q in kujis:
		_draw_kuji(q)
	for q in rites:
		var a: float = clampf(1.0 if q.fly <= 0.0 else (1.5 - q.fly) * 3.0, 0.0, 1.0)
		draw_arc(q.pos, q.r, 0.0, TAU, 36, Color(COL, 0.35 * a), 1.0)
		var st := star_pts(q.pos, q.r, q.a)
		draw_polyline(st, Color(COL, 0.3 * a), 4.0)
		draw_polyline(st, Color(1, 1, 1, 0.8 * a), 1.0)
		for i in 5:
			_solid(q.pos + Vector2.from_angle(q.a + TAU * i / 5.0) * q.r, 3.0, q.a, Color(GOLD, a))
	for f in frogs:
		if f.t < 0.0:
			continue
		var k: float = f.t / maxf(f.dur, 0.01)
		var up := sin(clampf(k, 0.0, 1.0) * PI) * 13.0
		draw_circle(f.pos, 4.0, Color(0, 0, 0, 0.25))
		var sc: float = f.r / 20.0 * (1.0 + up * 0.02)
		var sz := frog_tex.get_size() * sc
		draw_texture_rect(frog_tex, Rect2(f.pos - Vector2(sz.x / 2.0, sz.y / 2.0 + up), sz), false)
	for q in snakes:
		_draw_snake(q)

func _draw_faith(pp: Vector2) -> void:
	var r := 15.0
	var f := faith / need() * 5.0
	var st := star_pts(pp, r, -PI / 2.0)
	var col: Color = COL if side() < 0 else BLUE
	for i in 5:   # 五笔，涨满一笔画一笔
		var k := clampf(f - i, 0.0, 1.0)
		if k > 0.0:
			draw_line(st[i], st[i].lerp(st[i + 1], k), Color(col, 0.5 if f > 4.0 else 0.34), 1.0)
	if f > 3.8:   # 快满了：两边亮起来，提示站哪边请哪位
		var a := 0.10 + 0.06 * sin(b.t_now * 8.0)
		if side() < 0:
			draw_rect(Rect2(0, b.field_h * 0.55, 3, b.field_h * 0.45), Color(COL, a * 3.0))
		else:
			draw_rect(Rect2(G.FIELD_W - 3.0, b.field_h * 0.55, 3, b.field_h * 0.45), Color(BLUE, a * 3.0))
	if call_t > 0.0:   # 请神的一瞬间：脚下的星放大、变亮
		var k2 := 1.0 - call_t / 1.1
		draw_polyline(star_pts(pp, 15.0 + 60.0 * k2, -PI / 2.0), Color(COL if call_side < 0 else BLUE, 0.8 * (1.0 - k2)), 2.0)

func _draw_gale(pp: Vector2) -> void:
	var a: float = minf(1.0, gale_t * 2.0) * minf(1.0, (gale_max - gale_t) * 4.0)
	var t: float = b.t_now
	draw_rect(Rect2(0, 0, G.FIELD_W, b.field_h), Color(0.45, 0.95, 0.75, 0.07 * a))
	for i in 34:   # 一道道旋着往外走的风
		var ph := fmod(t * 0.9 + i * 0.381, 1.0)
		var r := 16.0 + 230.0 * ph
		var an := i * 2.399 + t * 3.2 + ph * 2.0
		var ln := 0.5 + 0.5 * (1.0 - ph)
		var col: Color = [Color(1, 1, 1), COL, Color(0.75, 1.0, 0.95)][i % 3]
		draw_arc(pp, r, an, an + ln, 12, Color(col, 0.5 * a * sin(ph * PI)), 2.0 if i % 3 == 0 else 1.0)
	for i in 26:   # 整个场子都斜斜地刮着风
		var sp := 420.0 + (i * 53) % 260
		var x := fposmod(i * 37.0 + t * sp, G.FIELD_W + 120.0) - 60.0
		var y := fposmod(i * 71.0 - t * sp * 0.35, b.field_h + 40.0) - 20.0
		draw_line(Vector2(x, y), Vector2(x - 26.0 - i % 5 * 6.0, y + 9.0 + i % 5 * 2.0), Color(0.85, 1.0, 0.95, (0.18 + 0.07 * (i % 4)) * a), 1.0)
	for i in 26:   # 被卷起来的叶子和小星
		var ph2 := fmod(t * 0.55 + i * 0.277, 1.0)
		var p := pp + Vector2.from_angle(i * 1.7 + t * 2.6 + ph2 * 3.0) * (20.0 + 200.0 * ph2)
		_solid(p, 3.0 + i % 3, t * 6.0 + i, Color(GOLD if i % 4 == 0 else COL, 0.75 * a * sin(ph2 * PI)))
	draw_polyline(star_pts(pp, 26.0, t * 2.0), Color(1, 1, 1, 0.6 * a), 1.0)

func _draw_nova(f: Dictionary) -> void:
	if f.t < f.wait:
		return
	var k: float = f.t - f.wait
	if k < 0.2:   # 天上先亮起一颗星，细线指下来
		draw_line(Vector2(f.x, 0), Vector2(f.x, b.field_h), Color(GOLD, 0.35), 1.0)
		_solid(Vector2(f.x, 9), 4.0 + k * 40.0, k * 12.0, Color(1, 1, 0.9, 0.9))
		return
	var a := clampf(1.0 - (k - 0.2) / 0.3, 0.0, 1.0)
	var w: float = f.w * (0.6 + 0.4 * a)
	draw_rect(Rect2(f.x - w, 0, w * 2.0, b.field_h), Color(GOLD, 0.30 * a))
	draw_rect(Rect2(f.x - w * 0.5, 0, w, b.field_h), Color(1, 1, 0.92, 0.6 * a))
	_solid(Vector2(f.x, 10), (13.0 if not f.has("thin") else 6.0) * a + 3.0, k * 6.0, Color(1, 1, 0.9, a))
	for i in 5:   # 顺着光柱往下掉的小星
		var y: float = fposmod(i * 0.21 + k * 1.6, 1.0) * b.field_h
		_solid(Vector2(f.x + sin(i * 2.4 + k * 9.0) * w * 0.8, y), 2.0 + i % 3, k * 8.0 + i, Color([GOLD, COL, BLUE][i % 3], 0.9 * a))

func _draw_kuji(q: Dictionary) -> void:
	var out: float = clampf((0.4 + q.hold - q.t) / 0.22, 0.0, 1.0)
	for i in q.n:
		var flat: bool = i % 2 == 0
		var off: float = ((i / 2) - (2.0 if flat else 1.5)) / 2.0 * q.r * 0.86
		var fresh: float = clampf(1.0 - (q.t - i * 0.045) * 5.0, 0.0, 1.0)
		var d := Vector2(q.r + 3.0, 0) if flat else Vector2(0, q.r + 3.0)
		var c: Vector2 = q.pos + (Vector2(0, off) if flat else Vector2(off, 0))
		draw_line(c - d, c + d, Color(COL, (0.35 + 0.4 * fresh) * out), 1.0 + 3.0 * fresh)
		draw_line(c - d, c + d, Color(1, 1, 1, (0.45 + 0.5 * fresh) * out), 1.0)
	if q.n >= 9 and q.br == 0:
		draw_rect(Rect2(q.pos - Vector2.ONE * q.r, Vector2.ONE * q.r * 2.0), Color(COL, 0.12 * out))

func _draw_snake(q: Dictionary) -> void:
	if q.age < q.wait:
		return
	var n: int = q.pts.size()
	for pass_i in 2:   # 先画深色的边，再画身子
		for i in range(n - 1, -1, -1):
			var k := 1.0 - float(i) / n
			var r: float = q.r * (0.35 + 0.65 * sqrt(k)) * (0.8 if i > 0 else 1.0)
			if pass_i == 0:
				draw_circle(q.pts[i], r + 1.5, Color(0.12, 0.2, 0.3, 0.9))
			else:
				draw_circle(q.pts[i], r, q.col)
	for i in range(n - 1, 0, -1):   # 背上一格一格的蓝菱纹
		if i % 4 == 1:
			var r2: float = q.r * (0.35 + 0.65 * sqrt(1.0 - float(i) / n)) * 0.42
			var d2: Vector2 = (q.pts[i - 1] - q.pts[i]).normalized()
			var o2 := d2.orthogonal()
			draw_colored_polygon(PackedVector2Array([q.pts[i] + d2 * r2 * 1.5, q.pts[i] + o2 * r2, q.pts[i] - d2 * r2 * 1.5, q.pts[i] - o2 * r2]), Color(0.4, 0.62, 0.95, 0.8) if q.r > 7.0 else Color(0.16, 0.5, 0.3, 0.8))
	var h: Vector2 = q.pts[0]
	var d: Vector2 = q.vel.normalized()
	var o := d.orthogonal()
	draw_circle(h + d * q.r * 0.5, q.r * 0.75, q.col)
	for sg in [-1.0, 1.0]:
		draw_circle(h + d * q.r * 0.5 + o * sg * q.r * 0.45, q.r * 0.2, Color(0.95, 0.2, 0.25))
	var tip: Vector2 = h + d * q.r * 1.25
	draw_line(tip, tip + d * q.r * 0.5 + o * 2.0, Color(0.95, 0.3, 0.35), 1.0)
	draw_line(tip, tip + d * q.r * 0.5 - o * 2.0, Color(0.95, 0.3, 0.35), 1.0)
