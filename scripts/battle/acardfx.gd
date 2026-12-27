class_name ACardFx
extends Node2D
## 能力卡在战斗里的效果（卡表在 core/acard.gd）。battle 每帧调 tick()，按卡片时调 use(i)。

var b
var its := []        # 画在场上的东西：要石、月亮、莉莉白……
var guard_n := 0     # 死秽回避之药：还能挡几次
var gap := false
var ghost := false
var ghost_n := 0
var psy_t := 0.0
var hat_t := 0.0
var back := {}       # 「再版印刷」：这一场已经回来过的卡
var used := 0        # 这一场用了几张
var _cd := 0.0
var _t := 0.0
var _acc := 0.0

func setup(battle) -> void:
	b = battle
	G.rice = false
	G.card_t = 0.0

## 伤害跟着章节走：卡片不会升级，靠这个才不会越往后越没用
func power() -> float:
	return G.dmg_mult() * (1.0 + 0.4 * G.depth())

## 这场战斗能不能用卡
func open() -> bool:
	return b.trial == null and b.encore < 0 and G.practice.is_empty()

func why_not(id: String) -> String:
	if not open() or b.state != "play":
		return "现在用不了"
	if id == "ac_vial" and G.run.bomb >= G.bomb_max():
		return "符卡槽是满的"
	if id == "ac_rice" and G.rice:
		return "已经吃过了"
	if id == "ac_gap" and gap:
		return "两边已经连着了"
	if id == "ac_ghost" and ghost:
		return "亡灵已经在身边了"
	return ""

func use(i: int) -> bool:
	var cards := ACard.held()
	if i < 0 or i >= cards.size() or _cd > 0.0:
		return false
	var id: String = cards[i]
	var no := why_not(id)
	if no != "":
		Au.sfx("deny", -8.0)
		b.fx.text(b.player.position + Vector2(0, -18), no, Color(1, 0.8, 0.5))
		return false
	_cd = 0.4
	cards.remove_at(i)
	G.run["cards"] = cards
	used += 1
	ACard.spent(id)
	var pp: Vector2 = b.player.position
	b.fx.text(pp + Vector2(0, -30), "「%s」" % ACard.LIST[id].name, Color(1, 0.9, 0.6))
	b.fx.burst(pp, Color(1, 0.9, 0.6), 14, 30.0)
	Au.sfx("card", 2.0)
	cast(id)
	if G.has("c_combo"):
		G.card_t = 8.0
	if G.has("c_again") and not back.has(id) and randf() < 0.4:
		back[id] = true
		G.run.cards.insert(mini(i, G.run.cards.size()), id)
		b.fx.text(pp + Vector2(0, -42), "再版！", Color(0.7, 1.0, 0.85))
	return true

func cast(id: String) -> void:
	var pp: Vector2 = b.player.position
	var fh: float = b.field_h
	match id:
		"ac_drum":
			b.bullets.clear_near(pp, 88.0, b.fx)
			for e in _alive():
				if e.pos.distance_to(pp) < 150.0:
					e.stun_t = maxf(e.stun_t, 0.6 if e.is_boss else 1.8)
				_hurt(e, 70.0)
			its.append({"k": "drum", "p": pp, "t": 0.0})
			b.player.invuln = maxf(b.player.invuln, 0.6)
			b.shake = 0.25
			Au.sfx("bomb", 2.0, 0.0, 0.7)
		"ac_stone":
			its.append({"k": "stone", "p": Vector2(clampf(pp.x, 30.0, G.FIELD_W - 30.0), pp.y - 40.0), "t": 0.0})
			Au.sfx("shield")
		"ac_mallet":
			var pts := []
			for bl in b.bullets.list:
				if not bl.dead and bl.pos.y < pp.y + 6.0 and absf(bl.pos.x - pp.x) < 34.0 + (pp.y - bl.pos.y) * 0.35:
					pts.append(bl.pos)
					_van(bl)
			pts.shuffle()
			for p in pts.slice(0, maxi(4, mini(18, pts.size()))):
				b.items.drop_coins(p, 1)
			for i in maxi(0, 4 - pts.size()):   # 前面没什么弹，也不至于白敲
				b.items.drop_coins(pp + Vector2(randf_range(-20, 20), -50), 1)
			its.append({"k": "mallet", "p": pp, "t": 0.0})
			Au.sfx("coin", 3.0)
		"ac_vial":
			b.add_bomb(1.0)
			Au.sfx("power")
		"ac_rice":
			G.rice = true
			Au.sfx("heal")
		"ac_gap":
			gap = true
			Au.sfx("stop", -4.0)
		"ac_halo":
			var hit := []
			for bl in b.bullets.list:
				if not bl.dead and randf() < 0.8:
					hit.append(bl.pos)
					_van(bl)
			b.items.drop_points(hit)
			its.append({"k": "halo", "p": pp, "t": 0.0})
			b.player.invuln = maxf(b.player.invuln, 0.8)
			Au.sfx("laser", 2.0, 0.0, 1.3)
		"ac_moon":
			its.append({"k": "moon", "p": pp + Vector2(0, -26), "t": 0.0, "eat": 0})
			Au.sfx("ebig", 4.0, 0.0, 0.7)
		"ac_fang":
			its.append({"k": "fang", "p": pp + Vector2(0, -46), "t": 0.0, "bit": false})
			b.player.invuln = maxf(b.player.invuln, 0.7)
		"ac_lily":
			its.append({"k": "lily", "p": Vector2(-16, minf(fh * 0.3, 110.0)), "t": 0.0, "s": 0.0, "d": 0.6, "heart": randf() < 0.3})
			Au.sfx("estar", 2.0)
		"ac_psy":
			psy_t = 6.0
			Au.sfx("shield", 2.0, 0.0, 1.4)
		"ac_ghost":
			ghost = true
			Au.sfx("graze", 2.0, 0.0, 0.6)
		"ac_sun":
			its.append({"k": "sun", "p": Vector2(pp.x, maxf(52.0, pp.y - 92.0)), "t": 0.0})
			b.player.invuln = maxf(b.player.invuln, 0.8)
			Au.sfx("laser", 3.0, 0.0, 0.6)
		"ac_med":
			guard_n += 2
			Au.sfx("shield")
		"ac_tail":
			if G.run.hearts >= G.run.max_hearts:
				G.run.shield += 2
				b.fx.text(pp + Vector2(0, -16), "护身结界 +2", Color(0.6, 0.9, 1.0))
			else:
				G.heal(2)
				b.fx.text(pp + Vector2(0, -16), "+2 心", Color(1, 0.5, 0.6))
			b.fx.burst(pp, Color(1, 0.55, 0.2), 30, 60.0)
			Au.sfx("heal", 3.0)
		"ac_hat":
			hat_t = 6.0
			b.player.invuln = maxf(b.player.invuln, 6.0)
			Au.sfx("stop", -3.0)

func _alive() -> Array:
	return b.enemies.list.filter(func(x): return not x.dead)

func _hurt(e, d: float) -> void:
	b.dmg_src = "acard"
	e.hurt(d * power(), b)

func _van(bl) -> void:
	bl.dead = true
	b.bullets._van(bl)

func _eat(p: Vector2, r: float) -> int:
	var n := 0
	for bl in b.bullets.list:
		if not bl.dead and bl.pos.distance_squared_to(p) < r * r:
			_van(bl)
			n += 1
	return n

## 死秽回避之药：这次被弹不算
func guard() -> bool:
	if guard_n <= 0:
		return false
	guard_n -= 1
	b.player.invuln = 1.6
	b.bullets.clear_near(b.player.position, 95.0, b.fx)
	b.fx.burst(b.player.position, Color(0.75, 1.0, 0.8), 26, 80.0)
	b.fx.text(b.player.position + Vector2(0, -16), "药效还剩 %d 次" % guard_n if guard_n > 0 else "药效用完了", Color(0.75, 1.0, 0.8))
	Au.sfx("shield_break")
	return true

func on_graze() -> void:
	if not ghost:
		return
	ghost_n += 1
	if ghost_n < 5:
		return
	ghost_n = 0
	var pp: Vector2 = b.player.position
	var near: Array = b.bullets.list.filter(func(x): return not x.dead and x.pos.distance_squared_to(pp) < 4900.0)
	near.sort_custom(func(x, y): return x.pos.distance_squared_to(pp) < y.pos.distance_squared_to(pp))
	for bl in near.slice(0, 4):
		var p: Vector2 = bl.pos
		_van(bl)
		b.shots.spawn("mothshot", p, Vector2.from_angle(randf() * TAU) * 90.0, 16.0 * power(), {"homing": 8.0, "life": 3.0, "src": "acard", "rot": true})

## 画面的界线：在边上还往外走，就从另一边出来
func wrap_x(p, want: float) -> void:
	if not gap or absf(want) < 0.3:
		return
	if (p.position.x <= 7.01 and want < 0.0) or (p.position.x >= G.FIELD_W - 7.01 and want > 0.0):
		b.fx.burst(p.position, Color(0.75, 0.45, 1.0), 10, 24.0)
		p.position.x = G.FIELD_W - 8.0 if want < 0.0 else 8.0
		p.invuln = maxf(p.invuln, 0.35)
		b.fx.burst(p.position, Color(0.75, 0.45, 1.0), 10, 24.0)
		Au.sfx("graze", -2.0, 0.0, 0.7)

func tick(dt: float) -> void:
	_t += dt
	_cd -= dt
	G.card_t = maxf(0.0, G.card_t - dt)
	if hat_t > 0.0:
		hat_t -= dt
	if not its.is_empty() or psy_t > 0.0:
		_tick_its(dt)
	queue_redraw()
	if G.bot and open() and b.state == "play" and not ACard.held().is_empty():
		_bot(dt)

func _tick_its(dt: float) -> void:
	var pp: Vector2 = b.player.position
	if psy_t > 0.0:
		psy_t -= dt
		for bl in b.bullets.list:
			if not bl.dead and bl.pos.distance_squared_to(pp) < 1600.0:
				var p: Vector2 = bl.pos
				_van(bl)
				var tg = b.shots.nearest(p, b.enemies.list)
				var dir: Vector2 = Vector2.UP if tg == null else (tg.pos - p).normalized()
				b.shots.spawn("orb", p, dir * 260.0, 9.0 * power(), {"homing": 4.0, "life": 2.5, "src": "acard"})
	for x in its:
		x.t += dt
		match x.k:
			"stone":
				for bl in b.bullets.list:
					if not bl.dead and absf(bl.pos.x - x.p.x) < 31.0 and absf(bl.pos.y - x.p.y) < 15.0:
						_van(bl)
						b.fx.spark(bl.pos, Color(1, 0.8, 0.6))
			"moon":
				var touch := false
				for e in _alive():
					if e.pos.distance_to(x.p) < 25.0 + e.radius:
						touch = true
						_hurt(e, 145.0 * dt)
				x.p.y -= (12.0 if touch else 85.0) * dt
				_eat(x.p, 30.0)
			"fang":
				if not x.bit and x.t >= 0.3:
					x.bit = true
					for e in _alive():
						if e.pos.distance_to(x.p) < 50.0 + e.radius:
							_hurt(e, 620.0)
							b.fx.burst(e.pos, Color(1, 0.2, 0.3), 24, 50.0)
					_eat(x.p, 56.0)
					b.shake = 0.2
					Au.sfx("bosskill", -6.0, 0.0, 1.3)
			"lily":
				x.p.x += 44.0 * dt
				x.p.y += sin(x.t * 3.0) * 18.0 * dt
				x.s -= dt
				if x.s <= 0.0:
					x.s = 0.16
					for i in 3:
						b.shots.spawn("petalshot", x.p, Vector2.from_angle(-PI / 2.0 + (i - 1) * 0.7 + sin(x.t * 4.0)) * 170.0, 5.0 * power(), {"homing": 5.0, "life": 2.5, "src": "acard", "rot": true})
				x.d -= dt
				if x.d <= 0.0:
					x.d = 0.55
					var n := int(x.t / 0.55)
					if x.heart and n == 4:
						b.items.drop_heart(x.p)
					elif n % 3 == 2:
						b.items.drop_power(x.p, 1)
					else:
						b.items.drop_coins(x.p, 1)
			"sun":
				var r := _sun_r(x)
				for e in _alive():
					_hurt(e, (260.0 if e.pos.distance_to(x.p) < r + e.radius else 135.0) * dt)
				_eat(x.p, r + 6.0)
				b.shake = maxf(b.shake, 0.05)
	its = its.filter(func(x): return x.t < {"stone": 9.0, "drum": 0.5, "mallet": 0.6, "halo": 0.9, "moon": 9.0, "fang": 0.6, "lily": 6.0, "sun": 5.0}[x.k] and x.p.y > -30.0)

func _sun_r(x: Dictionary) -> float:
	return lerpf(10.0, 50.0, minf(1.0, x.t / 3.5)) * minf(1.0, (5.0 - x.t) * 3.0)

## 机器人：弹多了、心少了，或者打 Boss 时随手用掉
func _bot(dt: float) -> void:
	_acc += dt
	if _acc < 1.5:
		return
	_acc = 0.0
	var n: int = b.bullets.list.size()
	for i in ACard.held().size():
		var id: String = ACard.held()[i]
		if why_not(id) != "":
			continue
		var go := false
		match id:
			"ac_tail": go = G.run.hearts <= G.run.max_hearts - 2
			"ac_drum", "ac_halo", "ac_psy", "ac_stone", "ac_mallet", "ac_hat": go = n > 70
			"ac_fang": go = _alive().any(func(e): return e.pos.distance_to(b.player.position + Vector2(0, -46)) < 50.0 + e.radius)
			_: go = b.boss != null
		if go:
			use(i)
			return

func _draw() -> void:
	var pp: Vector2 = b.player.position
	if gap:   # 两边的缝隙
		for sx in [0.0, G.FIELD_W]:
			for i in 9:
				var yy := fposmod(i * 44.0 + _t * 14.0, b.field_h + 40.0) - 20.0
				var hh := 13.0 + sin(_t * 2.0 + i) * 3.0
				draw_colored_polygon(PackedVector2Array([Vector2(sx, yy - hh), Vector2(sx + (5.0 if sx == 0.0 else -5.0), yy), Vector2(sx, yy + hh)]), Color(0.5, 0.2, 0.75, 0.55))
				draw_circle(Vector2(sx + (1.5 if sx == 0.0 else -1.5), yy), 1.5, Color(1, 0.35, 0.45, 0.8))
	if psy_t > 0.0:
		var a := minf(1.0, psy_t * 2.0)
		draw_circle(pp, 40.0, Color(0.6, 0.4, 1.0, 0.13 * a))
		for i in 6:
			var h0 := _t * 1.6 + TAU * i / 6.0
			draw_line(pp + Vector2.from_angle(h0) * 40.0, pp + Vector2.from_angle(h0 + TAU / 6.0) * 40.0, Color(0.85, 0.6, 1.0, 0.8 * a), 1.5)
	if hat_t > 0.0:   # 小石子帽子：一圈一圈往外淡掉
		for i in 3:
			var k := fposmod(_t * 0.7 + i / 3.0, 1.0)
			draw_arc(pp, 8.0 + k * 22.0, 0, TAU, 28, Color(0.6, 1.0, 0.75, 0.5 * (1.0 - k)), 1.0)
		draw_arc(pp, 14.0, -PI / 2.0, -PI / 2.0 + TAU * hat_t / 6.0, 28, Color(0.7, 1.0, 0.8, 0.9), 1.5)
	if guard_n > 0:
		for i in guard_n:
			var g := pp + Vector2.from_angle(_t * 2.4 + TAU * i / guard_n) * 15.0
			draw_circle(g, 2.6, Color(0.95, 1.0, 0.95, 0.9))
			draw_circle(g + Vector2(1.6, 0), 2.0, Color(0.95, 0.4, 0.45, 0.9))
	if ghost:
		for i in ghost_n:
			var q := pp + Vector2.from_angle(-_t * 2.0 + TAU * i / 5.0) * 18.0
			draw_circle(q, 1.8, Color(1, 0.65, 0.85, 0.85))
	for x in its:
		var p: Vector2 = x.p
		match x.k:
			"stone":
				var up := (1.0 - minf(1.0, x.t * 5.0)) * -14.0
				var al := minf(1.0, (9.0 - x.t) * 2.0)
				var o := p + Vector2(0, up)
				draw_colored_polygon(PackedVector2Array([o + Vector2(-24, -9), o + Vector2(24, -9), o + Vector2(17, 7), o + Vector2(0, 13), o + Vector2(-17, 7)]), Color(0.42, 0.38, 0.42, al))
				draw_colored_polygon(PackedVector2Array([o + Vector2(-24, -9), o + Vector2(24, -9), o + Vector2(19, -4), o + Vector2(-19, -4)]), Color(0.62, 0.58, 0.6, al))
				draw_line(o + Vector2(-22, -1), o + Vector2(22, -1), Color(0.95, 0.9, 0.75, al), 2.0)   # 注连绳
				for i in 3:
					var zz := o + Vector2((i - 1) * 12.0, 0)
					draw_polyline(PackedVector2Array([zz, zz + Vector2(3, 3), zz + Vector2(0, 5), zz + Vector2(3, 8)]), Color(1, 1, 1, al), 1.5)
			"drum":
				for i in 3:
					var rr: float = x.t / 0.5 * (88.0 - i * 16.0)
					draw_arc(p, maxf(1.0, rr), 0, TAU, 40, Color(1, 0.8, 0.4, (1.0 - x.t / 0.5) * (0.9 - i * 0.25)), 3.0 - i)
			"mallet":
				var ka: float = 1.0 - x.t / 0.6
				draw_colored_polygon(PackedVector2Array([p + Vector2(-34, 0), p + Vector2(34, 0), p + Vector2(34 + p.y * 0.35, -p.y), p + Vector2(-34 - p.y * 0.35, -p.y)]), Color(1, 0.85, 0.4, 0.28 * ka))
				var tx := G.tex("ac_mallet")
				draw_set_transform(p + Vector2(10, -22), -0.9 + minf(1.0, x.t * 6.0) * 1.5, Vector2.ONE * 1.6)
				draw_texture(tx, -tx.get_size() / 2.0, Color(1, 1, 1, minf(1.0, ka * 3.0)))
				draw_set_transform(Vector2.ZERO)
			"halo":
				var ha: float = 1.0 - x.t / 0.9
				for i in 16:
					var an: float = TAU * i / 16.0 + x.t * 0.5
					var d1 := Vector2.from_angle(an - 0.07) * 420.0
					var d2 := Vector2.from_angle(an + 0.07) * 420.0
					draw_colored_polygon(PackedVector2Array([p, p + d1, p + d2]), Color(1, 0.92, 0.6, 0.35 * ha))
				draw_arc(p, 16.0 + x.t * 20.0, 0, TAU, 32, Color(1, 0.95, 0.75, ha), 2.0)
			"moon":
				for i in 4:
					draw_circle(p, 38.0 - i * 3.0, Color(0.7, 0.3, 0.9, 0.07))
				draw_circle(p, 26.0, Color(0.98, 0.9, 0.55, 0.95))
				for c in [[-8, -6, 5.0], [9, 4, 6.5], [-4, 11, 3.5], [6, -13, 3.0]]:
					var cp := Vector2(c[0], c[1]).rotated(x.t * 0.8)
					draw_circle(p + cp, c[2], Color(0.86, 0.72, 0.4, 0.9))
				draw_arc(p, 26.0, 0, TAU, 40, Color(1, 0.6, 0.95, 0.8), 1.5)
			"fang":
				var op := (1.0 - clampf((x.t - 0.12) / 0.18, 0.0, 1.0)) * 30.0
				var fa := minf(1.0, (0.6 - x.t) * 5.0)
				for sg in [-1.0, 1.0]:
					for i in 5:
						var bx := (i - 2) * 17.0
						var big := 26.0 if i in [1, 3] else 15.0
						var by: float = p.y + sg * (op + 20.0)
						draw_colored_polygon(PackedVector2Array([Vector2(p.x + bx - 7, by), Vector2(p.x + bx + 7, by), Vector2(p.x + bx, by - sg * big)]), Color(1, 0.95, 0.95, fa))
					draw_line(Vector2(p.x - 46, p.y + sg * (op + 21.0)), Vector2(p.x + 46, p.y + sg * (op + 21.0)), Color(0.85, 0.1, 0.25, fa), 4.0)
			"lily":
				var lt := G.tex("c_lily")
				for i in 3:
					draw_circle(p + Vector2.from_angle(x.t * 3.0 + i * 2.1) * 13.0, 2.0, Color(1, 0.75, 0.85, 0.8))
				draw_texture(lt, p - lt.get_size() / 2.0)
			"sun":
				var r := _sun_r(x)
				for i in 5:
					draw_circle(p, r + 16.0 - i * 3.0, Color(1, 0.45, 0.1, 0.09))
				draw_circle(p, r, Color(1, 0.55, 0.15, 0.9))
				draw_circle(p, r * 0.78, Color(1, 0.78, 0.3, 0.95))
				draw_circle(p, r * 0.5, Color(1, 0.96, 0.75))
				for i in 10:
					var fa2: float = TAU * i / 10.0 + x.t * 1.4
					draw_line(p + Vector2.from_angle(fa2) * r, p + Vector2.from_angle(fa2 + 0.25) * (r + 9.0 + 4.0 * sin(x.t * 9.0 + i)), Color(1, 0.7, 0.25, 0.8), 2.0)
