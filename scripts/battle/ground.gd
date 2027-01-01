class_name Ground
extends Node2D
## 地利（v0.98）：每个地方自己的机关，只在普通战斗里出现，而且只帮忙、不伤人。站进去、碰一下，或者用子弹打它。
## 同一个地方永远是同一种，所以选哪条路也是在选机关。有小插曲的那一场不放，免得场上东西太多。
## 秘符「地脉涌动」让精英和 Boss 战也有；「借地生风」、宝具「风水罗盘」也看这里。

## name、desc（地图的「路况」里能看）、kind、同时有几个、贴图、颜色
## kind：zone 站在圈里 / touch 碰一下 / shoot 打它（站在旁边也算） / 其他各写各的
const LIST := {
	"lake": {"name": "浮冰", "desc": "湖面的冰块慢慢漂过，会替你挡住敌弹。碎掉的时候，周围的敌弹也一起碎", "kind": "floe", "tex": "gd_floe", "col": Color(0.7, 0.93, 1.0)},
	"forest": {"name": "爆裂蘑菇", "desc": "碰一下蘑菇，它会喷出一圈星星", "kind": "touch", "n": 3, "tex": "gd_shroom", "col": Color(1.0, 0.7, 0.45)},
	"garden": {"name": "蔷薇花丛", "desc": "站在花丛里，伤害 +35%", "kind": "zone", "r": 27.0, "tex": "gd_rose", "col": Color(1.0, 0.5, 0.62)},
	"village": {"name": "没点的灯笼", "desc": "打中它，或者待在旁边，灯笼就会亮起来，朝敌人吐一阵火", "kind": "shoot", "tex": "gd_lantern", "col": Color(1.0, 0.7, 0.35)},
	"rendaino": {"name": "迷路的鬼火", "desc": "碰到的鬼火会跟着你走，每一团替你挡 1 发敌弹", "kind": "touch", "n": 3, "tex": "gd_wisp", "col": Color(0.6, 0.8, 1.0)},
	"temple": {"name": "梵钟", "desc": "打中它，或者待在旁边，钟就会响。钟声把一大圈敌弹震散，符卡槽 +0.15 格", "kind": "shoot", "tex": "gd_bell", "col": Color(1.0, 0.85, 0.5)},
	"yama": {"name": "上升气流", "desc": "站在气流里，伤害 +25%；落进气流的敌弹会变慢", "kind": "draft", "tex": "gd_leaf", "col": Color(0.7, 1.0, 0.75)},
	"mansion": {"name": "窗里的月光", "desc": "站在窗子投下的月光里，符卡槽会慢慢充满", "kind": "zone", "r": 25.0, "tex": "gd_window", "col": Color(1.0, 0.45, 0.5)},
	"cellar": {"name": "上锁的魔导书", "desc": "打中它，或者待在旁边，锁就会松开，书页自己飞出去找敌人", "kind": "shoot", "tex": "gd_book", "col": Color(0.8, 0.6, 1.0)},
	"hakugyoku": {"name": "幽灵蝶", "desc": "碰一下蝴蝶，它就飞去找敌人", "kind": "touch", "n": 4, "tex": "gd_butterfly", "col": Color(1.0, 0.72, 0.9)},
	"moriya": {"name": "风里的绘马", "desc": "碰到绘马会灵验一件事：零钱、灵力、符卡槽，或者清掉周围的敌弹", "kind": "touch", "n": 2, "tex": "gd_ema", "col": Color(0.6, 1.0, 0.7)},
	"under": {"name": "间歇泉", "desc": "脚下冒热气的地方，一会儿会喷出热水：烫伤那一列的敌人，也冲掉那一列的敌弹。你自己不会受伤", "kind": "vent", "tex": "gd_vent", "col": Color(1.0, 0.6, 0.35)},
	"cave": {"name": "龙珠矿脉", "desc": "打中它，或者待在旁边，矿石就会裂开，掉出零钱和灵力", "kind": "shoot", "tex": "gd_ore", "col": Color(0.7, 0.9, 1.0)},
	"bamboo": {"name": "发光的竹子", "desc": "打中它，或者待在旁边，竹子就会断成两截，朝左右飞出去，扫掉这一排的敌弹", "kind": "shoot", "tex": "gd_bamboo", "col": Color(0.65, 1.0, 0.6)},
	"moon": {"name": "低重力", "desc": "飘进圈里的敌弹会慢一半", "kind": "zone", "r": 40.0, "tex": "gd_crater", "col": Color(0.75, 0.8, 1.0)},
	"beast": {"name": "霓虹灯", "desc": "左右两边的招牌轮流亮，每 5 秒换一次。站在亮着的那一边，伤害 +30%", "kind": "neon", "tex": "gd_neon", "col": Color(1.0, 0.4, 0.5)},
	"gap": {"name": "成对的隙间", "desc": "碰到一个，就从另一个出来，出来以后有一小会儿无敌", "kind": "portal", "n": 2, "tex": "gd_gap", "col": Color(0.85, 0.6, 1.0)},
	"backdoor": {"name": "四季的门", "desc": "推开门，会吹出一个季节：春天清掉周围的敌弹，夏天伤害 +40%（5 秒），秋天掉零钱，冬天让敌弹变慢（2.5 秒）", "kind": "touch", "n": 1, "tex": "gd_door", "col": Color(1.0, 0.8, 0.4)},
	"castle": {"name": "掉落的小槌", "desc": "捡起来会变小 6 秒：判定点小一半，伤害 +20%", "kind": "touch", "n": 1, "tex": "gd_mallet", "col": Color(1.0, 0.85, 0.45)},
}
const FIRST := 5.0      # 开打多久后第一次出现
const GAP := 6.5        # 上一批消失后隔多久再来
const LIFE := 13.0
const NEED := 24.0      # 打中多少下（站在旁边：每秒算 12 下）
const FLOE_HP := 20
const NEON_T := 5.0

var b
var id := ""
var d := {}
var t := 0.0
var cd := FIRST
var life := LIFE
var gap := GAP
var wind_t := 0.0        # 秘符「借地生风」还剩几秒
var os := []             # 场上的机关：{p 位置, t 出现多久, k 打了多少, v 速度, on 触发后过了多久（-1 = 还没有）}
var used := 0            # 这一场用到几次
var wisps := 0           # 跟着的鬼火
var small_t := 0.0       # 小槌：变小还剩几秒
var summer_t := 0.0
var lamp_cd := 0.0
var _port_cd := 0.0
var _note := false

func setup(battle) -> void:
	b = battle
	if b.trial != null or not G.practice.is_empty() or b.raid.id != "" or G.off("ground") or G.is_extra():
		return
	if (b.kind != "battle" or b.boss_override != "" or G.run.has("rush")) and not G.has("g_more"):
		return
	id = G.chap(G.run.chapter).bg
	if not LIST.has(id):
		id = ""
		return
	d = LIST[id].duplicate()
	if G.has("compass"):
		life += 5.0
		gap = GAP * 0.5
		cd = FIRST * 0.5
		if d.has("r"):
			d.r *= 1.35

func _exit_tree() -> void:
	G.ground = 0.0

## 地图用：这个地方的机关写成一句
static func line(bg: String) -> String:
	return "地利「%s」：%s" % [LIST[bg].name, LIST[bg].desc] if LIST.has(bg) else ""

func _put(p: Vector2, v := Vector2.ZERO) -> void:
	os.append({"p": p, "t": 0.0, "k": 0.0, "v": v, "on": -1.0, "ph": randf() * TAU})

func _spawn() -> void:
	var w := G.FIELD_W
	var h: float = b.field_h
	match d.kind:
		"zone":
			_put(Vector2(randf_range(38.0, w - 38.0), h * randf_range(0.6, 0.8)))
		"touch":
			var n: int = d.n
			for i in n:   # 每个占一格宽度，不会叠在一起
				var cw := (w - 36.0) / n
				_put(Vector2(18.0 + cw * (i + randf_range(0.25, 0.75)), h * randf_range(0.5, 0.8)))
		"shoot":
			var side := id == "cave"
			_put(Vector2((14.0 if randf() < 0.5 else w - 14.0) if side else randf_range(34.0, w - 34.0), h * randf_range(0.36, 0.5)))
		"floe":
			var s := 1.0 if randf() < 0.5 else -1.0
			_put(Vector2(w / 2.0 - s * (w / 2.0 + 22.0), h * randf_range(0.5, 0.62)), Vector2(s * 19.0, 0))
		"draft":
			_put(Vector2(randf_range(30.0, w - 30.0), h * 0.5))
		"vent":
			_put(Vector2(clampf(b.player.position.x, 16.0, w - 16.0), h - 14.0))
		"neon":
			_put(Vector2(0.0 if randf() < 0.5 else 1.0, 0))
		"portal":
			_put(Vector2(randf_range(20.0, w * 0.3), h * randf_range(0.5, 0.85)))
			_put(Vector2(randf_range(w * 0.7, w - 20.0), h * randf_range(0.5, 0.85)))
	Au.sfx("card", -14.0, 0.0, 0.8)
	if not _note:   # 每个地方第一次碰到时说明一次
		_note = true
		if not G.bot and not G.meta.tips.has("all") and not G.meta.tips.has("gd_" + id):
			G.meta.tips["gd_" + id] = true
			G.save_meta()
			G.main.hint("%s：%s" % [d.name, d.desc])

func _use(o: Dictionary, say := "") -> void:
	used += 1
	if G.has("g_use"):
		wind_t = 7.0
		b.add_bomb(0.2)
	if say != "":
		b.fx.text(o.p + Vector2(0, -16), say, d.col)
	if G.bot:
		return
	var m: Dictionary = G.meta.get_or_add("gds", {})
	if not m.has(id):
		m[id] = 1
		G.ach("gd1")
		if m.size() >= 12:
			G.ach("gd12")
		G.save_meta()

func tick(dt: float) -> void:
	G.ground = 0.0
	small_t = maxf(0.0, small_t - dt)
	summer_t = maxf(0.0, summer_t - dt)
	b.player.small = small_t > 0.0
	if small_t > 0.0:
		G.ground += 0.2
	if summer_t > 0.0:
		G.ground += 0.4
	if wind_t > 0.0:
		wind_t -= dt
		G.ground += 0.25
	if id == "":
		return
	t += dt
	queue_redraw()
	if wisps > 0:
		_guard()
	if b.state != "play":
		return
	_port_cd -= dt
	if os.is_empty():
		cd -= dt
		if cd <= 0.0:
			_spawn()
		return
	for o in os:
		o.t += dt
		if o.on >= 0.0:
			o.on += dt
		call("_t_" + d.kind, o, dt)
	os = os.filter(func(o): return not o.has("gone"))
	if os.is_empty():
		cd = gap

func _old(o: Dictionary) -> void:
	if o.t > life and o.on < 0.0:
		o["gone"] = true

func _t_zone(o: Dictionary, dt: float) -> void:
	_old(o)
	var r: float = d.r
	if id == "moon":
		for bl: BulletLayer.Bullet in b.bullets.list:
			if not bl.dead and bl.delay <= 0.0 and bl.pos.distance_squared_to(o.p) < r * r:
				bl.pos -= bl.vel * dt * 0.5
				if o.k == 0.0:
					o.k = 1.0
					_use(o)
		return
	if o.p.distance_squared_to(b.player.position) > r * r:
		return
	if o.k == 0.0:
		_use(o)
	o.k += dt
	if id == "garden":
		G.ground += 0.35
	else:
		b.add_bomb(0.11 * dt)

func _t_touch(o: Dictionary, dt: float) -> void:
	_old(o)
	if id == "hakugyoku":
		o.p += Vector2(cos(o.t * 1.1 + o.ph) * 13.0, sin(o.t * 1.7 + o.ph) * 9.0) * dt
	var reach := 22.0 if G.has("magnet") else 15.0
	if o.p.distance_squared_to(b.player.position) > reach * reach:
		return
	o["gone"] = true
	Au.sfx("power", -5.0)
	b.fx.burst(o.p, d.col, 12, 26.0)
	var m := G.dmg_now()
	match id:
		"forest":
			_use(o)
			for i in 12:
				b.shots.spawn("star", o.p, Vector2.from_angle(TAU * i / 12.0) * 210.0, 9.0 * m, {"pierce": 1, "homing": 1.5, "src": "ground"})
			b.bullets.clear_near(o.p, 34.0, b.fx)
		"rendaino":
			wisps = mini(3, wisps + 1)
			_use(o, "跟上来了")
		"hakugyoku":
			_use(o)
			for i in 3:
				b.shots.spawn("bat", o.p, Vector2.from_angle(-PI / 2.0 + (i - 1) * 0.7) * 170.0, 11.0 * m, {"homing": 7.0, "src": "ground"})
		"moriya":
			match randi() % 4:
				0:
					b.items.drop_coins(o.p, 5)
					_use(o, "财运")
				1:
					b.items.drop_power(o.p, 2)
					_use(o, "武运")
				2:
					b.add_bomb(0.35)
					_use(o, "符卡槽 +0.35 格")
				3:
					b.bullets.clear_near(o.p, 90.0, b.fx)
					_use(o, "除厄")
		"backdoor":
			match randi() % 4:
				0:
					b.bullets.clear_near(o.p, 100.0, b.fx)
					_use(o, "春")
				1:
					summer_t = 5.0
					_use(o, "夏")
				2:
					b.items.drop_coins(o.p, 7)
					_use(o, "秋")
				3:
					b.freeze_bullets(2.5)
					_use(o, "冬")
		"castle":
			small_t = 6.0
			_use(o, "变小了")

func _t_shoot(o: Dictionary, dt: float) -> void:
	_old(o)
	if o.on >= 0.0:
		_t_shot(o, dt)
		return
	var near := 0
	for s in b.shots.list:
		if s.pos.distance_squared_to(o.p) < 196.0:
			near += 1
	o.k += minf(4.0, near) * dt * 15.0
	if o.p.distance_squared_to(b.player.position) < 676.0:
		o.k += dt * 12.0
	if o.k < NEED:
		return
	o.on = 0.0
	b.fx.burst(o.p, d.col, 16, 34.0)
	_use(o)
	match id:
		"temple":
			Au.sfx("bell", 0.0)
			b.add_bomb(0.15)
		"cellar":
			Au.sfx("card", -4.0)
			for i in 9:
				b.shots.spawn("amulet", o.p, Vector2.from_angle(TAU * i / 9.0) * 150.0, 10.0 * G.dmg_now(), {"homing": 6.0, "rot": true, "src": "ground"})
		"cave":
			Au.sfx("kill", -2.0)
			b.items.drop_coins(o.p, 6)
			b.items.drop_power(o.p, 1)
		_:
			Au.sfx("slash" if id == "bamboo" else "power", -4.0)

## 打开以后还要过一会儿才完的几种
func _t_shot(o: Dictionary, dt: float) -> void:
	match id:
		"temple":
			var r: float = 100.0 * minf(1.0, o.on / 0.6)
			for bl: BulletLayer.Bullet in b.bullets.list:
				if not bl.dead and absf(bl.pos.distance_to(o.p) - r) < 9.0:
					bl.dead = true
					b.bullets._van(bl)
			if o.on > 0.7:
				o["gone"] = true
		"bamboo":
			var x: float = o.on * 320.0
			for bl: BulletLayer.Bullet in b.bullets.list:
				if not bl.dead and absf(bl.pos.y - o.p.y) < 15.0 and absf(absf(bl.pos.x - o.p.x) - x) < 14.0:
					bl.dead = true
					b.bullets._van(bl)
			for e: EnemyLayer.Enemy in b.enemies.list:
				if not e.dead and absf(e.pos.y - o.p.y) < 12.0 + e.radius and absf(absf(e.pos.x - o.p.x) - x) < 10.0:
					b.dmg_src = "ground"
					e.hurt(160.0 * dt * G.dmg_now(), b)
			if x > G.FIELD_W:
				o["gone"] = true
		"village":
			lamp_cd -= dt
			if lamp_cd <= 0.0 and b.enemies.alive() > 0:
				lamp_cd = 0.32
				b.shots.spawn("fire", o.p, Vector2(randf_range(-60, 60), -190.0), 9.0 * G.dmg_now(), {"burn": 5.0 * G.dmg_now(), "homing": 6.0, "rot": true, "src": "ground"})
			if o.on > 6.0:
				o["gone"] = true
		_:
			o["gone"] = true

func _t_floe(o: Dictionary, dt: float) -> void:
	o.p += o.v * dt
	for bl: BulletLayer.Bullet in b.bullets.list:
		if not bl.dead and absf(bl.pos.x - o.p.x) < 21.0 and absf(bl.pos.y - o.p.y) < 9.0:
			bl.dead = true
			b.bullets._van(bl)
			o.k += 1.0
	if o.k >= FLOE_HP:
		o["gone"] = true
		Au.sfx("ice", -3.0)
		b.fx.burst(o.p, d.col, 22, 48.0)
		b.bullets.clear_near(o.p, 56.0, b.fx)
		_use(o)
	elif o.p.x < -24.0 or o.p.x > G.FIELD_W + 24.0:
		o["gone"] = true

func _t_draft(o: Dictionary, dt: float) -> void:
	_old(o)
	for bl: BulletLayer.Bullet in b.bullets.list:
		if not bl.dead and absf(bl.pos.x - o.p.x) < 19.0 and bl.vel.y > 0.0:
			bl.pos.y -= bl.vel.y * dt * 0.4
	if absf(b.player.position.x - o.p.x) < 19.0:
		G.ground += 0.25
		if o.k == 0.0:
			_use(o)
		o.k += dt

const VENT_WARN := 1.4
func _t_vent(o: Dictionary, dt: float) -> void:
	if o.t < VENT_WARN:
		return
	if o.on < 0.0:
		o.on = 0.0
		Au.sfx("laser", -8.0, 0.0, 0.6)
	b.dmg_src = "ground"
	for e: EnemyLayer.Enemy in b.enemies.list:
		if not e.dead and absf(e.pos.x - o.p.x) < 13.0 + e.radius:
			e.hurt(70.0 * dt * G.dmg_now(), b)
			if o.k == 0.0:
				o.k = 1.0
				_use(o)
	for bl: BulletLayer.Bullet in b.bullets.list:
		if not bl.dead and absf(bl.pos.x - o.p.x) < 14.0:
			bl.dead = true
			b.bullets._van(bl)
	if o.on > 1.3:
		o["gone"] = true

func _t_neon(o: Dictionary, dt: float) -> void:
	o.k += dt
	if o.k >= NEON_T:
		o.k = 0.0
		o.p.x = 1.0 - o.p.x
		o.erase("u")
		Au.sfx("card", -14.0, 0.0, 1.4)
	if (b.player.position.x > G.FIELD_W / 2.0) == (o.p.x > 0.5):
		G.ground += 0.3
		if not o.has("u"):
			o["u"] = true
			_use(o)

func _t_portal(o: Dictionary, _dt: float) -> void:
	if o.t > life + 4.0:
		o["gone"] = true
	var pl = b.player
	if _port_cd > 0.0 or o.p.distance_squared_to(pl.position) > 144.0:
		return
	for q in os:
		if q != o:
			b.fx.burst(o.p, d.col, 12, 24.0)
			pl.position = q.p
			pl.invuln = maxf(pl.invuln, 0.7)
			_port_cd = 1.6
			b.fx.burst(q.p, d.col, 12, 24.0)
			Au.sfx("door", -5.0, 0.0, 1.3)
			_use(q)
			return

## 跟着的鬼火：绕着自机转，碰到敌弹就一起消失
func _wisp_pos(i: int) -> Vector2:
	return b.player.position + Vector2.from_angle(t * 2.6 + TAU * i / 3.0) * 15.0

func _guard() -> void:
	for bl: BulletLayer.Bullet in b.bullets.list:
		if wisps <= 0:
			return
		if not bl.dead and bl.pos.distance_squared_to(b.player.position) < 169.0:
			bl.dead = true
			b.bullets._van(bl)
			wisps -= 1
			b.fx.burst(_wisp_pos(wisps), d.col, 8, 16.0)

## —— 画 ——
func _draw() -> void:
	if id == "":
		return
	var tx := G.tex(d.tex)
	var sz := tx.get_size()
	var c: Color = d.col
	for i in wisps:
		draw_texture(tx, _wisp_pos(i) - sz / 2.0, Color(1, 1, 1, 0.9))
	for o in os:
		var a: float = minf(1.0, o.t * 2.5)
		if o.t > life - 2.0 and o.on < 0.0 and d.kind != "neon" and d.kind != "floe" and d.kind != "portal":   # 快没了就闪
			a *= 0.55 + 0.45 * absf(sin(o.t * 7.0))
		var p: Vector2 = o.p
		match d.kind:
			"zone":
				var on: bool = p.distance_squared_to(b.player.position) < d.r * d.r
				draw_circle(p, d.r, Color(c, (0.16 if on else 0.09) * a))
				draw_arc(p, d.r, 0, TAU, 40, Color(c, (0.75 if on else 0.4) * a), 1.0)
				if id == "garden":
					for i in 7:
						var q: Vector2 = p + Vector2.from_angle(TAU * i / 7.0 + o.ph) * (d.r - 5.0)
						draw_texture(tx, q - sz / 2.0, Color(1, 1, 1, 0.8 * a))
				else:
					draw_texture(tx, p - sz / 2.0, Color(1, 1, 1, 0.5 * a))
			"touch":
				var bob := Vector2(0, sin(o.t * 2.4 + o.ph) * 2.0)
				draw_circle(p + bob, 13.0, Color(c, 0.13 * a))
				draw_texture(tx, p + bob - sz / 2.0, Color(1, 1, 1, a))
			"shoot":
				_draw_shoot(o, tx, sz, a)
			"floe":
				draw_texture(tx, p + Vector2(0, sin(o.t * 1.6)) - sz / 2.0, Color(1, 1, 1, 0.92 - 0.4 * o.k / FLOE_HP))
				for i in int(o.k / FLOE_HP * 5.0):   # 裂纹
					draw_line(p + Vector2(-13 + i * 7, -5), p + Vector2(-9 + i * 5, 5), Color(0.25, 0.45, 0.7, 0.8), 0.8)
			"draft":
				var on2: bool = absf(b.player.position.x - p.x) < 19.0
				draw_rect(Rect2(p.x - 19, 0, 38, b.field_h), Color(c, (0.17 if on2 else 0.1) * a))
				for i in 9:
					var y: float = fposmod(i * b.field_h / 9.0 - o.t * 95.0, b.field_h)
					var q2 := Vector2(p.x + sin(i * 2.3 + o.t * 2.0) * 13.0, y)
					if i % 3 == 0:
						draw_set_transform(q2, o.t * 3.0 + i)
						draw_texture(tx, -sz / 2.0, Color(1, 1, 1, 0.6 * a))
						draw_set_transform(Vector2.ZERO)
					else:
						draw_line(q2, q2 + Vector2(0, 14), Color(c, 0.35 * a), 1.0)
			"vent":
				_draw_vent(o, tx, sz)
			"neon":
				var w2 := G.FIELD_W / 2.0
				var fl: float = 1.0 if o.k < NEON_T - 1.0 else 0.5 + 0.5 * absf(sin(o.k * 12.0))
				draw_rect(Rect2(p.x * w2, 0, w2, b.field_h), Color(c, 0.11 * a * fl))
				for k in 2:
					var lit: bool = (p.x > 0.5) == (k == 1)
					var sp := Vector2(11.0 if k == 0 else G.FIELD_W - 11.0, b.field_h * 0.46)
					draw_texture(tx, sp - sz / 2.0, Color(1, 1, 1, a * fl) if lit else Color(0.35, 0.35, 0.45, 0.7 * a))
			"portal":
				var k2 := 0.35 if _port_cd > 0.0 else 1.0
				draw_circle(p, 13.0, Color(c, 0.15 * a))
				draw_set_transform(p, 0.0, Vector2(1.0, 0.92 + 0.08 * sin(o.t * 3.0)))
				draw_texture(tx, -sz / 2.0, Color(1, 1, 1, a * k2))
				draw_set_transform(Vector2.ZERO)
	if small_t > 0.0:
		draw_arc(b.player.position, 11.0, -PI / 2.0, -PI / 2.0 + TAU * small_t / 6.0, 24, Color(c, 0.7), 1.2)
	if summer_t > 0.0:
		draw_arc(b.player.position, 11.0, -PI / 2.0, -PI / 2.0 + TAU * summer_t / 5.0, 24, Color(c, 0.7), 1.2)

func _draw_shoot(o: Dictionary, tx: Texture2D, sz: Vector2, a: float) -> void:
	var c: Color = d.col
	var p: Vector2 = o.p
	if o.on < 0.0:
		var k: float = o.k / NEED
		draw_texture(tx, p + Vector2(sin(o.t * 40.0) * k, 0) - sz / 2.0, Color(1, 1, 1, a) if id != "village" else Color(0.6 + 0.4 * k, 0.6 + 0.4 * k, 0.7 + 0.3 * k, a))
		if k > 0.0:
			draw_arc(p, 16.0, -PI / 2.0, -PI / 2.0 + TAU * k, 28, Color(c, 0.85 * a), 1.4)
		return
	match id:
		"temple":
			var r: float = 100.0 * minf(1.0, o.on / 0.6)
			draw_texture(tx, p - sz / 2.0, Color(1, 1, 1, 1.0 - o.on))
			for i in 3:
				draw_arc(p, maxf(1.0, r - i * 7.0), 0, TAU, 56, Color(c, 0.7 - i * 0.2), 2.0 - i * 0.5)
		"bamboo":
			for s in [-1.0, 1.0]:
				draw_set_transform(p + Vector2(s * o.on * 320.0, 0), s * (PI / 2.0 + o.on * 14.0))
				draw_texture(tx, -sz / 2.0, Color.WHITE)
			draw_set_transform(Vector2.ZERO)
			draw_line(p - Vector2(o.on * 320.0, 0), p + Vector2(o.on * 320.0, 0), Color(c, 0.35), 5.0)
		"village":
			var g := 20.0 + 2.0 * sin(o.on * 9.0)
			draw_circle(p, g, Color(c, 0.16))
			draw_circle(p, g * 0.6, Color(c, 0.22))
			draw_texture(tx, p - sz / 2.0, Color(1.15, 1.1, 1.0, minf(1.0, (6.0 - o.on) * 2.0)))

func _draw_vent(o: Dictionary, tx: Texture2D, sz: Vector2) -> void:
	var c: Color = d.col
	var x: float = o.p.x
	if o.on < 0.0:
		var k: float = o.t / VENT_WARN
		draw_rect(Rect2(x - 13, 0, 26, b.field_h), Color(c, 0.05 + 0.07 * k * absf(sin(o.t * 14.0))))
		for i in 5:
			var y: float = o.p.y - fposmod(o.t * 40.0 + i * 13.0, 60.0)
			draw_circle(Vector2(x + sin(i * 2.0 + o.t * 5.0) * 6.0, y), 2.0 + i % 3, Color(1, 1, 1, 0.22 * k))
	else:
		var e: float = minf(1.0, o.on * 6.0) * minf(1.0, (1.3 - o.on) * 5.0)
		draw_rect(Rect2(x - 13 * e, 0, 26 * e, b.field_h), Color(1.0, 0.75, 0.6, 0.42))
		draw_rect(Rect2(x - 7 * e, 0, 14 * e, b.field_h), Color(1.0, 0.95, 0.9, 0.5))
		for i in 12:
			var y2: float = b.field_h - fposmod(o.on * 420.0 + i * 37.0, b.field_h)
			draw_circle(Vector2(x + sin(i * 1.9 + o.on * 11.0) * 11.0, y2), 2.0 + i % 3, Color(1, 1, 1, 0.45 * e))
	draw_texture(tx, o.p - sz / 2.0, Color.WHITE)
