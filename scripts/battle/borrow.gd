class_name Borrow
extends Node2D
## 借符：打赢章末 Boss 之后，可以不拿宝具，改成借走她的一张符卡，换掉自己原来的那张（run.borrow = 种类，这一局有效）。
## battle.use_bomb() 调 start()，battle 每帧调 tick()。威力和各角色自己的符卡差不多，打法不同。
## 前十二种写在这里，后二十种在 borrow_b.gd。

## 种类 → [符卡名, 说明]
const LIST := {
	"freeze": ["冻符「完美冻结」", "屏幕上的敌弹全部冻住，变成冰柱扎向敌人。弹越多越强"],
	"knives": ["幻世「The World」", "时间停住，飞刀围满敌人，再一起扎下去"],
	"spark": ["起源「Master Spark」", "正前方的粗光柱，抹掉敌弹，移动会变慢"],
	"butterfly": ["「反魂蝶」", "蝴蝶成群飞出，碰到敌弹就抹掉，追着敌人停不下来"],
	"gungnir": ["神枪「冈格尼尔之枪」", "几杆巨大的红枪贯穿全场，专挑体力最高的敌人"],
	"laevatein": ["禁忌「莱瓦汀」", "一把很长的火剑绕着你横扫，扫过的敌弹全部烧掉"],
	"stones": ["火水木金土符「贤者之石」", "五颗贤者之石绕身旋转，不停射击，还会挡弹"],
	"jewel": ["神宝「蓬莱的玉枝」", "一圈一圈七色的弹，张开以后追向敌人"],
	"sun": ["核热「核反应失控」", "头顶升起一颗越来越大的太阳，碰到的全部烧掉"],
	"fist": ["四天王奥义「三步必杀」", "一步、两步、三步，一步比一步重，第三步震到全场"],
	"light": ["光符「正义之威光」", "从你身上射出一圈光，慢慢转动，扫过的敌弹都消失"],
	"star": ["奇迹「白昼的客星」", "客星落在敌人头上，还会带下来一点赛钱"],
	"tide": ["潮符「湖中的潮汐波」", "一道道浪从下往上推过全场，卷走敌弹，打湿的敌人动作变慢"],
	"dolls": ["战符「小小军势」", "一排人偶端着枪往前冲，边走边射，刺到敌人就炸开"],
	"jizo": ["地藏「菩萨践踏」", "石像砸在敌人头上，之后立在那里挡 3 秒弹"],
	"regalia": ["国符「三种神器」", "剑斩过全场，玉追着敌人走，镜把靠近你的敌弹照回去"],
	"heads": ["飞头「第七个头」", "好几个头飞出去，绕着敌人用眼光射，顺便咬掉敌弹"],
	"tower": ["念力「念动力 电波塔」", "铁塔一座座砸下来，塔身带电，站着的时候挡弹"],
	"desire": ["欲灵「贪分欲吞噬者」", "一群欲灵去吃敌弹，越吃越大。吃满 70 发回 1 心"],
	"recall": ["想起「心里的那张符卡」", "每次都想起另一位 Boss 的符卡，放出来之前不知道是哪张"],
	"judge": ["审判「最后审判」", "开庭时敌弹几乎不动，一秒后悔悟棒落下。体力不到一半的敌人罪加一等"],
	"rings": ["神具「洩矢的铁轮」", "铁轮在四面墙之间来回弹，切开敌人，也切开敌弹"],
	"pot": ["天丸「壶中的天地」", "把敌人关进壶里，弹出不来，壶壁的使魔朝里面射"],
	"reverse": ["「孤翼的白鹭」", "靠近你的敌弹全部掉头，飞向放它的人"],
	"lily": ["「杀意的百合」", "敌人身上开出大朵的百合，花开着的时候，那一带的弹都消失"],
	"shell": ["龟符「吉吊大结界」", "六片龟甲绕着你转，弹碰到就碎，碎了的弹变成獭灵扑过去"],
	"horde": ["「鬼形的乌合之众」", "狼、獭、鹰从下往上冲过全场，撞碎敌弹，踩过敌人"],
	"centipede": ["大蜈蚣「Dragon Eater」", "大蜈蚣从身边窜出去，一路吃敌弹，越吃越长，缠住敌人就咬"],
	"rainbow": ["虹光「光风霁月」", "七道虹一层一层往外荡开，抹掉敌弹，落下来的星星追着敌人走"],
	"pillar": ["御柱「Rising Onbashira」", "一根根御柱从屏幕底下冲上去，撞碎一整条路上的敌弹和敌人"],
	"hand": ["＊猿之手啊！捏碎敌人！＊", "一只比人还大的手罩住敌人，慢慢捏紧，连周围的敌弹一起捏碎"],
	"scroll": ["「圣尼公之大空卷轴」", "经卷在你头顶展开，弹过不来，光从卷上升起，追着敌人走"],
}
const OF := {"cirno": "freeze", "sakuya": "knives", "sakuya_r": "knives", "yuuka": "spark", "yuyuko": "butterfly", "remilia": "gungnir", "flandre": "laevatein",
	"patchouli_b": "stones", "kaguya": "jewel", "utsuho": "sun", "yuugi": "fist", "shou": "light", "sanae": "star",
	"wakasagi": "tide", "alice": "dolls", "narumi": "jizo", "keine": "regalia", "sekibanki": "heads", "sumireko": "tower", "yoshika": "desire", "satori": "recall", "eiki": "judge",
	"suwako": "rings", "eirin": "pot", "sagume": "reverse", "junko": "lily", "byakuren": "scroll", "yachie": "shell", "saki_b": "horde", "kanako": "pillar", "kasen": "hand", "momoyo": "centipede", "megumu_b": "rainbow"}
const KEEP := ["horde", "pillar", "butterfly", "star", "dolls", "jizo", "tower", "rings", "lily"]   # 时间到了也等自己的东西走完
const RAINBOW := [Color(1, 0.4, 0.4), Color(1, 0.7, 0.35), Color(1, 0.95, 0.45), Color(0.5, 1, 0.55), Color(0.45, 0.9, 1), Color(0.55, 0.6, 1), Color(0.9, 0.55, 1)]

var b
var kind := ""
var lv := 0
var mul := 1.0
var t := 0.0
var dur := 0.0
var step := 0
var acc := 0.0
var ang := 0.0
var eaten := 0
var cut := {}         # 火剑：敌人编号 → 下次能被砍到的时间
var its := []          # 各种自己画的东西，字典

func setup(battle) -> void:
	b = battle

func active() -> bool:
	return t > 0.0 or not its.is_empty()

func _alive() -> Array:
	return b.enemies.list.filter(func(x): return not x.dead)

func _eat(bl) -> void:
	bl.dead = true
	eaten += 1
	b.bullets._van(bl)
	if eaten % 3 == 0:
		b.items.drop_points([bl.pos])

## pts：放符卡那一刻屏幕上的敌弹位置
func start(k: int, m: float, pts: Array) -> void:
	kind = G.run.borrow
	if kind == "recall":   # 想起别人的一张
		var all := LIST.keys().filter(func(x): return x != "recall")
		kind = all[randi() % all.size()]
		b.fx.text(b.player.position + Vector2(0, -34), "想起 " + LIST[kind][0], Color(1, 0.75, 0.9))
	lv = k
	mul = m
	t = 0.0; step = 0; acc = 0.0; eaten = 0
	its.clear()
	cut.clear()
	var pp: Vector2 = b.player.position
	match kind:
		"freeze":
			pts.shuffle()
			pts = pts.slice(0, 16 + 14 * k)
			while pts.size() < 11 * k + 3:   # 没什么弹的时候，自己身边也结出几根
				pts.append(pp + Vector2.from_angle(randf() * TAU) * randf_range(20.0, 60.0))
			for i in pts.size():
				its.append({"p": pts[i], "w": 0.55 + i * 0.014})
			for e in _alive():
				e.slow_t = maxf(e.slow_t, 2.0 + 0.6 * k)
			Au.sfx("ice", 2.0, 0.0, 0.8)
		"knives":
			var es := _alive()
			if es.is_empty():
				return
			for e in es:
				e.stun_t = maxf(e.stun_t, (0.5 if e.is_boss else 1.6) + 0.2 * k)
			for i in 6 + 10 * k:
				var e = es[i % es.size()]
				var a := TAU * i / (6 + 10 * k) * 2.0 + i / es.size() * 0.4
				its.append({"tg": e, "a": a, "r": 46.0 + (i % 3) * 9.0, "w": 0.75 + i * 0.012, "p": e.pos + Vector2.from_angle(a) * 46.0})
			Au.sfx("stop")
		"spark":
			b.spark_t = [0.0, 1.9, 2.8, 3.9][k]
			b.spark_w = [0.0, 32.0, 44.0, 58.0][k]
			b.spark_dps = [0.0, 230.0, 300.0, 360.0][k] * m
			_inv(b.spark_t + 0.5)
			Au.sfx("laser", 4.0, 0.0, 0.7)
		"butterfly":
			for i in 4 + 9 * k:
				its.append({"p": pp, "v": Vector2.from_angle(TAU * i / (4 + 9 * k)) * 105.0, "t": 0.0, "hit": {}, "c": i % 3, "w": (i % 3) * 0.12})
		"gungnir":
			var top = null
			for e in _alive():
				if top == null or e.hp > top.hp:
					top = e
			for i in 2 * k:
				b.shots.spawn("gungnir", pp + Vector2((i - k + 0.5) * 16.0, 6.0), Vector2((i - k + 0.5) * 26.0, -250.0), 235.0 * m, {"homing": 5.0, "pierce": 99, "rot": true, "radius": 9.0, "aim": top, "src": "bomb", "clear_r": 26.0, "big": true})
		"laevatein":
			_go([0.0, 1.7, 2.3, 3.2][k])
			ang = PI
		"stones":
			_go([0.0, 3.0, 4.4, 6.2][k])
		"jewel":
			_go(0.2 + 0.32 * (2 * k + 1))
		"sun":
			_go([0.0, 2.3, 3.0, 3.9][k])
			its.append({"p": Vector2(pp.x, maxf(46.0, pp.y - 88.0))})
		"fist":
			_go(1.5)
		"light":
			_go([0.0, 2.2, 3.0, 4.0][k])
			ang = -PI / 2.0
		"star":
			for i in 1 + 3 * k:
				its.append({"w": 0.15 + i * 0.22, "p": Vector2.ZERO, "tg": null, "y": -20.0, "on": false})
			b.items.drop_coins(pp + Vector2(0, -40), 2 * k)
		_: BorrowB.start(self)

func _go(d: float) -> void:
	t = d
	dur = d
	_inv(d + 0.4)

func _inv(d: float) -> void:
	b.player.invuln = maxf(b.player.invuln, d)

func tick(dt: float) -> void:
	if not active():
		return
	b.dmg_src = "bomb"
	var pp: Vector2 = b.player.position
	var was := t
	t = maxf(0.0, t - dt)
	var el := dur - t
	match kind:
		"freeze":
			for x in its:
				x.w -= dt
				if x.w <= 0.0:
					var tg = b.shots.nearest(x.p, b.enemies.list)
					var dir: Vector2 = Vector2.UP if tg == null else (tg.pos - x.p).normalized()
					b.shots.spawn("ice", x.p, dir * 260.0, 32.0 * mul, {"rot": true, "homing": 4.0, "life": 2.5, "src": "bomb"})
			its = its.filter(func(x): return x.w > 0.0)
		"knives":
			for x in its:
				x.w -= dt
				if x.tg != null and not x.tg.dead:
					x.p = x.tg.pos + Vector2.from_angle(x.a) * x.r
				if x.w <= 0.0:
					b.shots.spawn("knife", x.p, Vector2.from_angle(x.a + PI) * 300.0, 34.0 * mul, {"rot": true, "homing": 3.0, "life": 1.6, "src": "bomb"})
					Au.sfx("eknife", 2.0)
			its = its.filter(func(x): return x.w > 0.0)
		"butterfly":
			var es := _alive()
			for x in its:
				if x.w > 0.0:
					x.w -= dt
					x.p = pp
					continue
				x.t += dt
				if x.t > 0.5:
					var tg = b.shots.nearest(x.p, es)
					if tg != null:
						x.v = x.v.rotated(clampf(wrapf((tg.pos - x.p).angle() - x.v.angle(), -PI, PI), -3.2 * dt, 3.2 * dt))
				x.p += x.v * dt
				for e in es:
					if not e.dead and e.pos.distance_squared_to(x.p) < pow(9.0 + e.radius, 2) and b.t_now >= x.hit.get(e.id, 0.0):
						x.hit[e.id] = b.t_now + 0.45
						e.hurt(36.0 * mul, b)
				for bl: BulletLayer.Bullet in b.bullets.list:
					if not bl.dead and bl.pos.distance_squared_to(x.p) < 196.0:
						_eat(bl)
			its = its.filter(func(x): return x.t < 3.6)
		"laevatein":
			ang += TAU * dt / 0.85 * (1.0 if step == 0 else -1.0)
			var u := Vector2.from_angle(ang)
			for e in _alive():
				var q := Geometry2D.get_closest_point_to_segment(e.pos, pp, pp + u * _len())
				var gap := absf(wrapf((e.pos - pp).angle() - ang, -PI, PI))
				if (q.distance_to(e.pos) < 11.0 + e.radius or (gap < 0.2 and e.pos.distance_to(pp) < _len())) and b.t_now >= cut.get(e.id, 0.0):   # 每扫过一次砍一下
					cut[e.id] = b.t_now + 0.4
					e.burn_t = 3.0
					e.burn_dps = maxf(e.burn_dps, 10.0 * mul)
					e.hurt([0.0, 230.0, 260.0, 330.0][lv] * mul, b)
					b.fx.burst(e.pos, Color(1, 0.6, 0.25), 10, 24.0)
			for bl: BulletLayer.Bullet in b.bullets.list:
				if not bl.dead and absf(wrapf((bl.pos - pp).angle() - ang, -PI, PI)) < 0.3 and bl.pos.distance_to(pp) < _len():
					_eat(bl)
			if randf() < dt * 40.0:
				b.fx.spark(pp + u * randf_range(20.0, _len()), Color(1, 0.6, 0.25))
		"stones":
			acc += dt
			var fire := acc >= 0.24
			if fire:
				acc = 0.0
			for i in 5:
				var p := _stone(i)
				for bl: BulletLayer.Bullet in b.bullets.list:
					if not bl.dead and bl.pos.distance_squared_to(p) < 169.0:
						_eat(bl)
				if fire:
					var tg = b.shots.nearest(p, b.enemies.list)
					var dir: Vector2 = Vector2.UP if tg == null else (tg.pos - p).normalized()
					b.shots.spawn(["fire", "ice", "star", "moon", "needle"][i], p, dir * 270.0, 11.0 * mul, {"rot": i != 2, "homing": 3.0, "life": 2.5, "src": "bomb"})
		"jewel":
			while step < 2 * lv + 1 and el >= step * 0.32:
				for i in 14:
					b.shots.spawn("star" if i % 2 else "moon", pp, Vector2.from_angle(TAU * i / 14.0 + step * 0.22) * (150.0 + step * 8.0), [0.0, 11.0, 12.0, 14.0][lv] * mul, {"homing": 3.4, "life": 3.0, "src": "bomb", "clear_r": 0.0})
				step += 1
				Au.sfx("estar", 2.0, 0.0, 0.8 + step * 0.1)
		"sun":
			var x: Dictionary = its[0]
			var r := _sun_r()
			for e in _alive():
				if e.pos.distance_to(x.p) < r + e.radius:
					e.burn_t = 3.0
					e.burn_dps = maxf(e.burn_dps, 10.0 * mul)
					e.hurt([0.0, 330.0, 440.0, 560.0][lv] * mul * dt, b)
				else:   # 离得远也会被烤到
					e.hurt([0.0, 170.0, 250.0, 340.0][lv] * mul * dt, b)
			for bl: BulletLayer.Bullet in b.bullets.list:
				if not bl.dead and bl.pos.distance_to(x.p) < r + 8.0:
					_eat(bl)
			b.shake = maxf(b.shake, 0.05)
			if t <= 0.0:
				its.clear()
				b.fx.burst(x.p, Color(1, 0.7, 0.3), 40, 100.0)
		"fist":
			for i in 3:
				var at: float = [0.1, 0.55, 1.1][i]
				if step == i and el >= at:
					step += 1
					var r: float = [70.0, 125.0, 600.0][i]
					for e in _alive():
						if e.pos.distance_to(pp) < r + e.radius or i == 2:
							e.hurt([70.0, 140.0, 400.0][i] * [0.0, 1.0, 2.0, 3.4][lv] * mul, b)
					for bl: BulletLayer.Bullet in b.bullets.list:
						if not bl.dead and bl.pos.distance_to(pp) < r:
							_eat(bl)
					b.fx.text(pp + Vector2(0, -24), ["一步", "两步", "三步必杀！"][i], Color(1, 0.8, 0.45))
					b.fx.burst(pp, Color(1, 0.75, 0.4), 16 + i * 14, minf(r, 130.0))
					b.shake = maxf(b.shake, 0.12 + 0.12 * i)
					Au.sfx("drum", 1.0 + i * 2.0, 0.0, 1.1 - i * 0.2)
					its = [{"r": 8.0, "m": r}]
			for x in its:
				x.r += dt * 300.0
			its = its.filter(func(x): return x.r < minf(x.m, 260.0) and t > 0.0)
		"light":
			ang += dt * 0.75
			var n := _rays()
			var es := _alive()
			for e in es:
				var off: Vector2 = e.pos - pp
				for i in n:
					var u := Vector2.from_angle(ang + TAU * i / n)
					if off.dot(u) > 0.0 and absf(off.cross(u)) < 7.0 + e.radius:
						e.hurt([0.0, 1500.0, 1600.0, 1550.0][lv] * mul * dt, b)
						break
			for bl: BulletLayer.Bullet in b.bullets.list:
				if bl.dead:
					continue
				var off: Vector2 = bl.pos - pp
				for i in n:
					var u := Vector2.from_angle(ang + TAU * i / n)
					if off.dot(u) > 0.0 and absf(off.cross(u)) < 8.0:
						_eat(bl)
						break
		"star":
			for x in its:
				if x.w > 0.0:
					x.w -= dt
					if x.w <= 0.0:
						var es := _alive()
						x.tg = es[randi() % es.size()] if not es.is_empty() else null
						x.p = x.tg.pos if x.tg != null else Vector2(randf_range(30, 170), randf_range(40, 140))
						x.y = x.p.y - 170.0
						Au.sfx("estar", 2.0, 0.0, 0.6)
					continue
				if x.tg != null and not x.tg.dead:
					x.p = x.tg.pos
				x.y += 520.0 * dt
				if x.y >= x.p.y:
					x.on = true
					for e in _alive():
						if e.pos.distance_to(x.p) < 42.0 + e.radius:
							e.hurt(115.0 * mul, b)
					b.bullets.clear_near(x.p, 46.0, b.fx)
					b.fx.burst(x.p, Color(0.8, 1.0, 0.75), 20, 42.0)
					b.shake = maxf(b.shake, 0.08)
					Au.sfx("smoke", 0.0, 0.05, 1.3)
			its = its.filter(func(x): return not x.on)
		_: BorrowB.tick(self, dt)
	if was > 0.0 and t <= 0.0 and not KEEP.has(kind):
		its.clear()
	queue_redraw()

func _len() -> float:
	return [0.0, 260.0, 285.0, 320.0][lv] * minf(1.0, minf((dur - t) * 6.0, t * 6.0))

func _rays() -> int:
	return [0, 5, 7, 9][lv]

func _sun_r() -> float:
	return lerpf(16.0, [0.0, 46.0, 60.0, 78.0][lv], minf(1.0, (dur - t) / dur * 1.6)) * minf(1.0, t * 6.0)

func _stone(i: int) -> Vector2:
	return b.player.position + Vector2.from_angle(b.t_now * 2.6 + TAU * i / 5.0) * 27.0

func _draw() -> void:
	if not active():
		return
	var pp: Vector2 = b.player.position
	match kind:
		"freeze":
			for x in its:
				var a := minf(1.0, x.w * 3.0)
				draw_circle(x.p, 5.0, Color(0.6, 0.9, 1.0, 0.35))
				for i in 3:
					var u := Vector2.from_angle(i * PI / 3.0) * 5.0
					draw_line(x.p - u, x.p + u, Color(0.9, 1.0, 1.0, 0.5 + 0.5 * a), 1.0)
		"knives":
			draw_rect(Rect2(0, 0, G.FIELD_W, b.field_h), Color(0.35, 0.4, 0.6, 0.16))
			var tx := G.tex("knife")
			for x in its:
				draw_set_transform(x.p, x.a + PI + PI / 2.0)
				draw_texture(tx, -tx.get_size() / 2.0)
			draw_set_transform(Vector2.ZERO)
		"butterfly":
			for x in its:
				if x.w > 0.0:
					continue
				var c: Color = [Color(1.0, 0.6, 0.85), Color(0.75, 0.7, 1.0), Color(1.0, 0.9, 0.97)][x.c]
				c.a = minf(1.0, (3.6 - x.t) * 2.0)
				var f: float = 0.45 + 0.55 * absf(sin(x.t * 11.0 + x.c))   # 扇翅膀
				draw_set_transform(x.p, x.v.angle() + PI / 2.0)
				for s in [-1.0, 1.0]:
					draw_colored_polygon(PackedVector2Array([Vector2(0, -1), Vector2(s * 9.0 * f, -8), Vector2(s * 10.0 * f, -1), Vector2(0, 1.5)]), Color(c, 0.85 * c.a))
					draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(s * 7.0 * f, 2), Vector2(s * 5.0 * f, 7), Vector2(0, 3)]), Color(c.lightened(0.3), 0.8 * c.a))
				draw_line(Vector2(0, -4), Vector2(0, 5), Color(1, 1, 1, c.a), 1.0)
			draw_set_transform(Vector2.ZERO)
		"laevatein":
			for i in 7:   # 剑身和拖在后面的火
				var a := ang - i * 0.09 * (1.0 if step == 0 else -1.0)
				var u := Vector2.from_angle(a)
				draw_line(pp + u * 10.0, pp + u * _len() * (1.0 - i * 0.03), Color(1.0, 0.35 + i * 0.05, 0.15, 0.55 - i * 0.075), 13.0 - i)
			var u0 := Vector2.from_angle(ang)
			draw_line(pp + u0 * 8.0, pp + u0 * _len(), Color(1.0, 0.95, 0.75, 0.95), 4.0)
		"stones":
			for i in 5:
				var p := _stone(i)
				var c: Color = [Color(1, 0.45, 0.35), Color(0.45, 0.8, 1), Color(0.5, 0.95, 0.5), Color(1, 0.92, 0.5), Color(0.85, 0.65, 0.4)][i]
				draw_circle(p, 9.0, Color(c, 0.25))
				draw_colored_polygon(PackedVector2Array([p + Vector2(0, -8), p + Vector2(5, 0), p + Vector2(0, 8), p + Vector2(-5, 0)]), c)
				draw_colored_polygon(PackedVector2Array([p + Vector2(0, -8), p + Vector2(2, 0), p + Vector2(0, 8), p + Vector2(-2, 0)]), c.lightened(0.55))
		"jewel":
			for i in 7:
				var r := 10.0 + i * 5.0 + 14.0 * sin(b.t_now * 6.0)
				draw_arc(pp, maxf(2.0, r), 0, TAU, 32, Color(RAINBOW[i], 0.4), 2.0)
		"sun":
			if its.is_empty():
				return
			var c: Vector2 = its[0].p
			var r := _sun_r()
			for i in 12:
				var u := Vector2.from_angle(b.t_now * 1.4 + TAU * i / 12.0)
				draw_line(c + u * r, c + u * (r + 9.0 + 5.0 * sin(b.t_now * 9.0 + i * 2.0)), Color(1, 0.6, 0.2, 0.7), 3.0)
			draw_circle(c, r + 4.0, Color(1, 0.45, 0.15, 0.35))
			draw_circle(c, r, Color(1, 0.7, 0.25, 0.75))
			draw_circle(c, r * 0.72, Color(1, 0.9, 0.55, 0.85))
			draw_circle(c, r * 0.4, Color(1, 1, 0.9, 0.95))
		"fist":
			for x in its:
				draw_arc(pp, x.r, 0, TAU, 48, Color(1, 0.8, 0.45, 0.8), 4.0)
				draw_arc(pp, x.r * 0.86, 0, TAU, 48, Color(1, 0.95, 0.8, 0.5), 2.0)
		"light":
			var a := minf(1.0, minf(t * 3.0, (dur - t) * 5.0))
			for i in _rays():
				var u := Vector2.from_angle(ang + TAU * i / _rays())
				draw_line(pp + u * 12.0, pp + u * 460.0, Color(1, 0.85, 0.4, 0.3 * a), 15.0)
				draw_line(pp + u * 12.0, pp + u * 460.0, Color(1, 0.97, 0.8, 0.85 * a), 5.0)
			draw_circle(pp, 14.0, Color(1, 0.95, 0.7, 0.35 * a))
		"star":
			var tx := G.tex("star")
			for x in its:
				if x.w <= 0.0:
					var p := Vector2(x.p.x, x.y)
					draw_line(p + Vector2(0, -46), p, Color(0.75, 1.0, 0.7, 0.5), 7.0)
					draw_set_transform(p, b.t_now * 8.0, Vector2(2.4, 2.4))
					draw_texture(tx, -tx.get_size() / 2.0)
					draw_set_transform(Vector2.ZERO)
		_: BorrowB.draw(self)
