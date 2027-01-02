class_name FamSys
extends Node2D
## 攻符系列的独特机制（每场战斗一个）：
##  阴阳玉：绕身的球 + 消弹计数 → 三段子技能
##  封魔针：保持专注叠「集中」
##  镭射：持续命中叠「过热」
##  星屑：移动距离 → 流星雨；星图按造成的伤害计数
##  使魔：跟随 / 原地切换、汇合特效、跟着放符卡
##  御柱：留在场上的墙，挡下敌弹给符卡充能
##  境界裂隙：命中计数 → 黑洞吸弹再射回去
##  飞刀：幻象飞刀攒一轮齐射；蝙蝠：伤害累计 → 增殖；冰：叠层冻住、碎裂消弹
##  火：燃烧中击破 → 爆炸传火；月：暴击叠「月运」
##  斩：砍掉敌弹攒「剑意」→ 六根清净斩（见 slash.gd）
##  雷：敌人身上叠「静电」→ 放电（见 bolt.gd）

var b   # 所在的战斗
var t := 0.0

# 阴阳玉
var orbs := []        # 每颗：{pos, r, dmg, cd, hit_cd, kind, state, tgt, rt}
var orb_ang := 0.0
var yy_cnt := 0
var yy_after := -99.0   # 子技能之后的余韵：前 5 秒梦想妙珠，前 10 秒阴阳反转
var yy_seq := -1.0    # 子技能进行中：从 0 开始计时
var yy_stage := 0
# 封魔针
var nd_acc := 0.0
var nd_stack := 0
var nd_mount_cd := 0.0
# 镭射
var heat := 0.0
var heat_hit := false
var vent_cd := 0.0
# 星屑
var st_dist := 0.0
var sm_acc := 0.0
var tail_cd := 0.0
var _last_pos := Vector2.ZERO
# 使魔
var fam_stay := false
var fam_anchor := []
var fam_return := false
var fam_bomb_t := 0.0
var fam_cds := []
# 御柱
var walls := []       # {rect, life, max, kind, mult, dps}
var side_cd := 1.5
var rope_cd := 2.0
# 境界裂隙
var rf_hits := 0
var hole := {}        # {pos, t, absorbed}
# 飞刀
var phantom := []     # 停在空中的幻象飞刀
var knife_n := 0
# 蝙蝠
var bat_acc := 0.0
var bat_frenzy := 0.0
var vamp_acc := 0.0
var vamp_used := false
# 冰
var mist_cd := 0.0
# 火
var patches := []     # 燃烧路线：[pos, life]
var patch_cd := 0.0
# 月
var luck := 0
var beam_cd := 0.0    # 月光柱
# 符札：护身灵符环绕的张数
var am_ring := 0
var card_cd := 0.0   # 搭配「式神符札」
var guard_cds := []   # 使魔挡弹冷却
var slash: SlashSys   # 斩系
var bolt: BoltSys     # 雷系
var flower: FlowerSys # 花系
var clay: ClaySys   # 埴轮系
var _gauge_a := 0.85  # 左下角计量文字的浓淡

## 持续输出的攻符没有「射速」可以减半，一击必杀改为伤害减半（和其他攻符一样净 +20%）
func mult() -> float:
	return G.dmg_now() * (0.5 if G.has("sniper") else 1.0)

## 由这里每帧处理的攻符，改造（连射、重弹）和觉醒也要生效：pw = 伤害倍率，rate = 频率倍率
func pw(id: String) -> float:
	var w = G.weapon(id)
	if w == null:
		return 1.0
	var ms: Array = w.get("mods", [])
	return G.reso_mult(Db.WEAPONS[id].get("fam", "")) * (1.6 if w.get("awake", false) else 1.0) * (0.85 if ms.has("rapid") else 1.0) * (1.45 if ms.has("heavy") else 1.0)

func rate(id: String) -> float:
	var w = G.weapon(id)
	if w == null:
		return 1.0
	var ms: Array = w.get("mods", [])
	return (1.35 if ms.has("rapid") else 1.0) / (1.25 if ms.has("heavy") else 1.0) * gear()

## 河童的齿轮箱、苍天：影响所有攻符的射速（其他攻符在 Weapons.fire_at 里算）
var _gear := 1.0
var _gear_f := -1
func gear() -> float:
	var f := Engine.get_process_frames()
	if f != _gear_f:
		_gear_f = f
		_gear = _calc_gear()
	return _gear

func _calc_gear() -> float:
	return (2.0 if G.beat_on else 1.0) * (1.0 / 0.88 if G.has("gear") else 1.0) * (1.0 / 0.85 if G.has("l_ring") else 1.0) / G.nuke_cd() / (1.12 if G.wx("souten") else 1.0)

func setup(battle) -> void:
	b = battle
	_last_pos = b.player.position
	slash = SlashSys.new()
	add_child(slash)
	slash.setup(b)
	bolt = BoltSys.new()
	add_child(bolt)
	bolt.setup(b)
	flower = FlowerSys.new()
	add_child(flower)
	flower.setup(b)
	clay = ClaySys.new()
	add_child(clay)
	clay.setup(b)

func yy_need() -> int:
	var n := 28 if G.has("yy_gate") else 40
	return n - (6 if G.run.char == "reimu" else 0)

func rf_need() -> int:
	return int(60 * (0.75 if G.has("rf_epic") else 1.0))

func sm_need() -> float:
	var w = G.weapon("starmap")
	return 200.0 * pow(1.55, G.depth()) * (0.65 if (w != null and G.br("starmap") == 0) else 1.0) / rate("starmap") * (0.75 if G.run.char == "renko" else 1.0)   # 莲子与星屑系亲和

func st_need() -> float:
	return 900.0 * (0.65 if G.has("st_grav") else 1.0) * (0.75 if G.run.char == "renko" else 1.0)

# ---------------------------------------------------------------- 每帧
func tick(dt: float) -> void:
	t += dt
	var p: Player = b.player
	var play: bool = b.state == "play"
	_tick_orbs(dt, play)
	if yy_seq >= 0.0:
		_tick_yy_skill(dt)
	yy_after -= dt
	# 封魔针：专注叠集中
	if G.has_fam("needle"):
		if G.focus_on:
			nd_acc = minf(5.0, nd_acc + dt * (1.6 if G.has("nd_fast") else 1.0))
		elif p.speed_s > 60.0:
			nd_acc = 0.0
		nd_stack = int(nd_acc)
		G.nd_full = nd_stack >= 5
		if G.has("nd_mount") and nd_stack >= 5 and play:
			nd_mount_cd -= dt
			if nd_mount_cd <= 0.0:
				nd_mount_cd = 2.0
				for i in 12:
					b.shots.spawn("needle", p.position, Vector2.from_angle(TAU * i / 12.0) * 260.0, 5.0 * mult(), {"rot": true})
	else:
		G.nd_full = false
	# 镭射：过热
	if heat_hit:
		heat = minf(3.0, heat + dt * (2.0 if G.run.char == "marisa" else 1.0))
	else:
		heat = maxf(0.0, heat - dt * (0.75 if G.has("ls_keep") else 1.5))
	heat_hit = false
	vent_cd -= dt
	if G.has("ls_vent") and heat >= 3.0 and vent_cd <= 0.0 and play and b.spark_t <= 0.0:
		vent_cd = 6.0
		b.spark_t = 1.0
		b.spark_w = 12.0
		b.spark_dps = 70.0 * mult()
	# 星屑：移动距离 → 流星雨
	var moved := p.position.distance_to(_last_pos)
	_last_pos = p.position
	if G.has_fam("star") and play:
		st_dist += moved
		if st_dist >= st_need():
			st_dist = 0.0
			meteor(6 * (2 if G.has("st_big") else 1), G.has("st_big"))
			if G.pair("starlight"):
				heat = 3.0
			_galaxy()
	var tw = G.weapon("star_tail")
	if tw != null and play:
		tail_cd -= dt
		if p.speed_s > 50.0 and tail_cd <= 0.0:
			tail_cd = 0.07 / rate("star_tail")
			var big: bool = tw.lv >= 2
			b.shots.spawn("star", p.position + Vector2(0, 6), Vector2(0, -95.0), (14.5 if big else 9.7) * mult() * pw("star_tail"),
				{"pierce": 99 if G.br("star_tail") == 0 else 2, "life": 5.0 if G.br("star_tail") == 0 else 2.6, "homing": 0.9 if G.br("star_tail") == 1 else 0.0, "radius": 5.0 if big else 4.0, "src": "star_tail"})
	# 使魔
	_tick_familiars(dt, play)
	_tick_ring()
	beam_cd -= dt
	# 御柱：墙
	_tick_walls(dt, play)
	# 境界裂隙：黑洞
	if not hole.is_empty():
		_tick_hole(dt)
	_tick_knives(dt, play)
	_tick_bats(dt)
	_tick_ice(dt, play)
	_tick_fire(dt)
	slash.tick(dt, play)
	bolt.tick(dt, play)
	flower.tick(dt, play)
	clay.tick(dt, play)
	queue_redraw()
	b.wall_layer.queue_redraw()

# ---------------------------------------------------------------- 阴阳玉
func _orb_specs() -> Array:
	var out := []
	var w = G.weapon("yinyang")
	if w != null:
		var n: int = [0, 1, 2, 2][w.lv] + (1 if G.br("yinyang") == 0 else 0)
		for i in n:
			out.append({"kind": "yy", "r": 9.0 if G.br("yinyang") == 1 else 6.0, "dmg": 31.0 if G.br("yinyang") == 1 else 19.5, "orbit": 22.0, "spd": 3.5})
	var wb = G.weapon("yinyang_big")
	if wb != null:
		var r: float = 11.0 * (1.4 if G.br("yinyang_big") == 1 else 1.0)
		out.append({"kind": "big", "r": r, "dmg": 25.5 * (1.6 if wb.lv >= 2 else 1.0) * (1.3 if G.br("yinyang_big") == 0 else 1.0), "orbit": 28.0, "spd": 2.0})
	var wm = G.weapon("yinyang_meteor")
	if wm != null:
		for i in (2 if G.br("yinyang_meteor") == 0 else 1):
			out.append({"kind": "met", "r": 6.0, "dmg": 55.0, "orbit": 22.0, "spd": 3.5, "every": 3.0 if wm.lv < 2 else 2.0})
	return out

const ORB_ID := {"yy": "yinyang", "big": "yinyang_big", "met": "yinyang_meteor"}
var _specs := []
var _orb_f := 0
func _tick_orbs(dt: float, play: bool) -> void:
	_orb_f += 1
	if _orb_f % 15 == 1:   # 几颗、多大、多疼：一场里基本不变，四分之一秒看一次就够
		_specs = _orb_specs()
		for sp in _specs:
			sp["pw"] = pw(ORB_ID[sp.kind])
			sp["rate"] = rate(ORB_ID[sp.kind])
	var specs := _specs
	while orbs.size() < specs.size():
		orbs.append({"pos": b.player.position, "cd": 0.0, "hit_cd": 0.0, "state": 0, "rt": 1.0 + orbs.size() * 0.7})
	orbs.resize(specs.size())
	var spin := 2.0 if (G.has("yy_spin") and yy_after > 0.0) else 1.0
	orb_ang += dt * spin
	var pp: Vector2 = b.player.position
	var m: float = mult()
	for i in orbs.size():
		var o: Dictionary = orbs[i]
		var sp: Dictionary = specs[i]
		o.merge(sp, true)
		var om: float = m * sp.pw
		var ort: float = sp.rate
		var home: Vector2 = pp + Vector2.from_angle(orb_ang * sp.spd + TAU * i / orbs.size()) * sp.orbit
		# 流星玉：定时脱离轨道砸向敌人
		if sp.kind == "met":
			match o.state:
				0:
					o.pos = home
					o.rt -= dt * ort
					if o.rt <= 0.0 and play:
						var tg = b.shots.nearest(o.pos, b.enemies.list)
						if tg != null:
							o.tgt = tg
							o.state = 1
				1:
					var tg2 = o.get("tgt")
					if tg2 == null or tg2.dead or tg2.gone:
						o.state = 2
					else:
						o.pos = o.pos.move_toward(tg2.pos, 300.0 * dt)
						if o.pos.distance_to(tg2.pos) < tg2.radius + o.r:
							b.dmg_src = "yinyang_met"
							tg2.hurt(o.dmg * om, b)
							b.fx.burst(o.pos, Color(1, 0.5, 0.5), 12, 24.0)
							b.shake = maxf(b.shake, 0.08)
							if G.br("yinyang_meteor") == 1:   # 爆裂
								for en: EnemyLayer.Enemy in b.enemies.list:
									if not en.dead and en.pos.distance_to(o.pos) < 32.0:
										en.hurt(18.0 * om, b)
								b.bullets.clear_near(o.pos, 30.0, b.fx)
							o.state = 2
				2:
					o.pos = o.pos.move_toward(home, 260.0 * dt)
					if o.pos.distance_to(home) < 3.0:
						o.state = 0
						o.rt = sp.every
		elif sp.kind == "big" and (G.br("yinyang_big") == 0 or o.state != 0):   # 重压：滚过去碾 0.8 秒，再滚回来
			match o.state:
				0:
					o.pos = home
					o.rt -= dt * ort
					if o.rt <= 0.0 and play:
						var tg3 = b.shots.nearest(o.pos, b.enemies.list)
						if tg3 != null:
							o.tgt = tg3
							o.state = 1
							o.rt = 0.8
				1:
					var tg4 = o.get("tgt")
					if tg4 == null or tg4.dead or tg4.gone or o.rt <= 0.0:
						o.state = 2
					else:
						o.pos = o.pos.move_toward(tg4.pos, 240.0 * dt)
						if o.pos.distance_to(tg4.pos) < tg4.radius + o.r:
							o.rt -= dt
				2:
					o.pos = o.pos.move_toward(home, 260.0 * dt)
					if o.pos.distance_to(home) < 4.0:
						o.state = 0
						o.rt = 4.0
		else:
			o.pos = home
		# 撞击敌人
		o.hit_cd -= dt
		if o.hit_cd <= 0.0 and play:
			b.dmg_src = "yinyang_" + sp.kind
			for en: EnemyLayer.Enemy in b.enemies.list:
				if not en.dead and en.pos.distance_squared_to(o.pos) < (en.radius + o.r) * (en.radius + o.r):
					en.hurt((o.dmg if sp.kind != "met" else 10.0) * om, b)
					b.fx.spark(o.pos)
					o.hit_cd = 0.25 / ort
		# 消弹
		o.cd -= dt
		if o.cd <= 0.0 and (i + _orb_f) % 2 == 0:   # 几颗玉轮流查，隔一帧查一次（敌弹一帧只走一两格，漏不掉）
			var reach: float = o.r - 1.0 + (6.0 if sp.kind == "big" and G.br("yinyang_big") == 1 else 0.0)
			var at: Vector2 = o.pos
			for bl: BulletLayer.Bullet in b.bullets.list:
				if absf(bl.pos.y - at.y) < 24.0 and not bl.dead and bl.pos.distance_squared_to(at) < (bl.r + reach) * (bl.r + reach):
					bl.dead = true
					b.bullets._van(bl)
					o.cd = 0.0 if (G.has("yy_spin") and yy_after > 0.0) else (0.12 if sp.kind == "big" else 0.2)
					_on_orb_clear(bl.pos)
					break

func _on_orb_clear(pos: Vector2) -> void:
	b.fx.spark(pos, Color(1, 0.75, 0.7))
	b.fx.burst(pos, Color(1, 1, 1), 4, 10.0)
	Au.sfx("graze", -8.0, 0.0, 1.0 + minf(1.0, yy_cnt / float(yy_need())) * 0.8)   # 越接近门槛音越高
	if b.state == "play":   # 消掉的弹化成小阴阳弹飞向敌人
		b.shots.spawn("orb", pos, Vector2.from_angle(-PI / 2.0 + randf_range(-0.8, 0.8)) * 170.0, 17.0 * mult(), {"homing": 9.0, "radius": 3.0, "life": 2.0, "src": "yy_return"})
	if G.has("yy_p") and randf() < 0.06:
		b.items.drop_power(pos, 1)
	if G.has("yy_epic") and yy_after > -5.0:
		b.on_graze(pos)
	if yy_seq < 0.0:
		yy_cnt += 1
		if yy_cnt >= yy_need() and b.state == "play":
			yy_cnt = 0
			yy_seq = 0.0
			yy_stage = 0

## 三段子技能：① 身边消弹 + 冲击波 → ② 大球横扫一圈 → ③ 炸开成小阴阳玉弹向敌人
func _tick_yy_skill(dt: float) -> void:
	var pp: Vector2 = b.player.position
	var m: float = mult()
	b.dmg_src = "yy_skill"
	yy_seq += dt
	if yy_stage == 0:
		yy_stage = 1
		b.player.invuln = maxf(b.player.invuln, 0.3)
		b.bullets.clear_near(pp, 46.0, b.fx)
		for en: EnemyLayer.Enemy in b.enemies.list:
			if not en.dead and en.pos.distance_to(pp) < 64.0:
				en.hurt(30.0 * m, b)
		b.fx.burst(pp, Color(1, 0.6, 0.6), 24, 46.0)
		b.shake = maxf(b.shake, 0.12)
		Au.sfx("drum", -2.0)
		b.fx.text(pp + Vector2(0, -22), "阴阳玉！", Color(1, 0.8, 0.8))
	elif yy_stage == 1 and yy_seq >= 0.2:
		yy_stage = 2
		for en: EnemyLayer.Enemy in b.enemies.list:
			if not en.dead and en.pos.distance_to(pp) < 60.0:
				en.hurt(50.0 * m, b)
		b.bullets.clear_near(pp, 58.0, b.fx)
		b.shake = maxf(b.shake, 0.15)
		Au.sfx("drum", -2.0, 0.0, 1.2)
	elif yy_stage == 2 and yy_seq >= 0.4:
		yy_stage = 3
		var n := 8 * (2 if G.has("yy_split") else 1)
		for i in n:
			b.shots.spawn("orb", pp, Vector2.from_angle(TAU * i / n) * 170.0, 16.0 * m, {"homing": 8.0, "pierce": 1, "radius": 5.0, "life": 3.0})
		b.fx.burst(pp, Color(1, 0.9, 0.9), 30, 60.0)
		Au.sfx("bomb", -8.0)
	elif yy_seq >= 0.75:
		yy_seq = -1.0
		yy_after = 5.0

# ---------------------------------------------------------------- 镭射：射线
## 从 from 沿 ang 发出的射线，宽 width，打到的敌人受到伤害；返回是否打中
func beam(from: Vector2, ang: float, width: float, dmg: float, col := Color(0.9, 1.0, 1.0), fam_laser := true, attach := true, length := 420.0) -> bool:
	var dir := Vector2.from_angle(ang)
	var hit := false
	var first = null
	var prism: bool = fam_laser and G.has("ls_epic")
	var alone: bool = prism and b.enemies.list.filter(func(o): return not o.dead).size() == 1
	b.dmg_src = b.shots.src if b.shots.src != "" else "familiar"
	for e: EnemyLayer.Enemy in b.enemies.list:
		if e.dead:
			continue
		var rel: Vector2 = e.pos - from
		var along := rel.dot(dir)
		if along <= 0.0 or along > length:
			continue
		if absf(rel.cross(dir)) < width / 2.0 + e.radius:
			e.hurt(dmg * (1.25 if alone else 1.0), b)
			hit = true
			if first == null or along < from.distance_to(first.pos):
				first = e
			if randf() < 0.25:
				b.fx.spark(from + dir * along, Color(0.7, 0.95, 1))
	# 自机发出的射线记录相对自机的偏移，每帧跟着自机画（否则移动时会拖在后面、一跳一跳）
	b.player.beams.append([from - b.player.position if attach else from, ang, width, 0.12, col, attach, length])
	if hit and fam_laser:
		heat_hit = true
	if prism and hit and not alone:   # 三棱镜：折射向另一个敌人
		var to = null
		for o: EnemyLayer.Enemy in b.enemies.list:
			if not o.dead and o != first and (to == null or o.pos.distance_squared_to(first.pos) < to.pos.distance_squared_to(first.pos)):
				to = o
		if to != null:
			var v: Vector2 = to.pos - first.pos
			beam(first.pos, v.angle(), 2.0, dmg * 0.5, Color(1.0, 0.8, 1.0), false, false, v.length() + 4.0)
	return hit

## 会在屏幕左右边缘折回一次的射线（斜射镭射）
func beam_bounce(from: Vector2, ang: float, width: float, dmg: float) -> void:
	var dir := Vector2.from_angle(ang)
	var wall := G.FIELD_W if dir.x > 0.0 else 0.0
	var along := (wall - from.x) / dir.x
	beam(from, ang, width, dmg, Color(0.9, 1.0, 1.0), true, true, along)
	beam(from + dir * along, PI - ang, width, dmg, Color(1.0, 0.92, 1.0), true, false)

func heat_mult() -> float:
	return 1.0 + heat * 0.25

# ---------------------------------------------------------------- 星屑
func meteor(n: int, pierce_all := false, k := 1.0) -> void:
	var alive: Array = b.enemies.list.filter(func(e): return not e.dead)
	for i in n:
		var mx := randf_range(10, G.FIELD_W - 10)
		if not alive.is_empty() and i % 3 != 2:   # 三分之二砸向敌人头顶，其余随机
			mx = clampf(alive[randi() % alive.size()].pos.x + randf_range(-16, 16), 6.0, G.FIELD_W - 6.0)
		var s = b.shots.spawn("star", Vector2(mx, -10 - i * 8.0), Vector2(randf_range(-8, 8), 240.0), 14.0 * k * mult(), {"src": "meteor", "pierce": 99 if pierce_all else 3, "radius": 6.0})
		if G.br("starmap") == 1:
			s.split_mod = true

## 银河之夜：流星雨降下时敌弹减速
func _galaxy() -> void:
	if G.has("st_epic"):
		b.bullet_slow_t = maxf(b.bullet_slow_t, 2.0)
		b.add_bomb(0.08)

func on_dealt(d: float) -> void:
	var w = G.weapon("starmap")
	if w == null or b.state != "play":
		return
	sm_acc += d
	if sm_acc >= sm_need():
		sm_acc = 0.0
		meteor(8 if w.lv < 2 else 16, false, pw("starmap"))
		_galaxy()
		b.fx.text(b.player.position + Vector2(0, -22), "流星雨", Color(1, 1, 0.6))

# ---------------------------------------------------------------- 使魔
func toggle_familiars() -> void:
	fam_stay = not fam_stay
	var p: Player = b.player
	if fam_stay:
		fam_anchor = p.fams.map(func(f): return f[0])
		b.fx.text(p.position + Vector2(0, -22), "原地输出", Color(1, 0.85, 1))
	else:
		fam_return = true
		b.fx.text(p.position + Vector2(0, -22), "跟随", Color(1, 0.85, 1))
	Au.sfx("click")

## 使魔的位置（跟随时绕着自机，原地时停在放下的地方）
func familiar_target(i: int, n: int) -> Vector2:
	var p: Player = b.player
	var orbit: Vector2 = Vector2.from_angle(-p.orb_ang * 0.45 + TAU * i / maxf(n, 1)) * 30.0
	if fam_stay and i < fam_anchor.size():
		return fam_anchor[i] + orbit * 0.15
	return p.position + orbit

func _tick_familiars(dt: float, play: bool) -> void:
	var p: Player = b.player
	var n := G.familiar_count()
	if n <= 0:
		return
	if fam_stay:
		while fam_anchor.size() < n:
			fam_anchor.append(p.position)
	var all_home := true
	for i in mini(n, p.fams.size()):
		var tg := familiar_target(i, n)
		if fam_return:
			p.fams[i][0] = p.fams[i][0].move_toward(tg, 320.0 * dt)
			if p.fams[i][0].distance_to(tg) > 4.0:
				all_home = false
		else:
			p.fams[i][0] = tg
	if fam_return and all_home:   # 汇合的一瞬间
		fam_return = false
		b.fx.burst(p.position, Color(1, 0.8, 1.0), 20, 34.0)
		b.fx.burst(p.position, Color(1, 1, 1), 8, 16.0)
		Au.sfx("select", -4.0)
		if G.has("fm_home"):
			b.bullets.clear_near(p.position, 42.0, b.fx)
	_tick_wires(dt, n)
	# 射击
	while fam_cds.size() < n:
		fam_cds.append(randf() * 0.3)
	fam_bomb_t -= dt
	if not play:
		return
	var base: float = G.familiar_dmg() * (1.5 if (fam_stay and G.has("fm_array")) else 1.0)
	base *= pw("familiar")
	var m: float = base * mult()
	var frt := rate("familiar") if G.weapon("familiar") != null else gear()
	var fw = G.weapon("familiar")
	card_cd -= dt
	if card_cd <= 0.0 and G.pair("paperdoll"):   # 搭配「式神符札」
		card_cd = 0.8
		for i in mini(n, p.fams.size()):
			b.shots.spawn("amulet", p.fams[i][0], Vector2(randf_range(-40.0, 40.0), -190.0), 5.0 * mult(), {"homing": 9.0, "rot": true, "src": "p_card"})
	var copy_id: String = fw.get("copy", "") if (fw != null and G.br("familiar") == 1) else ""
	for i in mini(n, p.fams.size()):
		var fp: Vector2 = p.fams[i][0]
		if fam_bomb_t > 0.0:   # 跟着自机放削弱版符卡
			if G.run.char == "marisa":
				beam(fp, -PI / 2.0, 9.0, m * 0.9, Color(1, 0.95, 0.7), false, false)
		fam_cds[i] -= dt * frt
		if fam_cds[i] > 0.0:
			continue
		if copy_id != "" and G.weapon(copy_id) != null:
			var cw: Dictionary = G.weapon(copy_id).duplicate()
			fam_cds[i] = Weapons.fire_at(cw, p, b, fp, 0.4 * base / 5.0) * gear() * 1.2 / (2.0 if G.has("puppeteer") else 1.0) / (2.0 if G.has("sniper") else 1.0)
		elif G.run.char == "marisa":   # 初始攻击的削弱版：细镭射
			beam(fp, -PI / 2.0, 2.0, m * 0.45, Color(1, 0.95, 0.8), false, false)
			fam_cds[i] = 0.1 / (2.0 if G.has("puppeteer") else 1.0)
		else:   # 灵梦：小追踪符札
			var tg = b.shots.nearest(fp, b.enemies.list)
			var dir: Vector2 = Vector2.UP if tg == null else (tg.pos - fp).normalized()
			b.shots.spawn("amulet", fp, dir * 200.0, m * 0.8, {"homing": 7.0, "rot": true})
			fam_cds[i] = 0.4 / (2.0 if G.has("puppeteer") else 1.0)

## 使魔挡弹、魔力之线
func _tick_wires(dt: float, n: int) -> void:
	var p: Player = b.player
	while guard_cds.size() < n:
		guard_cds.append(0.0)
	var guard := G.has("fm_guard")
	var wire := G.has("fm_wire")
	if not guard and not wire:
		return
	for i in mini(n, p.fams.size()):
		guard_cds[i] -= dt
		var fp: Vector2 = p.fams[i][0]
		var v: Vector2 = fp - p.position
		var ln := maxf(v.length(), 1.0)
		for bl: BulletLayer.Bullet in b.bullets.list:
			if bl.dead:
				continue
			if guard and guard_cds[i] <= 0.0 and bl.pos.distance_squared_to(fp) < 8.0 * 8.0:
				guard_cds[i] = 0.8
				bl.dead = true
				b.bullets._van(bl)
			elif wire and _seg(bl.pos, p.position, v, ln) < 2.5 and bl.pos.distance_squared_to(p.position) > 100.0:
				bl.dead = true
				b.bullets._van(bl)
		if wire:
			b.dmg_src = "fm_wire"
			for en: EnemyLayer.Enemy in b.enemies.list:
				if not en.dead and _seg(en.pos, p.position, v, ln) < en.radius + 3.0:
					en.hurt(55.0 * mult() * dt, b)

## 点到线段（起点 o，方向 v，长 ln）的距离
func _seg(q: Vector2, o: Vector2, v: Vector2, ln: float) -> float:
	var k := clampf((q - o).dot(v) / (ln * ln), 0.0, 1.0)
	return q.distance_to(o + v * k)

## 护身灵符：环绕的符札各挡一发
func _tick_ring() -> void:
	if am_ring <= 0:
		return
	for i in am_ring:
		var q: Vector2 = b.player.position + Vector2.from_angle(t * 3.0 + TAU * i / 8.0) * 15.0
		for bl: BulletLayer.Bullet in b.bullets.list:
			if not bl.dead and bl.pos.distance_squared_to(q) < (bl.r + 4.5) * (bl.r + 4.5):
				bl.dead = true
				b.bullets._van(bl)
				b.fx.spark(q, Color(1, 0.8, 0.7))
				am_ring -= 1
				return

func on_bomb(k: int) -> void:
	var p: Player = b.player
	var n := mini(G.familiar_count(), p.fams.size())
	if n <= 0:
		return
	if G.run.char == "marisa":
		fam_bomb_t = 0.8 + 0.4 * k
	else:
		var m: float = G.familiar_dmg() * 4.0 * mult() * pw("familiar")
		for i in n:
			for j in 3:
				b.shots.spawn("orb", p.fams[i][0], Vector2.from_angle(TAU * j / 3.0 + i) * 160.0, m, {"homing": 7.0, "pierce": 1, "radius": 4.0, "life": 2.5})

# ---------------------------------------------------------------- 御柱：墙
func add_wall(rect: Rect2, kind: String, life := 3.0, mult := 1.0, dps := 0.0) -> void:
	var l := life * (2.0 if G.has("pl_castle") else 1.0)
	walls.append({"rect": rect, "life": l, "max": l, "kind": kind, "mult": mult, "dps": dps})

func pillar_land(x: float, y: float, hw: float) -> void:
	add_wall(Rect2(x - hw, y - 30.0, hw * 2.0, 90.0), "pillar")
	if G.has("pl_quake"):
		var c := Vector2(x, y + 15.0)
		for en: EnemyLayer.Enemy in b.enemies.list:
			if not en.dead and en.pos.distance_to(c) < 50.0:
				en.hurt(20.0 * mult(), b)
		b.bullets.clear_near(c, 36.0, b.fx)
		b.fx.burst(c, Color(1, 0.85, 0.5), 16, 40.0)

func _tick_walls(dt: float, play: bool) -> void:
	var m: float = mult() * (1.4 if G.has("pl_yasaka") else 1.0)
	b.dmg_src = "pillar_side" if G.weapon("pillar_side") != null else "wall"
	# 横扫御柱
	var ws = G.weapon("pillar_side")
	if ws != null and play:
		side_cd -= dt
		if side_cd <= 0.0:
			side_cd = 3.5 / rate("pillar_side")
			var alive: Array = b.enemies.list.filter(func(e): return not e.dead and e.pos.y > 0)
			for k in (2 if G.br("pillar_side") == 0 else 1):
				if alive.is_empty():
					break
				var e = alive[randi() % alive.size()]
				var hl := 40.0 * (1.5 if G.br("pillar_side") == 1 else 1.0)
				var r := Rect2(clampf(e.pos.x - hl, 0, G.FIELD_W - hl * 2), e.pos.y + 18.0, hl * 2.0, 10.0)
				for en: EnemyLayer.Enemy in b.enemies.list:
					if not en.dead and r.grow(26.0).has_point(en.pos):   # 柱子横在目标下方 18 处，判定要够到目标本身
						en.hurt(48.0 * m * pw("pillar_side") * (1.6 if ws.lv >= 2 else 1.0) * (1.4 if G.br("pillar_side") == 1 else 1.0), b)
				add_wall(r, "beam")
				b.shake = maxf(b.shake, 0.1)
				Au.sfx("drum", -8.0, 0.0, 0.8)
	# 注连绳
	var wr = G.weapon("shimenawa")
	if wr != null and play:
		rope_cd -= dt
		if rope_cd <= 0.0:
			rope_cd = 4.0 / rate("shimenawa")
			var tg = b.shots.nearest(b.player.position, b.enemies.list)
			if tg != null:
				var y: float = tg.pos.y + 10.0
				var dps: float = 28.0 * pw("shimenawa") * (1.6 if wr.lv >= 2 else 1.0) * (2.0 if G.br("shimenawa") == 0 else 1.0)
				add_wall(Rect2(clampf(tg.pos.x - 36.0, 0, G.FIELD_W - 72.0), y - 2.0, 72.0, 5.0), "rope", 3.0, 3.0 if G.br("shimenawa") == 1 else 1.0, dps)
	# 挡弹 + 注连绳的持续伤害
	var charge := 0.004 * (2.0 if G.has("pl_yasaka") else 1.0)
	for w in walls:
		w.life -= dt
		var r: Rect2 = w.rect
		for bl: BulletLayer.Bullet in b.bullets.list:
			if not bl.dead and r.has_point(bl.pos):
				bl.dead = true
				b.bullets._van(bl)
				b.add_bomb(charge * w.mult)
				if G.has("pl_epic"):
					b.shots.spawn("orb", bl.pos, Vector2(0, -150.0), 4.0 * mult(), {"homing": 9.0, "radius": 3.0, "life": 2.0})
		if w.dps > 0.0:
			b.dmg_src = "shimenawa"
			for en: EnemyLayer.Enemy in b.enemies.list:
				if not en.dead and r.grow(16.0).has_point(en.pos):
					en.hurt(w.dps * m * dt, b)
	walls = walls.filter(func(w): return w.life > 0.0)

# ---------------------------------------------------------------- 境界裂隙：黑洞
func on_rift_hit() -> void:
	if not hole.is_empty() or b.state != "play":
		return
	rf_hits += 1
	if rf_hits >= rf_need():
		rf_hits = 0
		var pos: Vector2 = b.player.position + Vector2(0, -60)
		pos.y = maxf(pos.y, 40.0)
		hole = {"pos": pos, "t": 2.2, "absorbed": 0}
		b.fx.text(pos + Vector2(0, -20), "黑洞", Color(0.85, 0.6, 1.0))
		Au.sfx("stop", -8.0, 0.0, 0.7)

func _tick_hole(dt: float) -> void:
	hole.t -= dt
	var rad := 62.0 * (1.5 if G.has("rf_range") else 1.0)
	var c: Vector2 = hole.pos
	if G.has("rf_epic"):
		b.player.invuln = maxf(b.player.invuln, 0.1)
	for bl: BulletLayer.Bullet in b.bullets.list:
		if bl.dead:
			continue
		var d: float = bl.pos.distance_to(c)
		if d < rad:
			bl.pos = bl.pos.move_toward(c, (90.0 + (rad - d) * 3.0) * dt)
			bl.vel *= pow(0.9, dt * 60.0)   # 和帧率无关
			if bl.pos.distance_to(c) < 7.0:
				bl.dead = true
				hole.absorbed += 1
				if hole.absorbed % 3 == 0 and yy_seq < 0.0 and G.pair("gapjade"):
					yy_cnt = mini(yy_cnt + 1, yy_need() - 1)   # 最后一格留给阴阳玉自己消弹
	if hole.t <= 0.0:
		var n := clampi(hole.absorbed / 2, 6, 30) * (2 if G.has("rf_quad") else 1)
		for i in n:
			b.shots.spawn("gapshot", c, Vector2.from_angle(TAU * i / n) * 180.0, 6.0 * mult(), {"homing": 9.0, "rot": true, "life": 2.5})
		b.bullets.clear_near(c, rad, b.fx)   # 还没吸进去的弹已经被拖得几乎停住，不清掉会一直留在场上
		b.fx.burst(c, Color(0.8, 0.5, 1.0), 30, 50.0)
		Au.sfx("bomb", -6.0)
		if G.has("rf_train"):
			b.sealfx.train(c.x)
		hole = {}

# ---------------------------------------------------------------- 飞刀
func knife_volley() -> int:
	var w = G.weapon("knife_phantom")
	if w == null:
		return 99
	return int((6 + (3 if w.lv >= 2 else 0)) * (1.5 if G.br("knife_phantom") == 0 else 1.0))

## 杀人玩偶：每第 10 把刀必定暴击
func knife_crit(s) -> void:
	knife_n += 1
	if G.has("kn_doll") and knife_n % 10 == 0:
		s.dmg *= 3.0
		s.big = true

func _tick_knives(_dt: float, play: bool) -> void:
	phantom = phantom.filter(func(s): return not s.dead)
	if phantom.size() < knife_volley() or not play:
		return
	var n := phantom.size()
	var bonus := 1.0 + 0.05 * n   # 停住的刀越多，齐射越痛
	for s in phantom:
		var tg = b.shots.nearest(s.pos, b.enemies.list)
		var dir: Vector2 = Vector2.UP if tg == null else (tg.pos - s.pos).normalized()
		s.vel = dir * 330.0
		s.dmg *= bonus
		s.life = s.age + 2.0
	phantom.clear()
	Au.sfx("eknife", 4.0)
	b.fx.burst(b.player.position + Vector2(0, -20), Color(0.85, 0.9, 1.0), 10, 26.0)
	if G.has("kn_epic"):   # 私人空间：附近敌弹停止
		for bl: BulletLayer.Bullet in b.bullets.list:
			if not bl.dead and bl.delay <= 0.0 and bl.tag == "" and bl.pos.distance_to(b.player.position) < 80.0:
				bl.hold = bl.vel
				bl.vel = Vector2.ZERO
				bl.delay = bl.age + 0.8

# ---------------------------------------------------------------- 蝙蝠
func bat_need() -> float:
	return 220.0 * pow(1.55, G.depth()) * (0.7 if G.run.char == "remilia" else 1.0)   # 蕾米莉亚与蝙蝠系亲和

func on_bat_hit(d: float, vamp: bool) -> void:
	if bat_frenzy > 0.0:
		if G.has("bt_feast"):
			b.add_bomb(0.003)
	else:
		bat_acc += d
		if bat_acc >= bat_need():
			bat_acc = 0.0
			bat_frenzy = 5.0 + (3.0 if G.has("bt_night") else 0.0)
			b.fx.text(b.player.position + Vector2(0, -22), "增殖！", Color(1, 0.4, 0.5))
			Au.sfx("full", -4.0)
			if G.has("bt_epic"):
				b.player.guard_bat = true
	if vamp and not vamp_used:
		vamp_acc += d
		var need := 290.0 * pow(1.55, G.depth()) * (0.6 if G.br("bat_vamp") == 0 else 1.0)
		if vamp_acc >= need:
			vamp_used = true
			G.heal(1)
			b.fx.text(b.player.position + Vector2(0, -22), "吸血 +1", Color(1, 0.45, 0.55))
			Au.sfx("heal")

func _tick_bats(dt: float) -> void:
	if bat_frenzy > 0.0:
		bat_frenzy -= dt
		if bat_frenzy <= 0.0 and G.has("bt_epic"):
			b.player.guard_bat = false

# ---------------------------------------------------------------- 冰
func add_frost(e, n: int) -> void:
	if e.dead or e.frozen_t > 0.0:
		return
	e.frost += n
	if e.frost >= 5:
		e.frost = 0
		e.frozen_t = 1.6
		e.stun_t = maxf(e.stun_t, 1.6 * (0.3 if e.is_boss else 1.0))
		b.fx.burst(e.pos, Color(0.7, 0.95, 1.0), 10, 18.0)
		b.sealfx.on_freeze()
		Au.sfx("ice", -6.0)
		if G.has("ic_epic"):   # 绝对零度：附近的敌弹变成追踪冰晶
			var n2 := 0
			for bl: BulletLayer.Bullet in b.bullets.list:
				if n2 < 10 and not bl.dead and bl.pos.distance_squared_to(e.pos) < 60.0 * 60.0:
					n2 += 1
					bl.dead = true
					b.shots.spawn("ice", bl.pos, bl.vel.normalized() * 120.0, 8.0 * mult(), {"homing": 7.0, "rot": true, "src": "ic_epic"})

func mist_radius() -> float:
	var w = G.weapon("ice_mist")
	if w == null:
		return 0.0
	return 30.0 * (1.3 if w.lv >= 2 else 1.0) * (1.5 if G.br("ice_mist") == 0 else 1.0)

func _tick_ice(dt: float, play: bool) -> void:
	var r := mist_radius()
	if r <= 0.0 or not play:
		return
	for bl: BulletLayer.Bullet in b.bullets.list:   # 雾里的敌弹慢 30%
		if not bl.dead and bl.pos.distance_squared_to(b.player.position) < r * r:
			bl.pos -= bl.vel * dt * 0.3
	mist_cd -= dt
	if mist_cd > 0.0:
		return
	mist_cd = 0.5 / rate("ice_mist")
	var pp: Vector2 = b.player.position
	b.dmg_src = "ice_mist"
	if not b.enemies.list.is_empty():   # 寒雾里凝出的冰晶，自己飞向敌人
		for i in (2 if G.br("ice_mist") == 1 else 1):
			b.shots.spawn("ice", pp + Vector2.from_angle(randf() * TAU) * r * 0.7, Vector2(0, -150.0), (11.0 if G.weapon("ice_mist").lv < 2 else 16.5) * (1.5 if G.br("ice_mist") == 0 else 1.0) * mult() * pw("ice_mist"), {"homing": 6.0, "frost": 1, "slow": 1.0, "src": "ice_mist"})
	for en: EnemyLayer.Enemy in b.enemies.list:
		if not en.dead and en.pos.distance_to(pp) < r + en.radius:
			en.hurt(6.0 * mult() * pw("ice_mist"), b)
			add_frost(en, 2 if G.br("ice_mist") == 1 else 1)

# ---------------------------------------------------------------- 火
## 燃烧中的敌人被击破：爆炸，把火传给附近的敌人
func fire_burst(pos: Vector2) -> void:
	var k := 1.5 if G.has("fr_phoenix") else 1.0
	if G.run.char == "mokou":   # 妹红与火系亲和：爆炸范围 +25%
		k *= 1.25
	var m: float = mult()
	b.dmg_src = "burn"
	for en: EnemyLayer.Enemy in b.enemies.list:
		if not en.dead and en.pos.distance_to(pos) < 36.0 * k + en.radius:
			en.burn_t = 3.0
			en.burn_dps = maxf(en.burn_dps, 8.0 * m)
			en.fire_chain = true
			en.hurt(15.0 * m * k, b)
	b.fx.burst(pos, Color(1, 0.55, 0.2), 18, 36.0 * k)
	if G.has("k_volcano"):   # 富士火山
		for i in 4:
			b.shots.spawn("fire", pos, Vector2.from_angle(randf() * TAU) * 170.0, 13.0 * m, {"burn": 8.0 * m, "homing": 5.0, "big": true, "radius": 5.0, "life": 1.8, "src": "k_volcano"})
	Au.sfx("fire", -8.0, 0.1, 1.3)

func add_patch(pos: Vector2) -> void:
	patches.append([pos, 1.5 * (2.0 if G.br("fire_bird") == 0 else 1.0)])

## 藤原之火：被弹时身边爆发火焰
func fujiwara() -> void:
	var pp: Vector2 = b.player.position
	for en: EnemyLayer.Enemy in b.enemies.list:
		if not en.dead and en.pos.distance_to(pp) < 64.0:
			en.burn_t = 3.0
			en.burn_dps = maxf(en.burn_dps, 10.0 * mult())
	b.bullets.clear_near(pp, 50.0, b.fx)
	b.fx.burst(pp, Color(1, 0.5, 0.2), 24, 50.0)

func _tick_fire(dt: float) -> void:
	if patches.is_empty():
		return
	patch_cd -= dt
	var hit := patch_cd <= 0.0
	if hit:
		patch_cd = 0.2
	var m: float = mult()
	for pt in patches:
		pt[1] -= dt
		if hit:
			for en: EnemyLayer.Enemy in b.enemies.list:
				if not en.dead and en.pos.distance_to(pt[0]) < 9.0 + en.radius:
					en.burn_t = 3.0
					en.burn_dps = maxf(en.burn_dps, 8.0 * m)
	patches = patches.filter(func(pt): return pt[1] > 0.0)

# ---------------------------------------------------------------- 月
func on_moon(crit: bool) -> void:
	if crit:
		luck = mini(luck + 1, luck_max())
		if bat_frenzy <= 0.0 and G.pair("bloodmoon"):
			on_bat_hit(bat_need() * 0.04, false)
	else:
		luck = maxi(0, luck - 1) if G.has("mn_tide") else 0

func luck_max() -> int:
	return 5 + (3 if G.has("mn_epic") else 0)

## 月光柱：贯穿敌人所在的整列
func moon_pillar(x: float) -> void:
	if beam_cd > 0.0 or luck < luck_max():
		return
	beam_cd = 1.5
	b.shots.src = "mn_full"
	beam(Vector2(x, b.field_h + 10.0), -PI / 2.0, 16.0, 60.0 * mult(), Color(1.0, 0.9, 0.6), false, false, b.field_h + 20.0)
	b.shots.src = ""
	Au.sfx("laser", -10.0)

## 狂气之瞳：暴击时附近敌弹被扰乱、偏向两侧
func moon_eye(pos: Vector2) -> void:
	for bl: BulletLayer.Bullet in b.bullets.list:
		if not bl.dead and bl.pos.distance_to(pos) < 40.0:
			bl.vel = bl.vel.rotated(0.9 if bl.pos.x > pos.x else -0.9)
	b.fx.burst(pos, Color(1, 0.4, 0.5), 8, 30.0)

# ---------------------------------------------------------------- 绘制
## 御柱和注连绳画在敌人下面一层（由 battle 的 wall_layer 调用），不会把 Boss 整个盖住
func draw_walls(ci: Node2D) -> void:
	for w in walls:
		var r: Rect2 = w.rect
		var a2: float = clampf(w.life / 0.4, 0.0, 1.0)
		match w.kind:
			"pillar":
				ci.draw_rect(r, Color(0.62, 0.38, 0.2, 0.85 * a2))
				ci.draw_rect(Rect2(r.position.x, r.position.y + 8, r.size.x, 3), Color(0.95, 0.9, 0.75, 0.9 * a2))
				ci.draw_rect(Rect2(r.position.x + 1, r.position.y, 2, r.size.y), Color(0.85, 0.6, 0.35, 0.8 * a2))
			"beam":
				ci.draw_rect(r, Color(0.62, 0.38, 0.2, 0.85 * a2))
				ci.draw_rect(Rect2(r.position.x + r.size.x / 2 - 2, r.position.y, 4, r.size.y), Color(0.95, 0.9, 0.75, 0.9 * a2))
			"rope":
				ci.draw_rect(Rect2(r.position.x - 3, r.position.y - 10, 5, 16), Color(0.62, 0.38, 0.2, 0.9 * a2))
				ci.draw_rect(Rect2(r.end.x - 2, r.position.y - 10, 5, 16), Color(0.62, 0.38, 0.2, 0.9 * a2))
				ci.draw_line(Vector2(r.position.x, r.position.y + 2), Vector2(r.end.x, r.position.y + 2), Color(0.95, 0.9, 0.75, a2), 2.0)
				for k in 4:
					var x: float = r.position.x + r.size.x * (k + 1) / 5.0
					ci.draw_rect(Rect2(x - 1, r.position.y + 3, 3, 6), Color(1, 1, 1, 0.9 * a2))

## 左下角的一条计量：两个字加一段条，满了条会亮
func _gauge(f: Font, y: float, ln: Array) -> void:
	var fr: float = clampf(ln[1], 0.0, 1.0)
	var c: Color = ln[2]
	draw_rect(Rect2(2, y - 9.0, 50.0, 10.5), Color(0.04, 0.02, 0.1, 0.42 * _gauge_a))
	draw_string(f, Vector2(4, y), ln[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(c, _gauge_a))
	if ln[1] < 0.0:
		return
	var r := Rect2(26, y - 6.0, 24.0, 4.0)
	draw_rect(r, Color(c.darkened(0.7), 0.8 * _gauge_a))
	if fr >= 1.0:
		var g := 0.75 + 0.25 * sin(t * 8.0)
		draw_rect(r.grow(1.0), Color(c.lightened(0.5), 0.5 * g * _gauge_a))
	draw_rect(Rect2(r.position, Vector2(r.size.x * fr, r.size.y)), Color(c.lightened(0.35) if fr >= 1.0 else c, _gauge_a))
	for i in range(1, int(ln[3])):
		draw_rect(Rect2(r.position.x + r.size.x * i / float(ln[3]) - 0.5, r.position.y, 1.0, r.size.y), Color(0.04, 0.02, 0.1, _gauge_a))

func _draw() -> void:
	var yt := G.tex("yinyang")
	for o in orbs:
		var s: float = o.get("r", 6.0) / 6.0
		var sz := yt.get_size() * s
		draw_texture_rect(yt, Rect2(o.pos - sz / 2.0, sz), false)
	if yy_seq >= 0.0 and yy_stage >= 2:   # 子技能第二段：大球横扫
		var a: float = yy_seq * 18.0
		var c: Vector2 = b.player.position + Vector2.from_angle(a) * 40.0
		var sz2 := yt.get_size() * 3.0
		draw_texture_rect(yt, Rect2(c - sz2 / 2.0, sz2), false, Color(1, 1, 1, 0.9))
		draw_arc(b.player.position, 58.0, 0, TAU, 40, Color(1, 0.7, 0.7, 0.5), 2.0)
	var vis: float = G.meta.settings.get("shot", 7) / 10.0
	for pt in patches:   # 火鸟的燃烧路线
		var a3: float = clampf(pt[1] / 0.5, 0.0, 1.0)
		# 画成一簇簇小火苗：以前是圆点，和敌弹、零钱混在一起分不清
		var ft := G.tex("flame%d" % (int(t * 8.0 + pt[0].y * 0.13) % 2))
		var fz := ft.get_size() * (0.7 + 0.3 * a3)
		draw_texture_rect(ft, Rect2(pt[0] - Vector2(fz.x / 2.0, fz.y * 0.6), fz), false, Color(1, 1, 1, 0.75 * a3 * vis))
	if am_ring > 0:   # 护身灵符
		var at := G.tex("amulet")
		for k in am_ring:
			var ang := t * 3.0 + TAU * k / 8.0
			draw_set_transform(b.player.position + Vector2.from_angle(ang) * 15.0, ang + PI / 2.0, Vector2.ONE)
			draw_texture(at, -at.get_size() / 2.0)
		draw_set_transform(Vector2.ZERO)
	if G.has("fm_wire") and G.familiar_count() > 0:   # 魔力之线
		for fm in b.player.fams.slice(0, G.familiar_count()):
			draw_line(b.player.position, fm[0], Color(0.75, 0.85, 1.0, 0.55 + 0.25 * sin(t * 9.0)), 1.0)
	var mr := mist_radius()
	if mr > 0.0:   # 冰雾
		draw_circle(b.player.position, mr, Color(0.7, 0.9, 1.0, 0.08))
		draw_arc(b.player.position, mr, t, t + TAU, 40, Color(0.8, 0.95, 1.0, 0.35), 1.0)
	if bat_frenzy > 0.0 and G.has("bt_epic"):   # 不夜城：蝙蝠环绕
		var bt := G.tex("bat")
		for k in 6:
			var bp: Vector2 = b.player.position + Vector2.from_angle(t * 4.0 + TAU * k / 6.0) * 16.0
			draw_texture(bt, bp - bt.get_size() / 2.0, Color(1, 1, 1, 0.85))
	if not hole.is_empty():
		var c2: Vector2 = hole.pos
		var rad := 62.0 * (1.5 if G.has("rf_range") else 1.0)
		draw_circle(c2, 12.0 + sin(t * 9.0) * 1.5, Color(0.05, 0.0, 0.1, 0.95))
		draw_arc(c2, 14.0, t * 4.0, t * 4.0 + PI * 1.4, 20, Color(0.85, 0.5, 1.0), 2.0)
		draw_arc(c2, rad, 0, TAU, 48, Color(0.7, 0.4, 1.0, 0.25), 1.0)
	# 系列计量（左下角）
	var f := G.font
	var y: float = b.field_h - (76.0 if G.meta.settings.get("left", false) else 50.0)
	var lines := []   # [两个字, 走了几成（-1 = 只写字）, 颜色, 分几格（0 = 不分）]
	if not _orb_specs().is_empty():
		lines.append(["阴阳", yy_cnt / float(yy_need()), Color(1, 0.7, 0.7), 0])
	if G.has_fam("needle"):
		lines.append(["集中", nd_stack / 5.0, Color(0.8, 0.9, 1.0), 5])
	if G.has_fam("laser") and heat > 0.05:
		lines.append(["过热", heat / 3.0, Color(1, 0.75, 0.5), 0])
	if G.has_fam("star"):
		lines.append(["流星", st_dist / st_need(), Color(1, 1, 0.6), 0])
	if G.has_fam("rift"):
		lines.append(["隙间", rf_hits / float(rf_need()), Color(0.85, 0.6, 1.0), 0])
	if b.sana.on:
		lines.append(b.sana.hud_line())
	if b.saku.on:
		lines.append(b.saku.hud_line())
	if G.weapon("knife_phantom") != null:
		lines.append(["幻刀", phantom.size() / float(knife_volley()), Color(0.85, 0.9, 1.0), 0])
	if G.has_fam("bat"):
		lines.append(["增殖 %ds" % ceili(bat_frenzy), -1.0, Color(1, 0.5, 0.6), 0] if bat_frenzy > 0.0 else ["增殖", bat_acc / bat_need(), Color(1, 0.5, 0.6), 0])
	if G.has_fam("moon") and luck > 0:
		lines.append(["月运 %d" % luck, -1.0, Color(1, 0.6, 0.65), 0])
	if G.weapon("clay") != null or G.weapon("clay_bow") != null:
		var cn: int = clay.count("clay") + clay.count("clay_bow")
		lines.append(["埴轮", clay.alive().size() / maxf(1.0, cn), Color(1, 0.8, 0.6), cn])
	if G.has_fam("flower"):
		lines.append(["种花", flower.plants.size() / maxf(1.0, flower.cap()), Color(1, 0.8, 0.88), flower.cap()])
	if G.has_fam("slash"):
		lines.append(["剑意", slash.intent / float(slash.need()), Color(0.75, 1.0, 0.9), 0])
	var box := Rect2(0, y - 11.0 * lines.size(), 54.0, 11.0 * lines.size() + 6.0).grow(14.0)   # 人物走进来时变淡，免得和身边的子弹混在一起
	_gauge_a = move_toward(_gauge_a, 0.25 if box.has_point(b.player.position) else 0.9, get_process_delta_time() * 3.0)
	for ln in lines:
		_gauge(f, y, ln)
		y -= 11.0
