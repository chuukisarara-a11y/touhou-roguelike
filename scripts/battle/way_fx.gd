class_name WayFx
extends Node2D
## v0.70 的「路上学来的」秘符：四条岔路上的人各教一手（后户、沉锚、阿吽的呼吸、梵钟、飞碟、四季流转、回声、地藏、骰子、猫车）。
## 写法和 seal_fx.gd 一样：带着对应秘符才干活；伤害加成写进 G.way_k，由 G.dmg_now() 读取。

var b
var t := 0.0
var doors := []       # 后户：{at, tg, t, n}
var door_cd := 3.0
var anchors := []     # 沉锚：{x, y, hit}
var breath := 0.0     # 阿吽：0～4 秒「阿」，4～8 秒「吽」
var hits := 0         # 梵钟：命中几次
var hit_at := 0.0
var gong := 0.0       # 钟声的圆环
var ufo_n := 0        # 飞碟：攒了几个 P 点
var ufo := {}         # {x, y, dir, got, t}
var echo_t := 0.0     # 回声：还有几秒
var jizo := {}        # 地藏：{at, n, t}
var jizo_cd := 0.0
var still := 0.0
var dice := 0
var dice_t := 0.0     # 骰子显示多久
var souls := 0
var cart_t := 0.0

const SEASONS := ["春", "夏", "秋", "冬"]
const SEASON_COL := [Color(1.0, 0.7, 0.85), Color(0.6, 0.95, 0.5), Color(1.0, 0.7, 0.35), Color(0.7, 0.9, 1.0)]
const SEASON_T := 5.0
const HIT_N := 108

func setup(battle) -> void:
	b = battle
	G.way_k = 0.0
	G.way_graze = 1.0
	G.knob_t = 0.0
	G.plate_t = 0.0
	G.dense = 0
	G.me_pos = Vector2.ZERO

func season() -> int:
	return int(t / SEASON_T) % 4 if G.has("w_season") else -1

func tick(dt: float) -> void:
	var play: bool = b.state == "play"
	if play:
		t += dt
	var pp: Vector2 = b.player.position
	G.me_pos = pp
	G.dense = b.bullets.list.size() / 20
	G.knob_t = maxf(0.0, G.knob_t - dt)
	G.plate_t = maxf(0.0, G.plate_t - dt)
	var k := 0.0
	G.way_graze = 1.0
	if G.has("w_breath"):
		breath = fmod(breath + (dt if play else 0.0), 8.0)
		if breath < 4.0:
			k += 0.3
		else:
			G.way_graze = 2.0
	match season():
		0:
			if play:
				b.add_bomb(0.03 * dt)
		1:
			k += 0.35
		3:   # 冬：敌弹慢一成半
			for bl: BulletLayer.Bullet in b.bullets.list:
				if not bl.dead:
					bl.pos -= bl.vel * dt * 0.15
	if G.has("w_dice"):
		k += dice * 0.05
	G.way_k = k
	gong = maxf(0.0, gong - dt)
	dice_t = maxf(0.0, dice_t - dt)
	if play:
		_tick_door(dt)
		if G.has("w_cart") and b.boss != null and not b.boss.dead:
			cart_t += dt
			if cart_t >= 8.0:
				_cart()
		_tick_jizo(dt, pp)
	_tick_anchor(dt)
	_tick_ufo(dt)
	if echo_t > 0.0:
		echo_t -= dt
		if echo_t <= 0.0:
			_echo()
	queue_redraw()

# ---------------------------------------------------------------- 后户：敌人背后开一扇门，从后面射过去
func _tick_door(dt: float) -> void:
	if G.has("w_door"):
		door_cd -= dt
		if door_cd <= 0.0:
			var best = null
			for e: EnemyLayer.Enemy in b.enemies.list:
				if not e.dead and e.pos.y > 4.0 and (best == null or e.hp > best.hp):
					best = e
			door_cd = 6.0 if best != null else 0.5
			if best != null:
				doors.append({"tg": best, "at": best.pos + Vector2(0, -26), "t": 0.0, "n": 0})
				Au.sfx("door", -10.0)
	for d in doors:
		d.t += dt
		if is_instance_valid(d.tg) and not d.tg.dead:
			d.at = d.tg.pos + Vector2(0, -26)
		while d.t > 0.4 + d.n * 0.14 and d.n < 6:
			d.n += 1
			b.shots.spawn("knife", d.at, Vector2.DOWN.rotated(randf_range(-0.12, 0.12)) * 230.0, 19.0 * b.fams.mult(), {"rot": true, "homing": 5.0, "life": 1.2, "src": "w_door"})
	doors = doors.filter(func(d): return d.t < 1.5)

# ---------------------------------------------------------------- 沉锚：擦弹连击每 20，头顶沉下一只锚
func on_combo(n: int) -> void:
	if G.has("w_anchor") and n % 20 == 0:
		anchors.append({"x": b.player.position.x, "y": -30.0, "hit": {}})
		Au.sfx("water", -8.0)

func _tick_anchor(dt: float) -> void:
	for a in anchors:
		a.y += 340.0 * dt
		var box := Rect2(a.x - 15.0, a.y - 24.0, 30.0, 40.0)
		b.dmg_src = "w_anchor"
		for e: EnemyLayer.Enemy in b.enemies.list:
			if not e.dead and not a.hit.has(e.id) and box.grow(e.radius).has_point(e.pos):
				a.hit[e.id] = true
				e.hurt(100.0 * b.fams.mult(), b)
				b.shake = maxf(b.shake, 0.08)
		for bl: BulletLayer.Bullet in b.bullets.list:
			if not bl.dead and box.has_point(bl.pos):
				bl.dead = true
				b.bullets._van(bl)
	anchors = anchors.filter(func(a): return a.y < b.field_h + 40.0)

# ---------------------------------------------------------------- 梵钟：命中 108 次敲一下
func on_dealt() -> void:
	if not G.has("w_gong") or b.state != "play":
		return
	if t < hit_at:   # 镭射每帧都在命中，最多每 0.06 秒算一次
		return
	hit_at = t + 0.06
	hits += 1
	if hits < HIT_N:
		return
	hits = 0
	gong = 0.7
	b.freeze_bullets(0.8)
	b.shake = maxf(b.shake, 0.1)
	Au.sfx("drum", -4.0)
	b.dmg_src = "w_gong"
	for e: EnemyLayer.Enemy in b.enemies.list.duplicate():
		if not e.dead:
			e.hurt(60.0 * b.fams.mult(), b)
	hits = 0   # 钟声自己打中的不算

# ---------------------------------------------------------------- 飞碟：攒 6 个 P 点召来一架，吸走一路的敌弹，走的时候撒钱
func on_power() -> void:
	if not G.has("w_ufo") or not ufo.is_empty():
		return
	ufo_n += 1
	if ufo_n >= 6:
		ufo_n = 0
		var s := 1.0 if randf() < 0.5 else -1.0
		ufo = {"x": -20.0 if s > 0.0 else G.FIELD_W + 20.0, "y": b.field_h * 0.52, "dir": s, "got": 0}
		Au.sfx("ufo", -6.0)

func _tick_ufo(dt: float) -> void:
	if ufo.is_empty():
		return
	ufo.x += ufo.dir * 46.0 * dt
	var c := Vector2(ufo.x, ufo.y + sin(t * 2.4) * 10.0)
	for bl: BulletLayer.Bullet in b.bullets.list:
		if bl.dead or bl.delay > bl.age:
			continue
		var d2: float = bl.pos.distance_squared_to(c)
		if d2 < 100.0:
			bl.dead = true
			ufo.got += 1
		elif d2 < 1764.0:   # 吸过来
			bl.pos = bl.pos.move_toward(c, 95.0 * dt)
	if ufo.x < -24.0 or ufo.x > G.FIELD_W + 24.0:
		var n := mini(8, 1 + int(ufo.got) / 6)
		b.items.drop_coins(Vector2(clampf(ufo.x, 14.0, G.FIELD_W - 14.0), ufo.y), n)
		ufo = {}

# ---------------------------------------------------------------- 回声：放符卡 2 秒后再响一遍
func on_bomb() -> void:
	if G.has("knob"):
		G.knob_t = 8.0
	if G.has("w_echo"):
		echo_t = 2.6

func _echo() -> void:
	gong = 0.7
	b.fx.text(b.player.position + Vector2(0, -18), "——！", Color(0.6, 1.0, 0.85))
	Au.sfx("bell", -6.0, 0.0, 1.4)
	b.bullets.clear_near(b.player.position, 90.0, b.fx)
	b.dmg_src = "w_echo"
	for e: EnemyLayer.Enemy in b.enemies.list.duplicate():
		if not e.dead:
			e.hurt(150.0 * G.bomb_dmg() * b.fams.mult(), b)

# ---------------------------------------------------------------- 地藏：站定 1.5 秒，前面立一尊，挡 8 发
func _tick_jizo(dt: float, pp: Vector2) -> void:
	jizo_cd -= dt
	if not jizo.is_empty():
		jizo.t -= dt
		for bl: BulletLayer.Bullet in b.bullets.list:
			if not bl.dead and bl.delay <= bl.age and jizo.n > 0 and bl.pos.distance_squared_to(jizo.at) < 144.0:
				bl.dead = true
				b.bullets._van(bl)
				b.fx.spark(bl.pos, Color(0.85, 0.85, 0.8))
				jizo.n -= 1
		if jizo.n <= 0 or jizo.t <= 0.0:
			b.fx.burst(jizo.at, Color(0.8, 0.8, 0.78), 10, 16.0)
			jizo = {}
			jizo_cd = 6.0
		return
	if not G.has("w_jizo"):
		return
	still = still + dt if G.focus_on else 0.0
	if still >= 1.5 and jizo_cd <= 0.0:
		still = 0.0
		jizo = {"at": pp + Vector2(0, -30), "n": 8, "t": 10.0}
		b.fx.burst(jizo.at, Color(0.9, 0.9, 0.85), 10, 18.0)
		Au.sfx("bell", -12.0, 0.0, 2.2)

# ---------------------------------------------------------------- 骰子：每一波、每一张符卡掷一次
func on_wave() -> void:
	if G.has("hand_drum"):
		b.add_bomb(0.2)
	if not G.has("w_dice"):
		return
	dice = randi_range(1, 6)
	dice_t = 2.0
	if dice == 1:   # 安慰奖
		b.add_bomb(0.5)
	Au.sfx("click")

# ---------------------------------------------------------------- 猫车：每击破 10 个敌人推出一车怨灵；打精英和 Boss 时每 8 秒一车
func on_kill(pos: Vector2) -> void:
	if season() == 2 and randf() < 0.35:
		b.items.drop_coins(pos, 1)
	if not G.has("w_cart"):
		return
	souls += 1
	if souls >= 10:
		_cart()

func _cart() -> void:
	souls = 0
	cart_t = 0.0
	Au.sfx("door", -12.0, 0.0, 1.3)
	for i in 8:
		b.shots.spawn("moon", b.player.position, Vector2.UP.rotated((i - 3.5) * 0.3) * 160.0, 13.0 * b.fams.mult(), {"homing": 7.0, "life": 2.6, "src": "w_cart"})

## 狸猫的树叶：两成概率不扣心
func leaf() -> bool:
	if not G.has("fuda_leaf") or randf() >= 0.2:
		return false
	var pp: Vector2 = b.player.position
	b.player.invuln = 1.5
	b.bullets.clear_near(pp, 60.0, b.fx)
	b.fx.burst(pp, Color(0.55, 0.85, 0.35), 24, 40.0)
	b.fx.text(pp + Vector2(0, -16), "变成树叶！", Color(0.7, 1.0, 0.5))
	Au.sfx("smoke", -2.0)
	return true

func _draw() -> void:
	if b == null or b.state == "lost":
		return
	var pp: Vector2 = b.player.position
	for d in doors:
		var o: float = clampf(d.t / 0.35, 0.0, 1.0) * clampf((1.5 - d.t) / 0.3, 0.0, 1.0)
		var r := Rect2(d.at.x - 9.0, d.at.y - 14.0, 18.0, 22.0)
		draw_rect(r.grow(1.5), Color(0.6, 0.42, 0.25, o))
		draw_rect(r, Color(0.12, 0.08, 0.2, o))
		draw_rect(Rect2(d.at.x - 8.0 * o, r.position.y, 16.0 * o, 22.0), Color(1.0, 0.85, 0.5, 0.85 * o))
	for a in anchors:
		var c := Color(0.55, 0.65, 0.85)
		var o2 := Vector2(a.x, a.y)
		draw_line(Vector2(a.x, -4), o2 + Vector2(0, -22), Color(0.6, 0.65, 0.8, 0.6), 1.5)
		draw_line(o2 + Vector2(0, -20), o2 + Vector2(0, 12), c, 4.0)
		draw_line(o2 + Vector2(-9, -12), o2 + Vector2(9, -12), c, 3.0)
		draw_arc(o2 + Vector2(0, -1), 13.0, 0.35, PI - 0.35, 14, c, 4.0)
		draw_arc(o2 + Vector2(0, -22), 3.5, 0, TAU, 10, c, 2.0)
	if G.has("w_breath"):
		var a := breath < 4.0
		var q := fmod(breath, 4.0) / 4.0
		draw_arc(pp, 22.0 if a else 26.0 - 10.0 * q, -PI / 2.0, -PI / 2.0 + TAU * (1.0 - q), 28, Color(1.0, 0.8, 0.4, 0.4) if a else Color(0.5, 0.95, 0.6, 0.4), 1.2)
	if gong > 0.0:
		var g := 1.0 - gong / 0.7
		for i in 3:
			draw_arc(pp, 30.0 + 190.0 * maxf(0.0, g - i * 0.12), 0, TAU, 48, Color(1.0, 0.9, 0.55, 0.5 * (1.0 - g)), 2.0)
	if not ufo.is_empty():
		var c2 := Vector2(ufo.x, ufo.y + sin(t * 2.4) * 10.0)
		draw_circle(c2, 42.0, Color(0.6, 1.0, 0.8, 0.07))
		var tx := G.tex("mob_ufo")
		draw_texture_rect(tx, Rect2(c2 - tx.get_size() * 0.7, tx.get_size() * 1.4), false)
	if not jizo.is_empty():
		var j: Vector2 = jizo.at
		var ja: float = 0.35 + 0.1 * jizo.n
		draw_circle(j + Vector2(0, -5), 5.0, Color(0.78, 0.78, 0.76, ja))
		draw_rect(Rect2(j.x - 5.0, j.y - 1.0, 10, 11), Color(0.68, 0.68, 0.68, ja))
		draw_rect(Rect2(j.x - 5.0, j.y - 1.0, 10, 3), Color(0.9, 0.25, 0.3, ja))
		draw_arc(j, 12.0, 0, TAU, 20, Color(1, 1, 0.9, 0.3 * ja), 1.0)
	var s := season()
	if s >= 0:
		var f := 1.0 - fmod(t, SEASON_T) / SEASON_T
		var col: Color = SEASON_COL[s]
		draw_arc(pp, 19.0, -PI / 2.0, -PI / 2.0 + TAU * f, 26, Color(col, 0.5), 1.4)
		if f > 0.72:
			draw_string(G.font10, pp + Vector2(12, -12), SEASONS[s], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(col, (f - 0.72) * 3.5))
	if dice_t > 0.0 and dice > 0:
		var dp := pp + Vector2(0, -34)
		var da := minf(1.0, dice_t * 2.0)
		draw_rect(Rect2(dp - Vector2(8, 8), Vector2(16, 16)), Color(1, 1, 1, da))
		for q2 in [[], [Vector2.ZERO], [Vector2(-1, -1), Vector2(1, 1)], [Vector2(-1, -1), Vector2.ZERO, Vector2(1, 1)], [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)], [Vector2(-1, -1), Vector2(1, -1), Vector2.ZERO, Vector2(-1, 1), Vector2(1, 1)], [Vector2(-1, -1), Vector2(-1, 0), Vector2(-1, 1), Vector2(1, -1), Vector2(1, 0), Vector2(1, 1)]][dice]:
			draw_circle(dp + q2 * 4.5, 2.4 if dice == 1 else 1.7, Color(0.9, 0.2, 0.25, da) if dice == 1 else Color(0.2, 0.15, 0.3, da))
