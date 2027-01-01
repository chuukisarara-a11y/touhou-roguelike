class_name ShotLayer
extends Node2D
## 自机弹：统一更新、命中处理与绘制；另含御柱的范围区域与镭射。

class Shot:
	var tgt = null        # 追踪的目标：0.1 秒左右重新找一次最近的，不用每帧都找
	var tgt_n := 0
	var kind := ""
	var pos: Vector2
	var vel: Vector2
	var dmg := 1.0
	var homing := 0.0   # 转向速度（弧度/秒）
	var pierce := 0
	var radius := 4.0
	var bounce := 0
	var wrap := false
	var curve := 0.0    # 弹道弯曲（弧度/秒）
	var burn := 0.0     # 点燃的每秒伤害
	var slow := 0.0     # 减速秒数
	var ice_mark := false
	var charge := 0.0   # 命中时符卡槽充能
	var rot := false
	var split_mod := false
	var chain := 0        # 命中后弹向下一个敌人的次数
	var near_bonus := false   # 散札：离自机越近伤害越高
	var stun := 0.0       # 封印札：定身秒数
	var seal := false
	var clear_r := 0.0    # 命中时消除敌人周围的敌弹
	var rift := false     # 境界裂隙系：命中计数
	var pen := false      # 贯魔针·破甲
	var vamp := false     # 吸血蝙蝠：伤害计入回心
	var frost := 0        # 冰系：每次命中叠的冰冻层数
	var wave := 0.0       # 波长弹：左右摇摆幅度
	var crit := false     # 月系暴击弹
	var trail := false    # 火鸟：飞过的路线燃烧
	var trail_t := 0.0
	var child := false
	var big := false
	var dead := false
	var age := 0.0
	var life := 3.0
	var back := false     # 神枪·必中：飞到尽头后折返一次
	var aim = null        # 指定追踪的敌人
	var look := {}        # 弹的样子（LOOK 表），空的就照 kind 直接画
	var tex := ""
	var sc := 1.0
	var pic: Texture2D    # 下面六项：第一次画的时候算好
	var pic2: Texture2D
	var half := Vector2.ZERO
	var fwd := false
	var spin := 0.0
	var tail := 0
	var twin := 0         # 秘封双星：1 = 莲子，2 = 梅莉
	var cut := 0          # 破魔矢：还能击碎几发敌弹
	var hit_ids := {}
	var src := ""         # 来自哪张攻符（只用于自动测试统计伤害占比）

## 自机弹的样子，键是「攻符/弹」或只写弹。分支攻符一眼认得出是哪张，也不和敌弹（圆的、黄星的）混：t 图，sc 大小，rot 跟着方向转，spin 自转，tail 残影，big 只换大的（或只换小的）那种
const LOOK := {
	"ice_lance/ice": {"t": "s_lance", "rot": true, "tail": 2, "sc": 1.15},
	"ice_mist/ice": {"t": "s_flake", "spin": 4.0},
	"needle_wide/needle": {"t": "s_nail", "rot": true, "tail": 2, "sc": 1.1},
	"amulet_seal/amulet": {"t": "s_seal", "rot": true, "tail": 1, "sc": 1.2},
	"knife_phantom/knife": {"t": "s_pknife", "rot": true},
	"bat_vamp/bat": {"t": "s_vbat", "tail": 1},
	"moon_wave/moon": {"t": "s_wave", "rot": true, "tail": 1},
	"orb": {"t": "s_orb", "spin": 9.0, "tail": 1},
	"scarlet": {"t": "s_scar", "rot": true, "tail": 1},
	"amulet": {"t": "amulet", "tail": 1},
	"petalshot": {"t": "petalshot", "spin": 6.0, "tail": 1},
	"twin_star/star": {"t": "s_star1", "t2": "s_star2", "tail": 1},
	"star/star": {"t": "star", "tail": 2, "spin": 5.0},
	"star_tail/star": {"t": "s_comet", "rot": true},
	"fire_bird/fire": {"t": "phoenix", "rot": true, "tail": 1, "sc": 0.62, "big": true},
	"flame_claw/fire": {"t": "phoenix", "rot": true, "tail": 1, "sc": 0.5, "big": true},
	"k_volcano/fire": {"t": "phoenix", "rot": true, "sc": 0.45},
	"k_feather/fire": {"t": "phoenix", "rot": true, "sc": 0.4}}
const FLAP := {"bat": "bat2", "s_vbat": "s_vbat2"}

var knife_bat := 0      # 蕾米莉亚第三套：飞刀命中了几次
var calm := 1.0
var list := []
var zones := []   # 御柱：[x, half_w, delay, dmg, show_t, 落点y（<0 表示不留墙）]
var gaps := []    # 隙间：[pos, life]

func _ready() -> void:
	modulate = Color(1, 1, 1, 0.82)   # 自机弹略透明，不遮挡敌弹
var _new := []
var src := ""     # 正在开火的攻符 id（统计用）
var ctx := []     # 正在开火的符札的改造（Weapons.fire 设置）

func spawn(kind: String, pos: Vector2, vel: Vector2, dmg: float, opts := {}) -> Shot:
	var s := Shot.new()
	s.kind = kind; s.pos = pos; s.vel = vel; s.dmg = dmg
	s.src = src if src != "" else kind
	for k in opts:
		s.set(k, opts[k])
	s.sc = 1.7 if s.big else 1.0
	var lk = LOOK.get(s.src + "/" + kind, LOOK.get(kind))
	if lk != null and (not lk.has("big") or s.big == lk.big):
		s.look = lk
		s.tex = lk.t2 if s.twin == 2 and lk.has("t2") else lk.t
		s.sc = lk.get("sc", 1.7 if s.big and (lk.t == kind or LOOK.has(kind)) else 1.0)
	if G.nd_full and kind == "needle" and G.has("nd_epic"):
		s.cut = 3
	if kind == "knife" and G.has("kn_back"):
		s.back = true
	if not ctx.is_empty():
		if ctx.has("pierce"):
			s.pierce += 2
		if ctx.has("bounce"):
			s.bounce += 2
		if ctx.has("split"):
			s.split_mod = true
		if ctx.has("burn"):
			s.burn = maxf(s.burn, 6.0 * G.dmg_now())
		if ctx.has("frost"):
			s.slow = maxf(s.slow, 1.5)
		if ctx.has("big"):
			s.radius *= 1.8
			s.vel *= 0.75
			s.big = true
			s.sc *= 1.5
		if ctx.has("leech"):
			s.charge += 0.003
		if ctx.has("homing"):   # 本来只会微微转弯的也照样变成追踪
			s.homing = maxf(s.homing, 3.5)
	_new.append(s)
	return s

func add_zone(x: float, half_w: float, delay: float, dmg: float, land_y := -1.0) -> void:
	zones.append([x, half_w, delay, dmg, 0.25, land_y])

const COL_R := 14.0   # 弹的半径不超过这个才走分栏
func tick(dt: float, battle) -> void:
	list.append_array(_new)
	_new.clear()
	var enemies: Array = battle.enemies.list
	var h: float = battle.field_h
	var w := G.FIELD_W
	var e_top := 1e9   # 敌人所在的上下范围：范围外的弹不用逐个比，省一大半
	var e_bot := -1e9
	for e: EnemyLayer.Enemy in enemies:
		if not e.dead:
			e_top = minf(e_top, e.pos.y - e.radius)
			e_bot = maxf(e_bot, e.pos.y + e.radius)
	var cols := []   # 敌人多的时候按左右分成十栏，每颗弹只跟自己那一栏的比
	if enemies.size() > 6 and list.size() > 12:
		for i in 10:
			cols.append([])
		for e: EnemyLayer.Enemy in enemies:
			if not e.dead:
				var ew: float = e.radius + COL_R
				for i in range(clampi(int((e.pos.x - ew + 16.0) / 24.0), 0, 9), clampi(int((e.pos.x + ew + 16.0) / 24.0), 0, 9) + 1):
					cols[i].append(e)
	for s: Shot in list:
		s.age += dt
		if s.age > s.life:
			s.dead = true
			continue
		if s.homing > 0.0:
			var target = s.aim if s.aim != null and not s.aim.dead and not s.aim.gone and not s.hit_ids.has(s.aim.id) else _track(s, enemies)
			if target != null:
				var diff := wrapf((target.pos - s.pos).angle() - s.vel.angle(), -PI, PI)
				var turn: float = (s.homing + s.age * 8.0) * dt
				s.vel = s.vel.rotated(clampf(diff, -turn, turn))
		if s.wave > 0.0:
			s.curve = s.wave * cos(s.age * 7.0)
		if s.trail:
			s.trail_t -= dt
			if s.trail_t <= 0.0:
				s.trail_t = 0.06
				battle.fams.add_patch(s.pos)
		if s.curve != 0.0:
			s.vel = s.vel.rotated(s.curve * dt)
		s.pos += s.vel * dt
		if s.wrap:
			s.pos.x = fposmod(s.pos.x, w)
		elif s.bounce > 0:
			if (s.pos.x < 2 and s.vel.x < 0) or (s.pos.x > w - 2 and s.vel.x > 0):
				s.vel.x = -s.vel.x; s.bounce -= 1
			if s.pos.y < 2 and s.vel.y < 0:
				s.vel.y = -s.vel.y; s.bounce -= 1
		if s.back and (s.pos.y < 2.0 or s.pos.x < 2.0 or s.pos.x > w - 2.0):
			s.back = false
			s.hit_ids.clear()
			s.dmg *= 0.6
			s.age = 0.0
			var bt = _nearest(s.pos, enemies)
			s.vel = ((bt.pos if bt != null else battle.player.position) - s.pos).normalized() * s.vel.length()
		if s.pos.y < -16 or s.pos.y > h + 16 or s.pos.x < -16 or s.pos.x > w + 16:
			s.dead = true
			continue
		if s.pos.y - s.radius > e_bot or s.pos.y + s.radius < e_top:
			continue
		var near: Array = enemies if cols.is_empty() or s.radius > COL_R else cols[clampi(int((s.pos.x + 16.0) / 24.0), 0, 9)]
		for e: EnemyLayer.Enemy in near:
			var r: float = e.radius + s.radius
			if s.pos.distance_squared_to(e.pos) < r * r and not e.dead and not s.hit_ids.has(e.id):   # 先比距离：绝大多数都碰不到
				_on_hit(s, e, battle)
				if s.chain > 0:   # 连锁：转向下一个敌人
					s.chain -= 1
					s.hit_ids[e.id] = true
					var nx = null
					var bd := 1e12
					for o: EnemyLayer.Enemy in enemies:
						if not o.dead and not s.hit_ids.has(o.id):
							var dd: float = o.pos.distance_squared_to(s.pos)
							if dd < bd:
								bd = dd; nx = o
					if nx != null:
						s.vel = (nx.pos - s.pos).normalized() * s.vel.length()
						break
					s.dead = true
					break
				if s.pierce > 0:
					s.pierce -= 1
					s.hit_ids[e.id] = true
				else:
					s.dead = true
					break
	_cut_bullets(battle)
	var keep := []
	for s: Shot in list:
		if not s.dead:
			keep.append(s)
	list = keep
	for z in zones:
		z[2] -= dt
		if z[2] <= 0.0:
			if z[4] == 0.25:
				battle.dmg_src = "pillar"
				for e: EnemyLayer.Enemy in enemies:
					if not e.dead and absf(e.pos.x - z[0]) < z[1] + e.radius:
						e.hurt(z[3], battle)
				battle.shake = 0.12
				if z[5] >= 0.0:   # 御柱落地后留在原地当墙
					battle.fams.pillar_land(z[0], z[5], z[1])
			z[4] -= dt
	zones = zones.filter(func(z): return z[4] > 0.0)
	for g in gaps:
		g[1] -= dt
	gaps = gaps.filter(func(g): return g[1] > 0.0)
	queue_redraw()

## 破魔矢：针碰到敌弹就把它击碎。隔两帧分批检查，弹多时也不卡
var _cut_i := 0
func _cut_bullets(battle) -> void:
	_cut_i = (_cut_i + 1) % 3
	var bl: Array = battle.bullets.list
	for i in range(_cut_i, list.size(), 3):
		var s: Shot = list[i]
		if s.cut <= 0 or s.dead:
			continue
		for k: BulletLayer.Bullet in bl:
			if not k.dead and absf(k.pos.x - s.pos.x) < 5.0 and absf(k.pos.y - s.pos.y) < 11.0:
				k.dead = true
				battle.bullets._van(k)
				s.cut -= 1
				if s.cut <= 0:
					break

func _on_hit(s: Shot, e, battle) -> void:
	battle.fx.spark(s.pos)
	battle.dmg_src = s.src
	if s.split_mod and not s.child:
		for sg in [-1.0, 1.0]:
			var c := spawn(s.kind, s.pos, s.vel.rotated(sg * 0.7), s.dmg * 0.4, {"child": true, "src": s.src, "rot": s.rot, "life": 1.2, "radius": s.radius, "homing": s.homing})
			c.hit_ids[e.id] = true
	var steam := false
	if s.burn > 0.0:
		steam = e.slow_t > 0.0
		e.burn_t = 3.0
		e.burn_dps = maxf(e.burn_dps, s.burn)
	if s.slow > 0.0:
		steam = steam or e.burn_t > 0.0
		e.slow_t = s.slow
		if s.ice_mark:
			e.ice_mark = true
	if s.charge > 0.0:
		battle.add_bomb(s.charge)
	var d: float = s.dmg
	if s.near_bonus:
		var dist: float = battle.player.position.distance_to(e.pos)
		d *= clampf(2.0 - dist / 110.0, 0.9, 1.9) * (2.0 if (G.br("amulet_fan") == 0 and dist < 50.0) else 1.0)
	if e.stun_t > 0.0 and e.sealed:
		d *= 1.3
	if s.frost > 0:
		battle.fams.add_frost(e, s.frost)
	if s.kind == "knife" and G.run.char == "remilia" and G.run.get("kit", 0) == 2:   # 蕾米莉亚第三套：飞刀带出小蝙蝠
		knife_bat += 1
		if knife_bat >= (2 if battle.fams.bat_frenzy > 0.0 else 3):
			knife_bat = 0
			spawn("bat", s.pos, Vector2.from_angle(randf() * TAU) * 140.0, 15.0 * G.dmg_now() * G.reso_mult("bat"), {"homing": 8.0, "charge": 0.004, "src": "bat"})
	if s.kind == "bat" or s.kind == "gungnir" or s.kind == "scarlet":
		battle.fams.on_bat_hit(d, s.vamp)
	if s.src == "flower_petal":
		battle.fams.flower.on_petal_hit()
	if s.crit and G.pair("nightsakura"):
		battle.fams.flower.feed(1.0)
	if s.crit and G.has("mn_eye"):
		battle.fams.moon_eye(e.pos)
	if s.crit and G.has("mn_full"):
		battle.fams.moon_pillar(e.pos.x)
		battle.dmg_src = s.src
	if s.twin > 0:
		if e.twin_who != 0 and e.twin_who != s.twin and battle.t_now - e.twin_t < 0.8:   # 两人交汇
			d *= 2.0 if G.has("h_string") else 1.5
			battle.fx.spark(s.pos, Color(0.8, 0.7, 1.0))
			if G.has("h_string") and not s.child:
				for o: EnemyLayer.Enemy in battle.enemies.list:
					if not o.dead and o != e and o.pos.distance_squared_to(e.pos) < 70.0 * 70.0:
						var c2 := spawn("star", s.pos, (o.pos - s.pos).normalized() * 240.0, s.dmg * 0.8, {"child": true, "src": "h_string", "life": 0.8})
						c2.hit_ids[e.id] = true
						break
		e.twin_who = s.twin
		e.twin_t = battle.t_now
	if s.stun > 0.0:
		e.stun_t = maxf(e.stun_t, s.stun * (0.35 if e.is_boss else 1.0))
		e.sealed = s.seal
	if s.clear_r > 0.0:
		battle.bullets.clear_near(e.pos, s.clear_r, battle.fx)
	if G.has_fam("amulet") and G.has("am_seal") and s.kind == "amulet":
		battle.on_graze(s.pos, false)
	if G.has("am_stick") and Db.WEAPONS.get(s.src, {}).get("fam", "") == "amulet":
		e.stick += 1
		if e.stick >= 30:   # 贴符爆破
			e.stick = 0
			battle.dmg_src = "am_stick"
			for o: EnemyLayer.Enemy in battle.enemies.list:
				if not o.dead and o.pos.distance_to(e.pos) < 40.0 + o.radius:
					o.hurt(110.0 * G.dmg_now(), battle)
			battle.bullets.clear_near(e.pos, 44.0, battle.fx)
			battle.fx.burst(e.pos, Color(1, 0.85, 0.7), 22, 40.0)
			Au.sfx("smoke", -2.0, 0.0, 0.8)
			battle.dmg_src = s.src
			if e.dead:
				return
	if G.has("st_const") and Db.WEAPONS.get(s.src, {}).get("fam", "") == "star":
		battle.sealfx.on_star(e.pos)
	if s.rift:
		battle.fams.on_rift_hit()
	if s.kind == "knife":
		battle.saku.on_knife()
	if s.pen and (e.armor or (e.mech == "shield" and e.shield_n > 0)):
		var sn: int = e.shield_n
		e.shield_n = 0
		e.hurt(d * 2.0, battle)
		e.shield_n = sn
	else:
		e.hurt(d, battle)
	if steam and e.steam_cd <= 0.0 and G.has_tags("火", "冰"):
		e.steam_cd = 1.0
		battle.fx.burst(e.pos, Color(1, 1, 1), 12, 30.0)
		for o: EnemyLayer.Enemy in battle.enemies.list:
			if not o.dead and o.pos.distance_squared_to(e.pos) < 34.0 * 34.0:
				o.hurt(18.0 * G.dmg_now(), battle)

func _track(s: Shot, enemies: Array):
	s.tgt_n -= 1
	if s.tgt_n <= 0 or s.tgt == null or s.tgt.dead or s.tgt.gone:
		s.tgt_n = 6
		s.tgt = _nearest(s.pos, enemies)
	return s.tgt

func _nearest(pos: Vector2, enemies: Array):
	var best = null
	var bd := 1e12
	for e: EnemyLayer.Enemy in enemies:
		if e.dead:
			continue
		var d := pos.distance_squared_to(e.pos)
		if d < bd:
			bd = d; best = e
	return best

func nearest(pos: Vector2, enemies: Array):
	return _nearest(pos, enemies)

func _draw() -> void:
	var battle = get_parent()
	var p: Player = battle.player
	var vis: float = G.meta.settings.get("shot", 7) / 10.0   # 设置里的「己方子弹」浓淡，免得跟敌弹混在一起
	calm = lerpf(calm, clampf(1.0 - battle.bullets.list.size() / 110.0, 0.0, 1.0), 0.04)   # 敌弹少的时候自己的弹画得更实，弹幕一密再淡下去
	vis = minf(1.0, vis * (1.0 + 0.4 * calm))
	modulate.a = lerpf(0.82, 1.0, calm)
	if battle.state != "lost":   # 镭射类射线
		for bm in p.beams:
			var o: Vector2 = (p.position + bm[0]) if bm.size() > 5 and bm[5] else bm[0]
			var e: Vector2 = o + Vector2.from_angle(bm[1]) * (bm[6] if bm.size() > 6 else 420.0)
			var bw: float = bm[2]
			var c: Color = bm[4]
			draw_line(o, e, Color(c.r * 0.5, c.g * 0.85, 1.0, 0.45 * vis), bw + 2.0)
			draw_line(o, e, Color(c, 0.85 * vis), maxf(bw - 2.0, 1.0))
	for z in zones:
		if z[2] > 0.0:
			draw_rect(Rect2(z[0] - z[1], 0, z[1] * 2, battle.field_h), Color(1, 0.8, 0.4, 0.12))
		else:
			draw_rect(Rect2(z[0] - z[1], 0, z[1] * 2, battle.field_h), Color(1, 0.85, 0.5, 0.75 * z[4] / 0.25))
	if battle.spark_t > 0.0:   # 极限火花
		var sw: float = battle.spark_w * minf(1.0, battle.spark_t * 4.0) * (1.0 + 0.06 * sin(battle.spark_t * 50.0))
		var sx: float = p.position.x
		var sy: float = p.position.y - 8.0
		var hue := fmod(battle.spark_t * 1.5, 1.0)
		draw_rect(Rect2(sx - sw / 2.0 - 5, -10, sw + 10, sy + 10), Color.from_hsv(hue, 0.6, 1.0, 0.35))
		draw_rect(Rect2(sx - sw / 2.0, -10, sw, sy + 10), Color.from_hsv(fmod(hue + 0.15, 1.0), 0.35, 1.0, 0.8))
		draw_rect(Rect2(sx - sw * 0.3, -10, sw * 0.6, sy + 10), Color(1, 1, 1, 0.95))
		draw_circle(Vector2(sx, sy), sw * 0.6, Color(1, 1, 1, 0.9))
	if battle.cross_t > 0.0:   # 不夜城红：以自机为中心的十字光柱
		var cw: float = battle.cross_w * minf(1.0, battle.cross_t * 4.0) * (1.0 + 0.05 * sin(battle.cross_t * 40.0))
		var pc: Vector2 = p.position
		var fh: float = battle.field_h
		for lay in [[cw + 12.0, Color(0.8, 0.0, 0.12, 0.3)], [cw, Color(1.0, 0.12, 0.25, 0.75)], [cw * 0.5, Color(1.0, 0.75, 0.8, 0.95)]]:
			draw_rect(Rect2(pc.x - lay[0] / 2.0, -10, lay[0], fh + 20), lay[1])
			draw_rect(Rect2(-10, pc.y - lay[0] / 2.0, G.FIELD_W + 20, lay[0]), lay[1])
		draw_circle(pc, cw * 0.75, Color(1, 0.9, 0.92, 0.9))
	for bl in battle.balls:   # 阴阳飞鸟井
		var bt := G.tex("yinyang")
		draw_set_transform(bl[0], bl[2] * 9.0, Vector2.ONE)
		draw_texture_rect(bt, Rect2(-17, -17, 34, 34), false)
	draw_set_transform(Vector2.ZERO)
	if battle.ward_t > 0.0:   # 八方鬼缚阵：两个错开的方形结界
		var wa: float = minf(1.0, battle.ward_t * 3.0)
		draw_circle(battle.ward_pos, battle.WARD_R, Color(1, 0.3, 0.35, 0.14 * wa))
		for q in 2:
			var pts := PackedVector2Array()
			for i in 5:
				pts.append(battle.ward_pos + Vector2.from_angle(battle.ward_t * (1.2 if q else -1.2) + q * PI / 4.0 + i * PI / 2.0) * battle.WARD_R)
			draw_polyline(pts, Color(1, 0.55, 0.5, 0.9 * wa), 1.5)
		draw_arc(battle.ward_pos, battle.WARD_R, 0, TAU, 40, Color(1, 0.8, 0.7, 0.6 * wa), 1.0)
	if G.run.char == "renko" and battle.state != "lost":   # 梅莉，以及列车、轨道、照片
		for rl in battle.rails:
			var ra := minf(1.0, rl[1])
			for k in 9:
				var ry := fmod(k * battle.field_h / 9.0 + battle.t_now * 60.0, battle.field_h)
				draw_texture(G.tex("star"), Vector2(rl[0] - 4.0 + 7.0 * sin(k * 2.0 + battle.t_now * 3.0), ry), Color(1, 1, 1, 0.8 * ra))
			draw_rect(Rect2(rl[0] - 11, 0, 1, battle.field_h), Color(0.75, 0.65, 1.0, 0.6 * ra))
			draw_rect(Rect2(rl[0] + 10, 0, 1, battle.field_h), Color(0.75, 0.65, 1.0, 0.6 * ra))
		var mt := G.tex("c_merry")
		draw_texture(mt, battle.merry + Vector2(0, sin(battle.t_now * 3.0)) - mt.get_size() / 2.0, Color(1, 1, 1, 0.9))
		if battle.gap[1] > 0.0:   # 梅莉开的隙间：一只张开又合上的眼睛
			var gk: float = sin(PI * battle.gap[1] / 0.5)
			var up := PackedVector2Array()
			var dn := PackedVector2Array()
			for k in 13:
				var gx := -20.0 + k * 40.0 / 12.0
				var gy := 9.0 * gk * (1.0 - gx * gx / 400.0)
				up.append(battle.gap[0] + Vector2(gx, -gy))
				dn.append(battle.gap[0] + Vector2(gx, gy))
			if gk > 0.05:
				var eye := up.duplicate()
				for k in range(11, 0, -1):
					eye.append(dn[k])
				draw_colored_polygon(eye, Color(0.16, 0.05, 0.24, 0.85))
				draw_circle(battle.gap[0], 4.0 * gk, Color(0.85, 0.35, 0.6, 0.9))
			draw_polyline(up, Color(0.85, 0.7, 1.0, 0.95), 1.0)
			draw_polyline(dn, Color(0.85, 0.7, 1.0, 0.95), 1.0)
		if G.has("h_eye"):
			draw_arc(battle.merry, 38.0, 0, TAU, 32, Color(0.8, 0.6, 1.0, 0.4), 1.0)
		for tr in battle.trains:
			if tr[2] > 0.0:
				if tr[2] < 0.35:   # 进站提示
					draw_rect(Rect2(tr[0] - 13, 0, 26, battle.field_h), Color(0.8, 0.7, 1.0, 0.18))
				continue
			var hd := G.tex("train")
			var car := G.tex("train_car")
			draw_set_transform(Vector2(tr[0], tr[1]), 0.0 if tr[4] < 0.0 else PI, Vector2.ONE)
			draw_texture(hd, Vector2(-hd.get_size().x / 2.0, 0))
			for k in 4:
				draw_texture(car, Vector2(-car.get_size().x / 2.0, hd.get_size().y - 2.0 + k * (car.get_size().y - 1.0)))
		draw_set_transform(Vector2.ZERO)
		if battle.photo_t > 0.0:
			var pr: Rect2 = battle.photo
			draw_rect(pr, Color(1, 1, 1, 0.5 * battle.photo_t / 0.5))
			draw_rect(pr, Color(1, 1, 1, 0.9), false, 2.0)
	if not battle.birds.is_empty():   # 妹红的符卡：火鸟群
		var pt := G.tex("phoenix")
		for bd in battle.birds:
			if bd[2] <= 0.0:
				var flap := 1.0 + 0.14 * sin(bd[5] * 18.0)
				draw_set_transform(bd[0], bd[1].angle() + PI / 2.0, Vector2(1.35 * flap, 1.35))
				draw_texture(pt, -pt.get_size() / 2.0, Color(1.25, 1.15, 1.0, 0.95))
		draw_set_transform(Vector2.ZERO)
	var gt := G.tex("gap")
	for g in gaps:
		draw_texture(gt, (g[0] - gt.get_size() / 2.0), Color(1, 1, 1, minf(1.0, g[1] * 4.0)))
	var col := Color(1, 1, 1, vis)
	var faint := [Color(col, col.a * 0.36), Color(col, col.a * 0.22)]
	for s: Shot in list:
		if s.pic == null:   # 长什么样只在第一次画的时候查
			var id: String = s.tex if s.tex != "" else s.kind
			s.pic = G.tex(id)
			s.half = s.pic.get_size() / -2.0
			s.pic2 = G.tex(FLAP[id]) if FLAP.has(id) else null
			s.fwd = s.rot or s.look.get("rot", false)
			s.spin = s.look.get("spin", 0.0)
			s.tail = s.look.get("tail", 0)
		var t: Texture2D = s.pic if s.pic2 == null or int(s.age * 9.0 + s.pos.x * 0.05) % 2 == 0 else s.pic2   # 蝙蝠扇翅膀
		var rot: float = s.vel.angle() + PI / 2.0 if s.fwd else s.age * s.spin
		var sv := Vector2(s.sc, s.sc)
		if s.tail > 0 and s.vel.length_squared() > 400.0:   # 拖两道残影
			var step: Vector2 = s.vel.normalized() * 5.0
			for k in s.tail:
				draw_set_transform(s.pos - step * (k + 1), rot, sv * (0.9 - k * 0.15))
				draw_texture(t, s.half, faint[k])
		draw_set_transform(s.pos, rot, sv)
		draw_texture(t, s.half, col)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
