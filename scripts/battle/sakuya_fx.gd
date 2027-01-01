class_name SakuyaFx
extends Node2D
## 咲夜（v0.109）：怀表与时停、专属攻符「误导」「个人空间」、三张符卡和专属秘符。
## 飞刀系本来就有的东西（幻象飞刀、杀人玩偶……）在 fams.gd，这里只管她自己的。
##
## 怀表：擦弹、飞刀命中都会让它走；走满以后，敌弹贴到身边的一瞬间自动停住时间。
## 停住的时候敌人和敌弹都不动，也伤不到她；碰到的敌弹被收走，时间恢复时变成追踪飞刀还回去。

const COL := Color(0.72, 0.84, 1.0)
const RED := Color(1.0, 0.36, 0.42)
const NEED := 42.0
const NEAR := 24.0
const PICK := 15.0

var b
var on := false        # 自机是咲夜（弹幕试炼里不算）
var clock := 0.0
var stop_t := 0.0      # 时间还停多久
var stop_max := 1.0
var by_bomb := false
var picked := 0
var graze_n := 0.0     # 这一秒里擦弹已经走了几格
var hit_n := 0.0
var fast_t := 0.0
var tick_cd := 0.0
var knife_tex: Texture2D
var feints := []       # 误导：{pos, vel, t, dmg, n, again, more}
var blinks := []       # 飞刀消失 / 出现的闪光：[pos, t]
var squares := []      # 个人空间：{pos, r, t, dur, dmg, br, hit, held}
var rings := []        # 停住的世界里摆好的刀：{e, pos, ang, dmg}
var ring_left := 0
var ring_cd := 0.0
var ring_dmg := 0.0
var sculpt_t := 0.0    # 灵魂雕塑
var sculpt_cd := 0.0
var sculpt_dmg := 0.0
var sculpt_eat := 0
var arcs := []         # 灵魂雕塑的刀痕：[pos, 角度, 半径, t]
var bounce := []       # 闪光跳弹：{pos, vel, t, hit, trail}
var bounce_dmg := 0.0

func setup(battle) -> void:
	b = battle
	on = G.run.char == "sakuya" and b.trial == null
	knife_tex = G.tex("s_pknife")
	if on:
		G.youmu_k = 0.0
		clock = need() * 0.5

func need() -> float:
	return NEED * (0.8 if G.has("q_spring") else 1.0)

func stopped() -> bool:
	return stop_t > 0.0

## 敌人、敌弹这一帧走多快
func world() -> float:
	return 0.0 if stop_t > 0.0 else 1.0

func gain(n: float) -> void:
	if on and stop_t <= 0.0:
		clock = minf(need(), clock + n)

func tick(dt: float) -> void:
	var play: bool = b.state == "play"
	if on:
		_tick_clock(dt, play)
	if stop_t > 0.0:
		_tick_stop(dt)
	_tick_feints(dt)
	_tick_squares(dt, play)
	if sculpt_t > 0.0:
		_tick_sculpt(dt)
	_tick_bounce(dt)
	for x in blinks:
		x[1] += dt
	blinks = blinks.filter(func(x): return x[1] < 0.2)
	for x in arcs:
		x[3] += dt
	arcs = arcs.filter(func(x): return x[3] < 0.24)
	queue_redraw()

# ---------------------------------------------------------------- 怀表
func _tick_clock(dt: float, play: bool) -> void:
	graze_n = maxf(0.0, graze_n - dt * 5.0)
	hit_n = maxf(0.0, hit_n - dt * 2.5)
	fast_t = maxf(0.0, fast_t - dt)
	G.youmu_k = 0.3 * clock / need() if G.has("s_perfect") else 0.0
	if not play or stop_t > 0.0 or b.enemies.alive() == 0:
		return
	gain(dt * (1.0 + (3.0 if G.has("s_wait") and b.player.focus_t > 0.3 else 0.0)))
	if clock < need() or b.player.invuln > 0.0:
		return
	var pp: Vector2 = b.player.position
	for bl: BulletLayer.Bullet in b.bullets.list:
		if not bl.dead and bl.delay <= 0.0 and bl.pos.distance_squared_to(pp) < NEAR * NEAR:
			stop(1.5 + (0.8 if G.has("s_long") else 0.0))
			return

func stop(sec: float, bomb := false) -> void:
	stop_t = maxf(stop_t, sec)
	stop_max = stop_t
	by_bomb = by_bomb or bomb
	b.feat["tstop"] = b.feat.get("tstop", 0) + 1
	Au.sfx("shield", -4.0, 0.0, 0.6)
	b.fx.burst(b.player.position, COL, 26, 46.0)
	if bomb:
		return
	clock = 0.0
	b.fx.text(b.player.position + Vector2(0, -20), "时停", COL)
	if G.has("s_dust"):   # 扫除：先收走身边一大圈
		_collect(58.0)
	if G.has("s_tea"):
		b.add_bomb(0.15)

func _collect(r: float) -> void:
	var pp: Vector2 = b.player.position
	for bl: BulletLayer.Bullet in b.bullets.list:
		if not bl.dead and bl.pos.distance_squared_to(pp) < r * r:
			bl.dead = true
			picked += 1
			if picked % 3 == 0:
				Au.sfx("graze", -6.0, 0.0, 1.0 + 0.03 * mini(picked, 20))
			blinks.append([bl.pos, 0.0])

func _tick_stop(dt: float) -> void:
	stop_t -= dt
	tick_cd -= dt
	if tick_cd <= 0.0:
		tick_cd = 0.25
		Au.sfx("graze", -10.0, 0.0, 0.5)
	if on:
		_collect(PICK)
	_place(dt)
	if stop_t <= 0.0:
		stop_t = 0.0
		_resume()

## 时间恢复：收走的敌弹变成飞刀还回去，摆好的刀一起射出
func _resume() -> void:
	Au.sfx("eknife", 5.0, 0.0, 0.9)
	b.shake = maxf(b.shake, 0.15)
	var pp: Vector2 = b.player.position
	var m := _m()
	if on:
		var n: int = 6 + mini(30, picked) * (2 if G.has("s_two") else 1)
		for i in n:
			var a := -PI / 2.0 + (i - (n - 1) / 2.0) * minf(0.2, 4.4 / n)
			_knife(pp + Vector2.from_angle(a) * 14.0, a, 11.0 * m, "timestop")
		if G.has("s_dolls"):   # 提线玩偶
			for i in 20:
				_knife(pp, TAU * i / 20.0, 12.0 * m, "s_dolls")
		if G.has("s_pick") and picked >= 8:
			b.items.drop_power(pp + Vector2(0, -50), 1)
			b.items.drop_coins(pp + Vector2(0, -50), 1 + picked / 12)
		if G.has("s_fast") and not by_bomb:
			fast_t = 5.0
		if G.has("s_slow"):
			b.bullet_slow_t = maxf(b.bullet_slow_t, 2.5)
		if picked >= 25:
			G.ach("sakuya25")
	for x in rings:
		var a2: float = x.ang if x.e == null or x.e.dead else (x.e.pos - x.pos).angle()
		b.shots.spawn("knife", x.pos, Vector2.from_angle(a2) * 340.0, x.dmg, {"rot": true, "life": 1.2, "homing": 5.0, "src": "bomb"})
	rings.clear()
	ring_left = 0
	picked = 0
	by_bomb = false

func _m() -> float:
	return G.dmg_now() * G.reso_mult("knife") * (0.5 if G.has("sniper") else 1.0)

func _knife(p: Vector2, a: float, dmg: float, src: String) -> void:
	var s = b.shots.spawn("knife", p, Vector2.from_angle(a) * 260.0, dmg, {"rot": true, "life": 2.4, "homing": 8.0, "src": src})
	b.fams.knife_crit(s)

# ---------------------------------------------------------------- 由别处调用的钩子
func on_graze() -> void:
	if on and graze_n < 6.0:
		graze_n += 1.0
		gain(2.0 if G.has("s_tick") else 1.0)

## 飞刀命中
func on_knife() -> void:
	if on and hit_n < 3.0:
		hit_n += 0.5
		gain(0.5)

func on_wave() -> void:
	if G.has("s_first"):
		gain(need() * 0.5)

## 差一秒：怀表走过一半时，被弹就用掉它挡住
func guard() -> bool:
	if stop_t > 0.0:
		return true
	if not on or not G.has("s_guard") or clock < need() * 0.5:
		return false
	b.fx.text(b.player.position + Vector2(0, -30), "差一秒", Color(0.9, 0.95, 1.0))
	b.player.invuln = 1.0
	stop(1.0)
	return true

func rate() -> float:
	return 1.0 / 0.65 if fast_t > 0.0 else 1.0

# ---------------------------------------------------------------- 误导：刀先往两边飞，消失，再出现在敌人四周
func feint(pos: Vector2, dmg: float, n: int, br: int) -> void:
	for i in n:
		var side := 1.0 if i % 2 == 0 else -1.0
		var a := -PI / 2.0 + side * (0.7 + 0.28 * (i / 2))
		feints.append({"pos": pos + Vector2(side * 5.0, -4), "vel": Vector2.from_angle(a) * 190.0, "t": 0.0, "dmg": dmg, "i": i, "n": n, "again": 1 if br == 0 else 0, "back": br == 1})

func _tick_feints(dt: float) -> void:
	for f in feints:
		f.t += dt
		f.pos += f.vel * dt
		if f.t < 0.3:
			continue
		blinks.append([f.pos, 0.0])
		f.t = 99.0
		var tg = b.shots.nearest(b.player.position, b.enemies.list)
		if tg == null or tg.pos.y < 0.0:
			_knife(f.pos, -PI / 2.0, f.dmg, "misdir")
			continue
		_appear(tg, f, f.dmg, f.again)
	feints = feints.filter(func(f): return f.t < 90.0)

func _appear(tg, f: Dictionary, dmg: float, again: int) -> void:
	var a: float = TAU * f.i / f.n + b.t_now * 1.7
	if f.back:   # 背后：从敌人后面扎过来
		a = -PI / 2.0 + (f.i - (f.n - 1) / 2.0) * 0.3
	var p: Vector2 = tg.pos + Vector2.from_angle(a) * (tg.radius + 26.0)
	p.x = clampf(p.x, 3.0, G.FIELD_W - 3.0)
	blinks.append([p, 0.0])
	var s = b.shots.spawn("knife", p, (tg.pos - p).normalized() * 240.0, dmg, {"rot": true, "life": 0.5, "src": "misdir", "homing": 3.0})
	b.fams.knife_crit(s)
	if again > 0:   # 幻惑误导：过一会儿再从另一边来一次
		feints.append({"pos": p, "vel": Vector2.ZERO, "t": 0.02, "dmg": dmg * 0.5, "i": f.i + 1, "n": f.n, "again": 0, "back": false, "ghost": true})

# ---------------------------------------------------------------- 个人空间：敌人脚下的方格，里面的敌弹停住
func square(e, dmg: float, lv: int, br: int) -> void:
	squares.append({"pos": e.pos, "r": (30.0 if lv < 2 else 36.0) * (1.4 if br == 0 else 1.0), "t": 0.0, "dur": 1.7, "dmg": dmg, "br": br, "cd": 0.0})
	Au.sfx("shield", -12.0, 0.05, 1.8)

func _in(q: Dictionary, p: Vector2, pad := 0.0) -> bool:
	return absf(p.x - q.pos.x) < q.r + pad and absf(p.y - q.pos.y) < q.r + pad

func _tick_squares(dt: float, play: bool) -> void:
	for q in squares:
		q.t += dt
		if not play:
			continue
		for bl: BulletLayer.Bullet in b.bullets.list:
			if not bl.dead and bl.delay <= 0.0 and bl.tag == "" and _in(q, bl.pos):
				if q.br == 0:
					bl.dead = true
					b.bullets._van(bl)
				else:
					bl.hold = bl.vel
					bl.vel = Vector2.ZERO
					bl.delay = bl.age + maxf(0.05, q.dur - q.t)
		b.dmg_src = "own_square"
		q.cd -= dt
		if q.cd <= 0.0:
			q.cd = 0.2
			for e: EnemyLayer.Enemy in b.enemies.list:
				if not e.dead and _in(q, e.pos, e.radius):
					e.hurt(q.dmg * 0.09, b)
					if q.br == 1:
						e.slow_t = maxf(e.slow_t, 0.5)
		if q.t >= q.dur:   # 时间到：方格里的一切同时挨刀
			for e: EnemyLayer.Enemy in b.enemies.list:
				if not e.dead and _in(q, e.pos, e.radius):
					e.hurt(q.dmg * (1.4 if q.br == 1 else 1.0), b)
			for i in 6:
				arcs.append([q.pos + Vector2(randf_range(-q.r, q.r), randf_range(-q.r, q.r)) * 0.6, randf() * TAU, q.r * 0.8, 0.0])
			Au.sfx("eknife", -4.0, 0.05, 1.3)
	squares = squares.filter(func(q): return q.t < q.dur)

# ---------------------------------------------------------------- 第一套符卡：杀人玩偶 / 迷幻的杰克 / The World
func bomb_world(k: int, m: float) -> void:
	ring_left = int([0, 26, 42, 66][k] * (1.4 if G.has("sa_more") else 1.0))
	ring_dmg = 21.0 * m
	ring_cd = 0.0
	var sec: float = [0.0, 2.0, 2.8, 3.8][k]
	b.player.invuln = maxf(b.player.invuln, sec + 0.8)
	stop(sec, true)

## 停住的时候，一圈圈的刀在敌人四周摆好
func _place(dt: float) -> void:
	if ring_left <= 0:
		return
	ring_cd -= dt
	var gap: float = maxf(0.008, (stop_t - 0.25) / ring_left)
	while ring_left > 0 and (ring_cd <= 0.0 or stop_t < 0.2):
		ring_cd += gap
		ring_left -= 1
		var es: Array = b.enemies.list.filter(func(e): return not e.dead and e.pos.y > -4.0)
		var i := rings.size()
		var e = null if es.is_empty() else es[i % es.size()]
		var c: Vector2 = Vector2(G.FIELD_W / 2.0, b.field_h * 0.3) if e == null else e.pos
		var a := i * 2.399
		var r := 40.0 + (i % 4) * 9.0
		var p := c + Vector2.from_angle(a) * r
		rings.append({"e": e, "pos": p, "ang": a + PI, "dmg": ring_dmg})

# ---------------------------------------------------------------- 第二套符卡：铭刻于红魂 / 灵魂雕塑 / 咲夜的世界
func bomb_sculpt(k: int, m: float) -> void:
	sculpt_t = [0.0, 2.2, 3.0, 4.0][k]
	sculpt_dmg = 38.0 * m
	sculpt_cd = 0.0
	b.player.invuln = maxf(b.player.invuln, sculpt_t + 0.6)

func _tick_sculpt(dt: float) -> void:
	sculpt_t -= dt
	sculpt_cd -= dt
	if sculpt_cd > 0.0:
		return
	sculpt_cd = 0.08
	var pp: Vector2 = b.player.position
	var far := G.has("sb_far")
	var top := pp + Vector2(0, -60)
	for i in 3:
		arcs.append([pp + Vector2(randf_range(-30, 30), randf_range(-84, -14)), randf() * TAU, randf_range(40, 78), 0.0])
		arcs.append([Vector2(pp.x + randf_range(-34, 34), randf_range(6.0, maxf(7.0, pp.y - 90.0))), randf_range(-0.6, 0.6) + (PI / 2.0 if i == 2 else 0.0), randf_range(26, 48), 0.0])
	b.dmg_src = "bomb"
	for e: EnemyLayer.Enemy in b.enemies.list:
		if e.dead:
			continue
		if e.pos.distance_to(top) < 82.0 + e.radius:
			e.hurt(sculpt_dmg, b)
		elif absf(e.pos.x - pp.x) < 44.0 + e.radius and e.pos.y < pp.y:   # 刀风一直刮到画面顶上，远处轻一些
			e.hurt(sculpt_dmg * (1.0 if far else 0.75), b)
	for bl: BulletLayer.Bullet in b.bullets.list:
		if not bl.dead and (bl.pos.distance_squared_to(top) < 84.0 * 84.0 or absf(bl.pos.x - pp.x) < 44.0):
			bl.dead = true
			b.bullets._van(bl)
			sculpt_eat += 1
			if G.has("sb_tick") and sculpt_eat % 4 == 0:
				gain(3.0)
	b.shake = maxf(b.shake, 0.06)
	if int(sculpt_t / 0.08) % 2 == 0:
		Au.sfx("eknife", -3.0, 0.1, 1.5)

# ---------------------------------------------------------------- 第三套符卡：银之跳跃 / 闪光跳弹 / 光速跳弹
func bomb_bounce(k: int, m: float) -> void:
	bounce_dmg = 62.0 * m
	var n: int = [0, 1, 2, 3][k] + (1 if G.has("sc_more") else 0)
	for i in n:
		var a := -PI / 2.0 + (i - (n - 1) / 2.0) * 0.7 + 0.35
		bounce.append({"pos": b.player.position, "vel": Vector2.from_angle(a) * 620.0, "t": [0.0, 3.4, 3.8, 4.4][k], "hit": {}, "trail": []})
	b.player.invuln = maxf(b.player.invuln, 2.5)

func _tick_bounce(dt: float) -> void:
	for q in bounce:
		q.t -= dt
		for step in 3:   # 飞得太快，分几步走才不会穿过去
			_bounce_step(q, dt / 3.0)
		q.trail.push_front(q.pos)
		if q.trail.size() > 9:
			q.trail.pop_back()
	bounce = bounce.filter(func(q): return q.t > 0.0)

func _bounce_step(q: Dictionary, dt: float) -> void:
	q.pos += q.vel * dt
	var wall := false
	if (q.pos.x < 4.0 and q.vel.x < 0.0) or (q.pos.x > G.FIELD_W - 4.0 and q.vel.x > 0.0):
		q.vel.x = -q.vel.x
		wall = true
	if (q.pos.y < 6.0 and q.vel.y < 0.0) or (q.pos.y > b.field_h - 6.0 and q.vel.y > 0.0):
		q.vel.y = -q.vel.y
		wall = true
	if wall:
		var es: Array = b.enemies.list.filter(func(e): return not e.dead and e.pos.y > 0.0)
		if not es.is_empty():   # 每次弹开都朝一个敌人去
			var e = es[randi() % es.size()]
			q.vel = (e.pos + Vector2(randf_range(-8, 8), randf_range(-8, 8)) - q.pos).normalized() * 620.0
		Au.sfx("eknife", -4.0, 0.08, 1.8)
		blinks.append([q.pos, 0.0])
		if G.has("sc_split"):
			for i in 3:
				b.shots.spawn("knife", q.pos, Vector2.from_angle(randf() * TAU) * 230.0, bounce_dmg * 0.22, {"rot": true, "life": 1.6, "homing": 9.0, "src": "sc_split"})
	b.dmg_src = "bomb"
	for e: EnemyLayer.Enemy in b.enemies.list:
		if not e.dead and e.pos.distance_squared_to(q.pos) < pow(12.0 + e.radius, 2) and b.t_now >= q.hit.get(e.id, 0.0):
			q.hit[e.id] = b.t_now + 0.16
			e.hurt(bounce_dmg, b)
			b.fx.burst(e.pos, COL, 8, 22.0)
	for bl: BulletLayer.Bullet in b.bullets.list:
		if not bl.dead and bl.pos.distance_squared_to(q.pos) < 16.0 * 16.0:
			bl.dead = true
			b.bullets._van(bl)

# ---------------------------------------------------------------- 绘制
func hud_line() -> Array:
	var full := clock >= need()
	return ["怀表 停", -1.0, COL, 0] if stop_t > 0.0 else ["怀表", clock / need(), COL if not full else Color(1, 0.95, 0.6), 0]

func _blade(p: Vector2, a: float, col := Color.WHITE, k := 1.0) -> void:
	draw_set_transform(p, a + PI / 2.0, Vector2(k, k))
	draw_texture(knife_tex, -knife_tex.get_size() / 2.0, col)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _dial(c: Vector2, r: float, frac: float, col: Color, w := 1.0) -> void:
	for i in 12:
		var d := Vector2.from_angle(TAU * i / 12.0)
		draw_line(c + d * r * (0.8 if i % 3 == 0 else 0.88), c + d * r * 0.96, col, w)
	draw_arc(c, r, 0.0, TAU, 40, col, w)
	draw_line(c, c + Vector2.from_angle(-PI / 2.0 + TAU * frac) * r * 0.78, col, w)
	draw_line(c, c + Vector2.from_angle(-PI / 2.0 + TAU * frac / 12.0 + 0.9) * r * 0.5, col, w)

func _draw() -> void:
	if b == null:
		return
	var pp: Vector2 = b.player.position
	for q in squares:
		var k := minf(1.0, q.t * 6.0)
		var rc := Rect2(q.pos - Vector2.ONE * q.r * k, Vector2.ONE * q.r * 2.0 * k)
		draw_rect(rc, Color(0.45, 0.6, 1.0, 0.13))
		draw_rect(rc, Color(COL, 0.75), false, 1.0)
		draw_rect(rc.grow(-3.0), Color(COL, 0.3), false, 1.0)
		_dial(q.pos, q.r * 0.7 * k, q.t / q.dur, Color(COL, 0.32))
	if stop_t > 0.0:
		var f := clampf(1.0 - stop_t / stop_max, 0.0, 1.0)
		_dial(Vector2(G.FIELD_W / 2.0, b.field_h * 0.45), 84.0, f, Color(COL, 0.2), 2.0)
		if on and picked > 0:   # 收走的敌弹变成刀，绕在身边
			var n := mini(picked, 24)
			for i in n:
				var a: float = TAU * i / n + b.t_now * 1.5
				_blade(pp + Vector2.from_angle(a) * 17.0, a, Color(1, 1, 1, 0.75), 0.7)
	elif on and b.state == "play":
		var full := clock >= need()
		var c := Color(1, 0.95, 0.6, 0.55) if full else Color(COL, 0.3)
		draw_arc(pp, 14.0, -PI / 2.0, -PI / 2.0 + TAU * clock / need(), 28, c, 1.0)
		if full:
			draw_arc(pp, NEAR, 0.0, TAU, 32, Color(1, 0.95, 0.6, 0.16 + 0.08 * sin(b.t_now * 6.0)), 1.0)
	for x in rings:
		_blade(x.pos, x.ang, Color(0.9, 0.95, 1.0))
	for fe in feints:
		if not fe.has("ghost"):
			_blade(fe.pos, fe.vel.angle(), Color(1, 1, 1, 0.9))
	for x in blinks:
		var k2: float = 1.0 - x[1] / 0.2
		draw_line(x[0] - Vector2(5, 0) * k2, x[0] + Vector2(5, 0) * k2, Color(1, 1, 1, k2), 1.0)
		draw_line(x[0] - Vector2(0, 5) * k2, x[0] + Vector2(0, 5) * k2, Color(1, 1, 1, k2), 1.0)
	for x in arcs:
		var k3: float = 1.0 - x[3] / 0.24
		var d: Vector2 = Vector2.from_angle(x[1]) * x[2]
		var nn: Vector2 = d.orthogonal().normalized() * 4.0 * k3
		var ccol := RED if sculpt_t > 0.0 else COL
		draw_colored_polygon(PackedVector2Array([x[0] - d, x[0] + nn, x[0] + d, x[0] - nn]), Color(ccol, 0.75 * k3))
		draw_line(x[0] - d * 0.8, x[0] + d * 0.8, Color(1, 1, 1, k3), 1.0)
	for q in bounce:
		for i in range(q.trail.size() - 1):
			draw_line(q.trail[i], q.trail[i + 1], Color(COL, 0.55 * (1.0 - i / 9.0)), 6.0 * (1.0 - i / 10.0))
			draw_line(q.trail[i], q.trail[i + 1], Color(1, 1, 1, 0.8 * (1.0 - i / 9.0)), 2.0)
		_blade(q.pos, q.vel.angle(), Color.WHITE, 2.0)
