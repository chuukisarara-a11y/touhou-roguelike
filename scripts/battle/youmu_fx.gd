class_name YoumuFx
extends Node2D
## 妖梦（v0.75）：半灵、专属攻符「结跏趺斩」、两张符卡（现世斩、幽明的苦轮）和专属秘符。
## 刀光、剑意、六根清净斩都沿用 slash.gd，这里只管她自己的东西。

const COL := Color(0.55, 1.0, 0.85)
const PINK := Color(1.0, 0.72, 0.86)
const HALF_CD := 30.0
const FEAR_R := 60.0

var b
var on := false       # 自机是妖梦（弹幕试炼里不算）
var soul := Vector2.ZERO
var soul_cd := 0.6
var side := -1.0
var half_cd := 0.0    # 半生半死：半灵休息到什么时候
var crosses := []     # 结跏趺斩：{at, vel, r, t, dmg, cuts, hit, stop, src}
var strikes := 0      # 樱花：斩中了几次
var see_n := 0.0      # 心眼：这一秒里还能攒几点
var wait_t := 0.0
var cuts := []        # 现世斩：[还有几秒, 第几刀, 总数, 伤害]
var shades := []      # 现世斩的残影：{a, b, t}
var clone_t := 0.0    # 幽明的苦轮：化成人形的半灵
var clone_dur := 1.0
var clone := Vector2.ZERO
var clone_cd := 0.0
var clone_dmg := 0.0
var clone_lv := 1

func setup(battle) -> void:
	b = battle
	on = G.run.char == "youmu" and b.trial == null
	G.youmu_k = 0.0
	soul = b.player.position + Vector2(-14, 8)

## 半灵在哪：带着攻符「半灵」时就是正在挥刀的那一个
func soul_pos() -> Vector2:
	var gs: Array = b.fams.slash.ghosts
	return soul if gs.is_empty() else gs[0]

func tick(dt: float) -> void:
	var play: bool = b.state == "play"
	_tick_crosses(dt)
	for s in shades:
		s.t += dt
	shades = shades.filter(func(s): return s.t < 0.34)
	_tick_cuts(dt)
	if clone_t > 0.0:
		_tick_clone(dt)
	if on:
		_tick_soul(dt, play)
	queue_redraw()

func _tick_soul(dt: float, play: bool) -> void:
	var pp: Vector2 = b.player.position
	if absf(pp.x - soul.x) > 30.0:   # 拖在身后，换边时绕过去
		side = signf(soul.x - pp.x)
	soul = soul.lerp(pp + Vector2(15.0 * side, 9.0 + sin(b.t_now * 3.0) * 2.0), minf(1.0, dt * 7.0))
	half_cd = maxf(0.0, half_cd - dt)
	if play and half_cd <= 0.0 and clone_t <= 0.0:   # 半灵自己放灵弹
		soul_cd -= dt
		if soul_cd <= 0.0:
			var tg = b.shots.nearest(soul_pos(), b.enemies.list)
			soul_cd = 0.2 if tg == null else 0.6
			if tg != null:
				var more := G.has("y_soul")
				for i in 2 if more else 1:
					b.shots.spawn("soulshot", soul_pos(), Vector2.from_angle(-PI / 2.0 + (i - 0.5) * (0.9 if more else 0.0)) * 170.0, 5.5 * b.fams.slash._mult() * (1.5 if more else 1.0), {"homing": 7.0, "life": 2.2, "src": "soulshot"})
	see_n = maxf(0.0, see_n - dt * 4.0)
	if G.has("y_wait") and play and b.player.focus_t > 0.3:
		wait_t += dt * 3.0
		if wait_t >= 1.0:
			wait_t -= 1.0
			b.fams.slash._gain(1)
	G.youmu_k = 0.0
	if G.has("y_fear"):
		var n := 0
		for bl: BulletLayer.Bullet in b.bullets.list:
			if not bl.dead and bl.pos.distance_squared_to(pp) < FEAR_R * FEAR_R:
				n += 1
		G.youmu_k = 0.06 * mini(6, n / 3)

# ---------------------------------------------------------------- 由别处调用的钩子
func on_graze() -> void:
	if G.has("y_see") and see_n < 3.0:
		see_n += 1.0
		b.fams.slash._gain(1)

func on_wave() -> void:
	if G.has("y_first"):
		b.fams.slash._gain(16)

## 每次斩中敌人
func on_strike(e) -> void:
	if not G.has("y_petal"):
		return
	strikes += 1
	if strikes % 8 == 0:
		for i in 8:
			b.shots.spawn("petalshot", e.pos, Vector2.from_angle(TAU * i / 8.0 + randf_range(-0.2, 0.2)) * 130.0, 7.0 * b.fams.slash._mult(), {"homing": 5.0, "life": 2.0, "rot": true, "src": "y_petal"})

## 六根清净斩发动
func on_six() -> void:
	if G.has("y_wind"):
		b.add_bomb(0.2)
	if G.has("y_eter"):
		var n: int = b._clear_to_points()
		if n > 0:
			b.fx.text(b.player.position + Vector2(0, -42), "成佛得脱", PINK)

## 二刀一流：你每挥一刀，半灵也在最近的敌人身边挥一刀
func echo(dmg: float) -> void:
	if not on or not G.has("y_two"):
		return
	var tg = b.shots.nearest(soul_pos(), b.enemies.list)
	if tg == null or tg.pos.y < 0.0:
		return
	b.fams.slash.swing(tg.pos + Vector2(0, tg.radius), -PI / 2.0, 34.0, PI, dmg * 0.7, 3, "y_two", false, false)

## 半生半死：半灵替你挨这一下
func guard() -> bool:
	if not on or not G.has("y_half") or half_cd > 0.0:
		return false
	half_cd = HALF_CD
	b.player.invuln = 1.4
	b.bullets.clear_near(b.player.position, 48.0, b.fx)
	b.fx.burst(soul_pos(), Color(0.9, 1.0, 1.0), 24, 34.0)
	b.fx.text(b.player.position + Vector2(0, -16), "半生半死", Color(0.85, 1.0, 0.95))
	Au.sfx("smoke", -2.0)
	return true

# ---------------------------------------------------------------- 结跏趺斩
func cross(pos: Vector2, vel: Vector2, r: float, dmg: float, n: int, stop: float, gain: int) -> void:   # gain：这一道最多攒几点剑意
	crosses.append({"at": pos, "vel": vel, "r": r * b.fams.slash._sharp(), "t": 0.0, "dmg": dmg, "cuts": n, "hit": {}, "stop": stop, "ang": 0.0, "met": false, "gain": gain})

func _tick_crosses(dt: float) -> void:
	for c in crosses:
		c.t += dt
		c.ang += dt * (9.0 if c.met and c.stop > 0.0 else 2.2)
		if c.met and c.stop > 0.0:   # 业风：停在敌人身上转
			c.stop -= dt
		else:
			var tg = b.shots.nearest(c.at, b.enemies.list)
			if tg != null and tg.pos.y < c.at.y:
				c.at.x = move_toward(c.at.x, tg.pos.x, dt * 46.0)
			c.at += c.vel * dt
		b.dmg_src = "kekka"
		for e: EnemyLayer.Enemy in b.enemies.list:
			if e.dead or e.pos.distance_to(c.at) > c.r + e.radius:
				continue
			if not c.hit.has(e.id):
				c.met = true
				if c.gain > 0:
					c.gain -= 1
					b.fams.slash._gain(1)
			elif c.t - c.hit[e.id] < 0.12:
				continue
			c.hit[e.id] = c.t
			b.fams.slash._strike(e, c.dmg)
		for bl: BulletLayer.Bullet in b.bullets.list:
			if c.cuts > 0 and not bl.dead and bl.pos.distance_squared_to(c.at) < c.r * c.r:
				c.cuts -= 1
				b.fams.slash._cut(bl, c.gain > 0)
				c.gain -= 1
	crosses = crosses.filter(func(c): return c.at.y > -30.0 and c.t < 6.0)

# ---------------------------------------------------------------- 第一套符卡：现世斩 / 冥想斩 / 未来永劫斩
func bomb_cuts(k: int, m: float) -> void:
	var n: int = [0, 4, 7, 11][k] + (3 if G.has("ya_more") else 0)
	cuts.clear()
	for i in n:
		cuts.append([0.1 + i * 0.17, i, n, 88.0 * m])
	b.player.invuln = maxf(b.player.invuln, 0.8 + n * 0.17)
	b.bullet_slow_t = maxf(b.bullet_slow_t, 0.4 + n * 0.17)

func _tick_cuts(dt: float) -> void:
	for c in cuts:
		c[0] -= dt
		if c[0] > 0.0:
			continue
		var alive: Array = b.enemies.list.filter(func(e): return not e.dead and e.pos.y > 0.0)
		var at := Vector2(G.FIELD_W / 2.0, b.field_h * 0.35)
		if not alive.is_empty():
			at = alive[c[1] % alive.size()].pos
		var last: bool = c[1] == c[2] - 1
		var ang: float = 0.0 if last else c[1] * 2.4 + 0.5
		b.fams.slash.iai(at, ang, 46.0 if last else 26.0, c[3], "bomb", 2.0 if G.has("ya_wind") else 0.0, false)
		b.fams.slash.lines[-1].dps *= 0.4   # 西行春风斩的刀痕比「迷津慈航斩」轻
		var d := Vector2.from_angle(ang) * (1.0 if c[1] % 2 == 0 else -1.0)
		shades.append({"a": at - d * 150.0, "b": at + d * 150.0, "t": 0.0})
		b.shake = maxf(b.shake, 0.3 if last else 0.12)
		if last:
			for i in 16:
				b.fx.spark(at + Vector2(randf_range(-90, 90), randf_range(-10, 10)), PINK)
	cuts = cuts.filter(func(c): return c[0] > 0.0)

# ---------------------------------------------------------------- 第二套符卡：半灵化成另一个妖梦
func bomb_clone(k: int, m: float) -> void:
	clone_lv = k
	clone_dur = [0.0, 5.0, 6.5, 8.5][k] * (1.5 if G.has("yb_long") else 1.0)
	clone_t = clone_dur
	clone_dmg = [0.0, 17.0, 23.0, 31.0][k] * m
	clone = soul_pos()
	clone_cd = 0.0
	b.fx.burst(clone, COL, 24, 30.0)

func _tick_clone(dt: float) -> void:
	clone_t -= dt
	clone_cd -= dt
	var tg = null   # 找体力最高的敌人
	for e: EnemyLayer.Enemy in b.enemies.list:
		if not e.dead and e.pos.y > 0.0 and (tg == null or e.hp > tg.hp):
			tg = e
	var home: Vector2 = b.player.position + Vector2(20, -4)
	if tg != null:
		home = tg.pos + Vector2(sin(b.t_now * 5.0) * 16.0, tg.radius + 12.0)
	clone = clone.move_toward(home, 300.0 * dt)
	if clone_cd <= 0.0:
		clone_cd = 0.3
		if tg != null and clone.distance_to(home) < 26.0:
			b.fams.slash.swing(clone, 0.0, 46.0 + 5.0 * clone_lv, PI, clone_dmg, 40, "bomb", false, false)
		else:   # 赶路的时候替你挡弹
			b.fams.slash.swing(b.player.position, -PI / 2.0, 40.0, PI, clone_dmg * 0.5, 12, "bomb", true, false)
	if clone_t <= 0.0:
		soul = clone
		b.fx.burst(clone, Color(0.9, 1.0, 1.0), 16, 24.0)

func clone_on() -> bool:
	return clone_t > 0.0

# ---------------------------------------------------------------- 绘制
func _draw() -> void:
	for c in crosses:
		var al := clampf(c.t * 8.0, 0.0, 1.0)
		for q in 2:
			var a: float = c.ang + PI / 4.0 + q * PI / 2.0
			var u := Vector2.from_angle(a)
			var v := u.orthogonal()
			var r: float = c.r * 1.15
			var blade := PackedVector2Array([c.at - u * r, c.at + v * r * 0.2, c.at + u * r, c.at - v * r * 0.2])
			draw_colored_polygon(blade, Color(COL, 0.55 * al))
			draw_line(c.at - u * r, c.at + u * r, Color(1, 1, 1, 0.95 * al), 1.5)
		draw_circle(c.at, 3.0, Color(1, 1, 1, al))
	var me := G.tex("c_youmu")
	for s in shades:   # 一闪而过的残影
		var f: float = minf(1.0, s.t / 0.16)
		for i in 5:
			var g: float = f - i * 0.12
			if g > 0.0:
				draw_texture(me, (s.a as Vector2).lerp(s.b, g) - me.get_size() / 2.0, Color(0.7, 1.0, 0.9, (0.9 - i * 0.17) * (1.0 - s.t / 0.34)))
	if not on or b.state == "lost":
		return
	if clone_t > 0.0:
		draw_circle(clone, 15.0, Color(COL, 0.18))
		draw_texture(me, clone + Vector2(0, sin(b.t_now * 6.0)) - me.get_size() / 2.0, Color(0.75, 1.0, 0.92, 0.85 if clone_t > 1.0 else 0.45 + 0.4 * absf(sin(clone_t * 12.0))))
		draw_arc(b.player.position, 13.0, -PI / 2.0, -PI / 2.0 + TAU * clone_t / clone_dur, 24, Color(COL, 0.7), 1.0)
	elif half_cd > 0.0:   # 半灵在休息：只剩一小团，慢慢长回来
		draw_circle(soul, 1.5 + 3.0 * (1.0 - half_cd / HALF_CD), Color(0.9, 1.0, 1.0, 0.45))
	elif b.fams.slash.ghosts.is_empty():
		var t := G.tex("halfghost")
		draw_circle(soul, 7.0, Color(COL, 0.14))
		draw_texture(t, soul - t.get_size() / 2.0, Color(1, 1, 1, 0.9))
