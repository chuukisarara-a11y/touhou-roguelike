class_name BombB
extends Node2D
## 第二套装备的符卡：每个角色一张，和第一套的打法不同。battle.use_bomb() 调 start()，battle 每帧调 tick()。
## 灵梦「封魔阵」方阵 + 光柱 / 魔理沙「星尘幻想」螺旋飞散的大星星 / 蕾米莉亚「吸血鬼之夜」把敌弹变成蝙蝠
## 妹红「自灭火焰大旋风」飞到敌人身边吸走敌弹 / 莲子「境界线」锁定敌人高度的横线 / 妖梦「幽明的苦轮」半灵化成人形（写在 youmu_fx.gd）/ 咲夜「灵魂雕塑」（写在 sakuya_fx.gd）

var b
var who := ""
var t := 0.0
var dur := 0.0
var lv := 0
var mul := 1.0        # 伤害加成（发动那一刻的 dmg_mult × 符卡加成）
var r := 0.0          # 方阵半宽 / 旋风半径
var pos := Vector2.ZERO
var eaten := 0        # 抹掉的敌弹数
var stars := []       # [角度, 半径, 延迟, {敌人 id: 下次可命中的时间}, 颜色序号, 环绕剩余秒数, 位置, 速度, 飞散后的秒数]
var lines := []       # [延迟, 剩余, 目标, y, 斜率]
var bats_left := 0
var bat_cd := 0.0

func setup(battle) -> void:
	b = battle

func active() -> bool:
	return t > 0.0 or not stars.is_empty() or not lines.is_empty() or bats_left > 0

func start(k: int, m: float) -> void:
	who = G.run.char
	lv = k
	mul = m
	pos = b.player.position
	eaten = 0
	match who:
		"reimu":
			var w := G.has("bb_wide")
			dur = [0.0, 2.2, 3.0, 4.0][k] * (1.4 if w else 1.0)
			r = [0.0, 40.0, 52.0, 66.0][k] * (1.3 if w else 1.0)
			t = dur
			b.player.invuln = maxf(b.player.invuln, dur + 0.5)
		"marisa":
			var n: int = int([0, 10, 18, 28][k] * (1.5 if G.has("mb_more") else 1.0))
			for i in n:
				stars.append([TAU * i / 5.0 + (i / 5) * 0.4, 8.0, (i / 5) * 0.22, {}, i % 5, 0.0, Vector2.ZERO, Vector2.ZERO, 0.0])
			if G.has("mb_ring"):
				for i in 4:
					stars.append([TAU * i / 4.0, 30.0, 0.0, {}, i, 8.0, Vector2.ZERO, Vector2.ZERO, 0.0])
			b.player.invuln = maxf(b.player.invuln, 1.5 + (n / 5) * 0.22)
		"remilia":
			t = [0.0, 2.4, 3.2, 4.2][k]
			dur = t
			bats_left = int([0, 16, 26, 40][k] * (1.5 if G.has("rb_more") else 1.0))
			bat_cd = 0.0
			b.player.invuln = maxf(b.player.invuln, t)
		"mokou":
			var big := G.has("kb_big")
			dur = [0.0, 3.0, 4.0, 5.2][k] * (1.3 if big else 1.0)
			r = [0.0, 40.0, 52.0, 66.0][k] * (1.35 if big else 1.0)
			t = dur
		"youmu":
			b.youmu.bomb_clone(k, m)
		"sanae":
			b.sana.bomb_nova(k, m)
		"sakuya":
			b.saku.bomb_sculpt(k, m)
		"renko":
			for i in [0, 3, 5, 8][k] + (2 if G.has("hb_more") else 0):
				lines.append([0.05 + i * 0.28, 1.1, null, 0.0, randf_range(-0.28, 0.28)])

func tick(dt: float) -> void:
	if not active():
		return
	t = maxf(0.0, t - dt)
	b.dmg_src = "bomb"
	match who:
		"reimu": _ward(dt)
		"marisa": _stars(dt)
		"remilia": _bats(dt)
		"mokou": _whirl(dt)
		"renko": _lines(dt)
	queue_redraw()

func _alive() -> Array:
	return b.enemies.list.filter(func(x): return not x.dead)

## 抹掉一发敌弹，每 3 发留一个灵点
func _eat(bl) -> void:
	bl.dead = true
	eaten += 1
	b.bullets._van(bl)
	if eaten % 3 == 0:
		b.items.drop_points([bl.pos])

# ---- 灵梦：封魔阵。跟着自机的方阵，正上方升起同宽的光柱
func _ward(dt: float) -> void:
	if t <= 0.0:
		return
	pos = b.player.position
	var dps: float = [0.0, 190.0, 270.0, 380.0][lv] * mul
	for en in _alive():
		if absf(en.pos.x - pos.x) < r + en.radius and en.pos.y < pos.y + r + en.radius:
			en.hurt(dps * dt, b)
	for bl: BulletLayer.Bullet in b.bullets.list:
		if not bl.dead and absf(bl.pos.x - pos.x) < r and bl.pos.y < pos.y + r:
			_eat(bl)
			if G.has("bb_rain") and eaten % 12 == 0 and eaten <= 240:   # 八方龙杀：敌弹化成大封印札
				b.shots.spawn("orb", bl.pos, Vector2.from_angle(randf() * TAU) * 160.0, 30.0 * mul, {"homing": 8.0, "radius": 7.0, "life": 3.0, "src": "bb_rain"})
	b.shake = maxf(b.shake, 0.05)

# ---- 魔理沙：星尘幻想。一圈圈大星星转着张开，再散开扑向敌人
func _stars(dt: float) -> void:
	var c: Vector2 = b.player.position
	var es := _alive()
	for s in stars:
		if s[2] > 0.0:
			s[2] -= dt
			continue
		if s[5] > 0.0:   # 银河：留在身边环绕
			s[5] -= dt
			s[0] += dt * 3.4
			s[1] = move_toward(s[1], 30.0, dt * 60.0)
			if s[5] <= 0.0:
				s[8] = 9.0
		elif s[1] < 72.0:   # 先绕着自机转开
			s[0] += dt * 3.2
			s[1] += dt * 90.0
			s[7] = Vector2.from_angle(s[0] + 0.9) * 250.0
		else:   # 再散开，慢慢拐向最近的敌人
			s[0] += dt * 3.0
			s[8] += dt
			var tg = b.shots.nearest(s[6], b.enemies.list)
			if tg != null:
				s[7] = s[7].rotated(clampf(wrapf((tg.pos - s[6]).angle() - s[7].angle(), -PI, PI), -5.0 * dt, 5.0 * dt))
			s[6] += s[7] * dt
		if s[5] > 0.0 or s[8] <= 0.0:
			s[6] = c + Vector2.from_angle(s[0]) * s[1]
		var p: Vector2 = s[6]
		for en in es:
			if not en.dead and en.pos.distance_squared_to(p) < pow(15.0 + en.radius, 2) and b.t_now >= s[3].get(en.id, 0.0):
				s[3][en.id] = b.t_now + 0.3
				en.hurt((23.0 if s[5] <= 0.0 else 20.0) * mul, b)
				b.fx.burst(p, Color.from_hsv(s[4] / 5.0, 0.4, 1.0), 6, 16.0)
		for bl: BulletLayer.Bullet in b.bullets.list:
			if not bl.dead and bl.pos.distance_squared_to(p) < 15.0 * 15.0:
				_eat(bl)
	stars = stars.filter(func(x): return x[8] < 2.4)

# ---- 蕾米莉亚：吸血鬼之夜。蝙蝠成群飞出；靠近的敌弹也变成蝙蝠
func _bats(dt: float) -> void:
	pos = b.player.position
	bat_cd -= dt
	while bats_left > 0 and bat_cd <= 0.0:
		bats_left -= 1
		bat_cd += 0.07
		_bat(pos + Vector2(randf_range(-12, 12), 0))
	if t > 0.0:
		var n := 0
		for bl: BulletLayer.Bullet in b.bullets.list:
			if not bl.dead and bl.pos.distance_squared_to(pos) < 58.0 * 58.0:
				_eat(bl)
				n += 1
				if n <= 2 and eaten <= 60:
					_bat(bl.pos)

func _bat(p: Vector2) -> void:
	b.shots.spawn("bat", p, Vector2.from_angle(randf() * TAU) * randf_range(130.0, 190.0), 25.0 * mul, {"homing": 8.0, "life": 4.0, "src": "bomb", "vamp": G.has("rb_drink")})

# ---- 妹红：自灭火焰大旋风。飞向最近的敌人，停在那里烧
func _whirl(dt: float) -> void:
	if t <= 0.0:
		return
	var tg = b.shots.nearest(pos, b.enemies.list)
	if tg != null:
		pos = pos.move_toward(tg.pos, 190.0 * dt)
	var dps: float = [0.0, 165.0, 235.0, 345.0][lv] * mul
	for en in _alive():
		if en.pos.distance_to(pos) < r + en.radius:
			en.burn_t = 3.0
			en.burn_dps = maxf(en.burn_dps, 14.0 * G.dmg_now())
			en.hurt(dps * dt, b)
	var pull := r * 1.9
	for bl: BulletLayer.Bullet in b.bullets.list:
		if bl.dead:
			continue
		var d: float = bl.pos.distance_to(pos)
		if d < r * 0.8:
			_eat(bl)
			if G.has("kb_feather") and eaten % 6 == 0 and eaten <= 120 and b.shots.list.size() < 160:   # 火羽飞散
				b.shots.spawn("fire", bl.pos, Vector2.from_angle(randf() * TAU) * 170.0, 16.0 * mul, {"homing": 6.0, "burn": 5.0 * G.dmg_now(), "life": 2.5, "src": "kb_feather"})
		elif d < pull:   # 吸过来，边吸边转
			bl.pos += ((pos - bl.pos) / d * 120.0 + (pos - bl.pos).orthogonal() / d * 70.0) * dt
	b.shake = maxf(b.shake, 0.04)

# ---- 莲子：境界线。每条锁定一个敌人，横穿整个战场
func _lines(dt: float) -> void:
	var es := _alive()
	for l in lines:
		if l[0] > 0.0:
			l[0] -= dt
			if l[0] <= 0.0:
				l[2] = es[randi() % es.size()] if not es.is_empty() else null
				l[3] = l[2].pos.y if l[2] != null else randf_range(40.0, b.field_h * 0.6)
				Au.sfx("eknife", 4.0, 0.0, 0.7)
				b.shake = maxf(b.shake, 0.12)
			continue
		l[1] -= dt
		var cx: float = G.FIELD_W / 2.0
		if l[2] != null and not l[2].dead:
			cx = l[2].pos.x
			l[3] = l[2].pos.y
		l.resize(6)
		l[5] = cx
		var dps: float = [0.0, 115.0, 135.0, 160.0][lv] * mul
		for en in es:
			if not en.dead and absf(en.pos.y - _line_y(l, en.pos.x)) < 8.0 + en.radius:
				en.hurt(dps * dt, b)
		for bl: BulletLayer.Bullet in b.bullets.list:
			if not bl.dead and absf(bl.pos.y - _line_y(l, bl.pos.x)) < 9.0:
				_eat(bl)
				if G.has("hb_back") and eaten % 4 == 0 and eaten <= 120 and b.shots.list.size() < 160:   # 敌弹变成星星
					b.shots.spawn("star", bl.pos, Vector2.from_angle(randf() * TAU) * 170.0, 18.0 * mul, {"homing": 7.0, "life": 2.5, "src": "hb_back"})
	lines = lines.filter(func(x): return x[1] > 0.0)
	if not lines.is_empty():
		b.player.invuln = maxf(b.player.invuln, 0.3)

func _line_y(l: Array, x: float) -> float:
	return l[3] + (x - (l[5] if l.size() > 5 else G.FIELD_W / 2.0)) * l[4]

# ---------------------------------------------------------------- 绘制
func _draw() -> void:
	match who:
		"reimu": _draw_ward()
		"marisa":
			for s in stars:
				if s[2] <= 0.0:
					_star(s[6], 13.0 if s[5] <= 0.0 else 9.0, s[0] * 2.0, Color.from_hsv(s[4] / 5.0, 0.55, 1.0))
		"remilia":
			if t > 0.0:
				var a := minf(1.0, t * 2.0)
				draw_circle(b.player.position, 58.0, Color(0.6, 0.0, 0.15, 0.16 * a))
				for i in 3:
					draw_arc(b.player.position, 58.0 - i * 7.0, b.t_now * (2.0 + i) + i, b.t_now * (2.0 + i) + i + 3.6, 24, Color(1.0, 0.25, 0.4, (0.75 - i * 0.2) * a), 1.5)
		"mokou": _draw_whirl()
		"renko": _draw_lines()

func _draw_ward() -> void:
	if t <= 0.0:
		return
	var a := minf(1.0, minf(t * 4.0, (dur - t) * 6.0))
	var top := Rect2(pos.x - r, -4.0, r * 2.0, pos.y + 4.0)
	draw_rect(top, Color(1.0, 0.35, 0.45, 0.16 * a))
	for i in 7:   # 向上流动的光带
		var y := fposmod(pos.y - b.t_now * 220.0 - i * pos.y / 7.0, maxf(1.0, pos.y))
		draw_rect(Rect2(pos.x - r, y, r * 2.0, 5.0), Color(1.0, 0.85, 0.9, 0.22 * a))
	for sg in [-1.0, 1.0]:
		draw_rect(Rect2(pos.x + sg * r - 1.5, -4.0, 3.0, pos.y + 4.0), Color(1.0, 0.95, 0.95, 0.8 * a))
	var tx := G.tex("amulet")
	for lay in 2:   # 两层方阵，方向相反
		var ang: float = b.t_now * (1.1 if lay == 0 else -1.5)
		var rr := r * (1.12 if lay == 0 else 0.78)
		var ps := PackedVector2Array()
		for i in 5:
			ps.append(pos + Vector2.from_angle(ang + TAU * i / 4.0) * rr)
		draw_polyline(ps, Color(1.0, 0.5, 0.6, 0.9 * a), 2.0)
		for i in 4:
			for j in 3:
				var q := ps[i].lerp(ps[i + 1], (j + 0.5) / 3.0)
				draw_set_transform(q, ang + TAU * i / 4.0 + PI * 0.75, Vector2.ONE)
				draw_texture_rect(tx, Rect2(-tx.get_size() / 2.0, tx.get_size()), false, Color(1, 1, 1, a))
	draw_set_transform(Vector2.ZERO)

func _star(p: Vector2, rr: float, ang: float, col: Color) -> void:
	if rr < 0.4:   # 小到看不见，画多边形会报错
		return
	var ps := PackedVector2Array()
	var pi := PackedVector2Array()
	for i in 10:
		var v := Vector2.from_angle(ang + TAU * i / 10.0) * (rr if i % 2 == 0 else rr * 0.45)
		ps.append(p + v)
		pi.append(p + v * 0.55)
	draw_circle(p, rr * 1.25, Color(col, 0.16))
	draw_colored_polygon(ps, col)
	draw_colored_polygon(pi, Color(1, 1, 1, 0.9))

func _draw_whirl() -> void:
	if t <= 0.0:
		return
	var a := minf(1.0, minf(t * 3.0, (dur - t) * 5.0))
	draw_circle(pos, r * 1.1, Color(1.0, 0.3, 0.05, 0.18 * a))
	for arm in 5:
		var ps := PackedVector2Array()
		var cs := PackedColorArray()
		for i in 14:
			var k := i / 13.0
			ps.append(pos + Vector2.from_angle(b.t_now * 7.0 + TAU * arm / 5.0 + k * 3.2) * r * (0.12 + k * 0.98))
			cs.append(Color(1.0, 0.9 - k * 0.65, 0.45 - k * 0.4, a * (1.0 - k * 0.55)))
		draw_polyline_colors(ps, cs, 5.0)
		draw_polyline_colors(ps, cs, 2.0)
	for i in 16:   # 飞溅的火星
		var ph := fposmod(b.t_now * 1.3 + i * 0.37, 1.0)
		draw_circle(pos + Vector2.from_angle(i * 2.4 + b.t_now * 5.0) * r * (0.3 + ph), 2.2 * (1.0 - ph) + 0.6, Color(1.0, 0.8 - ph * 0.5, 0.2, a * (1.0 - ph)))
	draw_circle(pos, r * 0.16, Color(1.0, 0.97, 0.8, 0.9 * a))

func _draw_lines() -> void:
	for l in lines:
		if l[0] > 0.0 or l.size() < 6:
			continue
		var k := minf(1.0, minf(l[1] * 5.0, (1.1 - l[1]) * 8.0))
		var w := 9.0 * k
		var up := PackedVector2Array()
		var dn := PackedVector2Array()
		for i in 13:   # 中间宽、两头尖的裂缝
			var x := G.FIELD_W * i / 12.0
			var hw := maxf(0.4, w * (0.35 + 0.65 * sin(PI * i / 12.0)) + sin(b.t_now * 18.0 + i * 1.7) * 0.8)   # 变细时也不能翻过来
			up.append(Vector2(x, _line_y(l, x) - hw))
			dn.append(Vector2(x, _line_y(l, x) + hw))
		var poly := up.duplicate()
		var rev := dn.duplicate()
		rev.reverse()
		poly.append_array(rev)
		if k > 0.15:
			draw_colored_polygon(poly, Color(0.16, 0.04, 0.26, 0.85))
		draw_polyline(up, Color(0.95, 0.75, 1.0, k), 1.8)
		draw_polyline(dn, Color(0.75, 0.5, 1.0, k), 1.8)
		if k > 0.6:   # 裂缝里的眼睛
			for i in 4:
				var x2 := G.FIELD_W * (i + 0.5) / 4.0 + sin(b.t_now * 2.0 + i) * 4.0
				var e := Vector2(x2, _line_y(l, x2))
				draw_set_transform(e, 0.0, Vector2(1.0, 0.55))
				draw_circle(Vector2.ZERO, 4.6, Color(1.0, 0.92, 0.95))
				draw_circle(Vector2.ZERO, 2.4, Color(0.85, 0.1, 0.3))
				draw_set_transform(Vector2.ZERO)
