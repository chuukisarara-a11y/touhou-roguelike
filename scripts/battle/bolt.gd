class_name BoltSys
extends Node2D
## 雷系：打中敌人会留下「静电」，叠满就在它身上「放电」，炸到旁边的敌人。由 FamSys 创建和驱动。

const NEED := 6
const COL := Color(1.0, 0.92, 0.4)
const COL2 := Color(0.6, 0.85, 1.0)
const R := 46.0      # 放电的范围

var b
var zaps := []       # 画出来的电光：{pts, t, max, w, col}
var drums := []      # 雷鼓弹：{pos, dmg, life, cd, stop, hold}
var arrows := []     # 雷矢预兆：{x, y, t, dmg, r, cut}
var boom := []       # 放电的光圈：[pos, t, r]
var graze_cd := 0.0

func setup(battle) -> void:
	b = battle

func need() -> int:
	return 4 if G.has("bo_epic") else NEED

func _mult() -> float:
	return G.dmg_now() * G.reso_mult("bolt") * (0.5 if G.has("sniper") else 1.0)

func alive() -> Array:
	return b.enemies.list.filter(func(e): return not e.dead and e.pos.y > 0.0)

# ---------------------------------------------------------------- 静电与放电
func hit(e, dmg: float, src: String, n := 1) -> void:
	b.dmg_src = src
	e.hurt(dmg, b)
	charge(e, n)

func charge(e, n: int) -> void:
	if e.dead or e.pause > 0.0 or b.state != "play":
		return
	if e.slow_t > 0.0 or e.frozen_t > 0.0:   # 搭配「超导」
		n += 1 if G.pair("super") else 0
	e.elec += n
	if e.elec >= need():
		e.elec = 0
		_discharge(e)

func _discharge(e) -> void:
	var c: Vector2 = e.pos
	var d := 30.0 * _mult()
	b.dmg_src = "bolt_dis"
	boom.append([c, 0.0, R])
	b.fx.burst(c, COL, 8, 28.0)
	Au.sfx("thunder", -8.0, 0.08, 1.2)
	if G.has("bo_epic"):   # 天雷：打穿那个敌人所在的整列
		_zap(Vector2(c.x, -6.0), Vector2(c.x, b.field_h), 5.0, COL, 0.3)
		for o in alive():
			if o != e and absf(o.pos.x - c.x) < 10.0 + o.radius:
				o.hurt(d, b)
		d *= 1.6
	e.hurt(d, b)
	for o in alive():
		if o != e and o.pos.distance_to(c) < R + o.radius:
			_zap(c, o.pos, 1.5, COL2, 0.18)
			o.hurt(d * 0.7, b)
			if G.has("bo_spread") and not o.dead and o.pause <= 0.0:   # 只留静电、不当场放电，免得一下子连个没完
				o.elec = mini(o.elec + 2, need() - 1)
	if G.pair("rod"):   # 搭配「引雷」
		for w in b.fams.walls.slice(0, 6):
			var p: Vector2 = Vector2(w.rect.get_center().x, w.rect.position.y)
			var o = b.shots.nearest(p, b.enemies.list)
			if o != null and o.pos.y > 0.0:
				_zap(p, o.pos, 2.0, COL, 0.18)
				b.dmg_src = "p_rod"
				o.hurt(d * 0.5, b)
	if G.has("bo_rod"):
		b.bullets.clear_near(c, R, b.fx)

func on_graze() -> void:
	if not G.has("bo_cloud") or graze_cd > 0.0 or b.state != "play":
		return
	var e = b.shots.nearest(b.player.position, b.enemies.list)
	if e == null or e.pos.y < 0.0:
		return
	graze_cd = 0.25
	_zap(b.player.position + Vector2(0, -8), e.pos, 1.5, COL2, 0.15)
	hit(e, 6.0 * _mult(), "bo_cloud")

# ---------------------------------------------------------------- 三张攻符
## 入鹿之雷：打最近的敌人，再跳向旁边的敌人。jump = 跳几次，keep = 每跳一次剩多少威力
func chain(o: Vector2, dmg: float, jump: int, keep: float, n := 1) -> bool:
	var e = b.shots.nearest(o, b.enemies.list)
	if e == null or e.pos.y < 0.0:
		return false
	var from := o
	var seen := []
	for i in jump + 1:
		_zap(from, e.pos, 2.5 if i == 0 else 1.5, COL, 0.16)
		b.fx.spark(e.pos, COL)
		seen.append(e)
		from = e.pos
		hit(e, dmg, "bolt", n)
		dmg *= keep
		var nx = null
		var best := 80.0
		for x in alive():
			var ds: float = x.pos.distance_to(from)
			if ds < best and not seen.has(x):
				best = ds
				nx = x
		if nx == null:
			break
		e = nx
	return true

func drum(o: Vector2, dmg: float, stop: bool, vx := 0.0) -> void:
	drums.append({"pos": o, "v": Vector2(vx, -85.0), "dmg": dmg, "life": 5.0, "cd": 0.0, "stop": stop, "hold": 0.0})

func arrow(e, dmg: float, r: float, cut: int) -> void:
	arrows.append({"e": e, "p": e.pos, "t": 0.35, "dmg": dmg, "r": r, "cut": cut})

# ---------------------------------------------------------------- 每帧
func tick(dt: float, play: bool) -> void:
	graze_cd -= dt
	for z in zaps:
		z.t -= dt
	zaps = zaps.filter(func(z): return z.t > 0.0)
	for x in boom:
		x[1] += dt
	boom = boom.filter(func(x): return x[1] < 0.25)
	for d in drums:
		d.life -= dt
		d.cd -= dt
		if d.hold > 0.0:   # 停雷：停在敌人旁边打
			d.hold -= dt
			if d.hold <= 0.0:
				d.life = 0.0
		else:
			d.pos += d.v * dt
		if d.pos.y < -10.0:
			d.life = 0.0
		if d.cd <= 0.0 and play and d.life > 0.0:
			var near := alive().filter(func(e): return e.pos.distance_to(d.pos) < 44.0 + e.radius)
			if near.is_empty():
				continue
			d.cd = 0.3
			if d.stop and d.hold <= 0.0:
				d.hold = 2.4
			for e in near.slice(0, 5):
				_zap(d.pos, e.pos, 1.5, COL2, 0.12)
				hit(e, d.dmg, "bolt_drum")
	drums = drums.filter(func(d): return d.life > 0.0)
	for a in arrows:
		a.t -= dt
		if a.e != null and not a.e.dead and not a.e.gone:   # 落下前跟着目标
			a.p = a.e.pos
		if a.t <= 0.0 and play:
			_fall(a)
	arrows = arrows.filter(func(a): return a.t > 0.0)
	queue_redraw()

func _fall(a: Dictionary) -> void:
	_zap(Vector2(a.p.x + randf_range(-14.0, 14.0), -8.0), a.p, 4.0, COL, 0.24)
	boom.append([a.p, 0.0, a.r])
	Au.sfx("eknife", 0.0, 0.0, 0.8)
	for e in alive():
		if e.pos.distance_to(a.p) < a.r + e.radius:
			hit(e, a.dmg, "bolt_arrow", 2)
	var me: Vector2 = b.player.position
	var can: Array = b.bullets.list.filter(func(bl): return not bl.dead and bl.pos.distance_to(a.p) < a.r + 10.0)
	can.sort_custom(func(x, y): return x.pos.distance_squared_to(me) < y.pos.distance_squared_to(me))
	for bl in can.slice(0, a.cut):
		bl.dead = true
		b.bullets._van(bl)
		b.fx.spark(bl.pos, COL)

# ---------------------------------------------------------------- 绘制
func _zap(p0: Vector2, p1: Vector2, w: float, col: Color, t: float) -> void:
	var n := clampi(int(p0.distance_to(p1) / 14.0), 2, 24)
	var side: Vector2 = (p1 - p0).normalized().orthogonal()
	var pts := PackedVector2Array([p0])
	for i in range(1, n):
		pts.append(p0.lerp(p1, i / float(n)) + side * randf_range(-5.0, 5.0))
	pts.append(p1)
	zaps.append({"pts": pts, "t": t, "max": t, "w": w, "col": col})
	if zaps.size() > 40:
		zaps.pop_front()

func _draw() -> void:
	for x in boom:
		var k: float = x[1] / 0.25
		draw_arc(x[0], x[2] * (0.4 + 0.6 * k), 0, TAU, 28, Color(COL, 0.7 * (1.0 - k)), 2.0)
	for a in arrows:   # 落点的预兆
		draw_arc(a.p, a.r * (0.5 + a.t), 0, TAU, 20, Color(COL, 0.4), 1.0)
	for z in zaps:
		var al: float = z.t / z.max
		draw_polyline(z.pts, Color(z.col, 0.35 * al), z.w + 3.0)
		draw_polyline(z.pts, Color(1, 1, 0.9, 0.9 * al), z.w)
	var tx := G.tex("ic_drum")
	for d in drums:
		draw_circle(d.pos, 13.0 + sin(b.t_now * 20.0) * 1.5, Color(COL, 0.14))
		for k in 3:   # 身上乱窜的电光，和敌弹区分开
			var a0 := randf() * TAU
			var q := Vector2.from_angle(a0) * 6.0
			draw_polyline(PackedVector2Array([d.pos + q, d.pos + q * 1.6 + Vector2(randf_range(-3, 3), randf_range(-3, 3)), d.pos + q * 2.4]), Color(COL, 0.8), 1.0)
		draw_texture_rect(tx, Rect2(d.pos - tx.get_size(), tx.get_size() * 2.0), false, Color(1, 1, 1, 0.9))
	for e: EnemyLayer.Enemy in b.enemies.list:   # 身上的静电：头顶一排小点
		if e.elec > 0 and not e.dead:
			for i in e.elec:
				draw_rect(Rect2(e.pos + Vector2((i - e.elec / 2.0) * 3.0, -e.radius - 7.0), Vector2(2, 2)), COL)
