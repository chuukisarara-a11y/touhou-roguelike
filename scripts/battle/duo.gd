class_name Duo
extends Node2D
## 助阵（v0.99）：通关过之后，有些章末 Boss 开打前会问要不要叫上熟人。答应了就多一个人在旁边放弹，
## 打赢多拿一件宝具和 40 钱；不答应照常打。助阵的人有自己的体力，打倒了就退场。

## [立绘名, 弹的样子（见 _fire）, 弹形, 颜色, Boss 问的话, 她来的时候说的话, 她被打退时说的话]
const PAIRS := {
	"cirno": ["daiyousei", "ring", 2, 2, "我一个人就是最强的！……不过大酱说她也想玩，叫上她行不行？", "我、我会小心不打疼你的！", "呜……琪露诺酱，加油……"],
	"wakasagi": ["kagerou", "claw", 2, 0, "草根妖怪也是有朋友的哦。要不要我把影狼叫来？", "满月……今晚一直都是满月呢。", "嗷呜……毛都乱了……"],
	"sekibanki": ["kagerou", "claw", 2, 0, "我的头够多了。不过影狼说想来凑个热闹，你敢让她来吗？", "别看我这样，跑起来可是很快的！", "不行了，先回竹林去……"],
	"sakuya_r": ["meiling", "fan", 4, 7, "美铃难得醒着。要让她也活动活动筋骨吗？", "请多指教！红美铃，参上！", "对、对不起，咲夜小姐……我回去看门了。"],
	"yuuka": ["medicine", "cloud", 0, 4, "铃兰田里的人偶刚好来做客。我可以让她也陪你玩。", "小铃，毒素的浓度刚刚好！", "小铃，我们回铃兰田……"],
	"yoshika": ["seiga", "wave", 13, 5, "娘——娘——也想打。让她来吗？让她来吧？", "哎呀，芳香真乖。那我也来搭把手。", "芳香，关节记得多活动哦。我先走啦。"],
	"shou": ["nazrin", "laser", 0, 7, "娜兹玲就在附近找东西。需要我请她过来吗？", "真是的，又把我叫来。那边，那边，还有那边！", "我还有东西要找，先失陪了。"],
	"byakuren": ["shou", "laser", 0, 7, "星一直想和您切磋。可以让她一起来吗？", "以毗沙门天的名义，请指教！", "惭愧……是我修行不够。"],
	"kanako": ["sanae", "star", 4, 2, "早苗在后面跃跃欲试呢。让她也上场，如何？", "奇迹的力量，给您看个够！", "怎么会……今天的奇迹用完了吗……"],
	"sakuya": ["meiling", "fan", 4, 7, "门口那位今晚没有打瞌睡。要不要请她进来？", "看我的虹色太极拳！", "咲夜小姐，后面就拜托您了……"],
	"remilia": ["sakuya", "knife", 3, 6, "咲夜已经擦好小刀了。怎么样，要不要让她也上场？", "遵命，大小姐。时间不会等您的。", "十分抱歉，大小姐。我去准备红茶。"],
	"patchouli_b": ["koakuma", "ring", 0, 0, "……小恶魔今天很闲。让她帮忙，你有意见吗？", "帕秋莉大人叫我了！我来搬……不对，我来打！", "帕秋莉大人，书我改天再整理……"],
	"flandre": ["koakuma", "ring", 0, 0, "人多才好玩！小恶魔也一起来，好不好？", "二、二小姐，请轻一点……", "我还是回图书馆比较安全……"],
	"satori": ["orin", "wheel", 1, 0, "你心里在想「再来一个也没关系」。……那我叫阿燐了。", "喵哈！尸体可以让我运走吗？", "喵……先回去推车……"],
	"yuyuko": ["youmu", "slash", 2, 6, "妖梦，妖梦～来陪客人玩玩嘛。客人不介意吧？", "妖怪锻造的这把楼观剑，请接招！", "幽幽子大人，对不起，我去练剑……"],
	"eiki": ["komachi", "coin", 1, 7, "小町又在偷懒。我命令她一起来，你可有异议？", "被抓到了……好吧，就稍微干点活。", "哎呀，船还没系好，我先走啦。"],
	"sanae": ["kanako", "pillar", 0, 7, "要不要请神奈子大人降临？会非常、非常隆重的！", "既然被呼唤了，就让你见识见识神的风采。", "不错。剩下的交给早苗吧。"],
	"suwako": ["sanae", "star", 4, 2, "早苗也想玩。一起来嘛，人多热闹！", "诹访子大人，我来帮忙了！", "诹访子大人，请您手下留情一点……"],
	"yuugi": ["suika", "big", 1, 0, "萃香提着酒来了。让她也过两招？", "嘿嘿，鬼可是说到做到的，接好了！", "酒洒了……我去再打一壶。"],
	"utsuho": ["orin", "wheel", 1, 0, "阿燐说我一个人会迷路。那就一起吧？", "阿空，别把旧地狱烧穿了哦！", "喵……好烫好烫，我先撤！"],
	"megumu_b": ["tsukasa", "cloud", 0, 7, "典也在这里。要不要让她也陪你过过招？", "呵呵，我只是来看热闹的。……真的哦？", "哎呀呀，接下来就看大人您的了。"],
	"kaguya": ["eirin", "arrow", 3, 1, "永琳总是不放心我。让她也来，你不会怕吧？", "公主殿下，请不要勉强。我来搭把手。", "没有生命危险。接下来是观察期。"],
	"eirin": ["reisen", "wave", 2, 0, "优昙华的训练还差一次实战。可以拿你当对手吗？", "是、是，师匠！看着我的眼睛！", "师父，我、我去把药搬回来……"],
	"sagume": ["doremy", "cloud", 1, 4, "……（纸条上写着：哆来咪说她有空。让她来吗？）", "晚上好。这个梦，稍微有点吵哦。", "那么，祝你有个好梦。"],
	"junko": ["clownpiece", "star", 4, 0, "赫卡提亚寄放在我这里的妖精很想玩。准不准她来？", "It's Lunatic Time！哈哈哈！", "哎——这就完了？朋友大人，加油！"],
	"yachie": ["urumi", "big", 1, 1, "润美今天没有别的客人。多一个人，也不算不公平吧？", "这孩子有点重哦，请抱稳了。", "孩子该睡了，先失陪。"],
	"shinmyo_b": ["tsukumo", "star", 11, 7, "小槌让乐器们也醒了。让她们来伴奏，你不会介意吧？", "琵琶和琴，今晚也是最好的状态！", "弦断了……我们去换一根！"],
	"yukari": ["ran", "wheel", 1, 7, "蓝正好醒着。……正确地说，是我不让她睡。让她也来吧？", "紫大人的命令，恕我不能放水。", "计算有误……紫大人，请自己努力一下。"],
	"okina": ["maisatono", "ring", 8, 3, "只有我一个人多没意思。二童子，想不想上台？", "后面、后面！看这边！", "跳累了，换班换班～"],
	"okina_b": ["maisatono", "ring", 8, 3, "舞和里乃也在后面等着。门再开大一点，好不好？", "我们来伴舞！手不要停哦！", "师父大人，我们先回后台了！"],
}
const GAP := 5.2       # 隔几秒放一次
const HP := 0.62       # 她的体力：Boss 第一张符卡的几成
const MONEY := 40

var b
var who := ""
var d := []
var e = null
var state := 0         # 0 还没来，1 在场，2 退场了
var t := 0.0
var cd := 3.0
var goal := Vector2.ZERO
var _late := []        # 过一会儿才放的：[还有几秒, Callable]

## 这个 Boss 会不会问：通关过一次以后才有；自己、同行者不会来当对手的帮手
static func offer(boss: String) -> String:
	if not PAIRS.has(boss) or G.off("duo") or G.run.has("rush") or not G.practice.is_empty() or G.meta.wins < 1 and not G.bot:
		return ""
	var w: String = PAIRS[boss][0]
	if w == G.run.char or Allies.cur().get("id", "") == w:
		return ""
	return w

static func tex(w: String) -> String:
	return "c_daiyousei_0" if w == "daiyousei" else "c_" + w

func setup(battle, boss: String) -> void:
	b = battle
	if boss == "":
		return
	d = PAIRS[boss]
	who = d[0]

func _come() -> void:
	state = 1
	var s := 1.0 if randf() < 0.5 else -1.0
	e = b.enemies.spawn("duo", {"type": "raid", "x0": G.FIELD_W / 2.0 + s * 120.0}, 1.0)
	e.pos.y = 60.0
	e.tex = tex(who)
	e.max_hp = b.boss.phases[0].hp * b.boss.hp_mult * HP
	e.hp = e.max_hp
	goal = Vector2(G.FIELD_W / 2.0 + s * 62.0, 96.0)
	b.hud.cutin("p_" + who)
	G.see(who)
	_say(d[5])
	Au.sfx("warn", -4.0)

func _say(s: String) -> void:
	b.banner = "%s：「%s」" % [UI.GALLERY[who][0].get_slice("·", 0), s]
	b.banner_t = 2.6

func tick(dt: float) -> void:
	if who == "" or b.state != "play" or b.boss == null:
		return
	t += dt
	if state == 0:
		if t > 3.2 and b.boss.pause <= 0.0:
			_come()
		return
	if state == 2:
		return
	if e.dead:
		state = 2
		_late.clear()
		_say(d[6])
		b.fx.burst(e.pos, Color(1, 0.85, 0.6), 26, 40.0)
		return
	if b.boss.dead:   # Boss 倒下，她也收手
		e.gone = true
		state = 2
		return
	if e.stun_t > 0.0:
		return
	e.pos = e.pos.move_toward(goal + Vector2(0, sin(t * 2.0) * 4.0), 46.0 * dt)
	for q in _late:
		q[0] -= dt
		if q[0] <= 0.0:
			b.bullets.by = "duo"
			q[1].call()
			b.bullets.by = ""
	_late = _late.filter(func(q): return q[0] > 0.0)
	if b.boss.pause > 0.0:   # 换符卡的时候不出手
		_late.clear()
		cd = maxf(cd, 1.6)
		return
	cd -= dt * (0.5 if e.slow_t > 0.0 else 1.0)
	if cd <= 0.0:
		cd = GAP
		b.fx.burst(e.pos, Color(1, 0.95, 0.7), 10, 20.0)   # 先闪一下，半秒后才出弹
		Au.sfx("charge", -10.0, 0.0, 1.3)
		_later(0.5, _fire)
		var side := signf(e.pos.x - b.boss.pos.x) if absf(e.pos.x - b.boss.pos.x) > 6.0 else 1.0
		goal = Vector2(clampf(b.boss.target.x + side * 60.0, 24.0, G.FIELD_W - 24.0), randf_range(84.0, 112.0))
		if absf(goal.x - b.boss.target.x) < 40.0:   # 挤到墙边了：换到另一侧
			goal.x = clampf(b.boss.target.x - side * 64.0, 24.0, G.FIELD_W - 24.0)

func _later(s: float, f: Callable) -> void:
	_late.append([s, f])

## 她的弹：每个人一种，都不多，慢一点，只是让 Boss 的弹幕多一层
func _fire() -> void:
	var p: Vector2 = e.pos
	var pp: Vector2 = b.player.position
	var aim := (pp - p).angle()
	var sh: int = d[2]
	var c: int = d[3]
	var bs = b.bullets
	match d[1]:
		"ring":
			var a0 := randf() * TAU
			for k in 2:
				for i in 14:
					var x = bs.add(p, Vector2.from_angle(a0 + TAU * i / 14.0) * (42.0 + k * 16.0), sh, c)
					x.w = 0.28 * (1.0 if k == 0 else -1.0)
		"claw":   # 三道爪痕：斜着划下来
			for k in 3:
				for i in 7:
					var q := p + Vector2((k - 1) * 20.0 + i * 5.0 - 15.0, i * 7.0)
					var x = bs.add(q, Vector2.ZERO, sh, c)
					x.hold = Vector2.from_angle(aim + (k - 1) * 0.28) * 88.0 * bs.speed_mult()
					x.delay = 0.35 + i * 0.05
		"fan":
			for k in 3:
				_later(k * 0.28 + 0.01, func():
					for i in 5:
						bs.add(e.pos, Vector2.from_angle(aim + (i - 2) * 0.3 + (k - 1) * 0.08) * (62.0 + k * 9.0), sh, (c + k * 2) % 8))
		"cloud":   # 一团慢慢散开的弹，过几秒自己消失
			for i in 20:
				var x = bs.add(p, Vector2.from_angle(randf_range(0.15, PI - 0.15)) * randf_range(40.0, 105.0), sh, c)
				x.drag = 0.9
				x.life = 4.6
		"laser":
			for i in 3:
				bs.laser(p, aim + (i - 1) * 0.55, 460.0, 7.0, 0.9, 0.7, c)
		"star":
			for i in 8:
				var x = bs.add(p, Vector2.from_angle(PI * (i + 0.5) / 8.0) * 58.0, sh, [c, 7, 1, 3][i % 4])
				x.bounce = 1
		"knife":   # 先围着她排开，再一起飞向自机
			for i in 12:
				var q := p + Vector2.from_angle(TAU * i / 12.0) * 22.0
				var x = bs.add(q, Vector2.ZERO, sh, c)
				x.hold = (pp - q).normalized().rotated((i - 5.5) * 0.045) * 105.0 * bs.speed_mult()
				x.face = x.hold.angle()
				x.delay = 0.7 + i * 0.04
		"wheel":   # 转着散开的轮子
			for i in 10:
				var x = bs.add(p, Vector2.from_angle(TAU * i / 10.0 + t) * 46.0, sh if i % 2 == 0 else 0, c)
				x.w = 0.75
		"slash":   # 一条横着的刀光，走到半路停一下再落
			var a := aim + PI / 2.0
			for i in 15:
				var x = bs.add(p + Vector2.from_angle(a) * (i - 7) * 7.0, Vector2.ZERO, sh, c)
				x.hold = Vector2.from_angle(aim + (i - 7) * 0.035) * 98.0 * bs.speed_mult()
				x.delay = 0.6
		"coin":
			for i in 9:
				var x = bs.add(p, Vector2(randf_range(-55.0, 55.0), randf_range(-70.0, -30.0)), sh, c)
				x.acc = Vector2(0, 62.0)
				x.maxs = 92.0
		"pillar":   # 从上面落下来的柱子，先有亮线
			for i in 3:
				var x0 := clampf(pp.x + (i - 1) * 46.0, 8.0, G.FIELD_W - 8.0)
				bs.laser(Vector2(x0, -6.0), PI / 2.0, 480.0, 11.0, 1.0 + 0.15 * i, 0.5, c)
		"big":
			for i in 3:
				var x = bs.add(p, Vector2.from_angle(aim + (i - 1) * 0.5) * 52.0, sh, c)
				x.split = 1.5
				x.split_n = 7
				x.split_spread = TAU * 6.0 / 7.0
		"arrow":   # 箭：两排平行的，中间留着路
			for i in 6:
				for s in [-1.0, 1.0]:
					var x = bs.add(p + Vector2.from_angle(aim + PI / 2.0) * s * (9.0 + i * 5.0), Vector2.ZERO, sh, c)
					x.hold = Vector2.from_angle(aim) * 112.0 * bs.speed_mult()
					x.face = aim
					x.delay = 0.3 + i * 0.12
		"wave":   # 波长：一排左右错开的弹，走着走着换方向
			for k in 2:
				for i in 11:
					var x = bs.add(Vector2(G.FIELD_W * (i + 0.25 + k * 0.5) / 11.0, p.y - 10.0 - k * 16.0), Vector2((k * 2 - 1) * 16.0, 48.0), sh, c)
					x.bounce = 2

## 打赢之后写在奖励画面上的话
var gift := ""
func result() -> String:
	if who == "" or state == 0:
		return ""
	G.run.money += MONEY
	var s := "一个人赢了两个！获得 %d 钱" % MONEY
	var rid := G.roll_relic(0, 2)
	if rid != "":
		G.add_relic(rid)
		gift = rid   # 结算画面单独画一行
	if not G.bot:
		G.ach("duo1")
		var m: Dictionary = G.meta.get_or_add("duos", {})
		m[b.boss_override] = int(m.get(b.boss_override, 0)) + 1
		if m.size() >= 10:
			G.ach("duo10")
		G.save_meta()
	return s
