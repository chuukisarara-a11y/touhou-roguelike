class_name EnemyLayer
extends Node2D
## 敌人层：杂鱼与 Boss 的移动、攻击、状态与绘制。

class Enemy:
	var id: int
	var kind := ""
	var def := {}
	var pos: Vector2
	var hp := 1.0
	var max_hp := 1.0
	var radius := 7.0
	var coins := 1
	var flash := 0.0
	var t := 0.0
	var dead := false
	var gone := false
	var move := {}
	var mphase := 0
	var stay := 0.0
	var atk_t := 1.0
	var burn_t := 0.0
	var elec := 0             # 雷系：身上的静电层数
	var twin_who := 0         # 秘封双星：上一次被谁打中
	var twin_t := -9.0
	var burn_dps := 0.0
	var slow_t := 0.0
	var steam_cd := 0.0
	var ice_mark := false
	# Boss 专用
	var is_boss := false
	var phases := []
	var phase_i := 0
	var pt := 0.0
	var ease_ch := 1.0   # 按章的快慢（G.EASE_CH）
	var ease_k := 1.0   # 出弹快慢：整个 Boss 的 ease 乘上这张符卡的 ease
	var spell_t := 0.0    # 符卡已用时间：限时用，不受减速、定身影响（pt 只管弹幕节奏）
	var tm := {}
	var pause := 0.0
	var target: Vector2
	var hp_mult := 1.0
	# 外观与机制
	var tex := ""
	var anim := false
	var tint := Color.WHITE
	var scale := 1.0
	var mech := ""
	var owner = null      # 使魔所属的本体
	var ang := 0.0
	var shield_n := 0     # 还活着的使魔数量
	var armor := false    # 被护卫型敌人保护中
	var split_lv := 0
	var vel := Vector2.ZERO
	var stun_t := 0.0     # 被封印札定住
	var stick := 0        # 贴符爆破：身上贴着的符札
	var frost := 0        # 冰冻层数（满 5 层冻住）
	var frozen_t := 0.0
	var fire_chain := false   # 被爆炸点燃的（没有「不死鸟」时不再连锁）
	var sealed := false

	func hurt(d: float, battle) -> void:
		if dead or pause > 0.0 or battle.trial != null:
			return
		if MobMech.faded(self):   # 若隐若现的：看不清的时候打不到
			return
		if mech == "shield" and shield_n > 0:
			flash = 0.03
			return
		if armor:
			d *= 0.35
		d *= G.target_mult(self)
		if frozen_t > 0.0 and G.has("ic_perfect"):   # 完美冻结：镭射、斩击、符卡等所有伤害都算
			d *= 1.4
		hp -= d
		if battle.has_method("on_dealt"):
			battle.on_dealt(d)
		flash = 0.06
		Au.sfx("hit", -8.0)
		if hp <= 0.0:
			if is_boss and phase_i < phases.size() - 1:
				phase_i += 1
				load_phase()
				battle.on_boss_phase(self)
			else:
				dead = true
				battle.on_enemy_killed(self)

	func load_phase() -> void:
		max_hp = phases[phase_i].hp * hp_mult
		hp = max_hp
		pt = 0.0
		ease_k = def.get("ease", 1.0) * phases[phase_i].get("ease", 1.0) * ease_ch
		spell_t = 0.0
		tm.clear()
		pause = 1.2
		burn_t = 0.0

	## 有名字的符卡限时（秒）；没名字的普通攻击不限时
	func time_limit() -> float:
		if phases[phase_i].name == "":
			return 60.0   # 没名字的阶段也有时限，免得打不动时拖上几分钟
		return phases[phase_i].get("time", 45.0)

	func phase_name() -> String:
		return phases[phase_i].name

var list := []
var _next_id := 1

var diving := []   # 钻进隙间、正在屏幕下方预警的敌人（不在 list 里，打不到也碰不到）

func alive() -> int:
	return list.size() + diving.size()

func spawn(kind: String, move: Dictionary, hp_mult: float, opts := {}) -> Enemy:
	var e := Enemy.new()
	var d: Dictionary = Db.ENEMIES[kind]
	e.id = _next_id; _next_id += 1
	e.kind = kind; e.def = d
	e.radius = d.r; e.coins = d.coins
	e.move = move
	e.atk_t = randf_range(0.5, 1.3)
	e.tex = d.tex
	e.anim = d.get("anim", false)
	if e.tex.begins_with("@"):   # 借用本章杂鱼的外观
		var mk: String = Waves._mobs[int(e.tex.substr(1))]   # 跟这一场用的那组小怪一致
		e.tex = Db.ENEMIES[mk].tex
		e.anim = Db.ENEMIES[mk].get("anim", false)
	e.tint = d.get("tint", Color.WHITE)
	e.mech = d.get("mech", "")
	e.split_lv = opts.get("split_lv", 2 if e.mech == "split" else 0)
	e.scale = opts.get("scale", d.get("scale", 1.0))
	e.radius *= e.scale / d.get("scale", 1.0)
	e.max_hp = d.hp * hp_mult * G.DIFF_HP * G.asc_hp() * opts.get("hp_k", 1.0); e.hp = e.max_hp
	match move.type:
		"hover", "mirror", "gapdive":
			e.pos = Vector2(move.tx + randf_range(-20, 20), -12)
			e.stay = move.get("stay", 8.0)
		"orbit":
			e.owner = move.owner
			e.ang = move.ang
			e.pos = e.owner.pos
		"drift", "fly":
			e.pos = move.pos
			e.vel = move.vel
		"curve":
			e.pos = move.p[0]
		"wheel":
			e.pos = Vector2(move.cx, -14.0 - move.r) + Vector2.from_angle(move.ang) * move.r
		"run":
			e.pos = Vector2(-12.0 if move.dir > 0 else G.FIELD_W + 12.0, move.y)
		"chase":
			e.pos = Vector2(move.x0, -10)
			e.vel = Vector2(0, 40)
		_:
			e.pos = Vector2(move.x0, -10)
	list.append(e)
	return e

## 这一场用哪几张符卡：候补的有一半机会换掉它对应的那张
static func pick_phases(all: Array) -> Array:
	var out := all.filter(func(p): return not p.has("alt") and not p.has("lw"))
	var alts := {}   # 同一张可以有几张候补：先抽要不要换，再抽换成哪张
	for p in all:
		if p.has("alt"):
			alts.get_or_add(p.alt, []).append(p)
	for i in alts:
		if randf() < alts[i].size() / (alts[i].size() + 1.0) or G.rule("d_alt") or OS.get_cmdline_user_args().has("--alt"):   # --alt：测试时必出候补
			out[i] = alts[i].pick_random()
	for p in all:
		if p.has("lw") and (G.asc() >= p.lw or G.rule("c_lw")):
			out.append(p)
	return out

func spawn_boss(bid: String, hp_mult: float, own := {}) -> Enemy:   # own：弹幕试炼的出题人，不在 BOSSES 里
	var e := Enemy.new()
	var d: Dictionary = own if not own.is_empty() else Db.BOSSES[bid]
	e.id = _next_id; _next_id += 1
	e.kind = bid; e.def = d; e.is_boss = true
	e.radius = d.r; e.coins = d.coins
	e.phases = pick_phases(d.phases); e.hp_mult = hp_mult * G.DIFF_BOSS_HP * G.asc_hp() * (1.0 + (0.08 * G.asc_k() if G.asc() >= 7 else 0.0)) * (1.15 if G.rule("d_alt") else 1.0)
	e.pos = Vector2(G.FIELD_W / 2, -20)
	e.target = Vector2(G.FIELD_W / 2, 62)
	if own.is_empty() and not bid.ends_with("_ex"):
		e.ease_ch = G.ease_ch("elite" if G.chap(G.run.chapter).elites.has(bid) else "boss")
	e.load_phase()
	e.pause = 1.8
	list.append(e)
	return e

var _h := 356.0

var _crowd := 1.0   # 场上敌弹太多时，小怪出弹自动放慢（180 发以内不变，420 发以上只剩四分之一）

func tick(dt: float, battle) -> void:
	_crowd = clampf(1.0 - (battle.bullets.list.size() - 180) / 320.0, 0.25, 1.0)
	var h: float = battle.field_h
	_h = h
	var pp: Vector2 = battle.player.position
	# 护盾（数使魔）与护卫（附近敌人减伤）
	for e: Enemy in list:
		e.armor = false
		e.shield_n = 0
	for e: Enemy in list:
		if e.dead:
			continue
		if e.owner != null and not e.owner.dead:
			e.owner.shield_n += 1
		if e.mech == "guard":
			for o: Enemy in list:
				if o != e and not o.dead and not o.is_boss and o.pos.distance_squared_to(e.pos) < 56.0 * 56.0:
					o.armor = true
	_spread(dt, h)
	for e: Enemy in list:
		if e.dead:
			continue
		e.flash -= dt
		e.steam_cd -= dt
		if e.burn_t > 0.0:
			e.burn_t -= dt
			battle.dmg_src = "burn"
			e.hurt(e.burn_dps * dt * (1.4 if G.has("fr_phoenix") else 1.0) * (1.6 if G.has("q_coal") else 1.0), battle)
			e.flash = -1.0
			if e.dead:
				continue
		var edt := dt
		if e.is_boss and e.pause > 0.0:   # 出场、换符卡的无敌时间不受减速和定身影响，否则会被拉长
			e.stun_t = 0.0
			e.slow_t = 0.0
		elif e.is_boss:
			e.spell_t += battle.ts_real if battle.timestop > 0.0 else dt
			var lim: float = e.time_limit()
			if lim > 0.0 and e.spell_t >= lim and battle.state == "play":   # 放在定身判断之前，定住也照样到时
				battle.on_spell_timeout(e)
				continue
		e.frozen_t -= dt
		if e.stun_t > 0.0:   # 定身 / 冻住：不动也不攻击
			e.stun_t -= dt
			continue
		if e.slow_t > 0.0:
			e.slow_t -= dt
			edt *= 0.5
		e.t += edt
		battle.bullets.by = e.kind
		if e.is_boss:
			_tick_boss(e, battle.ts_real if battle.timestop > 0.0 else edt, battle)
		else:
			_tick_mob(e, edt, h, battle)
			MobMech.tick(e, edt, battle)
		if battle.state == "play" and e.pos.distance_squared_to(pp) < (e.radius + 2.0) * (e.radius + 2.0):
			if not battle.ram(e):
				battle.rewind.hit = [battle.player.position, -2, 0, e.kind]
				battle.player_hit(e.kind)
	battle.bullets.by = ""
	# 钻进隙间的敌人：从 list 拿出来，预警结束后从屏幕下方冲出
	for e: Enemy in list:
		if e.mphase == 3 and not e.dead and not e.gone:
			diving.append(e)
	for e: Enemy in list:
		if e.gone and not e.dead and e.move.type not in ["orbit", "fly", "raid"]:   # 放跑的
			battle.feat["fled"] = battle.feat.get("fled", 0) + 1
	list = list.filter(func(e): return not e.dead and not e.gone and e.mphase != 3)
	for e in diving:
		e.tm.warn -= dt
		if e.tm.warn <= 0.0:
			e.pos = Vector2(e.tm.wx, h + 12.0)
			e.vel = Vector2(0, -190.0)
			e.mphase = 4
			list.append(e)
			battle.fx.burst(Vector2(e.tm.wx, h - 4.0), Color(0.8, 0.45, 1.0), 22, 40.0)
			Au.sfx("warn", -6.0)
			for k in 10:   # 冲出来时撒一圈慢弹
				battle.bullets.add(Vector2(e.tm.wx, h - 6.0), Vector2.from_angle(PI + k * PI / 9.0) * 46.0, 0, 5)
	diving = diving.filter(func(e): return e.mphase == 3)
	queue_redraw()

## 停在上方的小怪挤在一起时，慢慢互相让开，免得叠成一团看不清
func _spread(dt: float, h: float) -> void:
	var hv: Array = list.filter(func(e): return not e.dead and not e.is_boss and e.move.type == "hover" and e.mphase < 2)
	for i in hv.size():
		var a: Enemy = hv[i]
		for j in range(i + 1, hv.size()):
			var o: Enemy = hv[j]
			var d := Vector2(a.move.tx - o.move.tx, a.move.ty - o.move.ty)
			var want: float = a.radius + o.radius + 7.0
			var ln := d.length()
			if ln >= want:
				continue
			var push := (Vector2.from_angle(i * 2.4) if ln < 0.5 else d / ln) * minf(26.0 * dt, want - ln)
			for x in [[a, push], [o, -push]]:
				x[0].move.tx = clampf(x[0].move.tx + x[1].x, 14.0, G.FIELD_W - 14.0)
				x[0].move.ty = clampf(x[0].move.ty + x[1].y, 34.0, h * 0.42)

func _tick_mob(e: Enemy, dt: float, h: float, battle) -> void:
	var can_shoot := false
	var pp: Vector2 = battle.player.position
	match e.move.type:
		"raid":   # 位置由 raid.gd 管
			return
		"orbit":   # 绕着本体转的使魔
			if e.owner == null or e.owner.dead or e.owner.gone:
				e.gone = true
				return
			e.pos = e.owner.pos + Vector2.from_angle(e.ang + e.t * 1.7) * e.move.r
			can_shoot = true
		"drift":   # 分裂出来的碎片：往下飘
			e.vel.y = minf(e.vel.y + 30.0 * dt, 70.0)
			e.vel.x = move_toward(e.vel.x, 0.0, 40.0 * dt)
			e.pos += e.vel * dt
			if e.pos.y > h + 16:
				e.gone = true
		"fly":   # 鵺的飞碟：横着飞过去，出弹由符卡自己管
			if e.owner == null or e.owner.dead:
				e.gone = true
				return
			e.pos = Vector2(e.pos.x + e.vel.x * dt, e.move.pos.y + sin(e.t * 2.2) * 6.0)
			if e.pos.x < -18.0 or e.pos.x > G.FIELD_W + 18.0:
				e.gone = true
		"chase":   # 自爆型：追着自机飞，靠近就爆炸
			var want: Vector2 = (pp - e.pos).normalized() * 52.0
			e.vel = e.vel.move_toward(want, 45.0 * dt)
			e.pos += e.vel * dt
			if e.pos.distance_to(pp) < 24.0 and battle.state == "play":
				e.dead = true
				battle.on_enemy_killed(e)
				return
			if e.t > 14.0:
				e.gone = true
		"curve":   # 沿一条弧线飞过去（三次贝塞尔曲线，p 是四个点，dur 秒飞完）
			var k: float = e.t / e.move.dur
			if k >= 1.0:
				e.gone = true
			else:
				var p: Array = e.move.p
				e.pos = p[0].bezier_interpolate(p[1], p[2], p[3], k)
			can_shoot = e.pos.x > 6.0 and e.pos.x < G.FIELD_W - 6.0 and e.pos.y > 10.0 and e.pos.y < h * 0.5
		"wheel":   # 转轮：一圈小怪转着落下来，转够 stay 秒再一起升上去
			var top: float = -14.0 - e.move.r
			var cy: float = minf(top + e.t * 70.0, e.move.cy)
			var left: float = e.t - (e.move.cy - top) / 70.0 - e.move.stay
			if left > 0.0:
				cy -= left * 60.0
				if cy < top:
					e.gone = true
			can_shoot = cy >= e.move.cy - 1.0
			e.pos = Vector2(e.move.cx + sin(e.t * 0.7) * e.move.get("sway", 0.0), cy) + Vector2.from_angle(e.move.ang + e.t * e.move.spin) * e.move.r
		"run":     # 逃跑型：横穿屏幕，不攻击
			e.pos.x += e.move.dir * 62.0 * dt
			e.pos.y = e.move.y + sin(e.t * 3.0) * 10.0
			if e.pos.x < -16 or e.pos.x > G.FIELD_W + 16:
				e.gone = true
		"mirror":  # 镜像型：总是待在自机的左右镜像位置
			if e.mphase == 0:
				e.pos = e.pos.move_toward(Vector2(e.move.tx, e.move.ty), 80.0 * dt)
				if e.pos.y >= e.move.ty - 1.0:
					e.mphase = 1
			else:
				e.pos.x = move_toward(e.pos.x, G.FIELD_W - pp.x, 70.0 * dt)
				e.stay -= dt
				can_shoot = true
				if e.stay <= 0.0:
					e.pos.y -= 60.0 * dt
					if e.pos.y < -14:
						e.gone = true
	if e.move.type == "gapdive":   # 隙间型：在上方停一会儿 → 沉进隙间 → 下方预警 1 秒 → 从下往上冲出来
		match e.mphase:
			0:
				e.pos = e.pos.move_toward(Vector2(e.move.tx, e.move.ty), 80.0 * dt)
				if e.pos.distance_to(Vector2(e.move.tx, e.move.ty)) < 1.0:
					e.mphase = 1
					e.stay = 2.2
			1:
				e.stay -= dt
				can_shoot = true
				if e.stay <= 0.0:
					e.mphase = 2
					e.tm["sink"] = 0.5
			2:
				e.tm.sink -= dt
				if e.tm.sink <= 0.0:
					battle.fx.burst(e.pos, Color(0.8, 0.45, 1.0), 14, 26.0)
					e.tm["wx"] = clampf(pp.x + randf_range(-26.0, 26.0), 18.0, G.FIELD_W - 18.0)
					e.tm["warn"] = 1.0
					e.mphase = 3
			4:
				e.vel.y = move_toward(e.vel.y, -18.0, 150.0 * dt)
				e.pos += e.vel * dt
				if e.pos.y < h * 0.5:
					e.mphase = 5
					e.stay = 1.8
			5:
				e.stay -= dt
				can_shoot = true
				e.pos.y -= (0.0 if e.stay > 0.0 else 70.0) * dt
				if e.pos.y < -14:
					e.gone = true
	if e.move.type == "hover":
		match e.mphase:
			0:
				e.pos = e.pos.move_toward(Vector2(e.move.tx, e.move.ty), 80.0 * dt)
				if e.pos.distance_to(Vector2(e.move.tx, e.move.ty)) < 1.0:
					e.mphase = 1
			1:
				e.stay -= dt
				e.pos = Vector2(e.move.tx + sin(e.t * 1.3) * 6.0, e.move.ty + sin(e.t * 2.1) * 3.0)
				can_shoot = true
				if e.stay <= 0.0:
					e.mphase = 2
			2:
				e.pos.y -= 50.0 * dt
				if e.pos.y < -14:
					e.gone = true
	elif e.move.type == "swoop":
		e.pos.y += e.move.speed * dt
		e.pos.x = e.move.x0 + sin(e.t * 2.2) * 28.0 * e.move.dir
		can_shoot = e.pos.y > 10 and e.pos.y < h * 0.5
		if e.pos.y > h + 14:
			e.gone = true
	if can_shoot and e.def.atk != "" and not MobMech.faded(e):
		e.atk_t -= dt * _crowd
		if e.atk_t <= 0.0:
			e.atk_t = e.def.cd / (G.DIFF_RATE * G.asc_rate() * G.ease_ch("mob")) * randf_range(0.85, 1.15)
			battle.bullets.skin = Skins.MOB.get(e.def.atk, {})
			Pat.enemy_attack(e, battle)
			battle.bullets.skin = {}

func _tick_boss(e: Enemy, dt: float, battle) -> void:
	battle.bullets.ease_v = pow(minf(1.0, e.ease_k), 0.45)   # 放慢出弹的符卡，弹也飞得稍慢一点
	e.pos = e.pos.move_toward(e.target, 34.0 * dt)
	if e.pause > 0.0:
		e.pause -= dt
		return
	if Pat.every(e, "_mv", 3.6, dt):
		e.target = Vector2(randf_range(45, G.FIELD_W - 45), randf_range(48, 82))
	e.pt += dt
	if G.bot:
		G.bot_pat.get_or_add(e.phases[e.phase_i].pat, [0.0, 0])[0] += dt
	battle.bullets.boss_skin = Skins.BOSS.get(e.phases[e.phase_i].pat, {})
	battle.bullets.skin = battle.bullets.boss_skin
	Pat.boss(e, e.phases[e.phase_i].pat, dt, battle)
	battle.bullets.skin = {}

## 下方的隙间预警：闪烁的裂缝 + 红色感叹号 + 冲出路线
func _draw_dive_warn(h: float) -> void:
	for e in diving:
		var x: float = e.tm.wx
		var k: float = 1.0 - e.tm.warn          # 0 → 1，越接近冲出越明显
		var blink: float = 0.55 + 0.45 * absf(sin(e.tm.warn * 18.0))
		draw_rect(Rect2(x - 7, h * 0.5, 14, h * 0.5), Color(1, 0.2, 0.3, 0.06 + 0.1 * k))
		draw_set_transform(Vector2(x, h - 8), 0, Vector2(1, 0.32))
		var rr := 8.0 + 8.0 * k
		draw_circle(Vector2.ZERO, rr, Color(0.12, 0.0, 0.2, 0.95))
		draw_arc(Vector2.ZERO, rr, 0, TAU, 28, Color(0.9, 0.5, 1.0, blink), 2.5)
		draw_set_transform(Vector2.ZERO)
		var red := Color(1, 0.25, 0.3, blink)
		draw_rect(Rect2(x - 1.5, h - 40, 3, 11), red)
		draw_rect(Rect2(x - 1.5, h - 26, 3, 3), red)

func _draw() -> void:
	_draw_dive_warn(_h)
	for e: Enemy in list:
		var tn: String = e.tex if not e.is_boss else e.phases[e.phase_i].get("tex", e.def.tex)
		if (e.anim if not e.is_boss else e.def.get("anim", false)):
			tn += "_%d" % (int(e.t * 5.0) % 2)
		var t: Texture2D = G.tex(tn)
		var sz: Vector2 = t.get_size() * e.scale
		var p: Vector2 = (e.pos - sz / 2.0)
		if e.is_boss:
			p.y += sin(e.t * 2.5) * 2.0
		# 机制提示
		if e.mech == "shield" and e.shield_n > 0:
			draw_arc(e.pos, e.radius + 6.0, 0, TAU, 28, Color(0.75, 0.55, 1.0, 0.75), 1.5)
			draw_circle(e.pos, e.radius + 6.0, Color(0.6, 0.4, 1.0, 0.12))
		if e.mech == "guard":
			draw_arc(e.pos, 56.0, 0, TAU, 40, Color(1.0, 0.85, 0.4, 0.25), 1.0)
		if e.armor:
			draw_arc(e.pos, e.radius + 3.0, 0, TAU, 20, Color(1.0, 0.85, 0.4, 0.8), 1.0)
		MobMech.draw_under(self, e)
		if e.mech == "bomber":
			draw_circle(e.pos, e.radius + 2.0 + sin(e.t * 12.0) * 1.5, Color(1, 0.3, 0.3, 0.25))
		if e.mech == "gap" and e.mphase == 2:   # 正在沉进隙间
			draw_set_transform(e.pos + Vector2(0, 6), 0, Vector2(1, 0.3))
			draw_circle(Vector2.ZERO, 14.0, Color(0.15, 0.0, 0.25, 0.9))
			draw_arc(Vector2.ZERO, 14.0, 0, TAU, 24, Color(0.85, 0.5, 1.0), 2.0)
			draw_set_transform(Vector2.ZERO)
		var c: Color = e.tint
		if e.mech == "gap" and e.mphase == 2:
			c.a = clampf(e.tm.sink / 0.5, 0.0, 1.0)
		if MobMech.faded(e):
			c.a = 0.22
		elif e.flash > 0.0:
			c = Color(1.5, 1.45, 1.45) if e.is_boss else Color(2.4, 2.4, 2.4)   # 一直被打的时候也要看得清是谁
		elif e.burn_t > 0.0:
			c = Color(1.6, 1.0, 0.7)
		elif e.frozen_t > 0.0:
			c = Color(0.55, 1.1, 2.2)
		elif e.slow_t > 0.0:
			c = Color(0.7, 1.0, 1.7)
		if e.is_boss and e.pause > 0.0 and int(e.pause * 12.0) % 2 == 0:
			c.a = 0.5
		draw_texture_rect(t, Rect2(p, sz), false, c)
		MobMech.draw_mark(self, e, c.a)
		if e.stun_t > 0.0:   # 被封印札定住：头上一张符
			draw_rect(Rect2(e.pos.x - 3, p.y - 6, 6, 8), Color(1, 0.95, 0.85))
			draw_rect(Rect2(e.pos.x - 2, p.y - 4, 4, 1), Color(0.9, 0.2, 0.25))
			draw_rect(Rect2(e.pos.x - 2, p.y - 1, 4, 1), Color(0.9, 0.2, 0.25))
		if not e.is_boss and e.hp < e.max_hp:
			var w := 14.0
			draw_rect(Rect2(e.pos.x - w / 2, p.y - 3, w, 2), Color(0.1, 0.1, 0.15))
			draw_rect(Rect2(e.pos.x - w / 2, p.y - 3, w * maxf(e.hp, 0) / e.max_hp, 2), Color(1, 0.35, 0.4))
