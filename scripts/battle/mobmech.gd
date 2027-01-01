class_name MobMech
## 第二批机制小怪（v0.85）：背药箱的、提铃的、手拉手的、拉帘子的、揣磁石的、打鼓的、若隐若现的、扛烟花筒的。
## 前九种写在 enemies.gd / battle.gd 里。每种头上有个小标记（mk_*），画面和图鉴都用得到。

const MARK := {"heal": "mk_heal", "bell": "mk_bell", "twin": "mk_twin", "curtain": "mk_curtain", "magnet": "mk_magnet", "drum": "mk_drum", "fade": "mk_fade", "shell": "mk_shell"}
const HEAL_R := 62.0
const MAG_R := 78.0
const REVIVE := 3.5
const REVIVES := 2      # 一对最多叫回来几次（v0.111：以前没有上限，总打同一只就永远打不完）
const FADE := 3.4      # 一轮多长；前 2 秒看得见

static func faded(e) -> bool:
	return e.mech == "fade" and e.mphase == 1 and fmod(e.t, FADE) > 2.0

## 每帧：在 enemies.gd 里跟着小怪一起走（被定身、减速时一样会停、会慢）
static func tick(e, dt: float, battle) -> void:
	if not MARK.has(e.mech):
		return
	e.tm["pulse"] = maxf(0.0, e.tm.get("pulse", 0.0) - dt)
	if e.mphase != 1 or battle.state != "play":   # 飞进来、飞出去的时候不动手
		return
	e.tm["c"] = e.tm.get("c", 1.4) - dt
	match e.mech:
		"heal":
			if e.tm.c <= 0.0:
				var some := false
				for o: EnemyLayer.Enemy in battle.enemies.list:
					if o != e and not o.dead and not o.is_boss and o.hp < o.max_hp and o.pos.distance_to(e.pos) < HEAL_R:
						o.hp = minf(o.max_hp, o.hp + o.max_hp * 0.2)
						battle.fx.text(o.pos + Vector2(0, -10), "+", Color(0.5, 1.0, 0.6))
						some = true
				e.tm.c = 2.4 if some else 0.4
				if some:
					e.tm.pulse = 0.5
		"twin":
			var m = e.tm.get("mate")
			if m == null:
				for o: EnemyLayer.Enemy in battle.enemies.list:
					if o != e and o.mech == "twin" and not o.dead and o.tm.get("mate") == null and not o.tm.has("mourn"):
						e.tm["mate"] = o
						o.tm["mate"] = e
						break
			elif m.gone:
				e.tm.erase("mate")
			if e.tm.has("mourn"):
				e.tm.mourn -= dt
				e.stay = maxf(e.stay, 0.5)
				if e.tm.mourn <= 0.0:
					var at: Vector2 = e.tm.at
					e.tm.erase("mourn")
					var o: EnemyLayer.Enemy = battle.enemies.spawn("m_twin", {"type": "hover", "tx": at.x, "ty": at.y, "stay": e.stay}, battle.get_meta("hp_mult"), {"hp_k": 0.5})
					o.pos = at
					o.coins = 0
					o.tm["mate"] = e
					o.tm["called"] = e.tm.get("called", 0)   # 两只算在一起，轮流倒也不能多叫
					e.tm["mate"] = o
					battle.fx.burst(at, Color(1.0, 0.6, 0.8), 16, 24.0)
		"curtain":
			if e.tm.c <= 0.0:
				e.tm.c = 3.4
				for k in [-1, 0, 1]:
					var x: float = e.pos.x + k * 46.0
					if x > 6.0 and x < G.FIELD_W - 6.0:
						battle.bullets.laser(Vector2(x, e.pos.y + 4.0), PI / 2.0, 420.0, 6.0, 1.0, 0.5, 4)
		"magnet":
			for s in battle.shots.list:
				if s.vel != Vector2.ZERO and s.pos.distance_squared_to(e.pos) < MAG_R * MAG_R:
					s.vel = Vector2.from_angle(rotate_toward(s.vel.angle(), (e.pos - s.pos).angle(), 5.0 * dt)) * s.vel.length()
		"drum":
			if e.tm.c <= 0.0:
				e.tm.c = 3.0
				e.tm.pulse = 0.5
				Au.sfx("drum", -9.0, 0.0, 1.2)
				for o: EnemyLayer.Enemy in battle.enemies.list:
					if o != e and not o.dead and not o.is_boss and o.def.atk != "":
						o.atk_t = minf(o.atk_t, 0.12)
		"shell":
			if e.tm.c <= 0.0:
				e.tm.c = 3.2
				var bl = battle.bullets.add(e.pos + Vector2(0, 5), (battle.player.position - e.pos).normalized() * 72.0, 1, 7)
				bl.split = 1.15
				bl.split_n = 10
				bl.split_spread = TAU * 0.9
				Au.sfx("fire", -10.0, 0.05, 1.3)

static func on_kill(e, battle) -> void:
	match e.mech:
		"bell":
			battle.feat["bell"] = maxi(battle.feat.get("bell", 0), battle._clear_to_points())
			battle.fx.burst(e.pos, Color(1.0, 0.9, 0.5), 26, 60.0)
			Au.sfx("bell", -4.0)
		"twin":
			var m = e.tm.get("mate")
			if m != null and not m.dead and not m.gone:
				if e.tm.has("mourn") or m.tm.get("called", 0) >= REVIVES:
					return
				m.tm["called"] = m.tm.get("called", 0) + 1
				m.tm["mourn"] = REVIVE
				m.tm["at"] = Vector2(clampf(e.pos.x, 14.0, G.FIELD_W - 14.0), clampf(e.pos.y, 34.0, 120.0))

## 画在小怪下面的圈和线
static func draw_under(l: Node2D, e) -> void:
	var p: float = e.tm.get("pulse", 0.0) / 0.5
	match e.mech:
		"heal":
			l.draw_arc(e.pos, HEAL_R, 0, TAU, 40, Color(0.5, 1.0, 0.6, 0.2 + 0.4 * p), 1.0 + 1.5 * p)
		"magnet":
			for k in 3:
				var r: float = MAG_R * (1.0 - fmod(e.t * 0.6 + k / 3.0, 1.0))
				l.draw_arc(e.pos, r, 0, TAU, 36, Color(0.7, 0.75, 1.0, 0.28 * (1.0 - r / MAG_R) + 0.06), 1.0)
		"drum":
			if p > 0.0:
				l.draw_arc(e.pos, 14.0 + 120.0 * (1.0 - p), 0, TAU, 44, Color(1.0, 0.7, 0.4, 0.6 * p), 2.0)
		"bell":
			l.draw_arc(e.pos, e.radius + 5.0 + sin(e.t * 5.0) * 1.5, 0, TAU, 24, Color(1.0, 0.9, 0.5, 0.55), 1.0)
		"twin":
			var m = e.tm.get("mate")
			if m != null and not m.dead and not m.gone and e.id < m.id:
				l.draw_line(e.pos, m.pos, Color(1.0, 0.6, 0.8, 0.5), 1.5)
			if e.tm.has("mourn"):   # 剩多久同伴就回来
				var k2: float = clampf(e.tm.mourn / REVIVE, 0.0, 1.0)
				l.draw_arc(e.pos, e.radius + 5.0, -PI / 2.0, -PI / 2.0 + TAU * k2, 28, Color(1.0, 0.5, 0.7, 0.95), 2.0)
				l.draw_line(e.pos, e.tm.at, Color(1.0, 0.6, 0.8, 0.25), 1.0)
				l.draw_arc(e.tm.at, 7.0, 0, TAU * (1.0 - k2), 20, Color(1.0, 0.6, 0.8, 0.8), 1.5)

static func draw_mark(l: Node2D, e, a: float) -> void:
	if MARK.has(e.mech):
		var t := G.tex(MARK[e.mech])
		l.draw_texture(t, (e.pos + Vector2(e.radius - 1.0, -e.radius - 5.0) - t.get_size() / 2.0).round(), Color(1, 1, 1, a))
