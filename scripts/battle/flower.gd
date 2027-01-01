class_name FlowerSys
extends Node2D
## 花系：场上种着花，擦弹给所有花添养分，养满就「盛开」——撒出追踪的花瓣，并清掉花旁边的敌弹。由 FamSys 创建和驱动。

const NEED := 16.0
const CAP := 5
const PINK := Color(1.0, 0.72, 0.85)
const GREEN := Color(0.55, 0.95, 0.5)
const BLOOM_R := 30.0    # 盛开时清弹的范围

var b
var plants := []     # {kind: sun/bell/wild, pos, t, life, cd, eat, mul, br, lv}
var seeds := []      # 扔出去的铃兰：{from, to, t, d}
var rings := []      # 盛开的光圈：[pos, t, r]
var beams := []      # 花之火花：[x, y, t]
var _hits := 0       # 樱吹雪命中计数

func setup(battle) -> void:
	b = battle

func need() -> float:
	return NEED * (0.6 if G.has("fl_epic") else 1.0)

func cap() -> int:
	return CAP + (2 if G.has("fl_root") else 0) + (2 if G.br("flower") == 1 else 0)

func on() -> bool:
	return G.has_fam("flower")

func _mult() -> float:
	return b.fams.mult() * G.reso_mult("flower")

func alive() -> Array:
	return b.enemies.list.filter(func(e): return not e.dead and e.pos.y > 0.0)

# ---------------------------------------------------------------- 种花
## mul = 这张攻符的伤害倍率（改造、觉醒都算在里面）
func plant(kind: String, pos: Vector2, mul: float, lv := 1, br := -1) -> void:
	pos.x = clampf(pos.x, 8.0, G.FIELD_W - 8.0)
	pos.y = clampf(pos.y, 20.0, b.field_h - 14.0)
	for p in plants:   # 别长在同一个地方
		if p.pos.distance_to(pos) < 12.0:
			pos.x = clampf(pos.x + (16.0 if pos.x < G.FIELD_W / 2.0 else -16.0), 8.0, G.FIELD_W - 8.0)
	var life: float = {"sun": 9.0, "bell": 5.0, "wild": 7.0}[kind] * (1.5 if G.has("fl_root") else 1.0)
	plants.append({"kind": kind, "pos": pos, "t": 0.0, "life": life, "cd": 0.3, "eat": 0.0, "mul": mul, "lv": lv, "br": br, "in": {}})
	while plants.size() > cap():
		plants.pop_front()
	b.fx.spark(pos, GREEN)

## 铃兰：把种子扔到敌人脚下
func toss(from: Vector2, e, mul: float, lv: int, br: int) -> void:
	seeds.append({"from": from, "to": e.pos + Vector2(0, 8), "t": 0.0, "d": 0.4, "mul": mul, "lv": lv, "br": br})

func feed(n: float) -> void:
	for p in plants:
		p.eat += n

func on_graze() -> void:
	if not plants.is_empty() and b.state == "play":
		feed(1.0)

## 樱吹雪：每命中 16 次，脚边长出一朵野花
func on_petal_hit() -> void:
	_hits += 1
	if _hits >= 16:
		_hits = 0
		plant("wild", b.player.position + Vector2(randf_range(-14.0, 14.0), 10.0), _mult())

# ---------------------------------------------------------------- 盛开
func bloom(p: Dictionary) -> void:
	p.eat = 0.0
	G.run["bloom_n"] = G.run.get("bloom_n", 0) + 1
	if G.run.bloom_n == 40:
		G.ach("hanami")
	var c: Vector2 = p.pos
	var epic: bool = G.has("fl_epic")
	var n := 14 if epic else 7
	var burn := 6.0 * G.dmg_now() if G.pair("firework") else 0.0
	var slow := 1.6 if G.pair("frostflower") else 0.0
	var opt := {"homing": 5.0, "life": 2.6, "rot": true, "src": "ally" if p.has("ally") else "bloom", "burn": burn, "slow": slow}
	for i in n:
		b.shots.spawn("petalshot", c, Vector2.from_angle(TAU * i / n - PI / 2.0) * 150.0, 8.0 * _mult(), opt)
	var r := BLOOM_R * (1.7 if G.has("fl_wind") else 1.0)
	rings.append([c, 0.0, r])
	var gone := 0
	for bl: BulletLayer.Bullet in b.bullets.list:
		if not bl.dead and bl.pos.distance_squared_to(c) < r * r:
			bl.dead = true
			b.bullets._van(bl)
			gone += 1
			if G.has("fl_wind") and gone <= 12:
				b.shots.spawn("petalshot", bl.pos, Vector2(randf_range(-60, 60), -150.0), 7.0 * _mult(), opt)
	if G.has("fl_honey"):
		b.add_bomb(0.03)
	if p.kind == "sun" and p.br == 0:   # 花之火花：花朝上放出一道光
		beams.append([c.x, c.y, 0.45])
		b.dmg_src = "flower"
		for e in alive():
			if e.pos.y < c.y and absf(e.pos.x - c.x) < 11.0 + e.radius:
				e.hurt(75.0 * p.mul, b)
	b.fx.burst(c, PINK, 12, 34.0)
	Au.sfx("power", -9.0, 0.08, 1.3)

# ---------------------------------------------------------------- 每帧
func tick(dt: float, play: bool) -> void:
	for r in rings:
		r[1] += dt
	rings = rings.filter(func(r): return r[1] < 0.35)
	for x in beams:
		x[2] -= dt
	beams = beams.filter(func(x): return x[2] > 0.0)
	for s in seeds:
		s.t += dt
		if s.t >= s.d:
			plant("bell", s.to, s.mul, s.lv, s.br)
	seeds = seeds.filter(func(s): return s.t < s.d)
	var me: Vector2 = b.player.position
	for p in plants:
		p.t += dt
		if not play:
			continue
		p.cd -= dt
		if G.has("fl_walk") and p.pos.distance_to(me) < 26.0:
			p.eat += 7.0 * dt
		if p.has("ally"):   # 幽香种的：自己会长
			p.eat += need() / 4.0 * dt
		if p.eat >= need():
			bloom(p)
		if p.cd <= 0.0:
			match p.kind:
				"sun": _sun(p)
				"bell": _bell(p)
				_: p.cd = 1.0
	plants = plants.filter(func(p): return p.t < p.life)
	queue_redraw()

## 向日葵：朝最近的敌人吐瓜子
func _sun(p: Dictionary) -> void:
	var e = b.shots.nearest(p.pos, b.enemies.list)
	if e == null or e.pos.y < 0.0:
		p.cd = 0.15
		return
	p.cd = 0.5 / b.fams.rate("flower")
	b.shots.spawn("seedshot", p.pos + Vector2(0, -8), (e.pos - p.pos).normalized() * 230.0, 9.5 * p.mul, {"rot": true, "src": "ally" if p.has("ally") else "flower", "life": 2.4})

func bell_r(p: Dictionary) -> float:
	return 32.0 * (1.45 if p.br == 1 else 1.0)

## 铃兰：身边一圈毒雾
func _bell(p: Dictionary) -> void:
	p.cd = 0.4 / b.fams.rate("flower_bell")
	var r := bell_r(p)
	b.dmg_src = "flower_bell"
	for e in alive():
		if e.pos.distance_to(p.pos) < r + e.radius:
			var k: int = p["in"].get(e.id, 0)
			p["in"][e.id] = k + 1
			e.hurt(10.6 * p.mul * (1.0 + 0.2 * mini(k, 5) if p.br == 0 else 1.0), b)
	if p.br == 1:   # 铃兰之野：毒雾慢慢化掉敌弹
		var n := 2
		for bl: BulletLayer.Bullet in b.bullets.list:
			if not bl.dead and bl.pos.distance_to(p.pos) < r:
				bl.dead = true
				b.bullets._van(bl)
				n -= 1
				if n <= 0:
					break

# ---------------------------------------------------------------- 绘制
func _draw() -> void:
	for x in beams:
		var k: float = x[2] / 0.45
		var w := 22.0 * minf(1.0, k * 2.0)
		draw_rect(Rect2(x[0] - w / 2.0 - 3, -10, w + 6, x[1] + 6), Color(1, 0.75, 0.3, 0.3 * k))
		draw_rect(Rect2(x[0] - w / 2.0, -10, w, x[1] + 4), Color(1, 0.95, 0.6, 0.55 * k))
		draw_rect(Rect2(x[0] - w / 4.0, -10, w / 2.0, x[1] + 2), Color(1, 1, 1, 0.7 * k))
	for r in rings:
		var k2: float = r[1] / 0.35
		draw_arc(r[0], r[2] * (0.35 + 0.65 * k2), 0, TAU, 28, Color(PINK, 0.8 * (1.0 - k2)), 2.0)
	for s in seeds:
		var q: float = s.t / s.d
		draw_circle(s.from.lerp(s.to, q) + Vector2(0, -26.0 * sin(q * PI)), 2.0, GREEN)
	for p in plants:
		var c: Vector2 = p.pos
		var al: float = clampf((p.life - p.t) / 1.0, 0.0, 1.0) * (0.4 if c.distance_to(b.player.position) < 16.0 else 0.85)   # 人站在花上时变淡，不挡判定点
		var grow: float = clampf(p.t / 0.35, 0.2, 1.0)
		if p.kind == "bell":   # 毒雾
			var r2 := bell_r(p)
			draw_circle(c, r2 * grow, Color(0.5, 0.85, 0.45, 0.10 * al))
			draw_arc(c, r2 * grow, 0, TAU, 30, Color(0.6, 0.95, 0.5, 0.28 * al), 1.0)
		var tx: Texture2D = G.tex({"sun": "fl_sun", "bell": "fl_bell", "wild": "fl_wild"}[p.kind])
		var sz: Vector2 = tx.get_size() * grow
		var sway := sin(b.t_now * 2.0 + c.x) * 0.08
		draw_set_transform(c + Vector2(0, 8), sway, Vector2.ONE)
		draw_texture_rect(tx, Rect2(-sz.x / 2.0, -sz.y, sz.x, sz.y), false, Color(1, 1, 1, al))
		draw_set_transform(Vector2.ZERO)
		if p.eat > 0.0:   # 脚下的养分
			var f: float = minf(1.0, p.eat / need())
			draw_rect(Rect2(c.x - 6, c.y + 10, 12, 1.5), Color(0, 0, 0, 0.35 * al))
			draw_rect(Rect2(c.x - 6, c.y + 10, 12.0 * f, 1.5), Color(PINK, al))
