class_name BulletLayer
extends Node2D
## 敌弹与激光：统一更新、碰撞（被弹/擦弹）与绘制（含加法柔光、出弹闪光）。

var by := ""   # 正在行动的敌人

class Bullet:
	var pos: Vector2
	var vel: Vector2
	var sp := false     # 有没有特别的动作（下面带 set 的任意一项写过就算）：没有的走 tick 里的近路，省一半时间
	var acc := Vector2.ZERO:
		set(v):
			acc = v
			sp = true
	var r := 2.5
	var shape := 0   # 0小圆 1大圆 2米粒 3小刀 4星弹 5蝴蝶 6札弹
	var col := 0
	var grazed := false
	var dead := false
	var tag := "":
		set(v):
			tag = v
			sp = sp or v == "sa"
	var by := ""       # 谁放的（enemies.gd 在轮到它行动时写进 Bullets.by）
	var age := 0.0
	var spd := 0.0      # 停顿后再出发的速度
	var w := 0.0:   # 转向（弧度/秒）
		set(v):
			w = v
			sp = true
	var maxs := 0.0     # 加速时的速度上限（0 = 不限）
	var delay := 0.0:   # 出生后静止多久再出发
		set(v):
			delay = v
			sp = true
	var hold := Vector2.ZERO
	var bounce := 0:   # 碰左右边反弹次数
		set(v):
			bounce = v
			sp = true
	var split := 0.0:   # 多少秒后分裂
		set(v):
			split = v
			sp = true
	var split_n := 2
	var split_spread := 0.6
	var split_depth := 0
	var emit := 0.0:   # 每隔多少秒向两侧洒小弹
		set(v):
			emit = v
			sp = true
	var emit_t := 0.0
	var go_spread := 0.0
	var drag := 0.0:   # 减速（滞留弹用）
		set(v):
			drag = v
			sp = true
	var life := 0.0:   # 存活秒数（0 = 直到出屏）
		set(v):
			life = v
			sp = true
	var face := -PI / 2.0   # 朝向：随速度更新，停住时保持最后的方向（时停的刀不会全朝上）

	## 特别的动作做完了（出发了、加速到顶了……），就回到近路上
	func calm() -> void:
		sp = delay > 0.0 or w != 0.0 or drag > 0.0 or life > 0.0 or split > 0.0 or emit > 0.0 or bounce > 0 or acc != Vector2.ZERO or tag == "sa"

class Laser:
	var by := ""
	var o: Vector2
	var a := 0.0
	var length := 400.0
	var width := 6.0
	var warn := 1.0
	var life := 2.0
	var t := 0.0
	var col := 0
	var rot := 0.0
	var follow = null   # 跟随某个敌人
	var graze_cd := 0.0
	var has_stop := false   # 转到 stop_a 就停住
	var stop_a := 0.0
	var dead := false
	func active() -> bool:
		return t >= warn and t < warn + life
	func cur_w() -> float:
		if t < warn:
			return 0.0
		var k := minf(1.0, (t - warn) / 0.12) * minf(1.0, (warn + life - t) / 0.15)
		return width * k

## 形状：0小圆 1大圆 2米粒 3小刀 4星弹 5蝴蝶 6札弹 7人偶弹 8花瓣 9火焰 10冰晶 11音符 12鳞弹 13灵弹 14心弹
const RADII := [2.5, 5.0, 2.0, 2.0, 3.0, 3.2, 2.4, 3.2, 2.2, 2.5, 2.0, 2.5, 2.2, 2.6, 3.2]
const ROT_SHAPES := [2, 3, 5, 6, 8, 9, 10, 12, 13, 14]
const TURN := [0, 0, 1, 1, 2, 1, 1, 0, 1, 1, 1, 0, 1, 1, 1]
var skin := {}   # 当前符卡换用的样子（battle/skins.gd）：只换画，判定大小照原来的
var boss_skin := {}   # Boss 正在用的那一套：飞到一半分裂、洒火星时也照这套换
const COLORS := [Color(1, 0.3, 0.35), Color(0.35, 0.55, 1), Color(0.35, 0.9, 0.5), Color(1, 0.55, 0.85), Color(0.75, 0.45, 1), Color(0.45, 0.9, 1), Color(0.9, 0.92, 1), Color(1, 0.85, 0.35)]   # 0红 1蓝 2绿 3粉 4紫 5青 6白 7黄
const CAP := 1400
var list := []
var lasers := []
var ease_v := 1.0   # 当前符卡的弹速倍率（enemies.gd 里按 ease 算）
var _new := []
var mute := false   # 符卡工房的预览不出声
var vanish := []   # 消弹动画：[pos, shape, col, t]

func _van(b: Bullet) -> void:
	if vanish.size() < 260:
		vanish.append([b.pos, b.shape, b.col, 0.0])
var _atlas: Texture2D

func _ready() -> void:
	_atlas = G.tex("bullets", true)
	var glow := GlowLayer.new()
	glow.layer = self
	glow.show_behind_parent = true
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = mat
	add_child(glow)

func speed_mult() -> float:
	return ease_v * G.DIFF_SPEED * (1.0 + 0.05 * (3.0 if G.night_step() > 0 else G.depth()) + minf(0.5, 0.03 * G.night_step())) * G.asc_speed()

## 新敌弹：速度会乘上难度系数
func add(pos: Vector2, vel: Vector2, shape := 0, col := 0, tag := "") -> Bullet:
	return raw(pos, vel * speed_mult(), shape, col, tag)

## 不乘难度系数（分裂、洒出的子弹用）
func raw(pos: Vector2, vel: Vector2, shape := 0, col := 0, tag := "") -> Bullet:
	var b := Bullet.new()
	b.pos = pos; b.vel = vel; b.spd = vel.length(); b.col = col; b.tag = tag
	b.shape = skin.get(shape * 8 + col, skin.get(-1 - shape, shape)) if not skin.is_empty() else shape
	if vel != Vector2.ZERO:
		b.face = vel.angle()
	b.r = RADII[shape]
	b.by = by
	if list.size() + _new.size() < CAP:
		_new.append(b)
	return b

func laser(o: Vector2, a: float, length: float, width: float, warn: float, life: float, col := 0, rot := 0.0, follow = null) -> Laser:
	var l := Laser.new()
	l.o = o; l.a = a; l.length = length; l.width = width; l.warn = warn; l.life = life; l.col = col; l.rot = rot; l.follow = follow
	l.by = by
	lasers.append(l)
	return l

## 清掉全部敌弹（激光也一起），返回被清掉的子弹位置（用来变成灵点）
func clear_all(fx: FxLayer = null) -> Array:
	list.append_array(_new)
	_new.clear()
	var pts := []
	for b: Bullet in list:
		pts.append(b.pos)
		_van(b)
	if fx != null:
		for i in range(0, pts.size(), 3):
			fx.spark(pts[i], Color(0.8, 0.9, 1.0))
	list.clear()
	lasers.clear()
	return pts

func clear_near(pos: Vector2, radius: float, fx: FxLayer) -> void:
	for b: Bullet in list:
		if not b.dead and b.pos.distance_squared_to(pos) < radius * radius:
			b.dead = true
			_van(b)
			fx.spark(b.pos, Color(0.7, 0.95, 1.0))

## 敌弹出手的声音：一帧里不管出了多少颗，只按最多的那种响一声；颗数越多越响
var _born := [0, 0, 0, 0, 0, 0, 0, 0]   # 小弹、大弹、刀、星和蝴蝶、火焰、冰晶、音符、灵弹
const VOICE := ["eshot", "ebig", "eknife", "estar", "efire", "eice", "enote", "esoul"]
const VOICE_OF := [0, 1, 0, 2, 3, 3, 0, 0, 0, 4, 5, 6, 0, 7, 3]

func _voice() -> void:
	var m := 0
	for i in VOICE.size():
		if _born[i] > _born[m]:
			m = i
	var n: int = _born[m]
	_born.fill(0)
	if n > 0 and not mute and G.meta.settings.get("eshot", true):
		Au.sfx(VOICE[m], -13.0 + minf(7.0, 2.2 * log(n)), 0.03)

func tick(dt: float, battle) -> void:
	for b: Bullet in _new:
		if b.delay <= 0.0:
			_born[VOICE_OF[b.shape]] += 1
	list.append_array(_new)
	_new.clear()
	var h: float = battle.field_h
	var pp: Vector2 = battle.player.position
	var graze_r: float = battle.graze_radius()
	var alive: bool = battle.state == "play"
	var inv: bool = battle.player.invuln > 0.0
	var phr: float = battle.player.hit_r() if alive else 0.0
	var wind: float = battle.weather.wind   # 台风的横风
	skin = boss_skin
	for v in vanish:
		v[3] += dt
	vanish = vanish.filter(func(v): return v[3] < 0.25)
	var gust := Vector2(wind * dt, 0.0)
	var right: float = G.FIELD_W + 12.0
	var low: float = h + 12.0
	var any := false   # 这一帧有没有要拿掉的弹
	for b: Bullet in list:
		if b.dead:
			any = true
			continue
		b.age += dt
		if not b.sp:   # 近路：直直往前飞的弹（占大多数）
			var v: Vector2 = b.vel
			if v != Vector2.ZERO:
				b.face = v.angle()
			var q: Vector2 = b.pos + v * dt + gust
			b.pos = q
			if q.x < -12.0 or q.x > right or q.y < -12.0 or q.y > low:
				b.dead = true
				any = true
				continue
			if absf(q.y - pp.y) > 60.0:   # 离自机远，不用算碰撞
				continue
			if alive:
				any = _touch(b, pp, phr, graze_r, inv, battle) or any
			continue
		if b.delay > 0.0:
			if b.age < b.delay:
				if b.hold != Vector2.ZERO:
					b.face = b.hold.angle()
				continue
			b.vel = b.hold
			b.delay = 0.0
			b.calm()
			if alive:
				_born[VOICE_OF[b.shape]] += 1
		if b.tag == "sa":   # 飞一小段后停住，再朝自机射出
			if b.age > 1.5:
				b.vel = (pp - b.pos).normalized().rotated(b.go_spread) * b.spd
				b.tag = ""
				b.calm()
			elif b.age > 0.7:
				b.vel = Vector2.ZERO
		if b.life > 0.0 and b.age > b.life:
			b.dead = true
			any = true
			continue
		if b.drag > 0.0:
			b.vel *= maxf(0.0, 1.0 - b.drag * dt)
		if b.w != 0.0:
			b.vel = b.vel.rotated(b.w * dt)
		if b.acc != Vector2.ZERO:
			b.vel += b.acc * dt
			if b.maxs > 0.0 and b.vel.length() > b.maxs:
				b.vel = b.vel.normalized() * b.maxs
				if absf(b.vel.cross(b.acc)) < 0.01:   # 顺着飞的方向加速，到顶以后就是匀速
					b.acc = Vector2.ZERO
					b.calm()
		if b.vel.length_squared() > 0.000001:
			b.face = b.vel.angle()
		b.pos += b.vel * dt + gust
		if b.bounce > 0 and ((b.pos.x < 2 and b.vel.x < 0) or (b.pos.x > G.FIELD_W - 2 and b.vel.x > 0)):
			b.vel.x = -b.vel.x
			b.bounce -= 1
			b.calm()
		if b.split > 0.0 and b.age >= b.split:
			_split(b)
			any = true
			continue
		if b.emit > 0.0 and b.age < 1.6:   # 只在前 1.6 秒洒火星，避免满屏
			b.emit_t -= dt
			if b.emit_t <= 0.0:
				b.emit_t = b.emit
				var n: Vector2 = b.vel.normalized().orthogonal()
				for s in [1.0, -1.0]:
					var em := raw(b.pos, n * s * 20.0, 0, 3)
					em.by = b.by
					em.acc = n * s * 30.0
					em.maxs = 60.0
		if b.pos.x < -12 or b.pos.x > right or b.pos.y < -12 or b.pos.y > low:
			b.dead = true
			any = true
			continue
		if alive:
			any = _touch(b, pp, phr, graze_r, inv, battle) or any
	if any:
		var keep := []
		for b: Bullet in list:
			if not b.dead:
				keep.append(b)
		list = keep
	_tick_lasers(dt, battle, pp, graze_r, alive)
	skin = {}
	_voice()
	queue_redraw()

## 一颗弹碰没碰到自机、擦没擦到；返回 true 表示可能有弹要拿掉
func _touch(b: Bullet, pp: Vector2, phr: float, graze_r: float, inv: bool, battle) -> bool:
	var d2: float = b.pos.distance_squared_to(pp)
	var hr: float = b.r + phr
	if inv:   # 无敌期间：碰到自机的子弹被擦掉
		if d2 < (b.r + 9.0) * (b.r + 9.0):
			b.dead = true
			_van(b)
			return true
	elif d2 < hr * hr:
		b.dead = true
		battle.rewind.hit = [b.pos, b.shape, b.col, b.by, b.vel, b.age * 5.0 if b.shape == 4 else (b.face + PI / 2.0 if b.shape in ROT_SHAPES else 0.0)]
		battle.player_hit(b.by)
		return true
	elif not b.grazed and d2 < (b.r + graze_r) * (b.r + graze_r):
		b.grazed = true
		battle.on_graze(b.pos)
		if G.has("reflect"):
			b.dead = true
		return true   # 擦弹的效果可能顺手消了别的弹
	return false

func _split(b: Bullet) -> void:
	b.dead = true
	var base := b.vel.angle()
	for i in b.split_n:
		var a := base if b.split_n == 1 else base - b.split_spread / 2.0 + b.split_spread * i / (b.split_n - 1)
		var c := raw(b.pos, Vector2.from_angle(a) * b.vel.length(), b.shape if b.split_depth > 0 else 0, b.col)
		c.by = b.by
		if b.split_depth > 0:
			c.split = b.split
			c.split_n = b.split_n
			c.split_spread = b.split_spread
			c.split_depth = b.split_depth - 1

func _tick_lasers(dt: float, battle, pp: Vector2, graze_r: float, alive: bool) -> void:
	for l: Laser in lasers:
		if l.t <= 0.0 and l.warn >= 0.3 and alive:   # 预告线亮起来：越早预告，声音拖得越长
			Au.sfx("charge", -13.0 + minf(5.0, l.width * 0.2), 0.0, clampf(0.55 / l.warn, 0.45, 1.5))
		if l.t < l.warn and l.t + dt >= l.warn and alive:
			Au.sfx("laser", -14.0 + minf(9.0, l.width * 0.35), 0.03, 1.15 - minf(0.4, l.width * 0.012))
		l.t += dt
		l.a += l.rot * dt
		if l.has_stop and ((l.rot > 0.0 and l.a >= l.stop_a) or (l.rot < 0.0 and l.a <= l.stop_a)):
			l.a = l.stop_a
			l.rot = 0.0
		if l.follow != null:
			if l.follow.dead:
				l.dead = true
				continue
			l.o = l.follow.pos
		if l.t > l.warn + l.life:
			l.dead = true
			continue
		if not alive or not l.active():
			continue
		var dir := Vector2.from_angle(l.a)
		var rel: Vector2 = pp - l.o
		var along: float = clampf(rel.dot(dir), 0.0, l.length)
		var dist: float = (rel - dir * along).length()
		var half: float = l.cur_w() * 0.35
		if dist < half + battle.player.hit_r():
			battle.rewind.hit = [pp, -1, l.col, l.by]
			battle.player_hit(l.by)
		elif dist < half + graze_r:
			l.graze_cd -= dt
			if l.graze_cd <= 0.0:
				l.graze_cd = 0.1
				battle.on_graze(l.o + dir * along)
	lasers = lasers.filter(func(l): return not l.dead)

func _draw() -> void:
	# 激光：预警线 → 实体
	for l: Laser in lasers:
		var end: Vector2 = l.o + Vector2.from_angle(l.a) * l.length
		var c: Color = COLORS[l.col]
		if l.t < l.warn:
			var k: float = l.t / l.warn
			draw_line(l.o, end, Color(c.r, c.g, c.b, 0.25 + 0.35 * k * (0.5 + 0.5 * sin(l.t * 30.0))), 1.0)
		else:
			var w: float = l.cur_w()
			draw_line(l.o, end, Color(c.r, c.g, c.b, 0.85), w)
			draw_line(l.o, end, Color(1, 1, 1, 0.95), w * 0.45)
	for v in vanish:
		var vk: float = v[3] / 0.25
		var vs := 16.0 * (1.0 + vk * 1.6)
		draw_texture_rect_region(_atlas, Rect2(v[0] - Vector2(vs, vs) / 2.0, Vector2(vs, vs)), Rect2(v[2] * 32, v[1] * 32, 32, 32), Color(1, 1, 1, 0.8 * (1.0 - vk)))
	var turned := false   # 少发几百条「复位」指令：只在真的转过之后才复位
	for b: Bullet in list:
		var sh: int = b.shape
		var turn: int = TURN[sh]   # 0 不转，1 朝着飞的方向，2 自己打转
		if turn != 0:
			draw_set_transform(b.pos, b.face + PI / 2.0 if turn == 1 else b.age * 5.0)
			turned = true
		elif turned:
			draw_set_transform(Vector2.ZERO)
			turned = false
		var src := Rect2(b.col * 32, sh * 32, 32, 32)
		if b.age >= 0.12 and sh != 9 and b.life <= 0.0:   # 大多数：原样画
			draw_texture_rect_region(_atlas, Rect2(-8.0, -8.0, 16.0, 16.0) if turn != 0 else Rect2(b.pos.x - 8.0, b.pos.y - 8.0, 16.0, 16.0), src)
			continue
		var s := 1.0
		var a := 1.0
		if b.age < 0.12:   # 出弹闪光：从大到小、从透明到实
			var k: float = b.age / 0.12
			s = 1.0 + (1.0 - k) * 1.4
			a = 0.35 + 0.65 * k
		var rect := Rect2(-8.0 * s, -8.0 * s, 16.0 * s, 16.0 * s)
		if sh == 9:   # 火苗一窜一窜的
			rect.size.y *= 1.08 + 0.14 * sin(b.age * 22.0 + b.pos.x)
		if b.life > 0.0 and b.life - b.age < 1.0:   # 快消失时闪烁
			a *= 0.45 + 0.55 * absf(sin(b.age * 14.0))
		if turn == 0:
			rect.position += b.pos
		draw_texture_rect_region(_atlas, rect, src, Color(1, 1, 1, a))

## 加法混合的柔光层：画在子弹下面，让弹幕看起来发光
class GlowLayer extends Node2D:
	var layer
	func _process(_dt: float) -> void:
		queue_redraw()
	func _draw() -> void:
		if G.lite >= 2:
			return
		var g := G.tex("glow", true)
		var tint: Array = COLORS.map(func(c): return Color(c.r, c.g, c.b, 0.33))
		for b: Bullet in layer.list:
			var rad: float = 10.0 if b.shape == 1 else 6.0
			if b.age < 0.15:
				rad *= 1.0 + (0.15 - b.age) * 8.0
			draw_texture_rect(g, Rect2(b.pos.x - rad, b.pos.y - rad, rad * 2, rad * 2), false, tint[b.col])
		for l in layer.lasers:
			if l.t >= l.warn:
				var end: Vector2 = l.o + Vector2.from_angle(l.a) * l.length
				var c2: Color = layer.COLORS[l.col]
				draw_line(l.o, end, Color(c2.r, c2.g, c2.b, 0.35), l.cur_w() * 2.6)
