class_name Pat
## 弹幕模式库。颜色: 0红 1蓝 2绿 3黄 4紫 5青 6白；形状: 0小圆 1大圆 2米粒

static func aimed(b, pos: Vector2, n: int, spread_deg: float, speed: float, shape := 0, col := 0) -> void:
	var base: float = (b.player.position - pos).angle()
	fan(b, pos, base, n, spread_deg, speed, shape, col)

static func aimed_one(b, pos: Vector2, speed: float, shape: int, col: int):
	return b.bullets.add(pos, (b.player.position - pos).normalized() * speed, shape, col)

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
		iv /= G.DIFF_RATE * G.asc_rate() * e.ease_k   # 见 data.gd 的 ease：小于 1 出弹变慢，大于 1 变密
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
		# ---- 第三章和终章的第三组小怪
		"capsule":   # 药瓶：一颗胶囊飞到半路，拧成两半往两边分开
			var pv: Vector2 = (b.player.position - e.pos).normalized() * 58.0
			for s5 in [-1.0, 1.0]:
				var cp = b.bullets.add(e.pos + pv.orthogonal().normalized() * s5 * 3.5, pv, 1, 0 if s5 < 0.0 else 6)
				cp.w = s5 * 0.22
		"inject":   # 注射器：对准了，停一下，三滴药水连成一线射出去
			for k in 3:
				var ij = b.bullets.add(e.pos + Vector2(0, 6), (b.player.position - e.pos).normalized() * 92.0, 2, 2)
				Spells.hold(ij, 0.45 + k * 0.13)
		"pound":   # 大药臼：一杵下去，药渣先溅上去再落下来
			for i in 11:
				var pd = b.bullets.add(e.pos, Vector2((i - 5) * 13.0 + randf_range(-3, 3), -58.0 + absi(i - 5) * 5.0), 1 if i % 3 == 0 else 0, 2 if i % 2 else 3)
				pd.acc = Vector2(0, 54.0)
				pd.maxs = 82.0
			ring(b, e.pos, 8, 46.0, e.t, 2, 5)
		"crescent":   # 月光蝶：弯成月牙的五粒
			var ma: float = (b.player.position - e.pos).angle()
			for i in 5:
				b.bullets.add(e.pos + Vector2.from_angle(ma + (i - 2) * 0.55) * 8.0, Vector2.from_angle(ma) * 70.0, 0, 3)
		"peek":   # 门：开一条缝，左边或右边溜出来一排弹
			var ps := 1.0 if randf() < 0.5 else -1.0
			for i in 5:
				var pk = b.bullets.add(e.pos, Vector2.from_angle(PI / 2.0 + ps * (i * 0.24 - 0.14)) * (64.0 - i * 3.0), 2, 4 if i % 2 else 0)
				Spells.hold(pk, i * 0.1)
			aimed(b, e.pos, 1, 0, 70.0, 0, 4)
		"beat":   # 小鼓：咚、咚两下，后一下的声波追着前一下的空档
			for k in 2:
				for i in 9:
					var bt = b.bullets.add(e.pos, Vector2.from_angle(TAU * (i + k * 0.5) / 9.0 + e.t) * 56.0, 0 if k else 1, 3 if k else 0)
					Spells.hold(bt, k * 0.4)
		"backdoor":   # 后户：身子两边各开一扇门，斜着扫出两道扇面
			for s6 in [-1.0, 1.0]:
				var bp: Vector2 = e.pos + Vector2(s6 * 34.0, 8.0)
				fan(b, bp, PI / 2.0 - s6 * 0.25, 9, 96.0, 54.0, 2, 4 if s6 < 0.0 else 2)
			aimed(b, e.pos, 3, 26, 68.0, 1, 3)
		"encore":   # 茗荷：跳着舞甩出来的两片叶子，交叉着落下
			for s7 in [-1.0, 1.0]:
				var ec = b.bullets.add(e.pos, Vector2.from_angle(PI / 2.0 + s7 * 0.6) * 60.0, 2, 2 if s7 < 0.0 else 0)
				ec.w = -s7 * 0.4
			aimed(b, e.pos, 1, 0, 78.0, 0, 0)
		# ---- 第一、二章的第二组小怪
		"drip":   # 水滴：抛起来落下的三滴水
			for k in 3:
				var dp = b.bullets.add(e.pos, Vector2((k - 1) * 26.0 + randf_range(-6, 6), -40.0), 0, 5)
				dp.acc = Vector2(0, 66.0)
				dp.maxs = 84.0
		"icicle":   # 冰棱：一串越落越快的冰锥，对着自机所在的那一列
			var ix := clampf((b.player.position.x - e.pos.x) * 0.35, -26.0, 26.0)
			for k in 4:
				var ic = b.bullets.add(e.pos + Vector2(0, -k * 7.0), Vector2(ix, 26.0), 2, 1)
				ic.acc = Vector2(0, 40.0)
				ic.maxs = 104.0
		"snow":   # 雪人：左右飘着落下来的雪
			for i in 9:
				var sn = b.bullets.add(e.pos, Vector2.from_angle(PI / 2.0 + (i - 4) * 0.3) * randf_range(36, 56), 1 if i % 3 == 0 else 0, 6)
				sn.w = (0.35 if i % 2 else -0.35)
		"steam":   # 茶杯：三缕打着卷的热气
			for k in 3:
				for j in 2:
					var st = b.bullets.add(e.pos, Vector2.from_angle(PI / 2.0 + (k - 1) * 0.55) * (44.0 + j * 14.0), 0, 6 if j else 3)
					st.w = 0.55 if j else -0.55
		"candle":   # 烛台：三朵火苗，先慢后快
			for k in 3:
				var cd2 = b.bullets.add(e.pos + Vector2((k - 1) * 9.0, 0), Vector2((k - 1) * 14.0, 28.0), 1 if k == 1 else 0, 0 if k == 1 else 3)
				cd2.acc = Vector2(0, 46.0)
				cd2.maxs = 98.0
		"rampart":   # 盔甲：一整排剑，中间留门，朝自机推过去
			var ra: float = (b.player.position - e.pos).angle()
			var gate := randi_range(2, 6)
			for i in 9:
				if absi(i - gate) >= 1:
					b.bullets.add(e.pos + Vector2.from_angle(ra + PI / 2.0) * (i - 4) * 11.0, Vector2.from_angle(ra) * 56.0, 3, 1)
		"cards":   # 塔罗牌：一左一右两张
			aimed(b, e.pos, 2, 34, 74.0, 6, 4)
		"splash":   # 药瓶：抛出去摔碎
			var sp5 = b.bullets.add(e.pos, (b.player.position - e.pos).normalized() * 62.0, 1, 2)
			sp5.split = 0.8
			sp5.split_n = 5
			sp5.split_spread = 2.2
		"horn":   # 独角仙：直直的三连冲刺
			for k in 3:
				aimed(b, e.pos, 1, 0, 58.0 + k * 17.0, 2, 3)
		"hoot":   # 猫头鹰：两道扇形的叫声
			aimed(b, e.pos, 9, 92, 50.0, 0, 4)
			aimed(b, e.pos, 8, 82, 66.0, 2, 3)
		"dust":   # 飞蛾：身后留一点鳞粉
			for k in 2:
				var du = b.bullets.add(e.pos, Vector2(randf_range(-16, 16), 24.0), 0, 3)
				du.life = 4.0
		"sprinkle":   # 浇水壶：朝自机那边洒一排水
			var sd := signf(b.player.position.x - e.pos.x)
			for i in 5:
				var wa = b.bullets.add(e.pos, Vector2(sd * (8.0 + i * 15.0), -34.0 + i * 3.0), 0, 5)
				wa.acc = Vector2(0, 58.0)
				wa.maxs = 86.0
		"bloom":   # 郁金香：花瓣慢慢张开，再飞出去
			for i in 6:
				var tb = b.bullets.add(e.pos, Vector2.from_angle(TAU * i / 6.0 + e.t) * 58.0, 2, 0 if i % 2 else 3)
				tb.tag = "sa" if i % 3 == 0 else ""
		"leafring":   # 树篱：一圈叶子，每次换方向打旋
			var ls := 1.0 if int(e.t * 0.5) % 2 else -1.0
			for i in 13:
				var lf = b.bullets.add(e.pos, Vector2.from_angle(TAU * i / 13.0 + e.t) * 54.0, 2, 2)
				lf.w = ls * 0.4
		"sting":   # 蜜蜂：一根快针
			aimed(b, e.pos, 1, 0, 98.0, 2, 3)
		"square":   # 积木：方方正正的一框子弹
			var qv: Vector2 = (b.player.position - e.pos).normalized() * 54.0
			for ix2 in 3:
				for iy2 in 3:
					if ix2 != 1 or iy2 != 1:
						b.bullets.add(e.pos + Vector2((ix2 - 1) * 9.0, (iy2 - 1) * 9.0), qv, 0, 3 if (ix2 + iy2) % 2 else 1)
		"chain":   # 钥匙：甩出一条锁链
			var ca: float = (b.player.position - e.pos).angle()
			for i in 5:
				var ch = b.bullets.add(e.pos, Vector2.from_angle(ca + 0.35) * (46.0 + i * 9.0), 0, 6)
				ch.w = -0.28
		"surprise":   # 惊吓盒：弹簧一样甩出来的星弹
			for i in 6:
				for j in 2:
					b.bullets.add(e.pos, Vector2.from_angle(TAU * i / 6.0 + e.t * 1.3 + j * 0.24) * (48.0 + j * 14.0), 4, i)
		"bounce":   # 达摩：碰到左右墙会弹回来
			for s3 in [-1.0, 1.0]:
				var bo = b.bullets.add(e.pos, Vector2.from_angle(PI / 2.0 + s3 * 0.85) * 64.0, 1, 0)
				bo.bounce = 1
		"skewer":   # 团子：串成一串的三颗
			for k in 3:
				aimed(b, e.pos, 1, 0, 52.0 + k * 11.0, 1, [2, 6, 0][k])
		"leaves":   # 狸猫：撒叶子，再丢一个大酒壶
			for i in 10:
				var lv2 = b.bullets.add(e.pos, Vector2.from_angle(TAU * i / 10.0 + e.t) * randf_range(40, 60), 2, 2 if i % 2 else 3)
				lv2.w = randf_range(-0.4, 0.4)
			aimed(b, e.pos, 1, 0, 78.0, 1, 0)
		"foldfan":   # 折扇：慢慢展开的扇面
			var fa: float = (b.player.position - e.pos).angle()
			for i in 6:
				var ff = b.bullets.add(e.pos, Vector2.from_angle(fa + (i - 2.5) * 0.1) * 58.0, 5, 0 if i % 2 else 4)
				ff.w = (i - 2.5) * 0.09
		"cut":   # 楼观剑的影子：斜着的一道剑痕
			var cs := 1.0 if randf() < 0.5 else -1.0
			var cv: Vector2 = (b.player.position - e.pos).normalized()
			for i in 6:
				b.bullets.add(e.pos + Vector2((i - 2.5) * 9.0, (i - 2.5) * 5.0 * cs), cv * 66.0, 2, 1)
		"cherry":   # 石灯笼：一朵五瓣的樱花
			for i in 20:
				b.bullets.add(e.pos, Vector2.from_angle(TAU * i / 20.0 + e.t) * (34.0 + 24.0 * absf(sin(TAU * i / 20.0 * 2.5))), 2, 0 if i % 4 else 6)
		"plank":   # 卒塔婆：左右两列直落的木片
			for s4 in [-1.0, 1.0]:
				for k in 3:
					b.bullets.add(e.pos + Vector2(s4 * 7.0, 0), Vector2(s4 * 7.0, 48.0 + k * 13.0), 6, 3)
		"lily":   # 彼岸花：花丝向上翻开，再垂落
			for i in 7:
				var hl = b.bullets.add(e.pos, Vector2((i - 3) * 19.0, -46.0 + absi(i - 3) * 7.0), 2, 0)
				hl.acc = Vector2(0, 50.0)
				hl.maxs = 78.0
		"grave":   # 墓碑：一圈停下来、再朝你飞来的鬼火
			for i in 8:
				var gv = b.bullets.add(e.pos, Vector2.from_angle(TAU * i / 8.0 + e.t) * 44.0, 1 if i % 2 else 0, 1)
				if i % 2:
					gv.tag = "sa"
		"slither":   # 白蛇：扭着身子的一条弹
			var ss := 1.0 if randf() < 0.5 else -1.0
			var sa2: float = (b.player.position - e.pos).angle()
			for i in 6:
				var sk = b.bullets.add(e.pos, Vector2.from_angle(sa2 + ss * 0.45) * (44.0 + i * 7.0), 1 if i == 5 else 0, 6)
				sk.w = -ss * 0.42
		"shide":   # 御币：折来折去的纸垂
			for k in 4:
				var sh = b.bullets.add(e.pos, Vector2.from_angle(PI / 2.0 + (0.5 if k % 2 else -0.5)) * (52.0 + k * 8.0), 6, 6)
				sh.w = -0.35 if k % 2 else 0.35
		"cog":   # 河童的机器：转动的齿轮
			for k in 4:
				b.bullets.add(e.pos, Vector2.from_angle(e.t * 0.8 + k * PI / 2.0) * 58.0, 1 if k % 2 else 0, 5 if k % 2 else 2)
		# ---- 第一、二章的第三组小怪
		"float":   # 泡泡：落到一半，又慢慢浮上去
			for k in 3:
				var fl = b.bullets.add(e.pos, Vector2((k - 1) * 22.0 + randf_range(-5, 5), 74.0 + k * 6.0), 1 if k == 1 else 0, 5)
				fl.acc = Vector2(0, -30.0)
				fl.life = 6.0
		"tailflip":   # 鲤鱼：甩一下尾巴，水珠从一边扫到另一边
			var tf := 1.0 if randf() < 0.5 else -1.0
			var ta: float = (b.player.position - e.pos).angle()
			for i in 6:
				var tl = b.bullets.add(e.pos, Vector2.from_angle(ta + tf * (i - 2.5) * 0.22) * 68.0, 2, 0 if i % 2 else 5)
				Spells.hold(tl, i * 0.08)
		"shell":   # 大乌龟：六角形的龟甲，一大一小
			for k in 2:
				for i in 18 - k * 6:
					var ha: float = TAU * i / (18.0 - k * 6.0) + e.t + k * 0.5
					var hr := cos(PI / 6.0) / cos(fposmod(ha - e.t - k * 0.5, PI / 3.0) - PI / 6.0)
					b.bullets.add(e.pos, Vector2.from_angle(ha) * (58.0 - k * 20.0) * hr, 0 if k else 2, 2 if k else 5)
		"skate":   # 水黾：先往两边滑，再往下掉
			for s8 in [-1.0, 1.0]:
				var skt = b.bullets.add(e.pos, Vector2(s8 * 46.0, 8.0), 0, 1)
				skt.acc = Vector2(-s8 * 18.0, 42.0)
				skt.maxs = 80.0
		"twinkle":   # 掉下来的星星：身边亮起五颗小星，一起朝自机落
			var tw: Vector2 = (b.player.position - e.pos).normalized() * 64.0
			for i in 5:
				Spells.hold(b.bullets.add(e.pos + Vector2.from_angle(TAU * i / 5.0 - PI / 2.0) * 13.0, tw, 4, 3), 0.45)
		"web":   # 蜘蛛：三根丝，两道横线
			for i in 5:
				for sp6 in [44.0, 60.0]:
					if i % 2 == 0 or sp6 > 50.0:
						b.bullets.add(e.pos, Vector2.from_angle(PI / 2.0 + (i - 2) * 0.3) * sp6, 0, 6 if i % 2 else 4)
		"acorn":   # 树桩：橡子滚出去，碰到墙会弹回来；另外抖一圈叶子
			for s9 in [-1.0, 1.0]:
				for k in 2:
					var ac = b.bullets.add(e.pos, Vector2.from_angle(PI / 2.0 + s9 * (0.55 + k * 0.4)) * 64.0, 1, 3)
					ac.bounce = 1
			ring(b, e.pos, 11, 46.0, e.t, 2, 2)
		"trail":   # 扫帚：身后扫出三点星屑，慢慢散掉
			for k in 3:
				var tr = b.bullets.add(e.pos, Vector2((k - 1) * 20.0, -18.0), 4, [0, 3, 1][k])
				tr.acc = Vector2(0, 26.0)
				tr.maxs = 46.0
				tr.life = 4.0
		"coil":   # 蜗牛：壳上的螺旋，一颗一颗松开
			for i in 7:
				Spells.hold(b.bullets.add(e.pos, Vector2.from_angle(e.t + i * 0.9) * (40.0 + i * 4.0), 0, 3), i * 0.09)
		"spots":   # 瓢虫：一簇斑点，边飞边散开
			var sv: Vector2 = (b.player.position - e.pos).normalized() * 64.0
			b.bullets.add(e.pos, sv, 1, 0)
			for i in 6:
				b.bullets.add(e.pos, sv + Vector2.from_angle(TAU * i / 6.0) * 13.0, 0, 0)
		"wings":   # 石像鬼：左右两只翅膀，先张开再合拢，中间一直是空的
			for s10 in [-1.0, 1.0]:
				for i in 7:
					var wg = b.bullets.add(e.pos + Vector2(s10 * 8.0, 0), Vector2.from_angle(PI / 2.0 - s10 * (0.5 + i * 0.2)) * (46.0 + i * 5.0), 2 if i % 2 else 0, 4)
					wg.w = s10 * 0.13
			ring(b, e.pos, 6, 40.0, e.t, 1, 6)
		"swap":   # 蔷薇凤蝶：左右两只交叉着飞
			for s11 in [-1.0, 1.0]:
				b.bullets.add(e.pos + Vector2(s11 * 12.0, 0), Vector2(-s11 * 17.0, 62.0), 5, 0 if s11 < 0.0 else 3)
		"kitetail":   # 风筝：一颗大的，后面拖着弯弯的尾巴
			var ka: float = (b.player.position - e.pos).angle()
			b.bullets.add(e.pos, Vector2.from_angle(ka) * 66.0, 1, 0)
			for k in 4:
				var kt = b.bullets.add(e.pos, Vector2.from_angle(ka + (0.14 if k % 2 else -0.14)) * 66.0, 2, 6)
				Spells.hold(kt, 0.12 + k * 0.11)
		"firework":   # 烟花筒：先往上蹿，再炸成一朵
			var fw = b.bullets.add(e.pos, Vector2(clampf((b.player.position.x - e.pos.x) * 0.25, -20.0, 20.0), -52.0), 1, 3)
			fw.split = 0.65
			fw.split_n = 9
			fw.split_spread = TAU * 8.0 / 9.0
		"noren":   # 面摊：掀下来的布帘，一格一格，留着两个口
			var g1 := randi_range(1, 4)
			var g2 := g1 + randi_range(3, 5)
			for i in 11:
				if i != g1 and i != g2:
					for k in 2:
						Spells.hold(b.bullets.add(e.pos + Vector2((i - 5) * 12.0, 8.0), Vector2((i - 5) * 2.0, 54.0), 2 if k else 6, 6 if i % 2 else 0), absi(i - 5) * 0.05 + k * 0.17)
		"clack":   # 木屐：左一下，右一下
			for k in 2:
				Spells.hold(b.bullets.add(e.pos + Vector2(-6.0 + k * 12.0, 0), (b.player.position - e.pos).normalized() * 78.0, 0, 3), k * 0.28)
		"smoke":   # 线香：两缕烟，分开又合上
			for s12 in [-1.0, 1.0]:
				for k in 2:
					var sm = b.bullets.add(e.pos, Vector2(s12 * 34.0, 46.0 + k * 13.0), 0, 6 if k else 4)
					sm.acc = Vector2(-s12 * 30.0, 0)
					sm.maxs = 74.0
		"grab":   # 土里的手：五根手指从外面往中间捏
			var gd: float = (b.player.position - e.pos).angle()
			for i in 5:
				var gp: Vector2 = Vector2.from_angle(gd + PI / 2.0) * (i - 2) * 13.0
				Spells.hold(b.bullets.add(e.pos + gp, Vector2.from_angle(gd) * 62.0 - gp * 0.35, 2, 4), 0.3 + absi(i - 2) * 0.05)
		"teeth":   # 大骷髅：上牙一排，下牙一排，错开半颗
			var ga := randi_range(1, 6)
			for k in 2:
				for i in 9 - k:
					if i != ga:
						Spells.hold(b.bullets.add(e.pos + Vector2((i - 4 + k * 0.5) * 12.0, 6.0), Vector2((i - 4 + k * 0.5) * 3.0, 52.0), 1 if k else 3, 6 if k else 1), k * 0.55)
			aimed(b, e.pos, 1, 0, 72.0, 1, 1)
		"spinner":   # 纸风车：四片小纸，绕着圈转出去
			for k in 3:
				var pw = b.bullets.add(e.pos, Vector2.from_angle(e.t * 2.0 + k * TAU / 3.0) * 48.0, 6, [0, 3, 1][k])
				pw.w = 0.7
				pw.life = 5.0
		"prong":   # 叉子：三根齿并排戳过来，中间那根慢半拍
			var pa: float = (b.player.position - e.pos).angle()
			for i in 3:
				for k in 2:
					Spells.hold(b.bullets.add(e.pos + Vector2.from_angle(pa + PI / 2.0) * (i - 1) * 9.0, Vector2.from_angle(pa) * 72.0, 2, 6), k * 0.11 + (0.3 if i == 1 else 0.0))
		"shards":   # 花瓶：摔碎的瓷片，散开以后一起往下掉
			for i in 7:
				var sd2 = b.bullets.add(e.pos, Vector2.from_angle(TAU * i / 7.0 + e.t) * 48.0, 6, 6 if i % 2 else 1)
				sd2.acc = Vector2(0, 34.0)
				sd2.maxs = 82.0
		"crystal":   # 吊灯：五串水晶一串接一串地落，再荡开一圈光
			var cr := randi_range(0, 4)
			for i in 5:
				for k in 3:
					Spells.hold(b.bullets.add(e.pos + Vector2((i - 2) * 22.0, 4.0 - absi(i - 2) * 4.0), Vector2((i - 2) * 3.0, 62.0), 2, 1 if k % 2 else 6), ((i + cr) % 5) * 0.16 + k * 0.1)
			ring(b, e.pos, 10, 42.0, e.t, 1, 3)
		"ink":   # 羽毛笔：写一笔，再甩一滴慢吞吞的墨
			aimed(b, e.pos, 1, 0, 84.0, 2, 4)
			b.bullets.add(e.pos, Vector2(randf_range(-18, 18), 34.0), 1, 1).life = 5.0
		"blot":   # 墨水瓶：一大滴带着四小滴，越散越开
			var bv: Vector2 = (b.player.position - e.pos).normalized() * 56.0
			b.bullets.add(e.pos, bv, 1, 1)
			for i in 4:
				b.bullets.add(e.pos, bv + Vector2.from_angle(PI / 4.0 + TAU * i / 4.0) * 17.0, 0, 4)
		"unroll":   # 卷轴：从中间往两边摊开的一行字
			for i in 7:
				Spells.hold(b.bullets.add(e.pos + Vector2((i - 3) * 6.0, 4.0), Vector2((i - 3) * 9.0, 56.0), 6, 3), absi(i - 3) * 0.12)
		# 月都的三组
		"volley":   # 玉兔：三发一组，打两轮
			for k in 6:
				var vl = b.bullets.add(e.pos + Vector2(0, 4), (b.player.position - e.pos).normalized().rotated(0.16 if k >= 3 else -0.16) * 84.0, 2, 1 if k >= 3 else 0)
				Spells.hold(vl, 0.1 + (k % 3) * 0.09 + (0.35 if k >= 3 else 0.0))
		"peachpit":   # 桃子：果肉往下掉，桃核往两边弹
			b.bullets.add(e.pos, (b.player.position - e.pos).normalized() * 56.0, 1, 3)
			for s20 in [-1.0, 1.0]:
				for i in 3:
					var pc = b.bullets.add(e.pos, Vector2(s20 * (30.0 + i * 16.0), -34.0), 0, 0)
					pc.acc = Vector2(0, 60.0)
					pc.maxs = 74.0
		"tracks":   # 月面车：两道平行的车辙，中间能走人
			var td: Vector2 = (b.player.position - e.pos).normalized()
			for i in 7:
				for s21 in [-1.0, 1.0]:
					var tk = b.bullets.add(e.pos + td.orthogonal() * s21 * 15.0, td * 74.0, 6, 5)
					Spells.hold(tk, i * 0.13)
			ring(b, e.pos, 10, 46.0, e.t, 0, 6)
		"facet":   # 月长石：一个四角形
			for i in 4:
				b.bullets.add(e.pos, Vector2.from_angle((b.player.position - e.pos).angle() + PI / 2.0 * i) * 66.0, 4, 6)
				b.bullets.add(e.pos, Vector2.from_angle((b.player.position - e.pos).angle() + PI / 2.0 * i + PI / 4.0) * 47.0, 0, 5)
		"fleece":   # 绵羊：跳一下，羊毛掉一地
			for i in 6:
				var fl2 = b.bullets.add(e.pos, Vector2((i - 2.5) * 17.0, -30.0 - (6.0 if i % 2 else 0.0)), 0 if i % 2 else 1, 6)
				fl2.acc = Vector2(0, 44.0)
				fl2.maxs = 58.0
		"down":   # 枕头：羽毛左摇右摆地落
			for i in 5:
				var ft = b.bullets.add(e.pos, Vector2.from_angle(PI / 2.0 + (i - 2) * 0.42) * randf_range(44.0, 58.0), 5, 6)
				ft.w = 0.35 if i % 2 else -0.35
		"dreamball":   # 小貘：吐一颗大泡泡，泡泡破了是一圈小梦
			for s22 in [-1.0, 1.0]:
				var db = b.bullets.add(e.pos, (b.player.position - e.pos).normalized().rotated(s22 * 0.45) * 52.0, 1, 4)
				db.split = 1.2
				db.split_n = 8
				db.split_spread = TAU * 7.0 / 8.0
			ring(b, e.pos, 12, 44.0, e.t, 0, 3)
		"ringing":   # 闹钟：左一下右一下，急促地响
			for k in 4:
				var rg = b.bullets.add(e.pos, (b.player.position - e.pos).normalized().rotated(0.3 if k % 2 else -0.3) * 78.0, 0, 0 if k % 2 else 6)
				Spells.hold(rg, k * 0.12)
		"stripes":   # 旗子：红白相间的五条杠，一齐往下压
			for i in 5:
				for j in 2:
					var sp2 = b.bullets.add(e.pos + Vector2((i - 2) * 11.0, 0), Vector2((i - 2) * 7.0, 62.0), 2, 0 if i % 2 else 6)
					Spells.hold(sp2, j * 0.18)
		"scan":   # 探测器：扫一遍，照着扫到的方向打
			for i in 7:
				var sc = b.bullets.add(e.pos, Vector2.from_angle((b.player.position - e.pos).angle() + (i - 3) * 0.17) * 76.0, 0, 2)
				Spells.hold(sc, 0.35 + i * 0.07)
		"cannon":   # 大炮：一发大的，飞到半路炸开
			var sh = b.bullets.add(e.pos + Vector2(0, 8), (b.player.position - e.pos).normalized() * 76.0, 1, 0)
			sh.split = 1.0
			sh.split_n = 14
			sh.split_spread = TAU * 13.0 / 14.0
			fan(b, e.pos, PI / 2.0, 7, 130.0, 52.0, 2, 5)
		"drape":   # 羽衣：一条弯弯的飘带
			var ds := 1.0 if randf() < 0.5 else -1.0
			for i in 6:
				var dr = b.bullets.add(e.pos, (b.player.position - e.pos).normalized() * 64.0, 2, 3 if i % 2 else 6)
				dr.w = ds * (0.5 - i * 0.16)
				Spells.hold(dr, i * 0.08)
		"orrery":   # 天球仪：三层轨道，转的方向不一样
			for k in 3:
				for i in 6:
					var ob = b.bullets.add(e.pos, Vector2.from_angle(TAU * i / 6.0 + e.t * (1.0 if k % 2 else -1.0)) * (38.0 + k * 13.0), 1 if k == 0 else 4, [3, 1, 4][k])
					ob.w = 0.45 if k % 2 else -0.45
		"page":   # 书签：夹在两页之间，一左一右翻过来
			for s13 in [-1.0, 1.0]:
				var pg = b.bullets.add(e.pos, Vector2.from_angle((b.player.position - e.pos).angle() + s13 * 0.4) * 66.0, 6, 2)
				pg.w = -s13 * 0.26
		"march":   # 锡兵：两列纵队，齐步走
			var ma2: float = (b.player.position - e.pos).angle()
			for s14 in [-1.0, 1.0]:
				for k in 3:
					Spells.hold(b.bullets.add(e.pos + Vector2.from_angle(ma2 + PI / 2.0) * s14 * 9.0, Vector2.from_angle(ma2) * 66.0, 3, 0), k * 0.2)
		"scribble":   # 蜡笔：乱涂的一条线，左右晃着画过来
			var sc: float = (b.player.position - e.pos).angle()
			for i in 8:
				Spells.hold(b.bullets.add(e.pos, Vector2.from_angle(sc + sin(i * 1.1 + e.t) * 0.42) * 64.0, 0, i % 7), i * 0.08)
		"rock":   # 木马：前后摇，扇面也跟着左右摇
			var rk := sin(e.t * 1.4) * 0.55
			fan(b, e.pos, PI / 2.0 + rk, 9, 104.0, 48.0, 1, 6)
			fan(b, e.pos, PI / 2.0 - rk, 8, 92.0, 62.0, 4, 3)
		"dribble":   # 皮球：斜着拍出去，碰到墙弹回来
			var db2 = b.bullets.add(e.pos, Vector2.from_angle(PI / 2.0 + (0.8 if randf() < 0.5 else -0.8)) * 70.0, 1, randi() % 6)
			db2.bounce = 2
		"grains":   # 饭碗：朝自机泼一把米
			for i in 7:
				aimed(b, e.pos + Vector2(randf_range(-7, 7), randf_range(-4, 4)), 1, 0, randf_range(48, 76), 2, 6)
		"chime":   # 风铃：叮、叮、叮，三道越来越窄的声波
			var ch2: float = (b.player.position - e.pos).angle()
			for k in 3:
				for i in 4 - k:
					Spells.hold(b.bullets.add(e.pos, Vector2.from_angle(ch2 + (i - (3 - k) / 2.0) * 0.3) * 60.0, 0, [1, 5, 6][k]), k * 0.26)
		"zen":   # 枯山水：三道沙纹，缺口慢慢转
			for k in 3:
				for i in 16:
					if (i + k * 2 + int(e.t)) % 16 > 3:
						Spells.hold(b.bullets.add(e.pos, Vector2.from_angle(TAU * i / 16.0) * 50.0, 0 if k % 2 else 2, 6 if k % 2 else 3), k * 0.36)
		"crane":   # 纸鹤：人字形的三只
			var cv2: Vector2 = (b.player.position - e.pos).normalized()
			for i in 3:
				b.bullets.add(e.pos + cv2.orthogonal() * (i - 1) * 9.0 - cv2 * absi(i - 1) * 8.0, cv2 * 72.0, 2, 6 if i == 1 else 3)
		"jingle":   # 神铃：左摇右摇，一边一颗
			var ja: float = (b.player.position - e.pos).angle()
			for i in 6:
				Spells.hold(b.bullets.add(e.pos, Vector2.from_angle(ja + (0.3 if i % 2 else -0.3) * (1.0 - i * 0.12)) * 66.0, 0, 3 if i % 2 else 0), i * 0.13)
		"wish":   # 绘马：三个愿望停在半空，想好了再飞过来
			for i in 3:
				var ws = b.bullets.add(e.pos, Vector2.from_angle(PI / 2.0 + (i - 1) * 1.0) * 46.0, 6, [0, 3, 2][i])
				ws.tag = "sa"
			aimed(b, e.pos, 2, 40, 58.0, 0, 6)
		"gate":   # 鸟居：一座鸟居落下来，从门里钻过去
			for s15 in [-1.0, 1.0]:
				for k in 6:
					b.bullets.add(e.pos + Vector2(s15 * 21.0, -8.0 + k * 8.0), Vector2(0, 50.0), 1, 0)
				aimed(b, e.pos + Vector2(s15 * 34.0, 0), 1, 0, 64.0, 2, 6)
			for i in 9:
				b.bullets.add(e.pos + Vector2((i - 4) * 9.0, -16.0 - absi(i - 4) * 1.2), Vector2(0, 50.0), 6, 0)
			fan(b, e.pos, PI / 2.0, 6, 130.0, 42.0, 0, 6)
		# 命莲寺的三组
		"knock":   # 木鱼：笃、笃、笃，一圈比一圈小
			for k in 3:
				for bl in Spells.ring(b, e.pos, 6 - k, 44.0, randf() * TAU, 0, 7):
					Spells.hold(bl, k * 0.3)
		"lotus":   # 莲花灯：八片花瓣慢慢开
			for i in 8:
				var lo = b.bullets.add(e.pos, Vector2.from_angle(TAU * i / 8.0) * (30.0 if i % 2 else 48.0), 2 if i % 2 else 0, 3)
				lo.w = 0.25
		"toll":   # 大钟：咚的一声，三层声浪往下走，钟舌朝你甩过来
			for k in 3:
				for bl in Spells.fan(b, e.pos, PI / 2.0, 9 - k, 2.97, 58.0 - k * 9.0, 1 if k == 0 else 0, 7 if k else 0):
					Spells.hold(bl, k * 0.12)
			aimed(b, e.pos, 1, 0, 72.0, 1, 6)
		"rosary":   # 念珠：一小串珠子排着队下来
			for i in 4:
				var rs = b.bullets.add(e.pos, Vector2(sin(e.pos.x) * 10.0, 62.0), 0, 0 if i == 0 else 4)
				Spells.hold(rs, i * 0.12)
		"soul":   # 神灵：两团小小的愿望，绕着弯飘下来
			for s50 in [-1.0, 1.0]:
				var so = b.bullets.add(e.pos, Vector2.from_angle(PI / 2.0 - s50 * 0.7) * 54.0, 0, 5 if s50 > 0.0 else 2)
				so.w = s50 * 0.5
		"dish":   # 平瓮：飞到半路碎成五片
			var ds = b.bullets.add(e.pos, (b.player.position - e.pos).normalized() * 58.0, 1, 7)
			ds.split = 0.95
			ds.split_n = 5
			ds.split_spread = 2.2
		"ranks":   # 冠帽：六种颜色的位阶，从高到低排成一排
			for i in 6:
				b.bullets.add(e.pos, Vector2.from_angle(PI / 2.0 + (i - 2.5) * 0.24) * (72.0 - i * 5.0), 6, [4, 1, 0, 7, 6, 2][i])
		"soulring":   # 大神灵：一圈绿的往左拐，一圈蓝的往右拐
			for i in 16:
				var sr = b.bullets.add(e.pos, Vector2.from_angle(TAU * i / 16.0 + e.t) * (46.0 if i % 2 else 56.0), 2 if i % 2 else 0, 2 if i % 2 else 5)
				sr.w = 0.35 if i % 2 else -0.35
		"curl":   # 勾玉：甩着尾巴转一圈，弹从尾巴尖上一颗一颗飞出来
			for i in 9:
				var cu = b.bullets.add(e.pos + Vector2.from_angle(i * 0.7) * 6.0, Vector2.from_angle(i * 0.7) * (40.0 + i * 2.5), 0 if i % 3 else 1, [2, 5, 7][i % 3])
				cu.w = 0.5
		"flicker":   # 矿灯：亮一下，长短两圈光
			var fo := randf() * TAU
			for i in 12:
				b.bullets.add(e.pos, Vector2.from_angle(fo + TAU * i / 12.0) * (62.0 if i % 2 else 44.0), 2 if i % 2 else 0, 7 if i % 2 else 0)
		"spill":   # 矿车：两边往外洒七色的石头，再朝前面倒一车
			for s in [-1.0, 1.0]:
				for i in 7:
					var sp = b.bullets.add(e.pos + Vector2(s * 9.0, -6.0), Vector2(s * (14.0 + i * 9.0), -34.0 + i * 3.0), 1 if i % 3 == 0 else 0, [0, 7, 2, 5, 1, 4, 3][i])
					sp.acc = Vector2(0, 58.0)
					sp.maxs = 78.0
			aimed(b, e.pos, 5, 50, 62.0, 1, 6)
		"legs":   # 小蜈蚣：左右两排脚
			for s in [-1.0, 1.0]:
				for i in 3:
					b.bullets.add(e.pos + Vector2(s * 5.0, (i - 1) * 6.0), Vector2(s * (30.0 - i * 5.0), 30.0 + i * 12.0), 2, 7)
		"pick":   # 山童：锄头抡下来，一道弧，再溅起三颗碎石
			var pk := Spells.aim(b, e.pos)
			for i in 7:
				b.bullets.add(e.pos + Vector2.from_angle(pk + (i - 3) * 0.2) * 12.0, Vector2.from_angle(pk + (i - 3) * 0.12) * (56.0 + i * 3.0), 3 if i % 2 else 2, 6)
			for i in 3:
				var pr = b.bullets.add(e.pos, Vector2((i - 1) * 26.0, -30.0), 0, 2)
				pr.acc = Vector2(0, 56.0)
				pr.maxs = 74.0
		"puff":   # 烟管：两个烟圈，一边飘一边变大
			for s in [-1.0, 1.0]:
				for i in 9:
					var pu := Vector2.from_angle(TAU * i / 9.0)
					b.bullets.add(e.pos + Vector2(s * 8.0, 0) + pu * 4.0, Vector2(s * 16.0, 42.0) + pu * 9.0, 0, 4 if s > 0.0 else 6)
		"drill":   # 盾构机：钻头卷出两股螺旋，往前顶出一串
			for i in 18:
				var dr = b.bullets.add(e.pos + Vector2(0, 8.0), Vector2.from_angle(i * 0.42 * (1.0 if i % 2 else -1.0) + PI / 2.0) * (42.0 + i * 2.0), 2, 7 if i % 2 else 6)
				dr.w = 0.3 if i % 2 else -0.3
			var da := Spells.aim(b, e.pos)
			for i in 5:
				b.bullets.add(e.pos - Vector2.from_angle(da) * i * 7.0, Vector2.from_angle(da) * 84.0, 1 if i == 0 else 3, 6)
		"wriggle":   # 管狐：扭着身子过来的一串
			var wa := Spells.aim(b, e.pos)
			for i in 6:
				var wr = b.bullets.add(e.pos + Vector2.from_angle(wa + PI / 2.0) * sin(i * 1.1) * 7.0 - Vector2.from_angle(wa) * i * 5.0, Vector2.from_angle(wa) * 68.0, 0, 7 if i % 2 else 6)
				wr.w = 0.16 * sin(i * 1.1)
		"deal":   # 能力卡：发牌，五张摊成一把扇子
			for i in 5:
				b.bullets.add(e.pos + Vector2((i - 2) * 6.0, absf(i - 2.0) * -2.0), Vector2((i - 2) * 16.0, 62.0 - absf(i - 2.0) * 7.0), 6, [0, 7, 2, 5, 4][i])
		"sevenfacet":   # 龙珠矿石：七种颜色轮流往外冒，每种颜色两颗，一快一慢
			var fa := randf() * TAU
			for i in 7:
				for m in 2:
					b.bullets.add(e.pos, Vector2.from_angle(fa + TAU * i / 7.0 + m * 0.22) * (38.0 + m * 20.0), 2 if m else 0, [0, 7, 2, 5, 1, 4, 3][i])
		"shuffle":   # 卡牌箱：两摞牌交叉着洗开
			for s in [-1.0, 1.0]:
				for i in 9:
					var sh = b.bullets.add(e.pos + Vector2(s * 10.0, -4.0), Vector2(s * (62.0 - i * 13.0), 34.0 + i * 5.0), 6, [0, 7, 2, 5, 1, 4, 3][i % 7])
					sh.acc = Vector2(0, 8.0)
			aimed(b, e.pos, 3, 24, 70.0, 1, 7)
		# 妖怪之山
		"burr":   # 栗子：壳啪地裂开，刺往外弹，栗子自己掉下来
			ring(b, e.pos, 9, 46.0, randf() * TAU, 2, 2)
			var ku = b.bullets.add(e.pos, Vector2(0, 18.0), 1, 0)
			ku.acc = Vector2(0, 30.0)
			ku.maxs = 72.0
		"dangle":   # 柿饼：一串三颗，左右晃着落
			for s in [-1.0, 1.0]:
				for i in 3:
					var dg = b.bullets.add(e.pos + Vector2(s * 5.0, i * -8.0), Vector2(s * 22.0, 48.0), 1, 0 if i % 2 else 7)
					dg.w = -s * 0.4
		"harvestfest":   # 大南瓜：咧嘴一笑，喷出一排火星，再滚出来四只小南瓜
			for i in 11:
				b.bullets.add(e.pos + Vector2((i - 5) * 3.0, 6.0), Vector2((i - 5) * 12.0, 58.0 - absf(i - 5.0) * 3.0), 0 if i % 2 else 2, 7)
			for i in 4:
				var pm = b.bullets.add(e.pos, Vector2((i - 1.5) * 34.0, -26.0), 1, 0)
				pm.acc = Vector2(0, 46.0)
				pm.maxs = 68.0
		"chirp":   # 麻雀：叽叽喳喳，两粒谷子
			aimed(b, e.pos, 2, 26, 62.0, 2, 7)
		"gustfan":   # 团扇：扇一下，一排风打着旋过来
			var gs := 1.0 if randf() < 0.5 else -1.0
			for i in 6:
				var gu = b.bullets.add(e.pos + Vector2(gs * (i - 2.5) * 5.0, 0), Vector2(gs * (i - 2.5) * 12.0, 52.0 + i * 3.0), 5 if i % 3 == 0 else 2, 6)
				gu.w = gs * 0.3
		"lid":   # 茶碗：盖子转着圈飞出去，热气往两边冒
			for i in 7:
				var li = b.bullets.add(e.pos + Vector2((i - 3) * 5.0, -4.0 + absf(i - 3) * 1.6), (b.player.position - e.pos).normalized() * 58.0, 0, 6 if i != 3 else 0)
				li.w = 0.35 if e.pos.x < G.FIELD_W / 2.0 else -0.35
			for s in [-1.0, 1.0]:
				b.bullets.add(e.pos, Vector2(s * 26.0, 34.0), 2, 5).w = -s * 0.4
		"stitch":   # 缝衣针：一针扎过来，后面跟着一串线脚
			var sv: Vector2 = (b.player.position - e.pos).normalized()
			b.bullets.add(e.pos, sv * 92.0, 3, 6)
			for i in 4:
				Spells.hold(b.bullets.add(e.pos + sv.orthogonal() * (3.0 if i % 2 else -3.0), sv * 74.0, 2, 0), 0.12 + i * 0.1)
		"goldhit":   # 小槌：敲一下，金币往上蹦，再哗啦啦掉下来
			for i in 13:
				var gh = b.bullets.add(e.pos, Vector2((i - 6) * 11.0, -30.0 - (i * 7) % 26), 1 if i % 4 == 0 else 0, 7)
				gh.acc = Vector2(0, 58.0)
				gh.maxs = 82.0
		"pinch":   # 筷子：左右两排，斜着往中间夹
			for s in [-1.0, 1.0]:
				for i in 5:
					var pc = b.bullets.add(e.pos + Vector2(s * (12.0 + i * 2.0), -i * 6.0), Vector2(s * 16.0, 58.0), 2, 0 if s > 0.0 else 7)
					pc.w = s * 0.26
		"pluck":   # 琵琶：一拨一扇，后面的比前面的快
			var pk := Spells.aim(b, e.pos)
			for i in 6:
				Spells.hold(b.bullets.add(e.pos, Vector2.from_angle(pk + (i - 2.5) * 0.2) * (50.0 + i * 5.0), 6, 4), i * 0.06)
		"paradiddle":   # 鼓槌：右左右右、左右左左
			var pd := Spells.aim(b, e.pos)
			for i in 6:
				var ps := 1.0 if i in [0, 2, 3] else -1.0
				Spells.hold(b.bullets.add(e.pos + Vector2(ps * 5.0, 0), Vector2.from_angle(pd + ps * 0.12) * 76.0, 0, 0 if ps > 0.0 else 6), i * 0.09)
		"boom":   # 太鼓：两圈，一圈实一圈虚
			for i in 20:
				b.bullets.add(e.pos, Vector2.from_angle(TAU * i / 20.0 + e.t) * 58.0, 1 if i % 2 else 0, 0)
			for i in 14:
				Spells.hold(b.bullets.add(e.pos, Vector2.from_angle(TAU * i / 14.0) * 52.0, 2, 7), 0.45)
		"twang":   # 三味线：三根弦绷紧，再一起弹出去
			for j in 3:
				for i in 4:
					Spells.hold(b.bullets.add(e.pos + Vector2((j - 1) * 13.0, i * 7.0 - 8.0), Vector2((j - 1) * 14.0, 66.0), 2, [4, 6, 0][j]), 0.35 + j * 0.12)
		"pit":   # 仙桃：桃子慢慢掉，桃核半路蹦出来
			var pt = b.bullets.add(e.pos, Vector2(0, 44.0), 1, 3)
			pt.split = 1.0
			pt.split_n = 5
			pt.split_spread = 1.5
		"tiles":   # 屋瓦：先往上掉，再落下来
			for i in 7:
				var tl = b.bullets.add(e.pos + Vector2((i - 3) * 8.0, 0), Vector2((i - 3) * 7.0, -36.0 - (i % 2) * 8.0), 6, 1 if i % 2 else 5)
				tl.acc = Vector2(0, 52.0)
				tl.maxs = 76.0
		"spout":   # 金鯱：一股水柱喷出来，散成一把伞
			for i in 14:
				var so2 = b.bullets.add(e.pos + Vector2(0, -8.0), Vector2((i - 6.5) * 8.0, -58.0 + absf(i - 6.5) * 4.0), 0 if i % 3 else 4, 5 if i % 3 else 7)
				so2.acc = Vector2(0, 66.0)
				so2.maxs = 84.0
			Spells.fan(b, e.pos, Spells.aim(b, e.pos), 3, 0.4, 72.0, 1, 1)
		"flipshot":   # 反转的药瓶：斜着飞出去，飞到一半往另一边拐
			for s in [-1.0, 1.0]:
				for i in 4:
					var fl = b.bullets.add(e.pos, Vector2(s * (28.0 + i * 9.0), 44.0), 3, 4 if s > 0.0 else 0)
					fl.acc = Vector2(-s * (30.0 + i * 9.0), 4.0)
		"headline":   # 报纸卷：哗啦抖开，三行字
			for r in 3:
				for i in 4 - r:
					b.bullets.add(e.pos + Vector2((i - (3 - r) / 2.0) * 7.0, -r * 7.0), Vector2((i - (3 - r) / 2.0) * 10.0, 56.0), 6, 6 if r else 0)
		"cablecar":   # 缆车：车窗一扇一扇亮起来，游客往外扔果皮；顺着索道撒一排
			for i in 8:
				var cc = b.bullets.add(e.pos + Vector2((i - 3.5) * 6.0, 6.0), Vector2((i - 3.5) * 9.0, 50.0 + (8.0 if i % 2 else 0.0)), 6, 2 if i % 2 else 7)
				Spells.hold(cc, i * 0.07)
			for s in [-1.0, 1.0]:
				for i in 3:
					var ch = b.bullets.add(e.pos + Vector2(s * 14.0, 0), Vector2(s * (18.0 + i * 13.0), -20.0), 0, [3, 1, 7][i])
					ch.acc = Vector2(0, 42.0)
					ch.maxs = 70.0
		"howl":   # 哨兵小狼：仰头一声，声音一层一层地传过来
			var ho := Spells.aim(b, e.pos)
			for i in 3:
				Spells.hold(b.bullets.add(e.pos + Vector2.from_angle(ho + PI / 2.0) * (i - 1) * 7.0, Vector2.from_angle(ho + (i - 1) * 0.1) * 66.0, 2, 6 if i != 1 else 0), 0.1)
		"pillar":   # 小御柱：直直地砸一根下来
			for j in 5:
				b.bullets.add(e.pos + Vector2(0, -j * 6.0), Vector2(0, 68.0), 1, 7 if j == 1 else 0)
			for s in [-1.0, 1.0]:
				b.bullets.add(e.pos, Vector2(s * 34.0, 44.0), 6, 6)
		"shide":   # 注连绳：三条纸垂，折来折去地飘
			for i in 3:
				for j in 3:
					var sd = b.bullets.add(e.pos + Vector2((i - 1) * 10.0, j * -5.0), Vector2((i - 1) * 18.0 + (8.0 if j % 2 else -8.0), 50.0), 6, 6)
					sd.w = 0.25 if j % 2 else -0.25
		"nestling":   # 鹫巢：三张嘴一起叫，两颗蛋滚下来，滚到一半孵了
			for i in 3:
				for k in 3:
					b.bullets.add(e.pos + Vector2((i - 1) * 9.0, 0), Vector2.from_angle(PI / 2.0 + (i - 1) * 0.5 + (k - 1) * 0.16) * (58.0 - absi(k - 1) * 6.0), 2, 7)
			for s in [-1.0, 1.0]:
				var eg = b.bullets.add(e.pos + Vector2(s * 5.0, 4.0), Vector2(s * 26.0, 34.0), 1, 6)
				eg.split = 1.3
				eg.split_n = 6
				eg.split_spread = TAU * 5.0 / 6.0
		"sway":   # 小白蛇：身子一扭一扭地游过来
			for i in 4:
				var sw = b.bullets.add(e.pos + Vector2(sin(i * 1.4) * 5.0, -i * 5.0), (b.player.position - e.pos).normalized() * 58.0, 0, 6 if i else 0)
				sw.w = 0.22 * cos(i * 1.4)
		"bite":   # 狼灵：上下两排牙，合到一起
			var ba := Spells.aim(b, e.pos)
			for s in [-1.0, 1.0]:
				for i in 5:
					var bi = b.bullets.add(e.pos + Vector2.from_angle(ba + PI / 2.0 * s) * (16.0 - i * 1.5) + Vector2.from_angle(ba) * i * 6.0, Vector2.from_angle(ba) * 66.0 + Vector2.from_angle(ba - PI / 2.0 * s) * 7.0, 2, 0 if s > 0.0 else 7)
		"slide":   # 獭灵：贴着地滑一个大弯过来
			for s in [-1.0, 1.0]:
				for i in 4:
					var sl = b.bullets.add(e.pos + Vector2(s * i * 4.0, 0), Vector2(s * (50.0 - i * 5.0), 26.0 + i * 5.0), 0 if i else 1, 2)
					sl.acc = Vector2(-s * 26.0, 14.0)
					sl.maxs = 74.0
		"talon":   # 大鹰灵：两只翅膀各甩一把羽毛，中间三道爪痕
			for s in [-1.0, 1.0]:
				for i in 7:
					var ta = b.bullets.add(e.pos + Vector2(s * (8.0 + i * 3.0), -4.0), Vector2.from_angle(PI / 2.0 - s * (0.25 + i * 0.17)) * (46.0 + i * 3.0), 2, 4 if i % 2 else 6)
					ta.w = s * 0.18
			var tb := Spells.aim(b, e.pos)
			for i in 3:
				for m in 3:
					b.bullets.add(e.pos + Vector2((i - 1) * 7.0, 6.0) - Vector2.from_angle(tb) * m * 6.0, Vector2.from_angle(tb) * 84.0, 2, 7)
		"pebble":   # 石头婴灵：滚下来两颗，越滚越快
			for s in [-1.0, 1.0]:
				var pb = b.bullets.add(e.pos, Vector2(s * 12.0, 16.0), 1 if s > 0.0 else 0, 6 if s > 0.0 else 3)
				pb.acc = Vector2(0, 34.0)
				pb.maxs = 78.0
		"neonbox":   # 霓虹招牌：一个方框落下来，边框一段一段地换颜色
			for i in 16:
				var nq := i % 4 / 4.0 * 24.0 - 12.0
				b.bullets.add(e.pos + [Vector2(nq, -12), Vector2(12, nq), Vector2(-nq, 12), Vector2(-12, -nq)][i / 4], Vector2(0, 52.0) + [Vector2(nq, -12), Vector2(12, nq), Vector2(-nq, 12), Vector2(-12, -nq)][i / 4] * 0.9, 0, [3, 5, 7, 4][i / 4])
		"bars":   # 铁笼：五根竖着的铁条，隔着空当落下来
			for i in 5:
				for m in 4:
					b.bullets.add(e.pos + Vector2((i - 2) * 5.0, -m * 5.0), Vector2((i - 2) * 13.0, 58.0), 2, 6 if m % 2 else 1)
		"windows":   # 高楼：一层一层往下亮灯，每层空着两扇窗
			var wg := randi() % 6
			for r in 3:
				for i in 8:
					if i == (wg + r * 2) % 8 or i == (wg + r * 2 + 1) % 8:
						continue
					b.bullets.add(e.pos + Vector2((i - 3.5) * 5.0, -r * 8.0), Vector2((i - 3.5) * 11.0, 54.0 - r * 7.0), 6, [7, 3, 5][(i + r) % 3])
			aimed(b, e.pos, 2, 30, 62.0, 1, 7)
		"sob":   # 人灵：左右甩眼泪
			for s in [-1.0, 1.0]:
				for i in 2:
					var so = b.bullets.add(e.pos, Vector2(s * (18.0 + i * 14.0), -14.0), 0, 5)
					so.acc = Vector2(0, 52.0)
					so.maxs = 72.0
		"topple":   # 石堆：朝着你倒下来，上面的石头飞得更远
			var td: float = signf(b.player.position.x - e.pos.x)
			for i in 5:
				var tp = b.bullets.add(e.pos + Vector2(td * i * 2.0, 6.0 - i * 5.0), Vector2(td * (6.0 + i * 11.0), 34.0 + i * 5.0), 1 if i < 2 else 0, 6 if i < 4 else 3)
				tp.acc = Vector2(0, 16.0)
				tp.maxs = 74.0
		"clod":   # 跳舞的埴轮：往上抛一块泥，落下来的时候碎成三小块
			for s in [-1.0, 1.0]:
				var cl = b.bullets.add(e.pos, Vector2(s * 22.0, -26.0), 1, 7)
				cl.acc = Vector2(0, 62.0)
				cl.maxs = 76.0
				cl.split = 1.25
				cl.split_n = 3
				cl.split_spread = 1.1
		"gallop":   # 埴轮马：三列蹄印，一列比一列快
			for i in 3:
				for m in 3:
					b.bullets.add(e.pos + Vector2(0, -m * 5.0), Vector2.from_angle(PI / 2.0 + (i - 1) * 0.36) * (58.0 + m * 9.0), 0, 7 if m == 2 else 0)
		"roof":   # 埴轮屋：屋顶形状的一排，从中间往两边垂下来
			for i in 9:
				var d9 := absi(i - 4)
				b.bullets.add(e.pos + Vector2((i - 4) * 4.0, d9 * 2.5 - 6.0), Vector2((i - 4) * 9.0, 62.0 - d9 * 6.0), 6, 7 if i % 2 else 0)
		"pearl":   # 小蚌：吐一颗大珠子，珠子两边各一口慢慢散开的雾
			b.bullets.add(e.pos + Vector2(0, 4), Vector2(0, 74.0), 1, 6)
			for i in 8:
				var pe = b.bullets.add(e.pos + Vector2((i - 3.5) * 3.0, 4.0), Vector2((i - 3.5) * 11.0, 40.0 + absf(i - 3.5) * 3.0), 0, [4, 3, 5][i % 3])
				pe.w = 0.12 * signf(3.5 - i)
		"contrail":   # 飞机：机翼下面两道尾迹，停一下再落
			for s in [-1.0, 1.0]:
				for i in 5:
					var ct = b.bullets.add(e.pos + Vector2(s * (5.0 + i * 5.0), -i * 3.0), Vector2(s * 5.0, 60.0 - i * 5.0), 0, 6 if i % 2 else 5)
					Spells.hold(ct, 0.35 + i * 0.05)
		"beamup":   # 小灰人：一束光锥照下来，光边上落两列弹
			for m in 5:
				for s in [-1.0, 1.0]:
					b.bullets.add(e.pos + Vector2(s * (2.0 + m * 3.0), m * 6.0), Vector2(s * (5.0 + m * 2.0), 66.0), 2, 2)
			b.bullets.add(e.pos, Vector2(0, 52.0), 4, 7)
		"allsee":   # 看着你的三角：三条边往外推，中间的眼睛朝你眨一下
			SpellsKikei._form(b, e.pos, 3, 8, 8.0, PI / 2.0 + e.t * 0.4, Vector2.ZERO, 52.0, 2, 7)
			for i in 3:
				var ey = b.bullets.add(e.pos, Vector2.from_angle(Spells.aim(b, e.pos)) * 88.0, 1 if i == 0 else 0, 0)
				Spells.hold(ey, 0.3 + i * 0.12)
		"dogueye":   # 遮光器土偶：两只眼睛轮流睁开，各放一圈
			for s in [-1.0, 1.0]:
				for i in 13:
					var de = b.bullets.add(e.pos + Vector2(s * 9.0, -6.0), Vector2.from_angle(TAU * i / 13.0 + e.t) * (52.0 if s > 0.0 else 44.0), 2 if s > 0.0 else 0, 7 if s > 0.0 else 0)
					de.w = s * 0.22
		"scoop":   # 长勺：舀起一勺水往前一泼
			for i in 5:
				var sc = b.bullets.add(e.pos, Vector2((i - 2) * 15.0, -22.0 - absi(i - 2) * 5.0), 0, 5 if i % 2 else 1)
				sc.acc = Vector2(0, 54.0)
				sc.maxs = 74.0
		"anchorlet":   # 小锚：直直地沉下去，到半路两只爪子往两边翘
			for i in 3:
				var an = b.bullets.add(e.pos + Vector2(0, -i * 6.0), Vector2(0, 66.0), 1 if i == 0 else 0, 1)
			for s40 in [-1.0, 1.0]:
				var ah = b.bullets.add(e.pos + Vector2(s40 * 5.0, 0), Vector2(s40 * 12.0, 66.0), 2, 6)
				ah.w = -s40 * 0.55
		"cargo":   # 宝船：船舱里的宝贝洒了一路，五种颜色
			for i in 10:
				var cg = b.bullets.add(e.pos + Vector2((i - 4.5) * 5.0, 6.0), Vector2((i - 4.5) * 9.0, 26.0 + (i * 7) % 5 * 6.0), 1 if i % 4 == 0 else 0, [7, 0, 2, 1, 3][i % 5])
				cg.acc = Vector2(0, 10.0)
				cg.maxs = 62.0
			aimed(b, e.pos, 2, 30, 64.0, 2, 6)
		"jelly":   # 水母：一伸一缩地往下飘
			for s41 in [-1.0, 1.0]:
				var je = b.bullets.add(e.pos + Vector2(s41 * 4.0, 0), Vector2(s41 * 20.0, 48.0), 0, 5)
				je.w = s41 * 0.6
		"saucer":   # 飞碟的碎片：先平着飞出去，再拐个直角冲下来
			for s42 in [-1.0, 1.0]:
				for i in 2:
					var sa = b.bullets.add(e.pos, Vector2(s42 * (34.0 + i * 16.0), 4.0), 0, [0, 1, 2][randi() % 3])
					sa.acc = Vector2(-s42 * 22.0, 40.0)
					sa.maxs = 76.0
		"nibble":   # 小老鼠：啃了一口就跑，掉三粒渣
			for i in 3:
				var nb = aimed_one(b, e.pos, 70.0 - i * 9.0, 0, 7)
				nb.vel = nb.vel.rotated((i - 1) * 0.16)
		"punch":   # 小云山：一只云做的拳头
			var pa: float = (b.player.position - e.pos).angle()
			for p43 in SpellsTemple.FIST:
				var pu = b.bullets.add(e.pos + p43.rotated(pa) * 0.8, Vector2.from_angle(pa) * 78.0, 0 if p43.x < 10.0 else 1, 3)
				Spells.hold(pu, 0.45)
			ring(b, e.pos, 10, 38.0, randf() * TAU, 0, 6)
		"pagodaray":   # 小宝塔：先亮一条细线，再射一道短光
			b.bullets.laser(e.pos, (b.player.position - e.pos).angle(), 420.0, 5.0, 0.9, 0.35, 7)
		# 后户之国的三组
		"fanwave":   # 舞扇：扇一下，两层弧一前一后，扇的方向左右轮换
			var fw := PI / 2.0 + (0.35 if randf() < 0.5 else -0.35)
			for k in 2:
				for bl in Spells.fan(b, e.pos, fw, 6 - k, 1.1, 66.0 - k * 12.0, 5 if k == 0 else 0, 3 if k == 0 else 6):
					Spells.hold(bl, k * 0.18)
		"twirl":   # 伴舞妖精：转一圈，弹跟着裙摆甩出去
			var tw := 1.0 if randf() < 0.5 else -1.0
			for i in 12:
				var ti = b.bullets.add(e.pos, Vector2.from_angle(TAU * i / 12.0) * 54.0, 2, 2 if i % 2 else 3)
				ti.w = tw * 0.4
				Spells.hold(ti, i * 0.04)
		"masks":   # 能面：喜、怒、哀三张脸轮着换，每张脸的弹都不一样
			match randi() % 3:
				0:
					ring(b, e.pos, 20, 50.0, randf() * TAU, 5, 7)
					ring(b, e.pos, 14, 36.0, randf() * TAU, 0, 3)
				1:
					for s50 in [-5.0, 5.0]:
						for k in 6:
							var mk = b.bullets.add(e.pos + Vector2(s50, -4), (b.player.position - e.pos).normalized().rotated(s50 * 0.03) * 84.0, 2, 0)
							Spells.hold(mk, k * 0.1)
					ring(b, e.pos, 12, 42.0, randf() * TAU, 1, 0)
				2:
					for i in 14:
						var te = b.bullets.add(e.pos + Vector2(-6.0 if i % 2 else 6.0, 0), Vector2((-1.0 if i % 2 else 1.0) * (6.0 + i * 4.0), -14.0 + i), 0, 1 if i % 3 else 5)
						te.acc = Vector2(0, 38.0)
						te.maxs = 70.0
		"spearshoot":   # 竹笋：一根竹枪往前捅，两边掉两片笋壳
			for i in 4:
				var so = b.bullets.add(e.pos, (b.player.position - e.pos).normalized() * 88.0, 2, 2)
				Spells.hold(so, i * 0.08)
			for s51 in [-1.0, 1.0]:
				b.bullets.add(e.pos, Vector2(s51 * 26.0, 40.0), 0, 7).w = -s51 * 0.4
		"crawl":   # 毛虫：一拱一拱地爬，身子一节一节跟着
			var cr: Vector2 = (b.player.position - e.pos).normalized() * 50.0
			for i in 6:
				var cw = b.bullets.add(e.pos, cr.rotated(0.5), 1 if i == 0 else 0, 2 if i % 2 else 7)
				cw.w = -0.55
				Spells.hold(cw, i * 0.15)
		"nut":   # 橡子：掉下来，壳崩成三瓣
			var nu = b.bullets.add(e.pos, Vector2(randf_range(-14.0, 14.0), 52.0), 1, 0)
			nu.split = 1.1
			nu.split_n = 5
			nu.split_spread = 2.4
		"hatch":   # 蛹：裂开一道缝，蝴蝶一对一对地飞出来
			for i in 5:
				for s52 in [-1.0, 1.0]:
					var ha = b.bullets.add(e.pos + Vector2(s52 * 3.0, 0), Vector2.from_angle(PI / 2.0 - s52 * (0.15 + i * 0.32)) * (44.0 + i * 5.0), 5, [7, 5, 2, 3, 1][i])
					ha.w = s52 * 0.3
					Spells.hold(ha, i * 0.14)
			ring(b, e.pos, 12, 34.0, randf() * TAU, 0, 7)
		"shoo":   # 稻草人：两只袖子各甩出一排，中间留着路
			for s53 in [-1.0, 1.0]:
				for i in 5:
					b.bullets.add(e.pos + Vector2(s53 * (8.0 + i * 3.0), 0), Vector2(s53 * (8.0 + i * 9.0), 62.0 - i * 5.0), 2, 0 if i % 2 else 7)
		"chop":   # 菜刀：一刀横切，刀口上排着一排小刀
			var ch := 1.0 if randf() < 0.5 else -1.0
			for i in 7:
				var cp = b.bullets.add(e.pos + Vector2((i - 3) * 6.0, 0), Vector2((i - 3) * 5.0, 60.0), 3, 6)
				Spells.hold(cp, 0.1 + (i if ch > 0.0 else 6 - i) * 0.07)
		"flake":   # 雪晶：六根枝，每根两颗，慢慢转
			for i in 6:
				for j in 2:
					var fk = b.bullets.add(e.pos, Vector2.from_angle(TAU * i / 6.0) * (34.0 + j * 13.0), 2 if j else 0, 5 if j else 6)
					fk.w = 0.3
		"roar":   # 小狛犬：先吸一口气，再吼出三圈
			for k in 3:
				for bl in Spells.ring(b, e.pos, 16, 58.0 - k * 9.0, k * 0.2, 1 if k == 0 else 0, [7, 2, 6][k]):
					Spells.hold(bl, 0.35 + k * 0.16)
			aimed(b, e.pos, 3, 28, 76.0, 2, 0)
		"dipper":   # 北斗灯：七颗星排成勺子，一起落下来
			for q51 in [[-14, -7], [-8, -9], [-2, -6], [3, -3], [5, 4], [14, 5], [15, -3]]:
				b.bullets.add(e.pos + Vector2(q51[0], q51[1]), Vector2(0, 58.0), 4, 7 if q51[0] < 3 else 5)
		# 旧地狱的三组
		"glare":   # 鬼面：两只眼睛各瞪出一串
			for s30 in [-6.0, 6.0]:
				for k in 3:
					var gl = b.bullets.add(e.pos + Vector2(s30, 0), (b.player.position - e.pos).normalized().rotated(-s30 * 0.02) * 76.0, 2, 0)
					Spells.hold(gl, k * 0.13)
		"pour":   # 酒壶：倾出来的酒，先一道弧，再散成滴
			var po := 1.0 if randf() < 0.5 else -1.0
			for i in 6:
				var pr = b.bullets.add(e.pos, Vector2(po * (12.0 + i * 8.0), -26.0 + i * 3.0), 0, 5 if i % 2 else 6)
				pr.acc = Vector2(0, 58.0)
				pr.maxs = 78.0
		"barrel":   # 大酒桶：两只小桶往两边滚，碰到墙弹回来；桶盖朝你崩飞
			for s31 in [-1.0, 1.0]:
				for i in 6:
					var br = b.bullets.add(e.pos + Vector2(s31 * 10.0, 6.0) + Vector2.from_angle(TAU * i / 6.0) * 7.0, Vector2(s31 * 44.0, 40.0), 1 if i % 3 == 0 else 0, 3)
					br.bounce = 1
			aimed(b, e.pos, 3, 26, 66.0, 1, 7)
		"dice":   # 骰子：掷出几点，就飞出几颗
			var dn := randi_range(1, 6)
			for q in [[], [Vector2.ZERO], [Vector2(-1, -1), Vector2(1, 1)], [Vector2(-1, -1), Vector2.ZERO, Vector2(1, 1)], [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)], [Vector2(-1, -1), Vector2(1, -1), Vector2.ZERO, Vector2(-1, 1), Vector2(1, 1)], [Vector2(-1, -1), Vector2(-1, 0), Vector2(-1, 1), Vector2(1, -1), Vector2(1, 0), Vector2(1, 1)]][dn]:
				b.bullets.add(e.pos + q * 7.0, (b.player.position - e.pos).normalized() * (90.0 - dn * 6.0), 0, 0 if dn == 1 else 1)
		"cinder":   # 煤块：崩出来的火星，先上后下
			for i in 5:
				var cn = b.bullets.add(e.pos, Vector2((i - 2) * 17.0, -44.0 + absi(i - 2) * 9.0), 2, 7 if i % 2 else 0)
				cn.acc = Vector2(0, 62.0)
				cn.maxs = 82.0
		"geyser":   # 间歇泉：先冒一点热气，再喷一柱
			for i in 5:
				var gy = b.bullets.add(e.pos + Vector2(0, 6), Vector2(sin(i * 2.1) * 9.0, 88.0 - i * 9.0), 1 if i == 0 else 0, 5)
				Spells.hold(gy, 0.45)
			for s32 in [-1.0, 1.0]:
				b.bullets.add(e.pos, Vector2(s32 * 34.0, 30.0), 0, 6)
		"boiler":   # 锅炉：一圈蒸汽，再从三个阀门往下喷火
			ring(b, e.pos, 14, 40.0, randf() * TAU, 0, 6)
			for i in 3:
				for k in 3:
					var bo = b.bullets.add(e.pos + Vector2((i - 1) * 12.0, 8.0), Vector2((i - 1) * 16.0, 74.0), 2, 0 if k % 2 else 7)
					Spells.hold(bo, 0.25 + k * 0.14)
		"dive":   # 地狱鸦：俯冲时抖落的两片火羽
			for s33 in [-1.0, 1.0]:
				var dv = b.bullets.add(e.pos, Vector2(s33 * 30.0, 60.0), 5, 7)
				dv.w = s33 * 0.5
		"glass":   # 彩色玻璃：三角形的一片，边飞边散
			var ga: Vector2 = (b.player.position - e.pos).normalized() * 60.0
			for i in 6:
				var gp := Vector2.from_angle(TAU * (i / 2) / 3.0 - PI / 2.0).lerp(Vector2.from_angle(TAU * (i / 2 + 1) / 3.0 - PI / 2.0), 0.5 * (i % 2))
				b.bullets.add(e.pos + gp * 9.0, ga + gp * 9.0, 0, [0, 2, 1][i / 2])
		"zombie":   # 僵尸妖精：慢吞吞的一颗，走到一半又站起来加速
			for i in 2:
				var zb = aimed_one(b, e.pos, 26.0, 7, 4)
				zb.vel = zb.vel.rotated((i - 0.5) * 0.7)
				zb.acc = zb.vel.normalized() * 34.0
				zb.maxs = 86.0
		"wheel":   # 猫车：一只轮子滚过来，轮辐还在转
			var wv: Vector2 = (b.player.position - e.pos).normalized() * 44.0
			for i in 12:
				b.bullets.add(e.pos + Vector2.from_angle(TAU * i / 12.0) * 15.0, wv, 1 if i % 3 == 0 else 0, 0 if i % 3 == 0 else 4)
			fan(b, e.pos, PI / 2.0, 6, 150.0, 58.0, 2, 3)
		"thorn":   # 心形的蔷薇：一颗小小的心，慢慢落
			for i in 8:
				var hp := Spells2._heart_pt(TAU * i / 8.0) * 7.0
				b.bullets.add(e.pos + hp, Vector2(0, 50.0) + hp * 0.9, 0, 3)
		"gust":   # 天狗团扇：一阵横风，把三片叶子吹歪
			var gs := 1.0 if randf() < 0.5 else -1.0
			for k in 3:
				var gu = b.bullets.add(e.pos, Vector2(-gs * (10.0 + k * 9.0), 58.0), 2, 2)
				gu.acc = Vector2(gs * 24.0, 0)
				gu.maxs = 78.0
		"feather":   # 乌鸦：两片黑羽
			aimed(b, e.pos, 2, 22, 84.0, 2, 4)
		"ringaim":
			ring(b, e.pos, 14, 50.0, randf() * TAU, 0, 6)
			aimed(b, e.pos, 3, 30, 84.0, 2, 1)

## Boss / 精英的符卡（具体写在 spells.gd）
static func boss(e, id: String, dt: float, b) -> void:
	Spells.run(e, id, dt, b)
	if SEEK.has(id):   # 正对着人补一枪
		var k: Array = SEEK[id]
		if Spells.every(e, "seek", k[0], dt):
			Spells.fan(b, e.pos, Spells.aim(b, e.pos), k[1], k[2], k[3], k[4], k[5])

## 站着一动不动也几乎打不中的弹幕（--spellbench --still 量出来的，多半是瞄准弹成双数，正好从两边擦过去）：
## 每隔一会儿正对着人补一发，逼人挪一挪。弹幕: [间隔, 几发（单数）, 张开多大, 速度, 形状, 颜色]
const SEEK := {
	"mkb0": [1.7, 1, 0.0, 70.0, 1, 0], "nar2": [1.6, 3, 0.36, 62.0, 0, 4], "naz0": [1.5, 1, 0.0, 74.0, 2, 7],
	"saku0": [1.7, 1, 0.0, 84.0, 3, 0], "mik8": [1.4, 3, 0.3, 74.0, 4, 7], "kog3": [1.7, 1, 0.0, 66.0, 1, 4],
	"kas3": [1.5, 1, 0.0, 68.0, 1, 7], "ich0": [1.6, 1, 0.0, 66.0, 1, 3], "skb2": [1.5, 1, 0.0, 86.0, 1, 7],
	"koa3": [1.8, 1, 0.0, 74.0, 6, 0], "pri0": [1.9, 1, 0.0, 70.0, 0, 0], "chm3": [1.7, 3, 0.34, 66.0, 4, 6],
	"rem2": [1.5, 1, 0.0, 88.0, 1, 0], "min1": [1.7, 1, 0.0, 66.0, 0, 7], "pri3": [1.9, 1, 0.0, 66.0, 1, 7],
	"sho2": [1.7, 1, 0.0, 76.0, 1, 7], "hat2": [1.7, 1, 0.0, 76.0, 2, 4], "you0": [1.7, 1, 0.0, 78.0, 1, 2],
	"wak1": [1.6, 3, 0.3, 66.0, 0, 1], "shi2": [1.7, 1, 0.0, 64.0, 5, 0], "sky1": [1.6, 1, 0.0, 84.0, 1, 0],
	"mkb2": [1.8, 1, 0.0, 70.0, 1, 7], "wak5": [1.7, 1, 0.0, 68.0, 2, 5], "ftj2": [1.6, 3, 0.3, 74.0, 2, 7],
	"bya3": [1.8, 1, 0.0, 70.0, 4, 4], "par3": [1.8, 1, 0.0, 68.0, 0, 2], "dai3": [1.8, 1, 0.0, 64.0, 2, 2],
	"yos1": [1.8, 1, 0.0, 66.0, 1, 4], "kagu1": [1.8, 1, 0.0, 70.0, 1, 6], "cirno3": [1.9, 1, 0.0, 64.0, 2, 5],
	"rin1": [1.8, 1, 0.0, 68.0, 1, 3], "sei0": [1.7, 1, 0.0, 74.0, 2, 1]}
