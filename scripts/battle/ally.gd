class_name AllyLayer
extends Node2D
## 同行者（见 core/allies.gd）：跟在自机旁边，自己开火，隔一会儿使一次本事。不会被弹，也不挡视线。
var battle
var id := ""
var d := {}
var pos := Vector2.ZERO
var side := 1.0
var t := 0.0
var cd := 0.6
var sk := 2.5        # 本事的倒数
var k := 1.0         # 伤害倍率：跟着章节的敌人体力走
var guard := 4       # 美铃还能挡几发
var dash := 0.0      # 妖梦冲出去的剩余时间
var dash_to := Vector2.ZERO
var say := ""
var say_t := 0.0
var beam := 0.0      # 魔理沙的光柱：前 0.45 秒是预告线
var beam_x := 0.0
var torch := 0.0     # 皮丝的火把还亮多久
var souls := 0       # 燐：这段时间打倒了几个
var seen_k := 0      # 燐：上次看的时候，这场一共打倒了几个
const TURF_R := 42.0
var turf := Vector2.ZERO   # 合欢：地盘在哪、还留多久
var turf_t := 0.0
var ufo := Vector2.ZERO    # 鵺：飞碟在哪、往哪边飞（0 是没有）、收了几颗弹
var ufo_v := 0.0
var ufo_n := 0
var plates := []           # 布都：立着的盘子 [位置, 还能挡几颗, 剩余时间]
var path_t := 0.0          # 神子：让开的路还亮多久
var path_x := 0.0
var step := 0        # 勇仪：走到第几步
var rock := []             # 天子：要石 [位置, 剩余秒数, 挡了几颗]
var mask := -1             # 心：现在戴着哪张面（0 怒 1 哀 2 喜）
var pulse := 0.0     # 使出本事时的圆环

func setup(b, who: String) -> void:
	battle = b
	id = who
	d = Allies.LIST[who]
	k = 1.6 * pow(1.55, G.depth()) * (1.0 + G.run.floor * 0.05)
	pos = b.player.position + Vector2(24, 60)
	say = d.start[randi() % d.start.size()]
	say_t = 2.2
	if id == "sanae" and G.run.shield <= 0:
		G.run.shield = 1

func shot(kind: String, v: Vector2, dmg: float, opts := {}) -> void:
	battle.shots.spawn(kind, pos + Vector2(0, -6), v, dmg * k, opts).src = "ally"

func near():
	var best = null
	for e: EnemyLayer.Enemy in battle.enemies.list:
		if not e.dead and e.pos.y > -4.0 and (best == null or e.pos.distance_squared_to(pos) < best.pos.distance_squared_to(pos)):
			best = e
	return best

func tick(dt: float) -> void:
	t += dt
	say_t -= dt
	torch = maxf(0.0, torch - dt)
	G.torch_on = torch > 0.0
	pulse -= dt
	queue_redraw()
	var pp: Vector2 = battle.player.position
	if dash > 0.0:
		dash -= dt
		pos = pos.lerp(dash_to, minf(1.0, dt * 22.0))
		for bl: BulletLayer.Bullet in battle.bullets.list:
			if not bl.dead and bl.pos.distance_squared_to(pos) < 484.0:
				bl.dead = true
				battle.fx.spark(bl.pos, d.col)
	else:
		if pp.x > G.FIELD_W - 34.0:
			side = -1.0
		elif pp.x < 34.0:
			side = 1.0
		var to := pp + (Vector2(0, -26) if id == "meiling" else Vector2(side * 25.0, 9.0))
		pos = pos.lerp(to, minf(1.0, dt * 6.0))
	if beam > 0.0:
		beam -= dt
		if beam <= 0.45:
			battle.dmg_src = "ally"
			for en: EnemyLayer.Enemy in battle.enemies.list:
				if not en.dead and en.pos.y < pos.y and absf(en.pos.x - beam_x) < 11.0 + en.radius:
					en.hurt(85.0 * k * dt, battle)
	if battle.state != "play":
		return
	var e = near()
	if id == "meiling" and guard > 0:
		for bl: BulletLayer.Bullet in battle.bullets.list:
			if guard > 0 and not bl.dead and bl.pos.distance_squared_to(pos) < 169.0:
				bl.dead = true
				guard -= 1
				battle.fx.spark(bl.pos, d.col)
	if id == "aunn" and guard > 0:   # 只看侧面和后面
		for bl: BulletLayer.Bullet in battle.bullets.list:
			var ob: Vector2 = bl.pos - pp
			if guard > 0 and not bl.dead and bl.delay <= 0.0 and ob.y > -4.0 and ob.length_squared() < 324.0 and bl.vel.dot(ob) < 0.0:
				bl.dead = true
				guard -= 1
				battle.fx.spark(bl.pos, d.col)
	if turf_t > 0.0:   # 山姥的地盘：进来的敌弹只有六成快
		turf_t -= dt
		for bl: BulletLayer.Bullet in battle.bullets.list:
			if not bl.dead and bl.delay <= 0.0 and bl.pos.distance_squared_to(turf) < TURF_R * TURF_R:
				bl.pos -= bl.vel * dt * 0.4
	G.turf_on = turf_t > 0.0 and pp.distance_squared_to(turf) < TURF_R * TURF_R
	if ufo_v != 0.0:
		_tick_ufo(dt)
	path_t -= dt
	if not rock.is_empty():
		_tick_rock(dt, e)
	if not plates.is_empty():
		_tick_plates(dt, e)
	if id == "orin":
		souls = mini(6, souls + battle.kills - seen_k)
		seen_k = battle.kills
	sk -= dt
	if sk <= 0.0 and (e != null or id == "patchouli"):
		_skill(e)
	cd -= dt
	if cd > 0.0 or e == null:
		return
	var up: Vector2 = (e.pos - pos).normalized() * 300.0
	match id:
		"cirno":
			cd = 0.55
			shot("ice", up, 4.5, {"rot": true, "slow": 0.6})
		"reisen":
			cd = 0.8
			shot("needle", up * 1.3, 6.5, {"rot": true, "pierce": 2})
		"youmu":
			cd = 0.7
			shot("moon", up, 4.5, {"pierce": 1})
		"aya":
			cd = 0.6
			for s in [-0.12, 0.12]:
				shot("star", up.rotated(s), 2.6)
		"suika":
			cd = 0.9
			shot("fire", up * 0.8, 6.5, {"rot": true})
		"sanae":
			cd = 0.6
			shot("star", up, 6.0, {"homing": 3.0})
		"tewi":
			cd = 0.6
			shot("moon", up, 5.5)
		"meiling":
			cd = 0.5
			shot("star", up, 4.6)
		"marisa":
			cd = 0.6
			shot("star", up, 5.0)
		"mokou":
			cd = 0.9
			shot("fire", up * 0.8, 6.0, {"rot": true, "homing": 4.0, "burn": 5.0 * k})
		"doremy":
			cd = 0.7
			shot("moon", up * 0.85, 5.6, {"homing": 2.0})
		"clownpiece":
			cd = 0.45
			shot("star", up.rotated(randf_range(-0.12, 0.12)), 3.6)
		"komachi":
			cd = 0.8
			shot("needle", up, 6.2, {"rot": true, "pierce": 1})
		"orin":
			cd = 0.55
			shot("fire", up * 0.9, 4.2, {"rot": true, "homing": 2.0})
		"yuugi":
			cd = 1.0
			shot("rock", up * 0.8, 8.5, {"rot": true})
		"nazrin":
			cd = 0.6
			shot("needle", up, 4.6, {"rot": true})
		"aunn":
			cd = 0.7
			shot("star", up * 0.9, 5.6)
		"nemuno":
			cd = 0.9
			shot("needle", up * 0.9, 7.0, {"rot": true, "pierce": 1})
		"mamizou":
			cd = 0.7
			shot("star", up * 0.9, 5.4)
		"nue":
			cd = 0.6
			shot("needle", up, 4.4, {"rot": true, "homing": 2.0})
		"yuuka":
			cd = 0.7
			shot("petalshot", up * 0.8, 5.4, {"rot": true, "homing": 2.0})
		"futo":
			cd = 0.6
			shot("fire", up * 0.85, 4.8, {"rot": true})
		"keiki":
			cd = 0.7
			shot("clayshot", up * 0.85, 5.6, {"rot": true, "homing": 2.0})
		"shinmyo":
			cd = 0.55
			shot("needle", up, 4.4, {"rot": true})
		"raiko":
			cd = 0.7
			shot("star", up * 0.9, 4.4)
		"tenshi":
			cd = 0.75
			shot("needle", up * 0.95, 5.8, {"rot": true, "pierce": 1})
		"kokoro":
			cd = 0.7
			shot("star", up * 0.85, 5.0, {"homing": 2.0})
		"seija":
			cd = 0.6
			shot("needle", -up * 0.55, 5.2, {"rot": true, "homing": 7.0})   # 先往反方向飞，再绕回来
		"mayumi":
			cd = 0.7
			shot("clayarrow", up * 1.1, 5.4, {"rot": true, "pierce": 1})
		"miko":
			cd = 0.8
			shot("star", up, 6.4, {"pierce": 1})
		"ichirin":
			cd = 0.8
			shot("star", up * 0.9, 6.4, {"pierce": 1})
		"patchouli":
			cd = 0.8
			shot(["fire", "ice", "star", "moon"][randi() % 4], up * 0.8, 6.5, {"homing": 5.0})

## 合作符卡：你放符卡的时候，同行者也报一张自己的符卡，朝四面八方撒一轮会追人的弹。搭档之间更强
func assist(n: int) -> void:
	if battle.state != "play":
		return
	var team: String = Allies.team(id, G.run.char)
	var cnt := 6 + 5 * n
	var dmg := 48.0 * n / cnt * (1.5 if team != "" else 1.0)
	for i in cnt:
		shot(ASSIST.get(id, "star"), Vector2.UP.rotated((i - (cnt - 1) / 2.0) * TAU / cnt) * 190.0, dmg, {"homing": 6.0, "pierce": 1, "rot": true})
	battle.fx.burst(pos, d.col, 16, 40.0)
	pulse = 0.35
	say = ("「%s」！" % team) if team != "" else Allies.card_name(id)
	say_t = 1.8
	if team != "":
		G.ach("team1")

const ASSIST := {"cirno": "ice", "reisen": "needle", "youmu": "needle", "suika": "rock", "meiling": "star", "mokou": "fire", "clownpiece": "fire", "orin": "fire", "yuugi": "rock", "doremy": "moon", "mamizou": "tanuki", "nue": "needle", "nemuno": "needle", "tewi": "star", "yuuka": "petalshot", "futo": "fire", "keiki": "clayshot", "mayumi": "clayarrow", "shinmyo": "needle", "tenshi": "rock", "seija": "needle"}

func _skill(e) -> void:
	pulse = 0.35
	match id:
		"cirno":
			sk = 7.0
			var n := 0
			for bl: BulletLayer.Bullet in battle.bullets.list:
				if not bl.dead and bl.pos.distance_squared_to(battle.player.position) < 2704.0:
					bl.dead = true
					battle.fx.spark(bl.pos, d.col)
					n += 1
					if n <= 10:
						battle.shots.spawn("ice", bl.pos, (e.pos - bl.pos).normalized() * 260.0, 5.0 * k, {"rot": true, "homing": 4.0}).src = "ally"
			if n == 0:   # 身边没有弹：过一会儿再看
				sk = 0.5
				pulse = 0.0
				return
			Au.sfx("ice", -8.0)
		"reisen":
			sk = 11.0
			battle.freeze_bullets(1.6)
		"youmu":
			sk = 4.0
			dash = 0.28
			dash_to = e.pos + Vector2(-side * 12.0, 14.0)
			battle.dmg_src = "ally"
			e.hurt(24.0 * k, battle)
			battle.fx.burst(e.pos, d.col, 8, 20.0)
		"aya":
			sk = 9.0
			for it in battle.items.list:
				if it[4] < 0.0:
					it[4] = 0.0
			battle.dmg_src = "ally"
			for en: EnemyLayer.Enemy in battle.enemies.list:
				if not en.dead:
					en.hurt(14.0 * k, battle)
			battle.fx.burst(pos, d.col, 14, 90.0)
		"suika":
			sk = 6.0
			shot("rock", (e.pos - pos).normalized() * 170.0, 26.0, {"pierce": 9, "radius": 12.0})
		"doremy":
			sk = 8.0
			var near_b: Array = battle.bullets.list.filter(func(bl): return not bl.dead and bl.pos.distance_squared_to(battle.player.position) < 6400.0)
			if near_b.is_empty():   # 没有噩梦可吃：过一会儿再看
				sk = 0.5
				pulse = 0.0
				return
			near_b.sort_custom(func(x, y): return x.pos.distance_squared_to(battle.player.position) < y.pos.distance_squared_to(battle.player.position))
			var ate: int = mini(8, near_b.size())
			for i in ate:
				near_b[i].dead = true
				battle.fx.spark(near_b[i].pos, d.col)
			shot("moon", (e.pos - pos).normalized() * 200.0, 6.0 + ate * 3.0, {"pierce": 2, "radius": 4.0 + ate, "homing": 3.0})
			Au.sfx("smoke", -8.0)
		"clownpiece":
			sk = 10.0
			torch = 3.0
			battle.fx.burst(pos, d.col, 16, 40.0)
		"orin":
			sk = 6.0
			for i in 4 + souls:
				shot("moon", Vector2.UP.rotated((i - (3 + souls) / 2.0) * 0.32) * 150.0, 5.2, {"homing": 6.0})
			souls = 0
			battle.fx.burst(pos, d.col, 10, 26.0)
		"yuugi":
			step += 1
			sk = 0.45 if step < 3 else 11.0
			var reach := 38.0 + step * 26.0
			battle.dmg_src = "ally"
			for en: EnemyLayer.Enemy in battle.enemies.list:
				if not en.dead and en.pos.distance_to(e.pos) < reach:
					en.hurt((6.0 + step * 6.0) * k, battle)
			battle.fx.burst(e.pos, d.col, 8 + step * 6, reach)
			battle.shake = maxf(battle.shake, 0.05 * step)
			if step >= 3:
				step = 0
				for bl: BulletLayer.Bullet in battle.bullets.list:
					if not bl.dead and bl.pos.distance_squared_to(battle.player.position) < 3600.0:
						bl.dead = true
						battle.fx.spark(bl.pos, d.col)
				Au.sfx("drum", -4.0)
		"nazrin":
			sk = 9.0
			var q := Vector2(clampf(battle.player.position.x + randf_range(-46.0, 46.0), 14.0, G.FIELD_W - 14.0), battle.player.position.y - randf_range(50.0, 90.0))
			battle.items.drop_coins(q, 2)
			battle.items.drop_power(q, 2)
			battle.fx.burst(q, d.col, 12, 24.0)
			battle.fx.text(q + Vector2(0, -12), "有了！", d.col)
		"ichirin":
			sk = 7.0
			battle.dmg_src = "ally"
			var dir: Vector2 = (e.pos - pos).normalized()
			var far: float = pos.distance_to(e.pos)
			for bl: BulletLayer.Bullet in battle.bullets.list:   # 拳头飞过去的一路
				var off: Vector2 = bl.pos - pos
				var along := off.dot(dir)
				if not bl.dead and along > -8.0 and along < far and absf(off.cross(dir)) < 15.0:
					bl.dead = true
					battle.fx.spark(bl.pos, d.col)
			for i in 5:
				battle.fx.burst(pos + dir * far * (i + 1) / 5.0, d.col, 5, 14.0 + i * 3.0)
			e.hurt(34.0 * k, battle)
			battle.shake = maxf(battle.shake, 0.08)
			Au.sfx("drum", -6.0, 0.0, 0.8)
		"komachi":
			sk = 6.0
			var pn := 0
			for bl: BulletLayer.Bullet in battle.bullets.list:
				var off: Vector2 = bl.pos - battle.player.position
				if not bl.dead and bl.delay <= 0.0 and off.length_squared() < 3364.0:
					var dir := off.normalized() if off.length_squared() > 1.0 else Vector2.UP
					bl.pos += dir * 30.0
					if bl.vel.dot(dir) < 0.0:   # 朝你来的，改成往外飞
						bl.vel = dir * bl.vel.length()
						bl.face = dir.angle()
						bl.w = 0.0
						bl.acc = Vector2.ZERO
					battle.fx.spark(bl.pos, d.col)
					pn += 1
			if pn == 0:
				sk = 0.5
				pulse = 0.0
				return
			Au.sfx("door", -12.0, 0.0, 1.4)
		"mamizou":
			sk = 8.0
			var pp: Vector2 = battle.player.position
			var front: Array = battle.bullets.list.filter(func(bl): return not bl.dead and bl.delay <= 0.0 and bl.pos.y < pp.y + 6.0 and bl.pos.distance_squared_to(pp) < 9216.0)
			if front.size() < 3:   # 没几颗弹可变：过一会儿再看
				sk = 0.5
				pulse = 0.0
				return
			front.sort_custom(func(x, y): return x.pos.distance_squared_to(pp) < y.pos.distance_squared_to(pp))
			for bl in front.slice(0, 6):
				bl.dead = true
				battle.fx.burst(bl.pos, Color(0.9, 0.9, 0.85), 5, 12.0)   # 一团烟
				battle.shots.spawn("tanuki", bl.pos, (e.pos - bl.pos).normalized() * 190.0, 5.5 * k, {"homing": 6.0}).src = "ally"
			Au.sfx("smoke", -6.0)
		"yuuka":
			sk = 8.0
			battle.fams.flower.plant("sun", battle.player.position + Vector2(-side * 16.0, 8.0), 0.9 * k, 2)
			battle.fams.flower.plants[-1]["ally"] = true
			Au.sfx("power", -10.0, 0.0, 0.8)
		"futo":
			sk = 8.0
			plates.clear()
			for i in 3:
				plates.append([battle.player.position + Vector2((i - 1) * 22.0, -40.0 - (6.0 if i == 1 else 0.0)), 2, 7.0])
			Au.sfx("select", -8.0, 0.0, 1.5)
		"keiki":
			sk = 9.0
			var q: Vector2 = battle.player.position
			var cn := 0
			for bl: BulletLayer.Bullet in battle.bullets.list:
				if bl.dead or bl.delay > 0.0 or bl.pos.distance_squared_to(q) > 12100.0:
					continue
				if bl.shape in [1, 4, 5]:   # 大弹、星弹、蝴蝶捏成小圆弹
					bl.shape = 0
					bl.r = battle.bullets.RADII[0]
				bl.vel *= 0.7
				battle.fx.spark(bl.pos, d.col)
				cn += 1
			if cn < 4:   # 身边没几颗弹：过一会儿再看
				sk = 0.5
				pulse = 0.0
				return
			Au.sfx("select", -8.0, 0.0, 0.8)
		"shinmyo":
			sk = 4.0
			var grown := 0
			for s in battle.shots.list:
				if not s.big and s.src != "bomb":
					s.big = true
					s.radius *= 1.6
					s.dmg *= 1.5
					grown += 1
			if grown < 3:
				sk = 0.3
				pulse = 0.0
				return
			battle.fx.burst(pos, d.col, 12, 30.0)
			Au.sfx("power", -9.0, 0.0, 1.5)
		"raiko":
			step = (step + 1) % 4
			sk = 0.75
			battle.dmg_src = "ally"
			if step != 0:
				e.hurt(5.0 * k, battle)
				battle.fx.burst(e.pos, d.col, 5, 14.0)
				Au.sfx("drum", -16.0, 0.0, 1.5)
				return
			sk = 1.5
			for en: EnemyLayer.Enemy in battle.enemies.list:
				if not en.dead:
					en.hurt(11.0 * k, battle)
			battle.bullets.clear_near(battle.player.position, 38.0, battle.fx)
			battle.fx.burst(battle.player.position, d.col, 14, 38.0)
			Au.sfx("drum", -8.0)
		"tenshi":
			sk = 9.0
			rock = [battle.player.position + Vector2(0, -36.0), 3.0, 0]
			Au.sfx("shield", -10.0, 0.0, 0.8)
		"kokoro":
			sk = 5.0
			mask = (mask + 1) % 3
			battle.fx.burst(pos, _mask_col(), 12, 26.0)
			if mask == 0:
				for i in 6:
					shot("needle", (e.pos - pos).normalized().rotated((i - 2.5) * 0.12) * 280.0, 6.0, {"rot": true, "pierce": 1})
				Au.sfx("eknife", -9.0)
			elif mask == 1:
				for bl: BulletLayer.Bullet in battle.bullets.list:
					if not bl.dead and bl.delay <= 0.0 and bl.pos.distance_squared_to(battle.player.position) < 6400.0:
						bl.vel *= 0.6
						battle.fx.spark(bl.pos, _mask_col())
				Au.sfx("stop", -14.0)
			else:
				battle.items.drop_coins(pos + Vector2(0, -20), 1)
				battle.items.drop_power(pos + Vector2(8, -24), 1)
				Au.sfx("coin", -8.0)
		"seija":
			sk = 8.0
			var turned := 0
			for bl: BulletLayer.Bullet in battle.bullets.list:
				var o: Vector2 = bl.pos - battle.player.position
				if bl.dead or bl.delay > 0.0 or o.length_squared() > 3600.0 or bl.vel.dot(o) >= 0.0:   # 只管朝你飞来的
					continue
				bl.vel = -bl.vel
				bl.acc = Vector2.ZERO
				bl.w = 0.0
				bl.face = bl.vel.angle()
				battle.fx.spark(bl.pos, d.col)
				turned += 1
			if turned < 4:
				sk = 0.4
				pulse = 0.0
				return
			Au.sfx("ufo", -10.0, 0.0, 1.6)
		"mayumi":
			sk = 5.0
			var heavy := 1.0 + minf(1.0, battle.fams.clay.safe / 20.0)
			for i in 5:
				shot("clayarrow", (e.pos - pos).normalized().rotated((i - 2) * 0.11) * 300.0, 9.0 * heavy, {"rot": true, "pierce": 3})
			Au.sfx("eknife", -8.0, 0.0, 0.8)
		"miko":
			sk = 9.0
			path_x = battle.player.position.x
			var py: float = battle.player.position.y
			var mv := 0
			for bl: BulletLayer.Bullet in battle.bullets.list:
				var dx: float = bl.pos.x - path_x
				if bl.dead or bl.delay > 0.0 or absf(dx) > 28.0 or bl.pos.y > py + 6.0:
					continue
				var sg := 1.0 if dx >= 0.0 else -1.0
				bl.pos.x = path_x + sg * (30.0 + absf(dx) * 0.4)
				if bl.vel.x * sg < 0.0:   # 往路中间飞的，改成往外
					bl.vel.x = -bl.vel.x
					bl.face = bl.vel.angle()
				bl.w = 0.0
				bl.acc = Vector2.ZERO
				battle.fx.spark(bl.pos, d.col)
				mv += 1
			if mv < 3:   # 头顶上没什么弹：过一会儿再看
				sk = 0.5
				pulse = 0.0
				return
			path_t = 0.5
			Au.sfx("bell", -10.0, 0.0, 1.4)
		"nue":
			sk = 9.0
			ufo_v = 78.0 if randf() < 0.5 else -78.0
			ufo_n = 0
			ufo = Vector2(-12.0 if ufo_v > 0.0 else G.FIELD_W + 12.0, clampf(battle.player.position.y - 62.0, 40.0, battle.field_h - 40.0))
			Au.sfx("ufo", -8.0)
		"meiling":
			sk = 5.0
			guard = 4
		"aunn":
			sk = 6.0
			guard = 4
		"nemuno":
			sk = 11.0
			turf = battle.player.position
			turf_t = 5.0
			battle.fx.burst(turf, d.col, 14, 40.0)
		"marisa":
			sk = 8.0
			beam = 0.9
			beam_x = pos.x
		"patchouli":
			sk = 10.0
			battle.add_bomb(0.15)
		_:
			sk = 99999.0
			pulse = 0.0

## 布都的盘子：碰到的敌弹被挡掉，挡满两颗就碎成瓷片飞向敌人
func _tick_plates(dt: float, e) -> void:
	for p in plates:
		p[2] -= dt
		for bl: BulletLayer.Bullet in battle.bullets.list:
			if p[1] > 0 and not bl.dead and bl.delay <= 0.0 and absf(bl.pos.x - p[0].x) < 11.0 and absf(bl.pos.y - p[0].y) < 7.0:
				bl.dead = true
				p[1] -= 1
				battle.fx.spark(bl.pos, d.col)
				if p[1] <= 0:
					Au.sfx("ice", -10.0, 0.05, 1.3)
					battle.fx.burst(p[0], d.col, 10, 24.0)
					for i in 4:
						battle.shots.spawn("needle", p[0], Vector2.UP.rotated((i - 1.5) * 0.5) * 220.0, 7.0 * k, {"rot": true, "homing": 5.0 if e != null else 0.0}).src = "ally"
	plates = plates.filter(func(p): return p[1] > 0 and p[2] > 0.0)

func _mask_col() -> Color:
	return [Color(1.0, 0.35, 0.3), Color(0.45, 0.65, 1.0), Color(1.0, 0.88, 0.4)][maxi(0, mask)]

## 天子的要石：先挡弹，时间到了砸向敌人
func _tick_rock(dt: float, e) -> void:
	rock[1] -= dt
	for bl: BulletLayer.Bullet in battle.bullets.list:
		if not bl.dead and absf(bl.pos.x - rock[0].x) < 20.0 and absf(bl.pos.y - rock[0].y) < 11.0:
			bl.dead = true
			rock[2] += 1
			battle.fx.spark(bl.pos, d.col)
	if rock[1] <= 0.0:
		var to: Vector2 = Vector2.UP if e == null else (e.pos - rock[0]).normalized()
		battle.shots.spawn("rock", rock[0], to * 190.0, (18.0 + minf(18.0, rock[2])) * k, {"pierce": 4, "radius": 13.0}).src = "ally"
		Au.sfx("ebig", -10.0)
		rock = []

## 鵺的飞碟：横着飞过去，收走碰到的敌弹
func _tick_ufo(dt: float) -> void:
	ufo.x += ufo_v * dt
	if ufo.x < -14.0 or ufo.x > G.FIELD_W + 14.0:
		ufo_v = 0.0
		return
	for bl: BulletLayer.Bullet in battle.bullets.list:
		if not bl.dead and bl.delay <= 0.0 and bl.pos.distance_squared_to(ufo) < 484.0:
			bl.dead = true
			battle.fx.spark(bl.pos, d.col)
			ufo_n += 1
			if ufo_n % 6 == 0:
				battle.items.drop_power(ufo, 1)
	battle.dmg_src = "ally"
	for en: EnemyLayer.Enemy in battle.enemies.list:
		if not en.dead and en.pos.distance_to(ufo) < 14.0 + en.radius:
			en.hurt(40.0 * k * dt, battle)

func _draw() -> void:
	var tx := G.tex(d.tex)
	var sz := tx.get_size() * 0.8
	var a := 0.78 if battle.state != "lost" else 0.0
	if pulse > 0.0:
		draw_arc(pos, 40.0 * (1.0 - pulse / 0.35) + 6.0, 0, TAU, 28, Color(d.col, pulse * 2.0), 1.5)
	if beam > 0.45:
		draw_rect(Rect2(beam_x - 1.0, 0, 2, pos.y), Color(d.col, 0.35))
	elif beam > 0.0:
		var bw := 22.0 * minf(1.0, beam * 6.0)
		draw_rect(Rect2(beam_x - bw / 2.0, 0, bw, pos.y - 8.0), Color(d.col, 0.4))
		draw_rect(Rect2(beam_x - bw / 4.0, 0, bw / 2.0, pos.y - 8.0), Color(1, 1, 1, 0.55))
	if dash > 0.0:
		draw_line(battle.player.position + Vector2(side * 25.0, 9.0), pos, Color(d.col, dash * 2.5), 3.0)
	draw_texture_rect(tx, Rect2(pos + Vector2(0, sin(t * 3.0) * 1.2) - sz / 2.0, sz), false, Color(1, 1, 1, a))
	if id == "meiling" and guard > 0 and a > 0.0:
		draw_arc(pos, 13.0, 0, TAU, 24, Color(d.col, 0.18 * guard), 1.5)
	if id == "aunn" and guard > 0 and a > 0.0:   # 背后的半圈
		draw_arc(battle.player.position, 18.0, 0.0, PI, 18, Color(d.col, 0.14 * guard), 1.5)
	if ufo_v != 0.0:
		var ut := G.tex("mob_ufo")
		var up := ufo + Vector2(0, sin(t * 7.0) * 2.0)
		draw_arc(up, 22.0, 0, TAU, 30, Color(d.col, 0.35 + 0.2 * sin(t * 12.0)), 1.0)
		draw_texture(ut, (up - ut.get_size() / 2.0).round())
	if not rock.is_empty() and a > 0.0:
		var ro: Vector2 = rock[0] + Vector2(randf_range(-1, 1) if rock[1] < 0.4 else 0.0, 0)
		draw_colored_polygon(PackedVector2Array([ro + Vector2(-17, -7), ro + Vector2(17, -7), ro + Vector2(12, 5), ro + Vector2(0, 10), ro + Vector2(-12, 5)]), Color(0.45, 0.41, 0.46, a))
		draw_colored_polygon(PackedVector2Array([ro + Vector2(-17, -7), ro + Vector2(17, -7), ro + Vector2(13, -3), ro + Vector2(-13, -3)]), Color(0.66, 0.62, 0.65, a))
		draw_line(ro + Vector2(-15, 0), ro + Vector2(15, 0), Color(0.95, 0.9, 0.75, a), 1.5)
	if id == "kokoro" and mask >= 0 and a > 0.0:   # 头边的面具：颜色就是现在的心情
		var mp := pos + Vector2(8, -9)
		draw_circle(mp, 4.0, Color(0.98, 0.95, 0.9, a))
		draw_arc(mp, 4.0, 0, TAU, 14, Color(_mask_col(), a), 1.5)
		draw_line(mp + Vector2(-2, -1), mp + Vector2(-1, -1), Color(0.1, 0.05, 0.1, a), 1.0)
		draw_line(mp + Vector2(1, -1), mp + Vector2(2, -1), Color(0.1, 0.05, 0.1, a), 1.0)
	for p in plates:   # 立着的盘子：挡过一颗就裂一道
		var pa: float = minf(1.0, p[2]) * a
		draw_set_transform(p[0], 0.0, Vector2(1.0, 0.5))
		draw_circle(Vector2.ZERO, 10.0, Color(0.92, 0.97, 1.0, 0.75 * pa))
		draw_arc(Vector2.ZERO, 7.0, 0, TAU, 20, Color(0.3, 0.5, 0.85, 0.8 * pa), 1.5)
		draw_set_transform(Vector2.ZERO)
		if p[1] < 2:
			draw_polyline(PackedVector2Array([p[0] + Vector2(-3, -4), p[0] + Vector2(1, -1), p[0] + Vector2(-1, 1), p[0] + Vector2(3, 4)]), Color(0.2, 0.25, 0.4, pa), 1.0)
	if path_t > 0.0 and a > 0.0:
		var pw := 28.0 * (1.0 - path_t * 0.6)
		draw_rect(Rect2(path_x - pw, 0, pw * 2.0, battle.player.position.y), Color(d.col, 0.28 * path_t))
		for sg in [-1.0, 1.0]:
			draw_line(Vector2(path_x + sg * pw, 0), Vector2(path_x + sg * pw, battle.player.position.y), Color(d.col, 1.4 * path_t), 1.5)
	if turf_t > 0.0 and a > 0.0:
		var tk := minf(1.0, turf_t)
		draw_circle(turf, TURF_R, Color(d.col, 0.10 * tk))
		draw_arc(turf, TURF_R, 0, TAU, 40, Color(d.col, 0.55 * tk), 1.0)
	if torch > 0.0 and a > 0.0:   # 火光照在你身上
		draw_arc(battle.player.position, 15.0 + sin(t * 18.0) * 1.5, 0, TAU, 26, Color(1.0, 0.55, 0.25, minf(0.6, torch)), 1.5)
	if say_t > 0.0:
		var w := G.font10.get_string_size(say, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		var p := Vector2(clampf(pos.x - w / 2.0, 4.0, G.FIELD_W - 4.0 - w), minf(pos.y - 20.0, battle.player.position.y - 21.0)).round()   # 别被自机的头挡住
		var al := minf(1.0, say_t * 2.0)
		draw_rect(Rect2(p + Vector2(-3, -10), Vector2(w + 6, 13)), Color(0.05, 0.04, 0.12, 0.7 * al))
		draw_string(G.font10, p, say, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(d.col, al))
