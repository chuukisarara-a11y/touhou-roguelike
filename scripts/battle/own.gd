class_name OwnFx
extends Node2D
## 各角色的第二张专属攻符和后来加的专属秘符（v0.84）。攻符从 weapons.gd 调进来，这里管飞出去以后的事。
## 警醒阵（灵梦）、魔法瓶（魔理沙）、焰环（妹红）、天体望远镜（莲子）、炯眼剑（妖梦）；绯红射击（蕾米莉亚）是普通子弹，在 weapons.gd。

const RED := Color(1.0, 0.45, 0.4)
const POT := [Color(1.0, 0.5, 0.35), Color(0.5, 0.8, 1.0), Color(1.0, 0.92, 0.45)]
const RING_R := 250.0

var b
var walls := []      # 警醒阵：{pos, hw, n, dmg, hit, hold, br, t}
var bottles := []    # 魔法瓶：{from, to, t, d, k, r, dmg}
var booms := []      # 药水炸开：[pos, r, t, 颜色]
var rings := []      # 焰环：{o, r, hit, dmg, eat, br}
var lens := []       # 望远镜：{pos, on, e}
var lens_ang := 0.0
var falls := []      # 落下来的星：[x, y, t]
var eat_cd := 0.0
var parry_t := 0.0   # 炯眼剑：挡下的那一瞬间
var parry_p := Vector2.ZERO
# 秘符
var rise_from := 0.0
var rise_cd := 0.0
var kick := []       # 天霸风神脚：[pos, t]
var broom_cd := 0.0
var last_x := 0.0
var dir_x := 0.0
var mist_t := 0.0    # 红雾还有多久
var smoke := []      # 火柱：[x, t]
var class_t := 0.0   # 趁教授没来
var swift_t := 0.0   # 余势
var cut_n := 0

func setup(battle) -> void:
	b = battle
	class_t = 8.0
	rise_from = b.player.position.y
	last_x = b.player.position.x
	G.own_k = 0.0

func _m(fam: String) -> float:
	return G.dmg_now() * G.reso_mult(fam) * (0.5 if G.has("sniper") else 1.0)

func alive() -> Array:
	return b.enemies.list.filter(func(e): return not e.dead and e.pos.y > -4.0)

func _eat(bl) -> void:
	bl.dead = true
	b.bullets._van(bl)

# ---------------------------------------------------------------- 攻符
## 警醒阵：一道结界往前推，挡下敌弹再用符札还回去
func ward(pos: Vector2, dmg: float, lv: int, br: int) -> void:
	walls.append({"pos": pos + Vector2(0, -14), "hw": 21.0 if lv < 2 else 26.0, "n": 5 if lv < 2 else 8, "dmg": dmg, "hit": 0.0, "hold": 2.5 if br == 0 else 0.0, "go": 100.0, "br": br, "t": 0.0})
	Au.sfx("shield", -14.0, 0.05, 1.4)

## 魔法瓶：扔到最近的敌人身上炸开。红的烧、蓝的减速并清弹、黄的给符卡充能
func bottle(from: Vector2, to: Vector2, dmg: float, k: int, r: float) -> void:
	bottles.append({"from": from, "to": to, "t": 0.0, "d": 0.45, "k": k, "r": r, "dmg": dmg})

func ring(o: Vector2, dmg: float, eat: int, br: int) -> void:
	var lack: int = maxi(0, G.run.max_hearts - G.run.hearts)
	rings.append({"o": o, "r": 8.0, "hit": {}, "dmg": dmg * (1.0 + 0.12 * mini(5, lack)), "eat": eat, "br": br})

## 炯眼剑：有敌弹贴到身边就挡下来反击。返回冷却；没有弹时每 2.4 秒照常挥一刀
func parry(w: Dictionary, pos: Vector2, dmg: float, lv: int, br: int) -> float:
	var near: bool = b.bullets.list.any(func(bl): return not bl.dead and bl.delay <= 0.0 and bl.pos.distance_squared_to(pos) < 484.0)
	if near:
		w["wait"] = 0.0
		parry_t = 0.3
		parry_p = pos
		b.fams.slash.swing(pos, -PI / 2.0, 34.0 * (1.35 if br == 1 else 1.0), PI, dmg * 0.8, 7 if lv < 2 else 10, "own_parry")
		var e = b.shots.nearest(pos, b.enemies.list)
		if e != null and e.pos.y > 0.0:
			b.fams.slash.iai(pos, (e.pos - pos).angle(), 12.0, dmg * (1.6 if br == 0 else 1.0), "own_parry")
		Au.sfx("shield_break", -12.0, 0.05, 1.7)
		return 1.5 if br != 1 else 1.0
	w["wait"] = w.get("wait", 0.0) + 0.1
	if w.wait >= 1.5 and not alive().is_empty():
		w["wait"] = 0.0
		var e2 = b.shots.nearest(pos, b.enemies.list)
		b.fams.slash.iai(pos, (e2.pos - pos).angle(), 9.0, dmg * 0.75, "own_parry")
		return 0.6
	return 0.1

func _boom(x: Dictionary) -> void:
	booms.append([x.to, x.r, 0.0, POT[x.k]])
	b.dmg_src = "own_potion"
	for e in alive():
		if e.pos.distance_to(x.to) < x.r + e.radius:
			e.hurt(x.dmg, b)
			if x.k == 0:
				e.burn_t = 3.0
				e.burn_dps = maxf(e.burn_dps, x.dmg * 0.22)
			elif x.k == 1:
				e.slow_t = maxf(e.slow_t, 2.0)
	if x.k == 1:
		b.bullets.clear_near(x.to, x.r, b.fx)
	elif x.k == 2:
		b.add_bomb(0.02)
	b.fx.burst(x.to, POT[x.k], 10, x.r)
	Au.sfx("smoke", -9.0, 0.08, 1.5)

# ---------------------------------------------------------------- 每帧
func tick(dt: float) -> void:
	var play: bool = b.state == "play"
	parry_t -= dt
	for w in walls:
		_tick_wall(w, dt, play)
	walls = walls.filter(func(w): return w.n > 0 and w.pos.y > -12.0 and w.t < 7.0)
	for x in bottles:
		x.t += dt
		if x.t >= x.d and play:
			_boom(x)
	bottles = bottles.filter(func(x): return x.t < x.d)
	for x in booms:
		x[2] += dt
	booms = booms.filter(func(x): return x[2] < 0.3)
	for r in rings:
		_tick_ring(r, dt, play)
	rings = rings.filter(func(r): return r.r < RING_R)
	for x in falls:
		x[2] -= dt
	falls = falls.filter(func(x): return x[2] > 0.0)
	_tick_lens(dt, play)
	_tick_skills(dt, play)
	queue_redraw()

func _tick_wall(w: Dictionary, dt: float, play: bool) -> void:
	w.t += dt
	if w.hold > 0.0 and w.go <= 0.0:   # 常置阵：停在前面
		w.hold -= dt
		if w.hold <= 0.0:
			w.n = 0
	else:
		w.pos.y -= 68.0 * dt
		w.go -= 68.0 * dt
	if not play:
		return
	w.hit -= dt
	if w.hit <= 0.0:
		w.hit = 0.2
		b.dmg_src = "own_ward"
		for e in alive():
			if absf(e.pos.x - w.pos.x) < w.hw + e.radius and absf(e.pos.y - w.pos.y) < 9.0 + e.radius:
				e.hurt(w.dmg, b)
	for bl: BulletLayer.Bullet in b.bullets.list:
		if w.n > 0 and not bl.dead and bl.delay <= 0.0 and absf(bl.pos.x - w.pos.x) < w.hw + 2.0 and absf(bl.pos.y - w.pos.y) < 6.0:
			_eat(bl)
			w.n -= 1
			for i in (2 if w.br == 1 else 1):
				b.shots.spawn("amulet", bl.pos, Vector2(randf_range(-60, 60), -190.0), w.dmg * (0.72 if w.br == 1 else 1.0), {"homing": 8.0, "rot": true, "src": "own_ward"})
	if w.n <= 0:
		b.fx.burst(w.pos, RED, 12, 26.0)

func _tick_ring(r: Dictionary, dt: float, play: bool) -> void:
	r.r += 190.0 * dt
	if not play:
		return
	b.dmg_src = "own_ring"
	for e in alive():
		if not r.hit.has(e.id) and absf(e.pos.distance_to(r.o) - r.r) < 8.0 + e.radius:
			r.hit[e.id] = true
			e.hurt(r.dmg * lerpf(1.35, 0.65, r.r / RING_R), b)
			e.burn_t = 3.0
			e.burn_dps = maxf(e.burn_dps, r.dmg * 0.16)
	if r.eat > 0:
		for bl: BulletLayer.Bullet in b.bullets.list:
			if r.eat > 0 and not bl.dead and bl.delay <= 0.0 and absf(bl.pos.distance_to(r.o) - r.r) < 5.0:
				_eat(bl)
				b.fx.spark(bl.pos, Color(1, 0.6, 0.3))
				r.eat -= 1

func _tick_lens(dt: float, play: bool) -> void:
	var w = G.weapon("own_scope")
	if w == null:
		lens.clear()
		return
	var br: int = w.get("br", -1) if w.lv >= 3 else -1
	var n := 2 if br == 0 else 1
	while lens.size() < n:
		lens.append({"pos": b.player.position, "on": 0.0, "e": null})
	if not play:
		return
	var es := alive()
	es.sort_custom(func(x, y): return x.hp > y.hp)   # 盯住体力最高的
	var need: float = (1.25 if w.lv < 2 else 1.05) / b.fams.rate("own_scope")
	for i in lens.size():
		var l: Dictionary = lens[i]
		var home: Vector2 = b.player.position + Vector2((i * 2 - 1) * 16.0 if n > 1 else 14.0, -18.0)
		if l.e == null or l.e.dead or l.e.gone or not es.has(l.e):
			l.e = null if es.is_empty() else es[i % es.size()]
			l.on = 0.0
		var to: Vector2 = home if l.e == null else l.e.pos
		l.pos = l.pos.move_toward(to, 260.0 * dt)
		if l.e != null and l.pos.distance_to(l.e.pos) < 14.0:
			l.on += dt
			if l.on >= need:
				l.on = 0.0
				_star(l.pos, 46.0 * (1.45 if w.lv >= 2 else 1.0) * (0.65 if br == 0 else (1.1 if br == 1 else 1.0)) * _m("star") * _pw(w))
		if br == 1:
			eat_cd -= dt
			if eat_cd <= 0.0:
				for bl: BulletLayer.Bullet in b.bullets.list:
					if not bl.dead and bl.delay <= 0.0 and bl.pos.distance_to(l.pos) < 24.0:
						_eat(bl)
						eat_cd = 0.22
						break

func _pw(w: Dictionary) -> float:
	var ms: Array = w.get("mods", [])
	return (1.6 if w.get("awake", false) else 1.0) * (0.85 if ms.has("rapid") else 1.0) * (1.45 if ms.has("heavy") else 1.0)

func _star(p: Vector2, dmg: float) -> void:
	falls.append([p.x, p.y, 0.3])
	b.dmg_src = "own_scope"
	for e in alive():
		if e.pos.distance_to(p) < 20.0 + e.radius:
			e.hurt(dmg, b)
	b.fx.burst(p, Color(1, 1, 0.7), 12, 26.0)
	Au.sfx("estar", -8.0, 0.05, 1.4)

# ---------------------------------------------------------------- 秘符
func _tick_skills(dt: float, play: bool) -> void:
	class_t = maxf(0.0, class_t - dt)
	swift_t = maxf(0.0, swift_t - dt)
	G.own_k = 0.35 if G.has("h_class") and class_t > 0.0 else 0.0
	var me: Vector2 = b.player.position
	# 天霸风神脚：猛地往上冲一段，前面的敌弹被踢散
	rise_cd -= dt
	rise_from = maxf(me.y, move_toward(rise_from, me.y, 60.0 * dt))   # 起跳点慢慢跟上来：以前每 0.3 秒重新算一次，冲到一半正好碰上就不灵
	if G.has("b_rise") and play and rise_cd <= 0.0 and rise_from - me.y > 30.0:
		rise_cd = 3.0
		kick.append([me, 0.35])
		b.dmg_src = "b_rise"
		for bl: BulletLayer.Bullet in b.bullets.list:
			if not bl.dead and absf(bl.pos.x - me.x) < 22.0 and bl.pos.y < me.y + 6.0 and bl.pos.y > me.y - 96.0:
				_eat(bl)
				b.fx.spark(bl.pos, RED)
		for e in alive():
			if absf(e.pos.x - me.x) < 26.0 + e.radius and e.pos.y < me.y and e.pos.y > me.y - 120.0:
				e.hurt(70.0 * _m(""), b)
		Au.sfx("drum", -8.0, 0.0, 1.3)
	for x in kick:
		x[1] -= dt
	kick = kick.filter(func(x): return x[1] > 0.0)
	# 扫帚回旋：快速左右折返时甩出星星
	broom_cd -= dt
	var dx := me.x - last_x
	last_x = me.x
	if absf(dx) > 0.4:
		if G.has("m_broom") and play and dir_x != 0.0 and signf(dx) != dir_x and b.player.speed_s > 70.0 and broom_cd <= 0.0:
			broom_cd = 0.3
			for i in 3:
				b.shots.spawn("star", me + Vector2(0, -6), Vector2.from_angle(-PI / 2.0 + (i - 1) * 0.28) * 260.0, 11.0 * _m(""), {"src": "m_broom", "homing": 1.5})
		dir_x = signf(dx)
	# 红雾：放完符卡以后敌弹变慢
	if mist_t > 0.0:
		mist_t -= dt
		if play:
			for bl: BulletLayer.Bullet in b.bullets.list:
				if not bl.dead and bl.delay <= 0.0:
					bl.pos -= bl.vel * dt * 0.3
	# 不死烟：被弹的地方升起火柱
	for x in smoke:
		x[1] -= dt
		if not play:
			continue
		b.dmg_src = "k_smoke"
		for e in alive():
			if absf(e.pos.x - x[0]) < 15.0 + e.radius:
				e.hurt(95.0 * _m("fire") * dt, b)
		for bl: BulletLayer.Bullet in b.bullets.list:
			if not bl.dead and absf(bl.pos.x - x[0]) < 14.0:
				_eat(bl)
	smoke = smoke.filter(func(x): return x[1] > 0.0)

func on_wave() -> void:
	class_t = 8.0

func on_bomb() -> void:
	if G.has("r_mist"):
		mist_t = 7.0

func on_hit() -> void:
	if G.has("k_smoke"):
		smoke.append([b.player.position.x, 3.0])
		Au.sfx("fire", -4.0)

func on_six() -> void:
	if G.has("y_swift"):
		swift_t = 5.0

## 修剪枝叶：斩掉的敌弹攒够 30 发，掉一个 P 和一枚钱
func on_cut() -> void:
	if not G.has("y_prune"):
		return
	cut_n += 1
	if cut_n >= 30:
		cut_n = 0
		var q: Vector2 = b.player.position + Vector2(randf_range(-20, 20), -46.0)
		b.items.drop_power(q, 1)
		b.items.drop_coins(q, 1)

## 笔记本：每收取 4 张符卡，强化一张攻符
func on_capture() -> void:
	if not G.has("h_note"):
		return
	G.run["note_n"] = G.run.get("note_n", 0) + 1
	if G.run.note_n % 4 == 0:
		b.fx.text(b.player.position + Vector2(0, -30), "笔记派上用场了", Color(1, 0.95, 0.6))
		var ups: Array = G.upgradable()
		if ups.is_empty():
			b.add_bomb(1.0)
		else:
			var w: Dictionary = ups[randi() % ups.size()]
			w.lv += 1

# ---------------------------------------------------------------- 绘制
func _draw() -> void:
	for x in smoke:
		var k: float = minf(1.0, x[1])
		var fl := 1.0 + 0.12 * sin(b.t_now * 30.0)
		draw_rect(Rect2(x[0] - 15.0 * fl, 0, 30.0 * fl, b.field_h), Color(1, 0.35, 0.1, 0.22 * k))
		draw_rect(Rect2(x[0] - 8.0 * fl, 0, 16.0 * fl, b.field_h), Color(1, 0.6, 0.2, 0.3 * k))
	if mist_t > 0.0:
		draw_rect(Rect2(0, 0, G.FIELD_W, b.field_h), Color(0.8, 0.05, 0.12, 0.10 * minf(1.0, mist_t)))
	for x in kick:
		var k2: float = 1.0 - x[1] / 0.35
		for j in 3:
			draw_arc(x[0] + Vector2(0, -20.0 - k2 * 70.0 + j * 9.0), 24.0, -PI * 0.85, -PI * 0.15, 14, Color(1, 0.7 + j * 0.1, 0.6, (1.0 - k2) * (0.9 - j * 0.25)), 3.0 - j * 0.7)
	for w in walls:
		var p: Vector2 = w.pos
		var al: float = 0.85 if w.t > 0.15 else w.t * 5.0
		draw_rect(Rect2(p.x - w.hw, p.y - 5, w.hw * 2.0, 10), Color(1, 0.4, 0.4, 0.16 * al))
		for s in [-1.0, 1.0]:
			draw_line(p + Vector2(-w.hw, s * 5.0), p + Vector2(w.hw, s * 5.0), Color(1, 0.75, 0.6, 0.9 * al), 1.0)
		var tx := G.tex("amulet")
		var n: int = w.n
		for i in n:   # 还能挡几发，就贴着几张符
			draw_texture(tx, (p + Vector2((i - (n - 1) / 2.0) * (w.hw * 1.8 / maxf(n, 4)), 0) - tx.get_size() / 2.0).round(), Color(1, 1, 1, al))
	for x in bottles:
		var q: float = x.t / x.d
		var bp: Vector2 = x.from.lerp(x.to, q) + Vector2(0, -34.0 * sin(q * PI))
		draw_set_transform(bp, x.t * 14.0, Vector2.ONE)
		draw_rect(Rect2(-1.2, -6, 2.4, 3), Color(0.9, 0.85, 0.75))
		draw_circle(Vector2.ZERO, 3.8, Color(0.95, 0.97, 1.0, 0.85))
		draw_circle(Vector2(0, 0.6), 2.8, POT[x.k])
		draw_set_transform(Vector2.ZERO)
	for x in booms:
		var k3: float = x[2] / 0.3
		draw_circle(x[0], x[1] * (0.5 + 0.5 * k3), Color(x[3], 0.3 * (1.0 - k3)))
		draw_arc(x[0], x[1] * (0.4 + 0.6 * k3), 0, TAU, 30, Color(x[3], 0.9 * (1.0 - k3)), 2.0)
	for r in rings:
		var a: float = 0.75 * (1.0 - r.r / RING_R) + 0.12
		draw_arc(r.o, r.r, 0, TAU, 48, Color(1, 0.4, 0.12, a * 0.5), 6.0)
		draw_arc(r.o, r.r, 0, TAU, 48, Color(1, 0.8, 0.4, a), 1.6)
	var w2 = G.weapon("own_scope")
	if w2 != null and b.trial == null:
		for l in lens:
			var c := Color(0.75, 0.85, 1.0, 0.75)
			draw_circle(l.pos, 15.0, Color(0.6, 0.75, 1.0, 0.07))
			draw_arc(l.pos, 15.0, 0, TAU, 32, c, 1.2)
			draw_arc(l.pos, 15.0, -PI / 2.0, -PI / 2.0 + TAU * clampf(l.on / 1.05, 0.0, 1.0), 32, Color(1, 0.95, 0.5, 0.95), 2.0)
			for j in 4:
				var v := Vector2.from_angle(j * PI / 2.0)
				draw_line(l.pos + v * 11.0, l.pos + v * 18.0, c, 1.0)
	for x in falls:
		var k4: float = x[2] / 0.3
		draw_line(Vector2(x[0] + 26.0 * k4, -8), Vector2(x[0], x[1]), Color(1, 1, 0.75, 0.8 * k4), 5.0 * k4)
		draw_line(Vector2(x[0] + 26.0 * k4, -8), Vector2(x[0], x[1]), Color(1, 1, 1, k4), 2.0 * k4)
	if parry_t > 0.0:
		var k5: float = parry_t / 0.3
		draw_arc(parry_p, 26.0 + 14.0 * (1.0 - k5), 0, TAU, 28, Color(0.7, 1.0, 0.9, k5), 2.0)
		for j in 4:
			var v2 := Vector2.from_angle(j * PI / 2.0 + 0.6)
			draw_line(parry_p + v2 * 6.0, parry_p + v2 * (12.0 + 18.0 * (1.0 - k5)), Color(1, 1, 1, k5), 1.5)
