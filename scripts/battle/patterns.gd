class_name Pat
## 弹幕模式库。颜色: 0红 1蓝 2绿 3黄 4紫 5青 6白；形状: 0小圆 1大圆 2米粒

static func aimed(b, pos: Vector2, n: int, spread_deg: float, speed: float, shape := 0, col := 0) -> void:
	var base: float = (b.player.position - pos).angle()
	fan(b, pos, base, n, spread_deg, speed, shape, col)

static func fan(b, pos: Vector2, base: float, n: int, spread_deg: float, speed: float, shape := 0, col := 0) -> void:
	var spread := deg_to_rad(spread_deg)
	for i in n:
		var a := base if n == 1 else base - spread / 2.0 + spread * i / (n - 1)
		b.bullets.add(pos, Vector2.from_angle(a) * speed, shape, col)

static func ring(b, pos: Vector2, n: int, speed: float, offset := 0.0, shape := 0, col := 0) -> void:
	for i in n:
		b.bullets.add(pos, Vector2.from_angle(offset + TAU * i / n) * speed, shape, col)

static func every(e, key: String, iv: float, dt: float) -> bool:
	if not key.begins_with("_"):
		iv /= G.DIFF_RATE * G.asc_rate()
	var v: float = e.tm.get(key, iv * 0.6) - dt
	if v <= 0.0:
		e.tm[key] = v + iv
		return true
	e.tm[key] = v
	return false

## 杂鱼的攻击
static func enemy_attack(e, b) -> void:
	match e.def.atk:
		"aim1":
			aimed(b, e.pos, 1, 0, 80.0, 0, 1)
		"fan3":
			aimed(b, e.pos, 3, 36, 70.0, 2, 0)
		"ring":
			ring(b, e.pos, 10, 55.0, randf() * TAU, 0, 3)
		"burst3":
			for sp in [66.0, 80.0, 94.0]:
				aimed(b, e.pos, 1, 0, sp, 2, 1)
		"mine":   # 撒下会停住的滞留弹
			for i in 3:
				var bl = b.bullets.add(e.pos, Vector2.from_angle(randf() * TAU) * randf_range(22, 40), 1, 4)
				bl.drag = 1.6
				bl.life = 6.0
		"snipe":  # 先显示瞄准线，再射出细激光
			b.bullets.laser(e.pos, (b.player.position - e.pos).angle(), 420.0, 3.5, 0.9, 0.25, 0, 0.0, e)
		"ring8":
			ring(b, e.pos, 8, 58.0, randf() * TAU, 0, 4)
		"spiral":
			for k in 3:
				b.bullets.add(e.pos, Vector2.from_angle(e.t * 1.9 + k * TAU / 3.0) * 60.0, 0, 0)
		"fan5":
			aimed(b, e.pos, 5, 64, 76.0, 2, 3)
		"cross":
			ring(b, e.pos, 4, 66.0, e.t * 0.9, 0, 2)
		"slowbig":
			aimed(b, e.pos, 1, 0, 46.0, 1, 5)
		"spore":   # 蘑菇：喷出一小团孢子，飘一会儿停住再散掉
			for i in 5:
				var sp1 = b.bullets.add(e.pos, Vector2.from_angle(PI / 2.0 + randf_range(-1.0, 1.0)) * randf_range(30, 58), 0, 3 if i % 2 else 2)
				sp1.drag = 0.5
				sp1.life = 5.0
		"sporering":
			for i in 14:
				var sp2 = b.bullets.add(e.pos, Vector2.from_angle(TAU * i / 14.0 + e.t) * (62.0 if i % 2 else 44.0), 1 if i % 2 else 0, 4 if i % 2 else 3)
				sp2.drag = 0.35
				sp2.life = 6.5
		"petal":   # 玫瑰：五片打着旋的花瓣
			for i in 5:
				var pt = b.bullets.add(e.pos, Vector2.from_angle(e.t + TAU * i / 5.0) * 58.0, 2, 0)
				pt.w = 0.55
		"cotton":   # 玩偶：慢吞吞的棉花，过一会儿裂开
			for bl in [b.bullets.add(e.pos, (b.player.position - e.pos).normalized() * 50.0, 1, 6)]:
				bl.split = 1.1
				bl.split_n = 4
				bl.split_spread = 1.2
		"rainbow":   # 大玩偶：七色碎弹转圈
			for i in 7:
				b.bullets.add(e.pos, Vector2.from_angle(e.t * 1.2 + TAU * i / 7.0) * 58.0, 4, i)
		"ember":   # 灯笼：一前一后两点火星
			for sp3 in [58.0, 78.0]:
				aimed(b, e.pos, 1, 0, sp3, 0, 0 if sp3 < 60.0 else 3)
		"emberring":
			ring(b, e.pos, 9, 46.0, e.t, 1, 0)
			ring(b, e.pos, 9, 64.0, e.t + 0.35, 0, 3)
		"flutter":   # 幽蝶：左右各两只弯着飞的蝴蝶弹
			for s1 in [-1.0, 1.0]:
				for k in 2:
					var fb = b.bullets.add(e.pos, Vector2.from_angle(PI / 2.0 + s1 * (0.5 + k * 0.5)) * 60.0, 5, 3 if s1 > 0 else 4)
					fb.w = -s1 * 0.4
		"wisp":   # 鬼火：会慢慢拐向自机的火
			var wp = b.bullets.add(e.pos, Vector2(randf_range(-30, 30), 50.0), 1, 1)
			wp.w = clampf(wrapf((b.player.position - e.pos).angle() - wp.vel.angle(), -PI, PI), -0.8, 0.8) * 0.6
		"bone":   # 骷髅：旋转的十字骨头
			for k in 4:
				for sp4 in [52.0, 66.0]:
					b.bullets.add(e.pos, Vector2.from_angle(e.t * 0.7 + k * PI / 2.0) * sp4, 2, 6)
		"stone":   # 地藏：向下摊开的厚重石墙，中间留门
			var dr := randi_range(2, 6)
			for i in 9:
				if absi(i - dr) >= 1:
					b.bullets.add(e.pos, Vector2.from_angle(PI / 2.0 - 1.3 + i * 0.325) * 48.0, 1, 6 if i % 2 else 5)
		"hop":   # 青蛙：三颗高低错开的水泡
			for k in 3:
				aimed(b, e.pos + Vector2((k - 1) * 8.0, 0), 1, 0, 56.0 + k * 12.0, 0, 5)
		"ripple":   # 大青蛙：两层水波
			ring(b, e.pos, 12, 40.0, e.t, 0, 1)
			ring(b, e.pos, 12, 54.0, e.t + 0.26, 2, 5)
		"sprout":   # 竹笋：向上抛出，再落下来
			for i in 5:
				var sb = b.bullets.add(e.pos, Vector2(-44.0 + i * 22.0, -52.0), 2, 2)
				sb.acc = Vector2(0, 62.0)
				sb.maxs = 92.0
		"mochi":   # 年糕：一大团飞出去，裂成三小团
			var mb = b.bullets.add(e.pos, (b.player.position - e.pos).normalized() * 56.0, 1, 6)
			mb.split = 0.9
			mb.split_n = 3
			mb.split_spread = 0.9
		"veil":   # 大年糕臼：两圈反向旋开的米粒
			for i in 14:
				var vb = b.bullets.add(e.pos, Vector2.from_angle(TAU * i / 14.0 + e.t) * 52.0, 2, 3 if i % 2 else 5)
				vb.w = 0.45 if i % 2 else -0.45
		"glow":   # 萤火：慢慢飘的小光点
			var gb = b.bullets.add(e.pos, Vector2.from_angle(PI / 2.0 + randf_range(-0.9, 0.9)) * 42.0, 0, 2)
			gb.w = randf_range(-0.5, 0.5)
			gb.life = 5.0
		"detour":   # 路标：先走岔路，停一下再拐向自机
			for s2 in [-1.0, 1.0]:
				var db = b.bullets.add(e.pos, Vector2(s2 * 46.0, 18.0), 2, 0)
				db.tag = "sa"
		"lamp":   # 路灯：垂直照下来的一道光
			b.bullets.laser(e.pos + Vector2(0, 4), PI / 2.0, 420.0, 6.0, 1.0, 0.35, 3, 0.0, e)
		"clock":   # 大钟：时针和分针
			for k in 5:
				b.bullets.add(e.pos, Vector2.from_angle(e.t * 0.9) * (36.0 + k * 9.0), 2, 4)
				if k < 3:
					b.bullets.add(e.pos, Vector2.from_angle(PI / 2.0 - e.t * 0.35) * (36.0 + k * 11.0), 1, 4)
		"feather":   # 乌鸦：两片黑羽
			aimed(b, e.pos, 2, 22, 84.0, 2, 4)
		"ringaim":
			ring(b, e.pos, 14, 50.0, randf() * TAU, 0, 6)
			aimed(b, e.pos, 3, 30, 84.0, 2, 1)

## Boss / 精英的符卡（具体写在 spells.gd）
static func boss(e, id: String, dt: float, b) -> void:
	Spells.run(e, id, dt, b)
