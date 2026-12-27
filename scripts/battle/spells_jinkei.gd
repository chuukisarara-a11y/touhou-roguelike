class_name SpellsJinkei
## 第六个 Extra 关「虚构都市」（v0.97）：维缦·浅间，渡里贝子。符卡名出自《东方锦上京》。
## 浅间的弹幕是她记得的东西：鹿、蛇、听不懂的信号；贝子的弹幕是她在信息海里捡到的「真相」，一张比一张离谱。

const IDS := ["yui1", "yui2", "yui3", "bko1", "bko2", "bko3", "bko4", "bko5", "bko6", "bko7", "bko8", "bko9", "bko10"]
## 跳起来的鹿（朝右）：角、头、脖子、身子、四条腿、尾巴
const DEER := [Vector2(17, -25), Vector2(21, -20), Vector2(13, -20), Vector2(18, -15), Vector2(24, -11), Vector2(17, -9), Vector2(13, -3), Vector2(8, 1), Vector2(1, 1), Vector2(-6, 1), Vector2(-13, 0), Vector2(-17, -5), Vector2(-9, 8), Vector2(2, 8), Vector2(14, 7), Vector2(20, 11), Vector2(10, 13), Vector2(-16, 8), Vector2(-21, 13), Vector2(-13, 15)]
## 圆顶的高塔：尖、洋葱顶、塔身、底座
const TOWER := [Vector2(0, -30), Vector2(0, -23), Vector2(-5, -17), Vector2(5, -17), Vector2(-8, -10), Vector2(8, -10), Vector2(-5, -3), Vector2(5, -3), Vector2(-6, 5), Vector2(6, 5), Vector2(-6, 13), Vector2(6, 13), Vector2(-6, 21), Vector2(6, 21), Vector2(-12, 28), Vector2(-4, 28), Vector2(4, 28), Vector2(12, 28)]

static func _n(e, key: String) -> int:
	return SpellsTemple._n(e, key)

static func _later(e, sec: float, f: Callable) -> void:
	SpellsMid._later(e, sec, f)

static func _tagged(b, tag: String) -> Array:
	return b.bullets.list.filter(func(x): return not x.dead and x.tag == tag)

static func _tri(r: float, per: int) -> Array:
	return SpellsKikei._pts(3, per, PI / 2.0).map(func(p): return p * r)

static func run(e, id: String, dt: float, b) -> void:
	var t: float = e.pt
	var P: Vector2 = e.pos
	var W: float = G.FIELD_W
	var H: float = b.field_h
	SpellsMid._tick_later(e, dt)
	match id:
		# ---------------------------------------------------------------- 维缦·浅间
		"yui1":  # 鹿符「Deer Genocider」：鹿从天上跳过去，一箭追上它；中箭的鹿散成一地
			if Spells.every(e, "_a", 2.1, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var from := Vector2(W / 2.0 - s * (W / 2.0 - 26.0), H * [0.17, 0.26, 0.21][k % 3])
				var deer := []
				for q in DEER:
					var bl = b.bullets.raw(from + q * Vector2(s, 1.0), Vector2(s * 74.0, 0), 0, [7, 5, 3][k % 3])
					if bl != null:
						deer.append(bl)
				for m in 4:   # 每跳一步，蹄子底下落下一小把
					_later(e, 0.25 + m * 0.26, func():
						var at := from + Vector2(s * 74.0 * (0.25 + m * 0.26), 16.0)
						Spells.fan(b, at, PI / 2.0, 5, 1.7, 56.0, 2, 2))
				var hit := from + Vector2(s * 74.0 * 1.45, 0)
				b.bullets.laser(P, (hit - P).angle(), (hit - P).length(), 3.0, 1.35, 0.12, 0)
				_later(e, 1.42, func():
					Au.sfx("eknife", -12.0)
					b.fx.burst(hit, b.bullets.COLORS[0], 14, 30.0)
					for i in deer.size():
						var bl = deer[i]
						if bl.dead:
							continue
						var d: Vector2 = (bl.pos - hit).normalized()
						bl.vel = d * 26.0 + Vector2(0, 14.0 + (i % 4) * 9.0)
						bl.acc = Vector2(0, 30.0)
						bl.maxs = 82.0
						bl.shape = 2
						bl.r = b.bullets.RADII[2]
						bl.col = 0
					Spells.ring(b, hit, 22, 50.0, k * 0.4, 0, 0))
			if Spells.every(e, "b", 1.05, dt):
				for a in [-0.5, 0.0, 0.5]:
					SpellsKikei._arrow(e, b, P, Spells.aim(b, P) + a, 96.0, 7, 4)
		"yui2":  # 蛇姬「Snakelander」：几条蛇从两边游下来，身子跟着头走过的路；蛇嘴里吐出小弹
			if Spells.every(e, "_a", 1.25, dt):
				var k := _n(e, "k")
				var x: float = W * [0.18, 0.82, 0.5, 0.32, 0.68][k % 5]
				var col: int = [2, 5, 4][k % 3]
				var s := 1.0 if k % 2 else -1.0
				for i in 15:
					_later(e, i * 0.085, func():
						b.bullets.add(Vector2(x, 14.0), Vector2(s * 30.0, 62.0), 1 if i == 0 else 0, 7 if i == 0 else col, "snk1" if s > 0.0 else "snk0"))
				_later(e, 1.0, func():
					Spells.fan(b, Vector2(x, 80.0), Spells.aim(b, Vector2(x, 80.0)), 4, 0.8, 72.0, 2, 0))
			for i in 2:   # 每一节都走同一条弯路，所以看着是一条
				for bl in _tagged(b, "snk%d" % i):
					bl.vel = Vector2((1.0 if i == 1 else -1.0) * 52.0 * cos(bl.age * 2.5), 58.0)
			if Spells.every(e, "b", 0.95, dt):
				var k2 := _n(e, "k2")
				for bl in Spells.ring(b, P, 18, 46.0, k2 * 0.31, 2, 6):
					if bl != null:
						bl.w = 0.35 if k2 % 2 else -0.35
		"yui3":  # 「Zoltax Communication」：两边的石碑互相发信号。一排「0」和「1」横着送过去，停一停，翻译成一片落下来的弹
			if Spells.every(e, "_a", 1.15, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var y: float = H * (0.1 + 0.055 * (k % 4))
				var gap := clampi(int(b.player.position.x / W * 14.0) + randi_range(-3, 3), 1, 12)
				for i in 14:
					if absi(i - gap) <= 1:
						continue
					var x := (i + 0.5) * W / 14.0
					var bl = b.bullets.raw(Vector2(W / 2.0 - s * W / 2.0, y), Vector2.ZERO, [0, 2, 0, 1][(i * 7 + k * 3) % 4], [5, 7][(i * 5 + k) % 2])
					if bl != null:
						bl.vel = Vector2((x - bl.pos.x) / 0.75, 0)
						_later(e, 0.75, func():
							bl.vel = Vector2.ZERO
							bl.pos.x = x)
						_later(e, 1.15, func():
							bl.vel = Vector2(0, 52.0)
							bl.face = PI / 2.0)
			if Spells.every(e, "b", 1.3, dt):   # 听不懂的回答：两圈转向相反的星
				var k2 := _n(e, "k2")
				for bl in Spells.ring(b, P, 13, 58.0, k2 * 0.4, 4, 4):
					if bl != null:
						bl.w = 0.6 if k2 % 2 else -0.6
		# ---------------------------------------------------------------- 渡里贝子
		"bko1":  # 真相「Tetra Monoeye」：三角形里的一只眼睛，一直看着你。眨一次眼，射一道光
			var c := Vector2(W / 2.0 + sin(t * 0.5) * W * 0.12, H * 0.2)
			var look: Vector2 = (b.player.position - c).normalized()
			var ok1: bool = SpellsTemple._carry(e, b, "tri", _tri(46.0, 8), c, PI, 0, 7, dt, 1.5)
			SpellsTemple._carry(e, b, "white", range(12).map(func(i): return Vector2.from_angle(TAU * i / 12.0) * Vector2(17.0, 9.0)), c, 0.0, 0, 6, dt, 1.5)
			SpellsTemple._carry(e, b, "pupil", [Vector2.ZERO], c + look * Vector2(9.0, 4.0), 0.0, 1, 0, dt, 1.5)
			if ok1 and Spells.every(e, "_l", 2.3, dt):
				var a := look.angle()
				for j in [-0.42, 0.0, 0.42]:
					b.bullets.laser(c, a + j, 620.0, 7.0, 0.95, 0.35, 7)
			if ok1 and Spells.every(e, "a", 0.62, dt):
				var k := _n(e, "k")
				SpellsKikei._form(b, c, 3, 9, 10.0, PI / 2.0 + (PI / 3.0 if k % 2 else 0.0) + k * 0.05, Vector2.ZERO, 58.0, 2 if k % 2 else 0, [7, 4, 5][k % 3])
		"bko2":  # 真相「Old Illuminati」：一层一层砌起来的金字塔。塔尖飞走以后，每一层往左右错开着掉下来
			if Spells.every(e, "_a", 2.6, dt):
				var k := _n(e, "k")
				var c := Vector2(clampf(b.player.position.x + randf_range(-30, 30), 62.0, W - 62.0), H * 0.09)
				for j in 6:
					var w := j * 2 + 1
					var s := 1.0 if j % 2 else -1.0
					for i in w:
						var bl = b.bullets.raw(c + Vector2((i - j) * 10.5, j * 11.0), Vector2.ZERO, 6 if j > 0 else 1, 7 if j > 0 else 5)
						if bl == null:
							continue
						bl.delay = 9.0
						bl.face = PI / 2.0
						_later(e, 0.8 + (5 - j) * 0.17, func():
							bl.delay = 0.0
							bl.vel = Vector2(s * 15.0 + (i - j) * 1.6, 58.0) if j > 0 else (b.player.position - bl.pos).normalized() * 105.0)
				Au.sfx("select", -16.0, 0.0, 0.6)
			if Spells.every(e, "b", 0.8, dt):
				var k2 := _n(e, "k2")
				Spells.ring(b, P, 20, 50.0, k2 * 0.23, 0, [4, 1][k2 % 2])
		"bko3":  # 真相「Chemtrail Cloud」：飞机一架接一架飞过去，尾迹在天上停一会儿，散开，慢慢沉下来
			if Spells.every(e, "_a", 0.95, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var y := H * (0.06 + 0.07 * (k * 2 % 5)) + 6.0
				var tilt := randf_range(-0.12, 0.12)
				var v := Vector2(s * 150.0, 150.0 * tilt)
				var from := Vector2(W / 2.0 - s * W / 2.0, y)
				var plane = b.bullets.raw(from, v, 1, 6)
				if plane != null:
					plane.life = 1.5
				var gap := randi_range(2, 11)
				for i in 15:
					if absi(i - gap) <= 1:   # 尾迹断开的地方就是路
						continue
					_later(e, 0.04 + i * 0.088, func():
						var at := from + v * (0.04 + i * 0.088)
						for u in 2:
							var bl = b.bullets.add(at + Vector2(0, u * 7.0 - 3.0), Vector2(randf_range(-5, 5), 30.0 + u * 7.0), 0, [6, 5, 3][(k + u) % 3])
							if bl != null:
								bl.acc = Vector2(0, 7.0)
								bl.maxs = 62.0
								Spells.hold(bl, 0.8))
			if Spells.every(e, "b", 1.2, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.7, 82.0, 4, 1)
		"bko4":  # 真相「Reptilian Intelligence」：看起来是普通的白弹。眨一下眼，全都变成绿的，朝你拐过来
			if Spells.every(e, "a", 0.85, dt):
				var k := _n(e, "k")
				var arr := Spells.ring(b, P, 28, 54.0, k * 0.37, 0, 6)
				var s := 1.0 if k % 2 else -1.0
				_later(e, 0.85, func():
					Au.sfx("eknife", -18.0)
					for i in arr.size():
						var bl = arr[i]
						if bl == null or bl.dead:
							continue
						b.fx.spark(bl.pos, b.bullets.COLORS[2])
						bl.shape = 3
						bl.r = b.bullets.RADII[3]
						bl.col = 2 if i % 2 else 7
						bl.w = s * (1.1 if i % 2 else -1.1)
						_later(e, 0.7, func(): bl.w = 0.0))
			if Spells.every(e, "_c", 2.7, dt):   # 竖着的瞳孔：两道弯弯的墙从两边合过来，中间留一条缝
				var cx := clampf(b.player.position.x, 48.0, W - 48.0)
				for i in 13:
					var u := i / 12.0
					for sd in [-1.0, 1.0]:
						var bl = b.bullets.raw(Vector2(cx + sd * (18.0 + 40.0 * absf(u - 0.5) * 2.0), 6.0 + u * 62.0), Vector2(0, 66.0), 2, 2)
						Spells.hold(bl, 0.7)
		"bko5":  # 真相「Flat Earther」：大地是平的。水从圆盘的边上流下去，掉进什么也没有的地方
			var c := Vector2(W / 2.0, H * 0.19)
			var R := Vector2(W * 0.4, H * 0.055)
			if Spells.every(e, "a", 0.34, dt):
				var k := _n(e, "k")
				for i in 14:
					var a := TAU * i / 14.0 + k * 0.11 + 0.35 * sin(k * 0.16)
					var d := Vector2.from_angle(a) * R
					var bl = b.bullets.raw(c + d * 0.12, d * 0.88 / 0.9, 2, [5, 1, 5, 6][k % 4])
					if bl != null:
						_later(e, 0.9, func():
							bl.vel = Vector2(cos(a) * 7.0, 24.0)
							bl.acc = Vector2(0, 46.0)
							bl.maxs = 92.0)
			for i in 2:   # 太阳和月亮在盘子上面转圈
				var sa := t * 0.9 + PI * i
				var at := c + Vector2(cos(sa) * W * 0.3, -18.0 + sin(sa) * 9.0)
				var up: bool = SpellsTemple._carry(e, b, "sm%d" % i, [Vector2.ZERO], at, 0.0, 1, 7 if i == 0 else 6, dt, 1.0)
				if up and Spells.every(e, "s%d" % i, 1.5, dt):
					Spells.ring(b, at, 11, 48.0, t + i, 4 if i == 0 else 0, 7 if i == 0 else 4)
		"bko6":  # 真相「Artificial Disaster」：台风是造出来的。两个转着的眼从天上移过去，还有按了开关才落下的雷
			for i in 2:
				var sg := 1.0 if i == 0 else -1.0
				var c := Vector2(W / 2.0 + sg * W * 0.3 * cos(t * 0.55), H * 0.2 + sg * H * 0.07 * sin(t * 0.8))
				if Spells.every(e, "a%d" % i, 0.14, dt):
					var k := _n(e, "k%d" % i)
					for m in 4:
						var bl = Spells.shot(b, c, sg * k * 0.27 + TAU * m / 4.0, 54.0, 2 if k % 3 else 0, [5, 6][i] if k % 6 else 1)
						if bl != null:
							bl.w = sg * 0.35
			if Spells.every(e, "_c", 1.9, dt):
				var k3 := _n(e, "k3")
				var xs := [b.player.position.x, randf_range(12, W - 12)]
				for x in xs:
					b.bullets.laser(Vector2(x, 0), PI / 2.0, H, 8.0, 1.0, 0.25, 7)
				_later(e, 1.02, func():
					Au.sfx("laser", -12.0, 0.0, 1.6)
					for x in xs:
						for i in 6:
							Spells.shot(b, Vector2(x, H * (0.1 + i * 0.06)), (0.0 if (i + k3) % 2 else PI) + 0.35, 34.0, 4, 7))
		"bko7":  # 真相「New World Order」：所有的弹排着队走。一声令下，一起转弯
			if Spells.every(e, "a", 0.5, dt):
				var k := _n(e, "k")
				for i in 9:
					if (i + k) % 5 == 2:
						continue
					b.bullets.add(Vector2((i + 0.5 * (k % 2)) * W / 8.5, 8.0), Vector2(0, 58.0), 6, [0, 1][(i + k) % 2], "nwo")
			if Spells.every(e, "_o", 1.5, dt):
				var k2 := _n(e, "k2")
				var dir: float = [-PI / 5.0, PI / 5.0, PI / 5.0, -PI / 5.0][k2 % 4]   # 斜着走一段，再转回来
				Au.sfx("select", -10.0, 0.0, 0.7)
				for bl in _tagged(b, "nwo"):
					bl.col = 7
				_later(e, 0.35, func():
					for bl in _tagged(b, "nwo"):
						bl.vel = bl.vel.rotated(dir)
						bl.face = bl.vel.angle()
						bl.col = 0 if bl.vel.x > 1.0 else 1 if bl.vel.x < -1.0 else 6)
			if Spells.every(e, "b", 1.25, dt):
				Spells.ring(b, P, 16, 62.0, Spells.aim(b, P) + PI / 16.0, 1, 4)
		"bko8":  # 真相「Tartarian Rhapsody」：不存在的帝国，一夜之间立起来的高塔。泥水一到，塔就塌了
			if Spells.every(e, "_a", 2.4, dt):
				var k := _n(e, "k")
				var xs: Array = [[0.2, 0.62], [0.38, 0.8], [0.14, 0.5, 0.86]][k % 3]
				for x in xs:
					var c := Vector2(W * x, H * 0.14 + 14.0)
					var arr := []
					for i in TOWER.size():
						var bl = b.bullets.raw(c + TOWER[i], Vector2.ZERO, 4 if i == 0 else 0, 7 if i < 6 else 3)
						if bl != null:
							bl.delay = 9.0
							arr.append(bl)
					_later(e, 0.95, func():
						Au.sfx("ebig", -16.0)
						for i in arr.size():
							var bl = arr[i]
							if bl.dead:
								continue
							bl.delay = 0.0
							bl.vel = Vector2(randf_range(-30, 30), randf_range(4, 26))
							bl.acc = Vector2(0, 40.0)
							bl.maxs = 86.0
						Spells.ring(b, c + Vector2(0, 28.0), 14, 46.0, k * 0.5, 2, 0))
			if Spells.every(e, "b", 0.45, dt):   # 狂想曲：三拍子的扇
				var k2 := _n(e, "k2")
				if k2 % 4 != 3:
					Spells.fan(b, P, PI / 2.0 + sin(k2 * 0.5) * 0.7, 5, 1.5, 66.0, 5, [4, 3, 5][k2 % 3])
		"bko9":  # 「Chocolate River」：巧克力流成的河。河道弯来弯去，跟着它走；河面上漂着糖果
			var mid := W / 2.0 + W * 0.28 * sin(t * 0.62) + W * 0.07 * sin(t * 1.7)
			if Spells.every(e, "a", 0.2, dt):
				var k := _n(e, "k")
				for i in 14:
					var x := (i + (0.5 if k % 2 else 0.0)) * W / 13.0
					if absf(x - mid) < 27.0:
						continue
					var edge := absf(x - mid) < 42.0
					if not edge and (i + k) % 2:
						continue
					b.bullets.add(Vector2(x, 4.0), Vector2(0, 66.0), 0 if not edge else 2, 0 if edge else 7)
			if Spells.every(e, "b", 1.5, dt):
				var k2 := _n(e, "k2")
				var bl = b.bullets.add(Vector2(mid + (14.0 if k2 % 2 else -14.0), 4.0), Vector2(0, 50.0), 4, [3, 5, 2, 4][k2 % 4])
				if bl != null:
					bl.w = 0.0
			if Spells.every(e, "_c", 2.6, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 78.0, 5, 3)
		"bko10":  # 「安哥鲁莫亚王」：从天上来的王。王冠在头顶转，陨石先画线再落下；体力越少，天塌得越快
			var lv := 0 if e.hp > e.max_hp * 0.66 else 1 if e.hp > e.max_hp * 0.33 else 2
			var crown := []
			for i in 14:
				var a := TAU * i / 14.0 + t * 0.6
				crown.append(Vector2(cos(a) * 34.0, sin(a) * 9.0 - 24.0 - (11.0 if i % 2 else 0.0)))
			var on: bool = SpellsTemple._carry(e, b, "crown", crown, P, 0.0, 0, 7, dt, 1.4)
			if t > 0.8 and Spells.every(e, "_m", [1.5, 1.2, 0.95][lv], dt):
				var k := _n(e, "k")
				var to := Vector2(clampf(b.player.position.x + (randf_range(-14, 14) if k % 2 else randf_range(-80, 80)), 16.0, W - 16.0), H * randf_range(0.42, 0.62))
				var from := Vector2(clampf(to.x + randf_range(-60, 60), 0.0, W), -6.0)
				var d := (to - from).normalized()
				b.bullets.laser(from, d.angle(), (to - from).length(), 2.0, 0.85, 0.05, 0)
				var rock := []
				_later(e, 0.6, func():
					for q in [Vector2.ZERO, Vector2(6, 0), Vector2(-6, 0), Vector2(0, 6), Vector2(0, -6)]:
						rock.append(b.bullets.raw(from + q, d * 250.0, 1, 0))
					for i in 6:   # 尾巴
						var tail = b.bullets.raw(from - d * (8.0 + i * 7.0), d * 250.0, 2, 7)
						if tail != null:
							tail.life = (to - from).length() / 250.0)
				_later(e, 0.6 + (to - from).length() / 250.0, func():
					for bl in rock:
						if bl != null:
							bl.dead = true
					Au.sfx("ebig", -12.0)
					b.fx.burst(to, b.bullets.COLORS[0], 20, 44.0)
					b.shake = maxf(b.shake, 0.08)
					Spells.ring(b, to, 16, 40.0, k * 0.3, 0, 0)
					Spells.ring(b, to, 16, 62.0, k * 0.3 + 0.2, 2, 7))
			if on and Spells.every(e, "a", [0.7, 0.62, 0.55][lv], dt):
				var k2 := _n(e, "k2")
				for bl in Spells.ring(b, P, 20, 52.0, k2 * 0.21, 4 if k2 % 3 == 0 else 5, [4, 3, 1][k2 % 3]):
					if bl != null:
						bl.w = 0.22 if k2 % 2 else -0.22
			if lv >= 1 and Spells.every(e, "_e", 3.1, dt):   # 天上的眼睛：四道光
				var a0 := Spells.aim(b, P)
				var turn := 0.22 if _n(e, "k3") % 2 else -0.22
				for i in 4:
					b.bullets.laser(P, a0 + PI / 4.0 + TAU * i / 4.0, 620.0, 7.0, 1.0, 1.1, 4, turn)
