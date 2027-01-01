class_name BombC
extends Node2D
## 第三套装备（丙）的符卡。battle.use_bomb() 调 start()，battle 每帧调 tick()。
## 灵梦「阴阳鬼神玉」一颗越滚越大的玉，落下来还能顶回去 / 魔理沙「Blazing Star」彗星从下往上冲过敌人
## 蕾米莉亚「悲惨命运」锁链缠住敌人 / 妹红「富士火山」熔岩弹落在敌人头上 / 莲子「夏之大三角」星座围住的地方敌弹消失
## 妖梦「迷津慈航斩」刀身伸长到整个屏幕，来回横扫

var b
var who := ""
var t := 0.0
var dur := 1.0
var lv := 0
var mul := 1.0
var eaten := 0
# 灵梦
var orb := Vector2.ZERO
var orb_v := Vector2.ZERO
var orb_r := 0.0
var orb_hit := {}
var kicks := 0
# 魔理沙：[延迟, 起点, 终点, 进度, {敌人: 1}, 掉星计时]
var runs := []
# 蕾米莉亚：[敌人, 延迟, 伸出多少, 剩余]
var chains := []
# 妹红：[位置, 速度, 延迟, 落点 y, 半径]；熔岩池 [位置, 半径, 剩余]
var rocks := []
var pools := []
# 莲子
var sky := Vector2.ZERO
var sky_r := 0.0
var sky_n := 3
# 妖梦：[延迟, 进度, 方向, {敌人: 1}]
var sweeps := []

func setup(battle) -> void:
	b = battle

func active() -> bool:
	return t > 0.0 or not runs.is_empty() or not chains.is_empty() or not rocks.is_empty() or not pools.is_empty() or not sweeps.is_empty()

func start(k: int, m: float) -> void:
	who = G.run.char
	lv = k
	mul = m
	eaten = 0
	var pp: Vector2 = b.player.position
	match who:
		"reimu":
			var big := G.has("cb_big")
			dur = [0.0, 3.4, 4.4, 5.6][k] * (1.3 if big else 1.0)
			t = dur
			orb = pp + Vector2(0, -20)
			orb_r = [0.0, 20.0, 26.0, 33.0][k] * (1.35 if big else 1.0)
			orb_v = Vector2(randf_range(-50, 50), -400.0)
			orb_hit = {}
			kicks = 0
		"marisa":
			var n: int = [0, 3, 5, 8][k] + (2 if G.has("cm_more") else 0)
			for i in n:
				runs.append([0.05 + i * 0.36, Vector2.ZERO, Vector2.ZERO, 0.0, {}, 0.0])
			b.player.invuln = maxf(b.player.invuln, 0.6 + n * 0.36)
		"remilia":
			var es := _alive()
			es.sort_custom(func(x, y): return x.hp > y.hp)
			dur = [0.0, 3.2, 4.0, 5.0][k]
			t = dur
			for i in [0, 4, 7, 12][k]:   # 敌人不够多时，几条锁链一起缠最强的那个
				if not es.is_empty():
					chains.append([es[i % es.size()], i * 0.07, 0.0, dur, randf_range(-1.0, 1.0)])
		"mokou":
			var n: int = int([0, 9, 16, 26][k] * (1.4 if G.has("ck_more") else 1.0))
			for i in n:
				rocks.append([Vector2(pp.x, b.field_h + 6.0), Vector2.ZERO, 0.1 + i * 0.11, 0.0, 26.0 + 3.0 * k])
			b.player.invuln = maxf(b.player.invuln, 1.2 + n * 0.08)
		"renko":
			dur = [0.0, 3.2, 4.2, 5.4][k]
			t = dur
			sky_n = [0, 3, 6, 8][k]
			sky_r = [0.0, 62.0, 74.0, 88.0][k] * (1.3 if G.has("ch_wide") else 1.0)
			var tg = _top()
			sky = tg.pos if tg != null else Vector2(G.FIELD_W / 2.0, 100.0)
		"sanae":
			b.sana.bomb_beast(k, m)
		"sakuya":
			b.saku.bomb_bounce(k, m)
		"youmu":
			for i in [0, 2, 3, 5][k] + (1 if G.has("cy_long") else 0):
				sweeps.append([0.05 + i * 0.5, 0.0, 1.0 if i % 2 == 0 else -1.0, {}])
			b.player.invuln = maxf(b.player.invuln, 0.5 + sweeps.size() * 0.5)

func tick(dt: float) -> void:
	if not active():
		return
	t = maxf(0.0, t - dt)
	b.dmg_src = "bomb"
	match who:
		"reimu": _orb(dt)
		"marisa": _comets(dt)
		"remilia": _chains(dt)
		"mokou": _volcano(dt)
		"renko": _sky(dt)
		"youmu": _sweeps(dt)
	queue_redraw()

func _alive() -> Array:
	return b.enemies.list.filter(func(x): return not x.dead)

func _top():
	var top = null
	for e in _alive():
		if top == null or e.hp > top.hp:
			top = e
	return top

## 抹掉一发敌弹，每 3 发留一个灵点
func _eat(bl) -> void:
	bl.dead = true
	eaten += 1
	b.bullets._van(bl)
	if eaten % 3 == 0:
		b.items.drop_points([bl.pos])

# ---- 灵梦：阴阳鬼神玉。撞墙弹开，会往下落；自己碰到它就顶回去，越顶越疼
func _orb(dt: float) -> void:
	if t <= 0.0:
		return
	var es := _alive()
	var tg = b.shots.nearest(orb, b.enemies.list)
	if tg != null:
		orb_v.x = lerpf(orb_v.x, clampf((tg.pos.x - orb.x) * 3.0, -150.0, 150.0), dt * 3.0)
	var grind: bool = tg != null and tg.pos.distance_to(orb) < orb_r + tg.radius + 4.0
	orb_v.y += (110.0 if grind else 280.0) * dt   # 碾着敌人的时候落得慢
	if grind:
		orb_v *= maxf(0.0, 1.0 - 3.5 * dt)
	orb += orb_v * dt
	if orb.x < orb_r or orb.x > G.FIELD_W - orb_r:
		orb.x = clampf(orb.x, orb_r, G.FIELD_W - orb_r)
		orb_v.x *= -0.9
	if orb.y < orb_r:
		orb.y = orb_r
		orb_v.y = absf(orb_v.y) * 0.5
	var pp: Vector2 = b.player.position
	if orb_v.y > 0.0 and (orb.distance_to(pp) < orb_r + 12.0 or orb.y > b.field_h - orb_r - 6.0):   # 顶回去（漏了也会自己弹起来，只是不加伤害）
		var mine: bool = orb.distance_to(pp) < orb_r + 12.0
		orb_v.y = -430.0 if mine else -340.0
		orb_hit = {}
		b.shake = maxf(b.shake, 0.12)
		Au.sfx("ebig", 2.0, 0.0, 0.7)
		if mine:
			kicks += 1
			b.fx.burst(orb + Vector2(0, orb_r), Color(1.0, 0.8, 0.85), 14, 30.0)
			if G.has("cb_kick"):   # 飞鸟井：每顶一次放一圈符札
				for i in 12:
					b.shots.spawn("orb", orb, Vector2.from_angle(TAU * i / 12.0) * 170.0, 16.0 * mul, {"homing": 7.0, "radius": 5.0, "life": 2.5, "src": "cb_kick"})
	var dps: float = [0.0, 230.0, 380.0, 500.0][lv] * mul * (1.0 + 0.15 * mini(kicks, 6))
	for en in es:
		if en.pos.distance_to(orb) < orb_r + en.radius + 4.0:
			en.hurt(dps * dt, b)
	for bl: BulletLayer.Bullet in b.bullets.list:
		if not bl.dead and bl.pos.distance_squared_to(orb) < pow(orb_r + 6.0, 2):
			_eat(bl)
	b.player.invuln = maxf(b.player.invuln, 0.25)

# ---- 魔理沙：彗星。一趟一趟从屏幕底下冲上来，穿过敌人，身后拖着星星
func _comets(dt: float) -> void:
	for c in runs:
		if c[0] > 0.0:
			c[0] -= dt
			if c[0] <= 0.0:
				var es := _alive()
				var to: Vector2 = es[randi() % es.size()].pos if not es.is_empty() else Vector2(randf_range(40, 160), 90.0)
				var from := Vector2(clampf(to.x + randf_range(-90, 90), 0.0, G.FIELD_W), b.field_h + 20.0)
				c[1] = from
				c[2] = from + (to - from) * ((from.y + 40.0) / maxf(40.0, from.y - to.y))
				Au.sfx("ebig", 0.0, 0.0, 1.3)
			continue
		c[3] += dt / 0.55
		var p: Vector2 = c[1].lerp(c[2], c[3])
		b.shake = maxf(b.shake, 0.06)
		for en in _alive():
			if not c[4].has(en.id) and en.pos.distance_to(p) < 24.0 + en.radius:
				c[4][en.id] = 1
				en.hurt([0.0, 120.0, 130.0, 145.0][lv] * mul, b)
				b.fx.burst(en.pos, Color(1.0, 0.95, 0.6), 16, 34.0)
		for bl: BulletLayer.Bullet in b.bullets.list:
			if not bl.dead and bl.pos.distance_squared_to(p) < 30.0 * 30.0:
				_eat(bl)
		c[5] -= dt
		if G.has("cm_tail") and c[5] <= 0.0:   # 彗尾：沿路撒下追踪的星星
			c[5] = 0.08
			b.shots.spawn("star", p, Vector2.from_angle(randf() * TAU) * 120.0, 13.0 * mul, {"homing": 6.0, "life": 2.5, "src": "cm_tail"})
	runs = runs.filter(func(c): return c[3] < 1.0)

# ---- 蕾米莉亚：悲惨命运。锁链缠住敌人，一直勒到时间结束；链子经过的地方敌弹消失
func _chains(dt: float) -> void:
	var pp: Vector2 = b.player.position
	b.player.invuln = maxf(b.player.invuln, 0.2)
	for c in chains:
		if c[1] > 0.0:
			c[1] -= dt
			if c[1] <= 0.0:
				Au.sfx("eknife", 2.0, 0.0, 0.6)
			continue
		c[2] = minf(1.0, c[2] + dt * 4.0)
		c[3] -= dt
		if c[0] == null or c[0].dead or c[0].gone:   # 缠着的倒下了，换下一个
			var es := _alive()
			if es.is_empty():
				c[3] = minf(c[3], 0.15)
				continue
			c[0] = es[randi() % es.size()]
			c[2] = 0.3
		if c[2] < 1.0:
			continue
		var en = c[0]
		en.hurt([0.0, 40.0, 38.0, 32.0][lv] * mul * dt, b)
		if G.has("cr_bind"):
			en.slow_t = maxf(en.slow_t, 0.3)
		if c[3] <= 0.0 and G.has("cr_snap"):   # 命运已定：松开的时候再疼一下
			en.hurt(40.0 * mul, b)
			b.fx.burst(en.pos, Color(1.0, 0.2, 0.35), 14, 30.0)
	for bl: BulletLayer.Bullet in b.bullets.list:
		if bl.dead:
			continue
		for c in chains:
			if c[1] <= 0.0 and c[0] != null and Geometry2D.get_closest_point_to_segment(bl.pos, pp, pp.lerp(c[0].pos, c[2])).distance_squared_to(bl.pos) < 100.0:
				_eat(bl)
				break
	chains = chains.filter(func(c): return c[3] > 0.0)

# ---- 妹红：富士火山。熔岩弹从屏幕底下喷上来，落在敌人头上炸开
func _volcano(dt: float) -> void:
	for r in rocks:
		if r[2] > 0.0:
			r[2] -= dt
			if r[2] <= 0.0:
				var es := _alive()
				var to: Vector2 = es[randi() % es.size()].pos + Vector2(randf_range(-10, 10), 0) if not es.is_empty() else Vector2(randf_range(20, 180), randf_range(50, 160))
				var fl := 0.8   # 飞行 0.8 秒，刚好落在那里
				r[0] = Vector2(clampf(b.player.position.x, 20, 180), b.field_h + 6.0)
				r[1] = Vector2((to.x - r[0].x) / fl, (to.y - r[0].y) / fl - 0.5 * 700.0 * fl)
				r[3] = fl
				b.shake = maxf(b.shake, 0.05)
				Au.sfx("ebig", -5.0, 0.05, 0.8)
			continue
		r[1].y += 700.0 * dt
		r[0] += r[1] * dt
		r[3] -= dt
		if r[3] <= 0.0:
			b.fx.burst(r[0], Color(1.0, 0.55, 0.15), 18, r[4])
			for en in _alive():
				if en.pos.distance_to(r[0]) < r[4] + en.radius:
					en.burn_t = 3.0
					en.burn_dps = maxf(en.burn_dps, 14.0 * G.dmg_now())
					en.hurt([0.0, 42.0, 42.0, 44.0][lv] * mul, b)
			for bl: BulletLayer.Bullet in b.bullets.list:
				if not bl.dead and bl.pos.distance_squared_to(r[0]) < r[4] * r[4] * 1.4:
					_eat(bl)
			if G.has("ck_pool") and pools.size() < 8:
				pools.append([r[0], r[4] * 0.8, 3.0])
	rocks = rocks.filter(func(r): return r[2] > 0.0 or r[3] > 0.0)
	for p in pools:
		p[2] -= dt
		for en in _alive():
			if en.pos.distance_to(p[0]) < p[1] + en.radius:
				en.hurt(16.0 * mul * dt, b)
		for bl: BulletLayer.Bullet in b.bullets.list:
			if not bl.dead and bl.pos.distance_squared_to(p[0]) < p[1] * p[1]:
				_eat(bl)
	pools = pools.filter(func(p): return p[2] > 0.0)

# ---- 莲子：夏之大三角。星座围着体力最高的敌人转，圈里的敌弹消失、敌人一直受伤
func _sky(dt: float) -> void:
	if t <= 0.0:
		return
	var tg = _top()
	if tg != null:
		sky = sky.lerp(tg.pos, minf(1.0, dt * 4.0))
	var rr := _sky_r()
	b.player.invuln = maxf(b.player.invuln, 0.2)
	for en in _alive():
		if en.pos.distance_to(sky) < rr + en.radius:
			en.hurt([0.0, 160.0, 215.0, 285.0][lv] * mul * dt * (1.25 if G.has("ch_wide") else 1.0), b)
	for bl: BulletLayer.Bullet in b.bullets.list:
		if not bl.dead and bl.pos.distance_squared_to(sky) < rr * rr:
			_eat(bl)
			if G.has("ch_star") and eaten % 5 == 0 and eaten <= 120:   # 二等星：圈里消失的敌弹变成星星
				b.shots.spawn("star", bl.pos, Vector2.from_angle(randf() * TAU) * 150.0, 18.0 * mul, {"homing": 7.0, "life": 2.5, "src": "ch_star"})
	if t <= dt:   # 最后一颗流星落在正中间
		b.fx.burst(sky, Color(0.85, 0.95, 1.0), 40, rr)
		b.shake = maxf(b.shake, 0.2)
		Au.sfx("ebig", 3.0, 0.0, 0.6)
		for en in _alive():
			if en.pos.distance_to(sky) < rr + en.radius:
				en.hurt([0.0, 90.0, 130.0, 180.0][lv] * mul, b)

func _sky_r() -> float:
	return sky_r * minf(1.0, minf((dur - t) * 3.0, 0.3 + t * 3.0))

# ---- 妖梦：迷津慈航斩。刀身伸到屏幕顶，从一边扫到另一边
func _sweeps(dt: float) -> void:
	for s in sweeps:
		if s[0] > 0.0:
			s[0] -= dt
			if s[0] <= 0.0:
				Au.sfx("eknife", 5.0, 0.0, 0.5)
			continue
		var a0 := _sweep_a(s)
		s[1] += dt / 0.42
		var a1 := _sweep_a(s)
		var o: Vector2 = b.player.position
		b.shake = maxf(b.shake, 0.08)
		var lo := minf(a0, a1) - 0.05
		var hi := maxf(a0, a1) + 0.05
		for en in _alive():
			var d: Vector2 = en.pos - o
			var pad := atan2(en.radius + 5.0, maxf(20.0, d.length()))
			if not s[3].has(en.id) and d.angle() > lo - pad and d.angle() < hi + pad:
				s[3][en.id] = 1
				en.hurt([0.0, 210.0, 225.0, 240.0][lv] * mul, b)
				b.fx.burst(en.pos, Color(0.6, 1.0, 0.95), 14, 34.0)
				if G.has("cy_wave"):   # 反射卫星斩：斩中的地方飞出剑气
					for i in 4:
						b.shots.spawn("petalshot", en.pos, Vector2.from_angle(TAU * i / 4.0 + 0.6) * 150.0, 22.0 * mul, {"homing": 6.0, "life": 2.2, "rot": true, "src": "cy_wave"})
		for bl: BulletLayer.Bullet in b.bullets.list:
			if not bl.dead:
				var ba: float = (bl.pos - o).angle()
				if ba > lo - 0.06 and ba < hi + 0.06:
					_eat(bl)
	sweeps = sweeps.filter(func(s): return s[1] < 1.0)

func _sweep_a(s: Array) -> float:
	var k: float = s[1]
	k = k * k * (3.0 - 2.0 * k)
	return -PI / 2.0 + s[2] * lerpf(-1.5, 1.5, k)

# ---------------------------------------------------------------- 绘制
func _draw() -> void:
	match who:
		"reimu": _draw_orb()
		"marisa": _draw_comets()
		"remilia": _draw_chains()
		"mokou": _draw_volcano()
		"renko": _draw_sky()
		"youmu": _draw_sweeps()

func _draw_orb() -> void:
	if t <= 0.0:
		return
	var a := minf(1.0, minf(t * 3.0, (dur - t) * 6.0))
	var rr := orb_r * (0.4 + 0.6 * a)
	draw_circle(orb, rr * 1.35, Color(1.0, 0.4, 0.5, 0.16 * a))
	draw_arc(orb, rr * 1.18, b.t_now * 3.0, b.t_now * 3.0 + 4.6, 30, Color(1.0, 0.8, 0.85, 0.8 * a), 1.6)
	var ang: float = b.t_now * 5.0
	draw_circle(orb, rr, Color(0.98, 0.97, 1.0, a))
	var ps := PackedVector2Array()   # 红色的那一半
	for i in 17:
		ps.append(orb + Vector2.from_angle(ang + PI * i / 16.0) * rr)
	draw_colored_polygon(ps, Color(0.86, 0.13, 0.22, a))
	var ax := Vector2.from_angle(ang) * rr * 0.5
	draw_circle(orb + ax, rr * 0.5, Color(0.86, 0.13, 0.22, a))
	draw_circle(orb - ax, rr * 0.5, Color(0.98, 0.97, 1.0, a))
	draw_circle(orb + ax, rr * 0.16, Color(0.98, 0.97, 1.0, a))
	draw_circle(orb - ax, rr * 0.16, Color(0.86, 0.13, 0.22, a))
	draw_arc(orb, rr, 0.0, TAU, 36, Color(0.3, 0.05, 0.12, a), 1.5)
	for i in mini(kicks, 6):   # 顶过几次
		draw_circle(orb + Vector2.from_angle(-ang * 0.4 + TAU * i / 6.0) * rr * 1.28, 2.0, Color(1.0, 0.9, 0.5, a))

func _draw_comets() -> void:
	for c in runs:
		if c[0] > 0.0:
			continue
		var p: Vector2 = c[1].lerp(c[2], c[3])
		var dir: Vector2 = (c[2] - c[1]).normalized()
		var sd := dir.orthogonal()
		for lay in 3:   # 彗尾：外宽内亮
			var w: float = [22.0, 14.0, 7.0][lay]
			var ln: float = [150.0, 125.0, 95.0][lay]
			draw_polygon([p + sd * w, p + dir * w * 0.9, p - sd * w, p - dir * ln], [Color([Color(0.3, 0.5, 1.0), Color(0.75, 0.85, 1.0), Color(1.0, 1.0, 0.85)][lay], [0.4, 0.55, 0.95][lay]), Color([Color(0.5, 0.7, 1.0), Color(0.9, 0.95, 1.0), Color.WHITE][lay], [0.5, 0.7, 1.0][lay]), Color([Color(0.3, 0.5, 1.0), Color(0.75, 0.85, 1.0), Color(1.0, 1.0, 0.85)][lay], [0.4, 0.55, 0.95][lay]), Color(0.4, 0.5, 1.0, 0.0)])
		for i in 7:   # 尾巴里的小星星
			var q: Vector2 = p - dir * (18.0 + i * 17.0) + sd * sin(b.t_now * 14.0 + i * 2.1) * (5.0 + i * 1.6)
			_star(q, 6.0 - i * 0.5, b.t_now * 6.0 + i, Color.from_hsv(fposmod(0.14 * i + 0.1, 1.0), 0.45, 1.0))
		var tx := G.tex(Outfit.tex("c_", "marisa"))
		draw_texture_rect(tx, Rect2(p - tx.get_size() / 2.0, tx.get_size()), false, Color(1.3, 1.3, 1.4))

func _star(p: Vector2, rr: float, ang: float, col: Color) -> void:
	if rr < 0.5:
		return
	var ps := PackedVector2Array()
	for i in 10:
		ps.append(p + Vector2.from_angle(ang + TAU * i / 10.0) * (rr if i % 2 == 0 else rr * 0.45))
	draw_colored_polygon(ps, col)

func _draw_chains() -> void:
	var pp: Vector2 = b.player.position
	if t > 0.0:
		var a := minf(1.0, t * 3.0)
		for i in 2:   # 脚下的魔法阵
			var ps := PackedVector2Array()
			for j in 6:
				ps.append(pp + Vector2.from_angle(b.t_now * (1.0 if i == 0 else -1.3) + TAU * j * 2.0 / 5.0) * (30.0 - i * 8.0))
			draw_polyline(ps, Color(1.0, 0.2, 0.35, 0.75 * a), 1.3)
		draw_arc(pp, 31.0, 0.0, TAU, 36, Color(1.0, 0.3, 0.45, 0.8 * a), 1.4)
	for c in chains:
		if c[1] > 0.0 or c[0] == null:
			continue
		var to: Vector2 = pp.lerp(c[0].pos, c[2])
		var d := to - pp
		var n := maxi(2, int(d.length() / 7.0))
		var sd := d.normalized().orthogonal()
		var a2 := minf(1.0, c[3] * 4.0)
		var prev := pp
		for i in range(1, n + 1):   # 一节一节的链子，微微晃动
			var k := i / float(n)
			var q: Vector2 = pp + d * k + sd * sin(PI * k) * (c[4] * 26.0 + sin(b.t_now * 5.0 + c[4] * 9.0) * 5.0)
			var mid: Vector2 = (prev + q) / 2.0
			draw_set_transform(mid, (q - prev).angle(), Vector2(1.0, 0.62 if i % 2 == 0 else 0.3))
			draw_arc(Vector2.ZERO, 3.9, 0.0, TAU, 10, Color(0.35, 0.0, 0.08, a2), 3.0)
			draw_arc(Vector2.ZERO, 3.9, 0.0, TAU, 10, Color(1.0, 0.25, 0.38, a2), 1.5)
			draw_set_transform(Vector2.ZERO)
			prev = q
		if c[2] >= 1.0:   # 缠在身上的一圈
			var r: float = c[0].radius + 6.0 + sin(b.t_now * 8.0 + c[4]) * 1.5
			draw_set_transform(c[0].pos, c[4], Vector2(1.0, 0.5))
			draw_arc(Vector2.ZERO, r, 0.0, TAU, 20, Color(1.0, 0.2, 0.35, 0.85 * a2), 2.0)
			draw_set_transform(Vector2.ZERO)

func _draw_volcano() -> void:
	for p in pools:
		var a := minf(1.0, p[2])
		draw_set_transform(p[0], 0.0, Vector2(1.0, 0.6))
		draw_circle(Vector2.ZERO, p[1], Color(0.9, 0.22, 0.05, 0.35 * a))
		draw_circle(Vector2.ZERO, p[1] * (0.6 + 0.08 * sin(b.t_now * 6.0)), Color(1.0, 0.6, 0.15, 0.45 * a))
		draw_set_transform(Vector2.ZERO)
	if not rocks.is_empty():   # 屏幕底下的火口
		var x := clampf(b.player.position.x, 20, 180)
		for i in 9:
			var hh := 26.0 + 16.0 * sin(b.t_now * 13.0 + i * 1.9)
			draw_colored_polygon([Vector2(x - 22 + i * 5 - 4, b.field_h), Vector2(x - 22 + i * 5 + 4, b.field_h), Vector2(x - 22 + i * 5 + sin(b.t_now * 9.0 + i) * 4.0, b.field_h - hh)], Color(1.0, 0.45 + 0.05 * i, 0.12, 0.8))
	for r in rocks:
		if r[2] > 0.0:
			continue
		var v: Vector2 = r[1]
		for i in 6:
			draw_circle(r[0] - v * 0.016 * i, 6.0 - i * 0.8, Color(1.0, 0.75 - i * 0.1, 0.25 - i * 0.03, 0.75 - i * 0.1))
		draw_circle(r[0], 5.4, Color(0.42, 0.13, 0.08))
		draw_circle(r[0] + Vector2(-1.2, -1.2), 3.0, Color(1.0, 0.72, 0.3))

func _draw_sky() -> void:
	if t <= 0.0:
		return
	var rr := _sky_r()
	var a := minf(1.0, minf(t * 3.0, (dur - t) * 4.0))
	draw_circle(sky, rr, Color(0.06, 0.08, 0.28, 0.4 * a))
	for i in 26:   # 圈里的小星空
		var q := sky + Vector2.from_angle(i * 2.4 + b.t_now * 0.25) * rr * sqrt((i + 0.5) / 26.0)
		draw_circle(q, 0.7 + 0.5 * absf(sin(b.t_now * 3.0 + i)), Color(0.8, 0.9, 1.0, 0.8 * a))
	draw_arc(sky, rr, 0.0, TAU, 48, Color(0.6, 0.8, 1.0, 0.6 * a), 1.2)
	for i in 24:   # 刻度盘
		var u := Vector2.from_angle(TAU * i / 24.0 - b.t_now * 0.3)
		draw_line(sky + u * rr, sky + u * (rr + (6.0 if i % 6 == 0 else 3.0)), Color(0.6, 0.8, 1.0, 0.7 * a), 1.0)
	var vs := []
	for i in sky_n:
		vs.append(sky + Vector2.from_angle(b.t_now * 0.7 + TAU * i / sky_n) * rr)
	for i in sky_n:
		for j in range(i + 1, sky_n):
			if sky_n == 3 or (j - i) == sky_n / 2 - 1 or (j - i) == sky_n / 2 + 1:
				draw_line(vs[i], vs[j], Color(0.75, 0.9, 1.0, 0.85 * a), 1.4)
	for i in sky_n:
		draw_circle(vs[i], 8.0, Color(0.6, 0.8, 1.0, 0.25 * a))
		_star(vs[i], 6.5, b.t_now * 2.0 + i, Color(1.0, 0.97, 0.8, a))

func _draw_sweeps() -> void:
	for s in sweeps:
		if s[0] > 0.0:
			continue
		var o: Vector2 = b.player.position
		var ln: float = b.field_h * 1.15
		var ang := _sweep_a(s)
		var fade := minf(1.0, minf(s[1] * 6.0, (1.0 - s[1]) * 5.0))
		var tail := 0.75 * fade
		for i in 10:   # 扫过的残光
			var a0: float = ang - s[2] * tail * i / 10.0
			var a1: float = ang - s[2] * tail * (i + 1) / 10.0
			draw_colored_polygon([o + Vector2.from_angle(a0) * 14.0, o + Vector2.from_angle(a0) * ln, o + Vector2.from_angle(a1) * ln, o + Vector2.from_angle(a1) * 14.0], Color(0.35, 0.95, 0.9, 0.36 * (1.0 - i / 10.0) * fade))
		var u := Vector2.from_angle(ang)
		var sd := u.orthogonal()
		draw_colored_polygon([o + u * 12.0 + sd * 5.0, o + u * ln + sd * 9.0, o + u * ln - sd * 9.0, o + u * 12.0 - sd * 5.0], Color(0.4, 1.0, 0.95, 0.6 * fade))
		draw_colored_polygon([o + u * 12.0 + sd * 2.0, o + u * ln + sd * 3.5, o + u * ln - sd * 3.5, o + u * 12.0 - sd * 2.0], Color(0.95, 1.0, 1.0, 0.95 * fade))
