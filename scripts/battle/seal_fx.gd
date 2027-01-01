class_name SealFx
extends Node2D
## v0.63 加的机制秘符：镭射烧弹、星座连线、废线列车、红雾、冰凌护身、余火，还有通用的节拍、寸步不让、行云流水、破财消灾、灵点飞弹。
## 只有带着对应秘符时才干活；数值类的加成写进 G 的几个变量，由 G.dmg_now() 等读取。

var b
var t := 0.0
var burn_cd := 0.0
var stars := []       # 星座：最近命中的位置（最多 3 个）
var star_n := 0
var tri := []         # 正在亮的三角：[三个点, 剩余秒数]
var trains := []      # 废线列车：{x, y, hit}
var ice := 0          # 身边的冰凌数
var ice_ang := 0.0
var embers := []      # 余火：[位置, 剩余秒数]
var ember_cd := 0.0
var beat_t := 6.0
var points := 0
var paid := false     # 破财消灾：这一场用过了

const COIN := 50
const EMBER_R := 15.0

func setup(battle) -> void:
	b = battle
	G.beat_on = false
	G.push_k = 0.0
	G.clean_t = 0.0
	G.chain_n = 0

func tick(dt: float) -> void:
	t += dt
	var play: bool = b.state == "play"
	var pp: Vector2 = b.player.position
	G.push_k = clampf((b.field_h * 0.82 - pp.y) / (b.field_h * 0.45), 0.0, 1.0)
	if play:
		G.clean_t += dt
	# 节拍
	if G.has("n_beat") and play:
		beat_t -= dt
		if beat_t <= 0.0:
			beat_t = 8.0
			Au.sfx("drum", -8.0)
			b.fx.burst(pp, Color(1.0, 0.75, 0.4), 12, 30.0)
		G.beat_on = beat_t > 6.0
	else:
		G.beat_on = false
	if G.has("ls_burn"):
		_burn(dt)
	if G.has("bt_mist") and b.fams.bat_frenzy > 0.0:   # 红雾：敌弹慢三成
		for bl: BulletLayer.Bullet in b.bullets.list:
			if not bl.dead:
				bl.pos -= bl.vel * dt * 0.3
	for x in tri:
		x[1] -= dt
	tri = tri.filter(func(x): return x[1] > 0.0)
	_tick_trains(dt)
	_tick_ice(dt)
	_tick_embers(dt)
	queue_redraw()

# ---------------------------------------------------------------- 镭射：过热一半以上时，光束烧掉碰到的敌弹
func _burn(dt: float) -> void:
	burn_cd -= dt
	if burn_cd > 0.0 or b.fams.heat < 1.5:
		return
	for bm in b.player.beams:
		var o: Vector2 = (b.player.position + bm[0]) if bm[5] else bm[0]
		var dir := Vector2.from_angle(bm[1])
		for bl: BulletLayer.Bullet in b.bullets.list:
			if bl.dead:
				continue
			var rel: Vector2 = bl.pos - o
			var al := rel.dot(dir)
			if al > 0.0 and al < bm[6] and absf(rel.cross(dir)) < bm[2] / 2.0 + bl.r + 2.0:
				bl.dead = true
				b.bullets._van(bl)
				b.fx.spark(bl.pos, Color(1.0, 0.8, 0.5))
				burn_cd = 0.12
				return

# ---------------------------------------------------------------- 星屑：命中点连成三角
func on_star(pos: Vector2) -> void:
	star_n += 1
	if star_n % 5 != 0:   # 每 5 次命中记一个点
		return
	for s in stars:
		if s.distance_to(pos) < 26.0:   # 点太近连不出星座，往旁边挪一挪
			pos += Vector2.from_angle(randf() * TAU) * 40.0
	stars.append(Vector2(clampf(pos.x, 8.0, G.FIELD_W - 8.0), clampf(pos.y, 8.0, b.field_h * 0.8)))
	if stars.size() < 3:
		return
	var p := PackedVector2Array(stars)
	stars.clear()
	tri.append([p, 0.6])
	Au.sfx("estar", 0.0, 0.0, 1.2)
	b.dmg_src = "st_const"
	for e: EnemyLayer.Enemy in b.enemies.list:
		if not e.dead and _near_tri(e.pos, p, e.radius + 6.0):
			e.hurt(34.0 * b.fams.mult(), b)
	for bl: BulletLayer.Bullet in b.bullets.list:
		if not bl.dead and _near_tri(bl.pos, p, 5.0):
			bl.dead = true
			b.bullets._van(bl)

static func _near_tri(q: Vector2, p: PackedVector2Array, r: float) -> bool:
	if Geometry2D.is_point_in_polygon(q, p):
		return true
	for i in 3:
		if Geometry2D.get_closest_point_to_segment(q, p[i], p[(i + 1) % 3]).distance_to(q) < r:
			return true
	return false

# ---------------------------------------------------------------- 裂隙：黑洞关上时开出一列废弃的电车
func train(x: float) -> void:
	trains.append({"x": clampf(x, 16.0, G.FIELD_W - 16.0), "y": b.field_h + 20.0, "hit": {}})
	Au.sfx("train", -8.0)

func _tick_trains(dt: float) -> void:
	for tr in trains:
		tr.y -= 420.0 * dt
		var box := Rect2(tr.x - 15.0, tr.y, 30.0, 110.0)
		b.dmg_src = "rf_train"
		for e: EnemyLayer.Enemy in b.enemies.list:
			if not e.dead and not tr.hit.has(e.id) and box.grow(e.radius).has_point(e.pos):
				tr.hit[e.id] = true
				e.hurt(120.0 * b.fams.mult(), b)
				b.shake = maxf(b.shake, 0.1)
		for bl: BulletLayer.Bullet in b.bullets.list:
			if not bl.dead and box.has_point(bl.pos):
				bl.dead = true
				b.bullets._van(bl)
	trains = trains.filter(func(tr): return tr.y > -130.0)

# ---------------------------------------------------------------- 冰：每冻住一个敌人，身边多一根冰凌，替你挡一发
func on_freeze() -> void:
	if G.has("ic_spike") and ice < 5:
		ice += 1

func _tick_ice(dt: float) -> void:
	ice_ang += dt * 1.6
	if ice <= 0:
		return
	var pp: Vector2 = b.player.position
	for bl: BulletLayer.Bullet in b.bullets.list:
		if bl.dead or bl.delay > bl.age or bl.pos.distance_squared_to(pp) > 15.0 * 15.0:
			continue
		bl.dead = true
		b.bullets._van(bl)
		ice -= 1
		b.shots.spawn("ice", bl.pos, Vector2(0, -180.0), 26.0 * b.fams.mult(), {"homing": 7.0, "rot": true, "frost": 2, "src": "ic_spike"})
		b.fx.burst(bl.pos, Color(0.7, 0.95, 1.0), 8, 14.0)
		Au.sfx("ice", -8.0)
		if ice <= 0:
			return

# ---------------------------------------------------------------- 火：燃烧中的敌人倒下后留下一团火
func ember(pos: Vector2) -> void:
	if embers.size() >= 8:
		embers.pop_front()
	embers.append([pos, 4.0])

func _tick_embers(dt: float) -> void:
	if embers.is_empty():
		return
	for x in embers:
		x[1] -= dt
	embers = embers.filter(func(x): return x[1] > 0.0)
	ember_cd -= dt
	if ember_cd > 0.0:
		return
	ember_cd = 0.25
	b.dmg_src = "fr_ember"
	for x in embers:
		for e: EnemyLayer.Enemy in b.enemies.list:
			if not e.dead and e.pos.distance_to(x[0]) < EMBER_R + e.radius:
				e.burn_t = maxf(e.burn_t, 2.0)
				e.burn_dps = maxf(e.burn_dps, 6.0 * b.fams.mult())
				e.hurt(5.0 * b.fams.mult(), b)
		b.bullets.clear_near(x[0], EMBER_R, b.fx)

# ---------------------------------------------------------------- 通用
## 破财消灾：付得起钱就当没被弹
func pay() -> bool:
	if not G.has("n_coin") or paid or G.run.money < COIN:
		return false
	paid = true
	G.run.money -= COIN
	b.player.invuln = 1.5
	b.bullets.clear_near(b.player.position, 60.0, b.fx)
	b.fx.burst(b.player.position, Color(1.0, 0.85, 0.35), 24, 40.0)
	b.fx.text(b.player.position + Vector2(0, -16), "破财消灾！", Color(1.0, 0.88, 0.45))
	Au.sfx("coin")
	return true

func on_point() -> void:
	if not G.has("n_point"):
		return
	points += 1
	if points % 2 == 0 and b.state == "play":
		b.shots.spawn("orb", b.player.position, Vector2.from_angle(-PI / 2.0 + randf_range(-0.9, 0.9)) * 190.0, 11.0 * b.fams.mult(), {"homing": 8.0, "radius": 3.0, "life": 2.0, "src": "n_point"})

func _draw() -> void:
	if b == null:
		return
	var pp: Vector2 = b.player.position
	if G.has("bt_mist") and b.fams.bat_frenzy > 0.0:
		var ma := minf(1.0, b.fams.bat_frenzy) * 0.13
		draw_rect(Rect2(0, 0, G.FIELD_W, b.field_h), Color(0.9, 0.1, 0.2, ma))
		for i in 5:
			var mx := fposmod(i * 57.0 + t * (9.0 + i * 3.0), G.FIELD_W + 100.0) - 50.0
			draw_circle(Vector2(mx, b.field_h * (0.18 + i * 0.16)), 34.0 + 6.0 * sin(t + i), Color(1.0, 0.2, 0.3, ma * 0.6))
	for s in stars:
		_star(s, 4.0, Color(1.0, 0.95, 0.6, 0.8))
	for x in tri:
		var a: float = minf(1.0, x[1] * 2.5)
		draw_colored_polygon(x[0], Color(1.0, 0.95, 0.6, 0.22 * a))
		for i in 3:
			draw_line(x[0][i], x[0][(i + 1) % 3], Color(1.0, 0.97, 0.75, a), 1.5)
			_star(x[0][i], 6.0, Color(1, 1, 0.85, a))
	for tr in trains:
		var r := Rect2(tr.x - 13.0, tr.y, 26.0, 110.0)
		draw_rect(r.grow(4.0), Color(0.6, 0.35, 0.9, 0.35))
		for c in 2:
			var y0: float = tr.y + c * 56.0
			draw_rect(Rect2(tr.x - 13.0, y0, 26.0, 53.0), Color(0.36, 0.44, 0.4))
			draw_rect(Rect2(tr.x - 10.0, y0 + 3.0, 20.0, 47.0), Color(0.78, 0.72, 0.56))
			for w in 3:
				draw_rect(Rect2(tr.x - 7.0, y0 + 8.0 + w * 14.0, 14.0, 7.0), Color(0.3, 0.26, 0.42))
		draw_circle(Vector2(tr.x - 8.0, tr.y + 3.0), 2.4, Color(1, 0.95, 0.7))
		draw_circle(Vector2(tr.x + 8.0, tr.y + 3.0), 2.4, Color(1, 0.95, 0.7))
	for i in ice:
		var c2 := pp + Vector2.from_angle(ice_ang + TAU * i / maxf(1.0, ice)) * 15.0
		var d := (c2 - pp).normalized()
		var n := d.orthogonal()
		draw_colored_polygon(PackedVector2Array([c2 + d * 6.0, c2 + n * 2.6, c2 - d * 5.0, c2 - n * 2.6]), Color(0.72, 0.93, 1.0, 0.9))
		draw_line(c2 - d * 3.0, c2 + d * 4.0, Color(1, 1, 1, 0.9), 0.8)
	for x in embers:
		var ea: float = minf(1.0, x[1])
		var fl := 1.0 + 0.12 * sin(t * 13.0 + x[0].x)
		draw_circle(x[0], EMBER_R * fl, Color(1.0, 0.35, 0.1, 0.22 * ea))
		for k in 3:
			var o: Vector2 = x[0] + Vector2((k - 1) * 6.0, 3.0)
			var h := (9.0 + 4.0 * sin(t * 9.0 + k * 2.0)) * fl
			draw_colored_polygon(PackedVector2Array([o + Vector2(-4, 3), o + Vector2(0, -h), o + Vector2(4, 3)]), Color(1.0, 0.6, 0.2, 0.75 * ea))
	if G.beat_on:
		var k2 := fmod(t * 4.0, 1.0)
		draw_arc(pp, 10.0 + 14.0 * k2, 0, TAU, 28, Color(1.0, 0.75, 0.4, 0.8 * (1.0 - k2)), 1.5)

func _star(c: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		pts.append(c + Vector2.from_angle(-PI / 2.0 + PI * i / 5.0) * (r if i % 2 == 0 else r * 0.45))
	draw_colored_polygon(pts, col)
