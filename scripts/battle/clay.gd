class_name ClaySys
extends Node2D
## 埴轮系：陶做的小兵站在你身边，替你挡弹；挡够了就碎，碎片飞出去伤敌人，过一会儿重新捏好。由 FamSys 创建和驱动。

const CLAY := Color(0.95, 0.68, 0.45)
const REMOLD := 5.0      # 碎了以后几秒捏好
const SHARDS := 7        # 碎一次飞出几片
const BLOCK_R := 8.0     # 挡弹的范围
const HORSE_EAT := 5     # 骑兵一路最多撞掉几颗弹
## 站的位置（相对于你）：剑士在前面，弓兵在两边
const SPOT := {"clay": [Vector2(-13, -22), Vector2(13, -22), Vector2(0, -31), Vector2(-26, -14), Vector2(26, -14)],
	"clay_bow": [Vector2(-25, 2), Vector2(25, 2), Vector2(-36, -8), Vector2(36, -8)]}

var b
var figs := {"clay": [], "clay_bow": []}   # 每尊 {pos, hp, wait：还要捏几秒, cd, sw：挥剑的动作}
var horses := []   # {pos, dir, eat, mul, br, hit: {}, turned}
var rings := []    # 碎开的光圈 [pos, t]
var safe := 0.0    # 多久没被打中（「忠心」）
var _hits := 0

func setup(battle) -> void:
	b = battle

func _extra() -> int:
	return 1 if G.has("cl_epic") else 0

func loyal() -> float:
	return 1.0 + (minf(0.5, 0.1 * floorf(safe / 8.0)) if G.has("cl_loyal") else 0.0)

func _mult(id: String) -> float:
	return b.fams.mult() * b.fams.pw(id) * loyal()

func count(id: String) -> int:
	var w = G.weapon(id)
	return 0 if w == null else 2 + (1 if w.lv >= 2 and id == "clay" else 0) + _extra()

func tough(id: String) -> int:
	return (4 if G.br("clay") == 1 else 2) if id == "clay" else 1

func remold(id: String) -> float:
	return REMOLD * (0.6 if G.has("cl_fast") else 1.0) * (0.75 if id == "clay" and G.br("clay") == 1 else 1.0)

func alive() -> Array:
	return figs.clay.filter(func(f): return f.wait <= 0.0) + figs.clay_bow.filter(func(f): return f.wait <= 0.0)

# ---------------------------------------------------------------- 碎
## 碎片往上散开；n 片、每片 dmg
func burst(at: Vector2, k := 1.0, n := SHARDS) -> void:
	if G.has("cl_epic"):
		n = int(n * 1.6)
	var br0: bool = G.br("clay") == 0
	var opt := {"rot": true, "life": 1.8, "src": "clay_shard", "pierce": 1 if br0 else 0, "homing": 5.0 if G.pair("dollclay") else 1.2, "burn": 6.0 * G.dmg_now() if G.pair("kilnfire") else 0.0}
	for i in n:
		var a := -PI / 2.0 + (i - (n - 1) / 2.0) * (2.6 / maxf(1.0, n - 1))
		b.shots.spawn("clayshot", at, Vector2.from_angle(a) * randf_range(150.0, 200.0), 9.5 * k * b.fams.mult() * G.reso_mult("clay") * loyal() * (1.5 if br0 else 1.0), opt)
	rings.append([at, 0.0])
	b.fx.burst(at, CLAY, 9, 20.0)
	Au.sfx("shield_break", -13.0, 0.06, 1.35)
	G.run["clay_n"] = G.run.get("clay_n", 0) + 1
	if G.run.clay_n == 60:
		G.ach("clay60")
	if G.has("cl_bury"):
		b.add_bomb(0.025)
	if G.br("clay_bow") == 0:   # 同仇敌忾：有一尊碎了，弓兵一起放箭
		for f in figs.clay_bow:
			if f.wait <= 0.0:
				_volley(f, 3)
	if G.pair("magatama"):
		b.fams.yy_cnt = mini(b.fams.yy_cnt + 2, b.fams.yy_need() - 1)

func _break(f: Dictionary, id: String) -> void:
	f.wait = remold(id)
	burst(f.pos, 1.0 if id == "clay" else 0.75)

## 放符卡时（「窑变」）：站着的全部碎一次，然后所有的立刻捏好
func on_bomb() -> void:
	if not G.has("cl_kiln"):
		return
	for id in figs:
		for f in figs[id]:
			if f.wait <= 0.0:
				burst(f.pos)
			f.wait = 0.0
			f.hp = tough(id)

# ---------------------------------------------------------------- 骑兵
func charge(mul: float, br: int) -> void:
	var x: float = b.player.position.x
	for dx in ([-20.0, 0.0, 20.0] if br == 0 else [0.0]):
		horses.append({"pos": Vector2(clampf(x + dx, 8.0, G.FIELD_W - 8.0), b.field_h + 14.0 + absf(dx) * 0.5), "dir": -1.0, "eat": HORSE_EAT, "mul": mul * (0.6 if br == 0 else 1.0), "br": br, "hit": {}})
	Au.sfx("drum", -9.0, 0.05, 1.2)

func _tick_horses(dt: float) -> void:
	for h in horses:
		h.pos.y += h.dir * 240.0 * dt
		for bl: BulletLayer.Bullet in b.bullets.list:
			if h.eat > 0 and not bl.dead and bl.delay <= 0.0 and absf(bl.pos.x - h.pos.x) < 11.0 and absf(bl.pos.y - h.pos.y) < 12.0:
				bl.dead = true
				b.bullets._van(bl)
				h.eat -= 1
		b.dmg_src = "clay_horse"
		for e: EnemyLayer.Enemy in b.enemies.list:
			if not e.dead and e.pos.y > 0.0 and not h.hit.has(e.id) and absf(e.pos.x - h.pos.x) < 10.0 + e.radius and absf(e.pos.y - h.pos.y) < 12.0 + e.radius:
				h.hit[e.id] = true
				e.hurt(60.0 * h.mul * loyal(), b)
				b.fx.spark(e.pos, CLAY)
		if h.dir < 0.0 and h.pos.y < 14.0:
			if h.br == 1:   # 回马：掉头再冲一次
				h.dir = 1.0
				h.hit.clear()
				h.eat = HORSE_EAT
			else:
				h["gone"] = true
				burst(h.pos + Vector2(0, 14), 0.8, 5)
		elif h.dir > 0.0 and h.pos.y > b.field_h + 14.0:
			h["gone"] = true
	horses = horses.filter(func(h): return not h.has("gone"))

# ---------------------------------------------------------------- 每帧
func _volley(f: Dictionary, n: int) -> void:
	var e = b.shots.nearest(f.pos, b.enemies.list)
	if e == null or e.pos.y < 0.0:
		return
	var a: float = (e.pos - f.pos).angle()
	var w = G.weapon("clay_bow")
	var fire := 6.0 * G.dmg_now() if G.br("clay_bow") == 1 else 0.0
	for i in n:
		b.shots.spawn("clayarrow", f.pos + Vector2(0, -6), Vector2.from_angle(a + (i - (n - 1) / 2.0) * 0.13) * 290.0, (17.5 if w.lv < 2 else 25.0) * _mult("clay_bow"), {"rot": true, "pierce": 1, "src": "clay_bow", "burn": fire})

func tick(dt: float, play: bool) -> void:
	for r in rings:
		r[1] += dt
	rings = rings.filter(func(r): return r[1] < 0.3)
	if not horses.is_empty():
		_tick_horses(dt)
	if b.hits != _hits:
		_hits = b.hits
		safe = 0.0
	elif play:
		safe += dt
	var me: Vector2 = b.player.position
	for id in figs:
		var l: Array = figs[id]
		var n := count(id)
		while l.size() < n:
			l.append({"pos": me + SPOT[id][l.size()], "hp": tough(id), "wait": 0.0, "cd": 0.4 + 0.25 * l.size(), "sw": 0.0})
		while l.size() > n:
			l.pop_back()
		for i in l.size():
			var f: Dictionary = l[i]
			f.sw = maxf(0.0, f.sw - dt)
			f.pos = f.pos.lerp(me + SPOT[id][i], 1.0 - exp(-11.0 * dt))
			if f.wait > 0.0:
				f.wait -= dt
				if f.wait <= 0.0:
					f.hp = tough(id)
					b.fx.spark(f.pos, CLAY)
				continue
			if not play:
				continue
			f.cd -= dt
			if f.cd <= 0.0:
				if id == "clay_bow":
					f.cd = 0.72 / b.fams.rate(id)
					_volley(f, 1)
				else:   # 剑士：朝前挥出一道短短的剑气
					f.cd = 0.8 / b.fams.rate(id)
					f.sw = 0.2
					b.shots.spawn("swave", f.pos + Vector2(0, -8), Vector2(0, -230.0), (17.0 if G.weapon("clay").lv < 2 else 19.0) * _mult("clay"), {"rot": true, "life": 0.95, "pierce": 1, "src": "clay"})
	if play:   # 挡弹：只看人附近的弹
		var up := alive()
		if not up.is_empty():
			for bl: BulletLayer.Bullet in b.bullets.list:
				if bl.dead or bl.delay > 0.0 or bl.pos.distance_squared_to(me) > 3600.0:
					continue
				for f in up:
					if f.hp > 0 and bl.pos.distance_squared_to(f.pos) < BLOCK_R * BLOCK_R:
						bl.dead = true
						b.bullets._van(bl)
						f.hp -= 1
						break
			for id in figs:
				for f in figs[id]:
					if f.wait <= 0.0 and f.hp <= 0:
						_break(f, id)
	queue_redraw()

# ---------------------------------------------------------------- 绘制
func _draw() -> void:
	for r in rings:
		var k: float = r[1] / 0.3
		draw_arc(r[0], 6.0 + 14.0 * k, 0, TAU, 20, Color(CLAY, 0.8 * (1.0 - k)), 1.5)
	for id in figs:
		var tx: Texture2D = G.tex("cl_sword" if id == "clay" else "cl_bow")
		var sz: Vector2 = tx.get_size()
		for f in figs[id]:
			if f.wait > 0.0:   # 正在捏：从脚往上长出来
				var q: float = clampf(1.0 - f.wait / remold(id), 0.0, 1.0)
				var hh := sz.y * q
				draw_texture_rect_region(tx, Rect2(f.pos.x - sz.x / 2.0, f.pos.y + sz.y / 2.0 - hh, sz.x, hh), Rect2(0, tx.get_height() * (1.0 - q), tx.get_width(), tx.get_height() * q), Color(1, 1, 1, 0.35))
				continue
			var cr: bool = f.hp < tough(id)
			draw_set_transform(f.pos, -0.35 * f.sw / 0.2, Vector2.ONE)
			draw_texture_rect(tx, Rect2(-sz / 2.0, sz), false, Color(1, 0.86, 0.8, 0.8) if cr else Color(1, 1, 1, 0.9))
			draw_set_transform(Vector2.ZERO)
			if cr:   # 裂缝
				draw_polyline(PackedVector2Array([f.pos + Vector2(-2, -4), f.pos + Vector2(1, -1), f.pos + Vector2(-1, 2), f.pos + Vector2(2, 5)]), Color(0.3, 0.15, 0.12), 1.0)
	for h in horses:
		var t2: Texture2D = G.tex("cl_horse")
		var s2: Vector2 = t2.get_size()
		var hop := absf(sin(b.t_now * 18.0)) * 2.5
		draw_set_transform(h.pos + Vector2(0, -hop), 0.0, Vector2(1, 1.0 if h.dir < 0.0 else -1.0))
		draw_texture_rect(t2, Rect2(-s2 / 2.0, s2), false)
		draw_set_transform(Vector2.ZERO)
		for i in 3:
			draw_circle(h.pos + Vector2(sin(b.t_now * 23.0 + i * 2.1) * 6.0, -h.dir * (12.0 + i * 5.0)), 2.6 - i * 0.6, Color(0.85, 0.72, 0.58, 0.5 - i * 0.13))
