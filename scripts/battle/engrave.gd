class_name Engrave
extends Node2D
## 刻印（v0.87）：每章打赢 Boss，除了宝具，她还会在你的符卡上添一笔，三选一，这一局一直有效（run.engr）。
## 不管现在用的是自己的、第二三套装备的，还是借来的符卡，刻印都算。battle.use_bomb() 里分三步叫它：cut_k → power → fire。

## id: [名字, 说明, 一个字的图标]
const LIST := {
	"echo": ["回声", "放完符卡 1.5 秒后，身边再响一次：清掉周围一大圈敌弹，并伤害圈里的敌人", "声"],
	"trace": ["留痕", "放符卡的地方留下一个 6 秒的圈，敌弹进不来。站回去可以躲", "痕"],
	"refund": ["拾弹", "符卡每清掉 30 发敌弹，返还 0.1 格（一次最多 0.3 格）", "拾"],
	"full": ["满溢", "一次用掉三格时，威力 +50%，之后 4 秒敌弹变慢", "溢"],
	"thrift": ["细水长流", "每次只用掉一格，剩下的留着。每格的威力 +20%", "流"],
	"star": ["引星", "清掉的敌弹里，每四发有一发变成追踪敌人的星星（一次最多 24 颗）", "星"],
	"haste": ["余威", "放完符卡 6 秒内，攻符的发射间隔 -20%", "威"],
	"guard": ["护身", "精英战和 Boss 战里第一次放符卡，得到 1 层护身结界（身上已经有就不加）", "护"],
	"halt": ["凝时", "放符卡时，小怪定住 2.5 秒，精英和 Boss 定住 0.8 秒", "凝"],
	"brush": ["贴身", "放完符卡 6 秒内，擦弹充能变成两倍", "擦"],
	"burn": ["燃符", "放符卡时点燃所有敌人 6 秒，用的格数越多烧得越旺", "燃"],
	"coin": ["赛钱", "符卡清掉的敌弹，每六发掉一枚钱（一次最多 15 枚）", "钱"],
}
const CLASH := {"full": "thrift", "thrift": "full"}   # 互相矛盾，不会一起出现
const ECHO_R := 78.0
const TRACE_R := 34.0
const TRACE_T := 6.0
const STAR_DMG := 13.0

static func has(id: String) -> bool:
	return G.run.get("engr", []).has(id)

## 现在能刻的三种
static func roll(n := 3) -> Array:
	var pool := LIST.keys().filter(func(k): return not has(k) and not (CLASH.has(k) and has(CLASH[k])) and not (k == "thrift" and G.has("m_final")))   # 终极火花必须存满才能放
	var out := []
	while out.size() < n and not pool.is_empty():
		out.append(pool.pop_at(G.rng.randi_range(0, pool.size() - 1)))
	return out

static func add(id: String) -> void:
	var l: Array = G.run.get_or_add("engr", [])
	if not l.has(id):
		l.append(id)

static func text(id: String) -> String:
	return "刻印·%s\n%s" % [LIST[id][0], LIST[id][1]]

var b
var t := 0.0
var echo_t := 0.0      # 回声：还有多久响
var echo_dmg := 0.0
var wave := -1.0       # 回声的圈张到哪了
var traces := []       # 留痕：[位置, 剩几秒]
var brush_t := 0.0
var guarded := false

func setup(battle) -> void:
	b = battle
	G.eng_haste = 0.0

## 这次用几格
func cut_k(k: int) -> int:
	return 1 if has("thrift") else k

## 威力倍率
func power(k: int) -> float:
	return (1.2 if has("thrift") else 1.0) * (1.5 if has("full") and k >= 3 else 1.0)

## pts：被清掉的敌弹的位置；m：符卡的伤害倍率
func fire(k: int, m: float, pts: Array) -> void:
	var pp: Vector2 = b.player.position
	if has("echo"):
		echo_t = 1.5
		echo_dmg = 90.0 * k * m
	if has("trace"):
		traces.append([pp, TRACE_T])
	if has("refund") and pts.size() >= 30:
		b.add_bomb(minf(0.3, 0.1 * int(pts.size() / 30.0)))
	if has("full") and k >= 3:
		b.bullet_slow_t = maxf(b.bullet_slow_t, 4.0)
	if has("star"):
		for i in mini(24, pts.size() / 4):
			var p: Vector2 = pts[i * 4]
			b.shots.spawn("star", p, Vector2.from_angle(randf() * TAU) * 60.0, STAR_DMG * m, {"homing": 5.5, "life": 3.0, "src": "engr"})
	if has("haste"):
		G.eng_haste = 6.0
	if has("guard") and not guarded and b.kind != "battle":
		guarded = true
		if G.run.shield <= 0:
			G.run.shield = 1
			b.fx.text(pp + Vector2(0, -44), "护身", Color(0.6, 0.9, 1.0))
	if has("halt"):
		for e: EnemyLayer.Enemy in b.enemies.list:
			if not e.dead:
				e.stun_t = maxf(e.stun_t, 0.8 if e.is_boss else 2.5)
	if has("brush"):
		brush_t = 6.0
	if has("burn"):
		for e: EnemyLayer.Enemy in b.enemies.list:
			if not e.dead:
				e.burn_t = maxf(e.burn_t, 6.0)
				e.burn_dps = maxf(e.burn_dps, (10.0 + 8.0 * k) * m)
	if has("coin") and pts.size() >= 6:
		b.items.drop_coins(pp + Vector2(0, -30), mini(15, pts.size() / 6))

func charge() -> float:
	return 2.0 if brush_t > 0.0 else 1.0

func _wipe(c: Vector2, r: float) -> void:
	for bl: BulletLayer.Bullet in b.bullets.list:
		if not bl.dead and bl.pos.distance_squared_to(c) < r * r:
			bl.dead = true
			b.bullets._van(bl)

func tick(dt: float) -> void:
	t += dt
	brush_t -= dt
	G.eng_haste = maxf(0.0, G.eng_haste - dt)
	if echo_t > 0.0:
		echo_t -= dt
		if echo_t <= 0.0:
			wave = 0.0
			Au.sfx("bomb", -7.0, 0.0, 1.5)
			var pp: Vector2 = b.player.position
			b.dmg_src = "engr"
			for e: EnemyLayer.Enemy in b.enemies.list:
				if not e.dead and e.pos.distance_to(pp) < ECHO_R + e.radius:
					e.hurt(echo_dmg, b)
	if wave >= 0.0:
		wave += dt * 3.2
		_wipe(b.player.position, ECHO_R * minf(1.0, wave))
		if wave >= 1.3:
			wave = -1.0
	for x in traces:
		x[1] -= dt
		_wipe(x[0], TRACE_R)
	traces = traces.filter(func(x): return x[1] > 0.0)
	queue_redraw()

func _draw() -> void:
	for x in traces:
		var a := minf(1.0, x[1]) * 0.8
		draw_circle(x[0], TRACE_R, Color(0.75, 0.55, 1.0, 0.1 * a))
		draw_arc(x[0], TRACE_R, 0, TAU, 40, Color(0.85, 0.7, 1.0, a * 0.8), 1.2)
		draw_arc(x[0], TRACE_R - 3.0, -PI / 2.0, -PI / 2.0 + TAU * x[1] / TRACE_T, 40, Color(1.0, 0.85, 0.6, a), 1.4)
		for i in 5:   # 五角星慢慢转
			var p: Vector2 = x[0] + Vector2.from_angle(t * 0.5 + TAU * i / 5.0) * (TRACE_R - 4.0)
			var q: Vector2 = x[0] + Vector2.from_angle(t * 0.5 + TAU * (i + 2) / 5.0) * (TRACE_R - 4.0)
			draw_line(p, q, Color(0.85, 0.7, 1.0, a * 0.45), 1.0)
	if b == null or b.player == null:
		return
	var pp: Vector2 = b.player.position
	if wave >= 0.0:
		var r := ECHO_R * minf(1.0, wave)
		draw_arc(pp, r, 0, TAU, 48, Color(1.0, 0.85, 0.55, clampf(1.3 - wave, 0.0, 1.0)), 2.5)
		draw_arc(pp, r * 0.8, 0, TAU, 48, Color(1.0, 0.6, 0.7, clampf(1.0 - wave, 0.0, 1.0) * 0.6), 1.5)
	elif echo_t > 0.0:   # 快响了：圈往里收
		draw_arc(pp, 14.0 + 26.0 * echo_t, 0, TAU, 36, Color(1.0, 0.85, 0.55, 0.45), 1.2)
	if G.eng_haste > 0.0:
		draw_arc(pp, 11.0, -PI / 2.0, -PI / 2.0 + TAU * G.eng_haste / 6.0, 24, Color(1.0, 0.5, 0.4, 0.7), 1.2)
	if brush_t > 0.0:
		draw_arc(pp, 13.5, -PI / 2.0, -PI / 2.0 + TAU * brush_t / 6.0, 24, Color(0.5, 0.9, 1.0, 0.7), 1.2)
