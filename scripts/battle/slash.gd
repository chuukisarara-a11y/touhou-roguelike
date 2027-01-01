class_name SlashSys
extends Node2D
## 斩系：近身挥刀、砍掉敌弹；攒「剑意」，满了自动放出「六根清净斩」。由 FamSys 创建和驱动。

const NEED := 48
const QUIET := ["sl_six", "bomb"]   # 这些刀不攒剑意
const COL := Color(0.55, 1.0, 0.85)

var b
var arcs := []      # 刀光：{o 相对自机或固定的圆心, ang, r, half, t, dir, follow}
var lines := []     # 居合、六根清净斩的斩痕：{a, b, t, max, dps}
var later := []     # 燕返：稍后反手的一刀 [秒, 种类, 参数]
var ghosts := []    # 半灵的位置
var intent := 0     # 剑意
var six := 0        # 六根清净斩还剩几刀
var six_cd := 0.0
var six_n := 0
var sharp := false  # 见切：下一刀更强
var side := 1.0
var _hit_t := 0.0

func setup(battle) -> void:
	b = battle

## 攒满要多少：妖梦只要 42（以前是 32、36，v0.111 斩系整个调慢）
func need() -> int:
	return 42 if b.youmu.on else NEED

func on_graze() -> void:
	if G.has("sl_see"):
		sharp = true

func _mult() -> float:
	return G.dmg_now() * (0.5 if G.has("sniper") else 1.0)

## 见切：用掉这一次加成
func _sharp() -> float:
	if not sharp:
		return 1.0
	sharp = false
	b.fx.text(b.player.position + Vector2(0, -22), "见切", COL)
	return 1.5

# ---------------------------------------------------------------- 三种斩法
## 扇形的一刀。half = 半角；cut = 最多砍掉几发敌弹；wave = 剑气的伤害（0 为没有）
func swing(o: Vector2, ang: float, r: float, half: float, dmg: float, cut: int, src: String, follow := false, again := true) -> void:
	var k := _sharp() if again else 1.0
	r *= k
	dmg *= k
	side = -side
	arcs.append({"o": o - b.player.position if follow else o, "ang": ang, "r": r, "half": half, "t": 0.0, "dir": side, "follow": follow})
	b.dmg_src = src
	for e: EnemyLayer.Enemy in b.enemies.list:
		if e.dead or e.pos.distance_to(o) > r + e.radius:
			continue
		if half < PI and absf(wrapf((e.pos - o).angle() - ang, -PI, PI)) > half + 0.25:
			continue
		_strike(e, dmg)
		_gain(1)
	var can := []   # 刀下的敌弹里，先砍离自机最近的（最危险的）
	for bl: BulletLayer.Bullet in b.bullets.list:
		if bl.dead or bl.pos.distance_squared_to(o) > r * r:
			continue
		if half < PI and absf(wrapf((bl.pos - o).angle() - ang, -PI, PI)) > half + 0.15:
			continue
		can.append(bl)
	if can.size() > cut:
		var me: Vector2 = b.player.position
		can.sort_custom(func(x, y): return x.pos.distance_squared_to(me) < y.pos.distance_squared_to(me))
	for i in mini(cut, can.size()):
		_cut(can[i], i < (3 if src in QUIET else 6), not src in QUIET)   # 一刀砍到再多，剑意最多 +6
	if again:
		b.youmu.echo(dmg)
	if again and G.has("sl_back"):
		later.append([0.13, "swing", [o, ang, r, half, dmg * 0.6, maxi(1, cut / 2), src, follow]])

## 直线的一刀：贯穿整个画面
func iai(o: Vector2, ang: float, width: float, dmg: float, src: String, mark := 0.0, again := true) -> void:
	var k := _sharp() if again else 1.0
	width *= k
	dmg *= k
	var dir := Vector2.from_angle(ang)
	lines.append({"a": o - dir * 420.0, "b": o + dir * 420.0, "t": 0.28 + mark, "max": 0.28 + mark, "dps": 40.0 * _mult() if mark > 0.0 else 0.0, "w": width})
	b.dmg_src = src
	for e: EnemyLayer.Enemy in b.enemies.list:
		if not e.dead and absf((e.pos - o).cross(dir)) < width / 2.0 + e.radius:
			_strike(e, dmg)
			if six <= 0 and not src in QUIET:
				_gain(1)
	if again:
		b.youmu.echo(dmg)
	var got := intent
	for bl: BulletLayer.Bullet in b.bullets.list:
		if not bl.dead and absf((bl.pos - o).cross(dir)) < width / 2.0 + bl.r:
			_cut(bl, not src in QUIET and intent - got < 4, not src in QUIET and intent - got < 4)   # 一刀砍到再多，剑意最多 +4
	Au.sfx("eknife", 2.0, 0.08, 0.8)
	if again and src != "sl_six" and G.has("sl_back"):
		later.append([0.16, "iai", [o, ang + 0.12 * side, width, dmg * 0.6, src, 0.0]])

func _strike(e, dmg: float) -> void:
	if G.has("sl_exec"):
		if e.is_boss:
			dmg *= 1.2
		elif e.hp < e.max_hp * 0.2:   # 斩杀
			dmg = maxf(dmg, e.hp * 4.0)
			b.fx.text(e.pos + Vector2(0, -12), "斩", Color(1, 0.6, 0.6))
	e.hurt(dmg, b)
	b.fx.spark(e.pos, COL)
	b.youmu.on_strike(e)

## count：攒剑意；wave：触发「断迷」的剑气
func _cut(bl, count := true, wave := true) -> void:
	bl.dead = true
	b.bullets._van(bl)
	b.fx.spark(bl.pos, Color(1, 1, 1))
	b.own.on_cut()
	if count:
		_gain(1)
	if wave and G.has("sl_bolt") and b.state == "play":
		var tg = b.shots.nearest(bl.pos, b.enemies.list)
		var d: Vector2 = Vector2.UP if tg == null else (tg.pos - bl.pos).normalized()
		b.shots.spawn("swave", bl.pos, d * 260.0, 9.0 * _mult(), {"rot": true, "homing": 4.0, "life": 1.6, "src": "sl_bolt"})

func _gain(n: int) -> void:
	if six > 0 or b.state != "play":
		return
	intent += n * (2 if G.has("yb_soul") and b.youmu.clone_on() else 1)
	if intent >= need():
		intent = 0
		six = 12 if G.has("sl_epic") else 6
		six_n = 0
		six_cd = 0.0
		b.player.invuln = maxf(b.player.invuln, 0.8)
		b.fx.text(b.player.position + Vector2(0, -30), "六根清净斩", COL)
		b.youmu.on_six()
		b.own.on_six()
		if G.has("sl_epic"):
			b.freeze_bullets(1.4)
		if G.pair("swordknife"):
			for i in 12:
				b.shots.spawn("knife", b.player.position, Vector2.from_angle(TAU * i / 12.0) * 220.0, 9.0 * _mult(), {"rot": true, "homing": 6.0, "life": 2.5, "src": "p_knife"})
		Au.sfx("bell", -6.0, 0.0, 2.0)

# ---------------------------------------------------------------- 每帧
func tick(dt: float, play: bool) -> void:
	for a in arcs:
		a.t += dt
	arcs = arcs.filter(func(a): return a.t < 0.26)
	_hit_t -= dt
	var pulse := _hit_t <= 0.0
	if pulse:
		_hit_t = 0.15
	for l in lines:
		l.t -= dt
		if l.dps > 0.0 and pulse:   # 留下的斩痕：持续伤害，碰到的敌弹被斩断
			var dir: Vector2 = (l.b - l.a).normalized()
			b.dmg_src = "sl_mark"
			for e: EnemyLayer.Enemy in b.enemies.list:
				if not e.dead and absf((e.pos - l.a).cross(dir)) < 5.0 + e.radius:
					e.hurt(l.dps * 0.15, b)
			for bl: BulletLayer.Bullet in b.bullets.list:
				if not bl.dead and absf((bl.pos - l.a).cross(dir)) < 3.0 + bl.r:
					_cut(bl, false, false)
	lines = lines.filter(func(l): return l.t > 0.0)
	for x in later:
		x[0] -= dt
		if x[0] <= 0.0 and play:
			callv(x[1], x[2] + [false])
	later = later.filter(func(x): return x[0] > 0.0)
	if six > 0:
		six_cd -= dt
		if six_cd <= 0.0:
			six_cd = 0.11 if six_n < 6 else 0.07
			six -= 1
			six_n += 1
			var alive: Array = b.enemies.list.filter(func(e): return not e.dead and e.pos.y > 0.0)
			var c: Vector2 = Vector2(G.FIELD_W / 2.0, b.field_h * 0.35) if alive.is_empty() else alive[randi() % alive.size()].pos
			iai(c, six_n * 1.13 + randf_range(-0.25, 0.25), 14.0, 32.0 * _mult(), "sl_six", 2.5 if G.has("sl_mark") else 0.0)
			b.shake = maxf(b.shake, 0.08)
	_tick_ghosts(dt)
	queue_redraw()

func _tick_ghosts(dt: float) -> void:
	var w = G.weapon("slash_ghost")
	var n := 0 if w == null else (2 if G.br("slash_ghost") == 0 else 1)
	while ghosts.size() < n:
		ghosts.append(b.player.position)
	ghosts.resize(n)
	for i in n:
		var home: Vector2 = b.player.position + Vector2(-16.0 if i == 0 else 16.0, 4.0 + sin(b.t_now * 3.0 + i) * 2.0)
		var tg = ghost_target(i)
		if tg != null:
			home = tg.pos + Vector2(0, tg.radius + 8.0)
		ghosts[i] = ghosts[i].move_toward(home, 230.0 * dt)

## 两个半灵尽量找不同的敌人
func ghost_target(i: int):
	var tg = b.shots.nearest(b.player.position, b.enemies.list)
	if i == 0 or tg == null:
		return tg
	var other = b.shots.nearest(b.player.position, b.enemies.list.filter(func(e): return e != tg))
	return tg if other == null else other

# ---------------------------------------------------------------- 绘制
func _draw() -> void:
	for a in arcs:
		var k: float = a.t / 0.26
		var c: Vector2 = a.o + (b.player.position if a.follow else Vector2.ZERO)
		var h: float = minf(a.half, PI)
		# 月牙形的刀光：从一侧扫到另一侧，尾巴逐渐变细
		var head: float = a.ang + a.dir * lerpf(-h, h, minf(1.0, k * 1.8))
		var tail: float = a.ang + a.dir * lerpf(-h, h, clampf(k * 1.8 - 0.75, 0.0, 1.0))
		var pts := PackedVector2Array()
		var inner := PackedVector2Array()
		for i in 13:
			var f := i / 12.0
			var ang := lerpf(tail, head, f)
			pts.append(c + Vector2.from_angle(ang) * a.r)
			inner.append(c + Vector2.from_angle(ang) * (a.r * (1.0 - 0.26 * sin(f * PI * 0.5 + 0.02))))
		var al := 1.0 - k * 0.7
		for i in 12 if absf(head - tail) > 0.02 else 0:   # 刚挥出的那一帧还没有面积
			draw_colored_polygon(PackedVector2Array([pts[i], pts[i + 1], inner[i + 1], inner[i]]), Color(COL, al * 0.85 * (i + 1) / 12.0))
		draw_polyline(pts, Color(1, 1, 1, al * 0.9), 1.5)
	for l in lines:
		var f2: float = l.t / l.max
		var w: float = l.w * (0.25 if l.dps > 0.0 and l.t < l.max - 0.28 else maxf(0.12, f2)) * 0.6
		var al2: float = minf(1.0, l.t * 4.0)
		draw_line(l.a, l.b, Color(COL, 0.4 * al2), w + 3.0)
		draw_line(l.a, l.b, Color(1, 1, 1, 0.9 * al2), maxf(1.0, w * 0.5))
	var gt := G.tex("halfghost")
	for i in ghosts.size():
		var sz := gt.get_size() * 1.6
		draw_circle(ghosts[i], 11.0, Color(COL, 0.16))
		draw_texture_rect(gt, Rect2(ghosts[i] - sz / 2.0, sz), false, Color(1, 1, 1, 0.95))
