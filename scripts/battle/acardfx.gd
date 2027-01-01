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
var geta_t := 0.0
var centi := false
var usagi := false
var coin_n := 0      # 有钱能使鬼推磨：0 没用，之后是下一次要付的钱
var back := {}       # 「再版印刷」：这一场已经回来过的卡
var used := 0        # 这一场用了几张
var _cd := 0.0
var _t := 0.0
var _acc := 0.0

func setup(battle) -> void:
	b = battle
	G.rice = false
	G.centi = 0.0
	G.card_t = 0.0

## 伤害跟着章节走：卡片不会升级，靠这个才不会越往后越没用
func power() -> float:
	return G.dmg_now() * (1.0 + 0.4 * G.depth())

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
	if id == "ac_centi" and centi or id == "ac_usagi" and usagi or id == "ac_coin" and coin_n > 0:
		return "已经在生效了"
	if id == "ac_coin" and G.run.money < 30:
		return "钱不够 30"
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
			for bl: BulletLayer.Bullet in b.bullets.list:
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
			for bl: BulletLayer.Bullet in b.bullets.list:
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
		"ac_ice":
			var near: Array = b.bullets.list.filter(func(x): return not x.dead and x.pos.y < pp.y + 20.0)
			near.sort_custom(func(x, y): return x.pos.distance_squared_to(pp) < y.pos.distance_squared_to(pp))
			var ps := []
			for bl in near.slice(0, 36):
				ps.append(bl.pos)
				bl.dead = true
			for i in maxi(0, 8 - ps.size()):   # 没什么弹的时候，自己也结几根
				ps.append(pp + Vector2.from_angle(-PI * (i + 0.5) / 8.0) * 34.0)
			its.append({"k": "ice", "p": pp, "t": 0.0, "ps": ps, "done": false})
			b.player.invuln = maxf(b.player.invuln, 0.5)
			Au.sfx("ice", 2.0, 0.0, 0.8)
		"ac_frog":
			for i in 6:
				its.append({"k": "frog", "p": pp, "from": pp, "to": pp + Vector2((i - 2.5) * 30.0, -90.0), "n": 0, "s": 0.0, "t": -i * 0.13})
			Au.sfx("estar", 0.0, 0.0, 0.7)
		"ac_geta":
			geta_t = 10.0
			Au.sfx("graze", 3.0, 0.0, 1.5)
		"ac_turtle":
			for e in _alive():
				e.stun_t = maxf(e.stun_t, 1.3 if e.is_boss else 4.0)
				b.items.drop_coins(e.pos, 5 if e.is_boss else 1)
			its.append({"k": "turtle", "p": pp, "t": 0.0})
			b.shake = 0.2
			Au.sfx("ebig", 3.0, 0.0, 0.6)
		"ac_blank":
			for i in 2:
				var got := ACard.roll(["ac_blank"])
				ACard.gain(got)
				b.fx.text(pp + Vector2(0, -44 - i * 12), ACard.LIST[got].name, Color(0.8, 0.95, 1.0))
			Au.sfx("power")
		"ac_doll":
			for i in 3:
				its.append({"k": "doll", "p": pp + Vector2((i - 1) * 14.0, -8.0), "t": 0.0, "i": i, "s": 0.4 + i * 0.12, "st": 0.0, "to": pp})
			Au.sfx("shield", 0.0, 0.0, 1.5)
		"ac_ufo":
			its.append({"k": "ufo", "p": pp, "t": 0.0, "n": 0})
			Au.sfx("stop", -2.0, 0.0, 1.6)
		"ac_centi":
			centi = true
			Au.sfx("drum", 2.0)
		"ac_usagi":
			usagi = true
			Au.sfx("bell")
		"ac_coin":
			coin_n = 30
			Au.sfx("coin", 2.0)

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
	for bl: BulletLayer.Bullet in b.bullets.list:
		if not bl.dead and bl.pos.distance_squared_to(p) < r * r:
			_van(bl)
			n += 1
	return n

## 真的被打中了：蜈蚣饿回去
func on_hit() -> void:
	if G.centi > 0.1:
		b.fx.text(b.player.position + Vector2(0, -28), "蜈蚣松口了", Color(0.85, 0.7, 1.0))
	G.centi = 0.0

func _saved(col: Color, s: String) -> bool:
	b.player.invuln = 1.6
	b.bullets.clear_near(b.player.position, 60.0, b.fx)
	b.fx.burst(b.player.position, col, 20, 50.0)
	b.fx.text(b.player.position + Vector2(0, -16), s, col)
	Au.sfx("shield_break")
	return true

## 死秽回避之药、兔脚、付钱：这次被弹不算。先碰运气，再吃药，最后才花钱
func guard() -> bool:
	if usagi and randf() < 0.4:
		return _saved(Color(1.0, 0.85, 0.9), "运气真好！")
	if guard_n <= 0:
		if coin_n > 0 and G.run.money >= coin_n:
			G.run.money -= coin_n
			coin_n += 15
			return _saved(Color(1, 0.88, 0.4), "付了 %d 钱" % (coin_n - 15))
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
	b.player.geta = geta_t > 0.0
	if geta_t > 0.0:
		geta_t -= dt
		var pp: Vector2 = b.player.position
		for bl: BulletLayer.Bullet in b.bullets.list:
			var d: Vector2 = bl.pos - pp
			if d.length_squared() < 1024.0:
				bl.pos += (d.normalized() if d != Vector2.ZERO else Vector2.UP) * 46.0 * dt
	if centi and b.state == "play" and not _alive().is_empty():
		G.centi = minf(0.6, G.centi + 0.015 * dt)
	if not its.is_empty() or psy_t > 0.0:
		_tick_its(dt)
	queue_redraw()
	if G.bot and open() and b.state == "play" and not ACard.held().is_empty():
		_bot(dt)

func _tick_its(dt: float) -> void:
	var pp: Vector2 = b.player.position
	if psy_t > 0.0:
		psy_t -= dt
		for bl: BulletLayer.Bullet in b.bullets.list:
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
				for bl: BulletLayer.Bullet in b.bullets.list:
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
			"ice":
				if x.t >= 1.1 and not x.done:
					x.done = true
					for q in x.ps:
						var tg = b.shots.nearest(q, b.enemies.list)
						b.shots.spawn("ice", q, (Vector2.UP if tg == null else (tg.pos - q).normalized()) * 230.0, 8.0 * power(), {"homing": 4.0, "life": 2.5, "rot": true, "src": "acard"})
						b.fx.spark(q, Color(0.7, 0.95, 1.0))
					Au.sfx("shield_break", 0.0, 0.0, 1.5)
			"frog":
				if x.t < 0.0 or x.n >= 3:
					continue
				if x.s == 0.0:   # 起跳前挑一个落点
					var tg = b.shots.nearest(x.p, b.enemies.list)
					if tg != null:
						var d: Vector2 = tg.pos - x.p
						x.to = x.p + d.limit_length(120.0) + Vector2(randf_range(-10, 10), 0)
					x.from = x.p
				x.s += dt / 0.42
				x.p = x.from.lerp(x.to, minf(1.0, x.s))
				if x.s >= 1.0:
					x.s = 0.0
					x.n += 1
					var on := _alive().any(func(e): return e.pos.distance_to(x.p) < 26.0 + e.radius)
					if on or x.n >= 3:
						x.n = 3
						for e in _alive():
							if e.pos.distance_to(x.p) < 30.0 + e.radius:
								_hurt(e, 62.0)
						_eat(x.p, 34.0)
						b.fx.burst(x.p, Color(1, 0.35, 0.25), 18, 40.0)
						Au.sfx("bosskill", -14.0, 0.0, 1.8)
					else:
						x.to += Vector2(0, -60.0)
			"doll":
				var tg = b.shots.nearest(x.p, b.enemies.list)
				var a0: float = x.t * 1.3 + TAU * x.i / 3.0
				var goal: Vector2 = pp + Vector2.from_angle(a0) * 18.0 if tg == null else tg.pos + Vector2.from_angle(a0) * (tg.radius + 13.0)
				x.p = x.p.move_toward(goal, 210.0 * dt)
				x.to = goal if tg == null else tg.pos
				x.st = maxf(0.0, x.st - dt * 5.0)
				x.s -= dt
				if tg != null and x.s <= 0.0 and x.p.distance_to(goal) < 6.0:
					x.s = 0.36
					x.st = 1.0
					_hurt(tg, 7.0)
					b.fx.spark(tg.pos + Vector2(randf_range(-5, 5), randf_range(-5, 5)), Color(1, 0.95, 0.8))
			"ufo":
				x.p = pp
				for i in 3:
					x.n += _eat(ufo_at(x, i), 11.0)
				if x.t >= 13.9 and x.t - dt < 13.9:
					for i in clampi(x.n / 8, 1, 15):
						b.items.drop_coins(ufo_at(x, i % 3) + Vector2(randf_range(-8, 8), 0), 1)
	its = its.filter(func(x): return x.t < {"ice": 1.5, "frog": 2.6, "turtle": 0.9, "doll": 14.0, "ufo": 14.0, "stone": 9.0, "drum": 0.5, "mallet": 0.6, "halo": 0.9, "moon": 9.0, "fang": 0.6, "lily": 6.0, "sun": 5.0}[x.k] and x.p.y > -30.0)

func ufo_at(x: Dictionary, i: int) -> Vector2:
	return x.p + Vector2.from_angle(x.t * 3.4 + TAU * i / 3.0) * Vector2(31.0, 27.0) * minf(1.0, x.t * 3.0)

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
			"ac_drum", "ac_halo", "ac_psy", "ac_stone", "ac_mallet", "ac_hat", "ac_ice", "ac_geta", "ac_ufo", "ac_turtle": go = n > 70
			"ac_blank": go = true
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
	if geta_t > 0.0:   # 疾风木屐：绕着身子的几道风
		var wa := minf(1.0, geta_t)
		for i in 4:
			var h1 := _t * 7.0 + TAU * i / 4.0
			draw_arc(pp, 20.0 + (i % 2) * 9.0, h1, h1 + 0.9, 10, Color(0.75, 1.0, 0.85, 0.65 * wa), 1.5)
		draw_arc(pp, 14.0, -PI / 2.0, -PI / 2.0 + TAU * geta_t / 10.0, 28, Color(0.75, 1.0, 0.85, 0.9), 1.0)
	if centi and G.centi > 0.0:   # 蜈蚣：一节一节长出来，绕在脚边
		var seg := 2 + int(G.centi / 0.6 * 10.0)
		for i in seg:
			var cq := pp + Vector2.from_angle(_t * 1.8 - i * 0.36) * Vector2(22.0, 13.0) + Vector2(0, 6)
			draw_circle(cq, 3.0 if i == 0 else 2.3, Color(0.95, 0.4, 0.3, 0.8) if i == 0 else Color(0.5, 0.3, 0.7, 0.75))
	if usagi:
		var up := pp + Vector2(-13, -13 + sin(_t * 3.0) * 1.5)
		for sx in [-1.8, 1.8]:
			draw_line(up + Vector2(sx, 0), up + Vector2(sx * 1.3, -5), Color(1, 0.95, 0.97, 0.85), 2.0)
		draw_circle(up + Vector2(0, 1), 2.8, Color(1, 0.95, 0.97, 0.85))
	if coin_n > 0:
		var ok2: bool = G.run.money >= coin_n
		for i in 3:
			draw_circle(pp + Vector2.from_angle(_t * 1.5 + TAU * i / 3.0) * 17.0, 2.0, Color(1, 0.85, 0.35, 0.9 if ok2 else 0.25))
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
			"ice":
				if not x.done:
					var it := G.tex("ice")
					for q in x.ps:
						draw_circle(q, 6.0, Color(0.6, 0.9, 1.0, 0.25))
						var jit := Vector2(randf_range(-1, 1), 0) if x.t > 0.8 else Vector2.ZERO
						draw_texture(it, q + jit - it.get_size() / 2.0, Color(1, 1, 1, minf(1.0, x.t * 6.0)))
			"frog":
				if x.t >= 0.0 and x.n < 3:
					var ft := G.tex("ac_frog")
					var hop := Vector2(0, -sin(PI * minf(1.0, x.s)) * 26.0)
					draw_circle(p + Vector2(0, 6), 5.0, Color(0, 0, 0, 0.25))
					draw_texture_rect(ft, Rect2(p + hop - Vector2(11, 11), Vector2(22, 22)), false)
			"turtle":
				var ta: float = 1.0 - x.t / 0.9
				draw_rect(Rect2(0, 0, G.FIELD_W, b.field_h), Color(0.5, 0.05, 0.1, 0.25 * ta))
				for sx in [-1.0, 1.0]:   # 一双瞪大的眼睛
					var ec := Vector2(G.FIELD_W / 2.0 + sx * 30.0, b.field_h * 0.42)
					var op2 := minf(1.0, x.t * 8.0) * 13.0
					draw_colored_polygon(PackedVector2Array([ec + Vector2(-24, sx * 5.0), ec + Vector2(0, -op2 + 3), ec + Vector2(24, -sx * 5.0), ec + Vector2(0, op2)]), Color(1, 0.9, 0.5, ta))
					draw_circle(ec, 7.0, Color(0.85, 0.1, 0.15, ta))
					draw_rect(Rect2(ec + Vector2(-1.2, -7), Vector2(2.4, 14)), Color(0.1, 0, 0, ta))
			"doll":
				var dt2 := G.tex("doll")
				var da := minf(1.0, (14.0 - x.t) * 2.0)
				var dir: Vector2 = (x.to - p).normalized()
				draw_line(p + dir * 5.0, p + dir * (11.0 + 7.0 * x.st), Color(0.95, 0.97, 1.0, da), 1.5)
				draw_texture(dt2, p - dt2.get_size() / 2.0, Color(1, 1, 1, da))
			"ufo":
				for i in 3:
					var ut := G.tex(["mob_ufo", "mob_ufo_b", "mob_ufo_g"][i])
					var up2 := ufo_at(x, i)
					draw_circle(up2, 11.0, Color(1, 1, 1, 0.12))
					draw_texture_rect(ut, Rect2(up2 - Vector2(12, 10), Vector2(24, 20)), false, Color(1, 1, 1, minf(1.0, (14.0 - x.t) * 3.0)))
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
