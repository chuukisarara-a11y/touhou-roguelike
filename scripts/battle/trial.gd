class_name Trial
extends Node2D
## 弹幕试炼：只躲不打的一场。出题人不会被打倒，撑满时间就结束；被弹不扣心，只影响成绩。
## 四种题目：dodge 少被弹 / graze 多擦弹 / collect 接住掉下来的东西 / zone 待在会动的光圈里。数据在 data.gd 的 TRIALS。

const TIME := 24.0
const DROPS := 18        # 「接东西」一共掉几个
const GRAZE := [30, 34, 38]   # 三章拿金牌要擦多少次弹
const ZONE := 70         # 「待在圈里」拿金牌要百分之几的时间
const ZONE_R := 27.0
const HARD := 1.35       # 「加难」时出弹快多少

var battle
var id := ""
var def := {}
var hard := false
var got := 0
var spawned := 0
var drops := []          # [位置, 速度]
var zone := Vector2.ZERO # 光圈在哪
var inside := 0.0        # 在圈里待了几秒
var zone_t := 0.0
var _t := 0.0
var _cd := 1.0
var _hole: Texture2D     # 夜盲：中间透明的一圈

func setup(b, tid: String, h: bool) -> void:
	battle = b
	id = tid
	hard = h
	def = Db.TRIALS[tid]
	if def.get("dark", false):
		var im := Image.create(64, 64, false, Image.FORMAT_RGBA8)
		for y in 64:
			for x in 64:
				var d := Vector2(x - 31.5, y - 31.5).length() / 31.5
				im.set_pixel(x, y, Color(0.02, 0.01, 0.06, clampf((d - 0.55) / 0.4, 0.0, 1.0) * 0.93))
		_hole = ImageTexture.create_from_image(im)

## 出题人：借用 Boss 的框架，只有一张打不掉的符卡
func boss_def() -> Dictionary:
	var ch: int = clampi(G.run.chapter, 1, 3)
	return {"name": def.who, "tex": def.tex, "r": 9.0, "coins": 0, "ease": [0.8, 0.95, 1.1][ch - 1] * (HARD if hard else 1.0),
		"phases": [{"name": "试炼「%s」" % def.name, "hp": 1.0, "pat": id, "time": TIME}]}

func need() -> int:
	match def.goal:
		"graze": return int(GRAZE[clampi(G.run.chapter, 1, 3) - 1] * (1.2 if hard else 1.0) * def.get("k", 1.0))
		"collect": return 14
		"zone": return ZONE
	return 0

func score() -> int:
	match def.goal:
		"graze": return maxi(0, battle.grazes - battle.hits * 3)
		"collect": return maxi(0, got - battle.hits)
		"zone": return maxi(0, int(100.0 * inside / maxf(0.5, zone_t)) - battle.hits * 4)
	return battle.hits

## 成绩：2 金、1 银、0 铜
func rank() -> int:
	var s := score()
	if def.goal == "dodge":
		return 2 if s == 0 else 1 if s <= 2 else 0
	return 2 if s >= need() else 1 if s >= need() * 0.6 else 0

func hud_text() -> String:
	match def.goal:
		"graze": return "擦弹 %d/%d" % [score(), need()]
		"collect": return "%s %d/%d" % [def.item, score(), need()]
		"zone": return "%s里 %d%%/%d%%" % [def.item, score(), need()]
	return "被弹 %d" % score()

func tick(dt: float) -> void:
	queue_redraw()
	if battle.state != "play" or battle.boss == null or battle.boss.pause > 0.0:
		return
	_t += dt
	if def.goal == "zone":
		var h: float = battle.field_h
		var sp: float = (1.25 if hard else 1.0) * def.get("k", 1.0)
		var a := _t * sp
		zone = Vector2(G.FIELD_W * 0.5 + 62.0 * sin(a * 0.62) + 14.0 * sin(a * 1.7), h * 0.66 + h * 0.15 * sin(a * 0.93))
		if _t > 1.5:   # 前一秒半用来赶过去
			zone_t += dt
			if battle.player.position.distance_to(zone) < ZONE_R:
				inside += dt
		return
	if def.goal != "collect":
		return
	_cd -= dt
	if _cd <= 0.0 and spawned < DROPS:
		_cd = (TIME - 7.0) / DROPS
		spawned += 1
		drops.append([Vector2(randf_range(18.0, G.FIELD_W - 18.0), 16.0), randf_range(56.0, 72.0)])
	var pp: Vector2 = battle.player.position
	for d in drops:
		d[0].y += d[1] * dt
		if d[0].distance_to(pp) < 15.0:
			d[1] = -1.0
			got += 1
			Au.sfx("coin", -3.0)
			battle.fx.text(d[0], "+1", Color(1, 0.9, 0.5))
	drops = drops.filter(func(d): return d[1] > 0.0 and d[0].y < battle.field_h + 10.0)

func _draw() -> void:
	if _hole != null:
		var k := clampf(_t * 0.7, 0.0, 1.0) if battle.state == "play" else 0.0
		if k > 0.0:
			var p: Vector2 = battle.player.position
			var r := 88.0
			var h: float = battle.field_h
			var c := Color(0.02, 0.01, 0.06, 0.93 * k)
			draw_texture_rect(_hole, Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), false, Color(1, 1, 1, k))
			draw_rect(Rect2(0, 0, G.FIELD_W, maxf(0.0, p.y - r)), c)
			draw_rect(Rect2(0, p.y + r, G.FIELD_W, maxf(0.0, h - p.y - r)), c)
			draw_rect(Rect2(0, p.y - r, maxf(0.0, p.x - r), r * 2.0), c)
			draw_rect(Rect2(p.x + r, p.y - r, maxf(0.0, G.FIELD_W - p.x - r), r * 2.0), c)
	if def.goal == "zone" and battle.state == "play" and zone != Vector2.ZERO:
		var on: bool = battle.player.position.distance_to(zone) < ZONE_R
		var zc := Color(0.6, 1.0, 0.75) if on else Color(1.0, 0.85, 0.5)
		draw_circle(zone, ZONE_R, Color(zc, 0.13 if on else 0.08))
		draw_arc(zone, ZONE_R, 0, TAU, 36, Color(zc, 0.8), 1.4)
		for i in 6:
			var za := _t * 1.2 + i * TAU / 6.0
			draw_circle(zone + Vector2.from_angle(za) * ZONE_R, 1.8, Color(zc, 0.9))
	for d in drops:
		var q: Vector2 = d[0]
		draw_circle(q, 9.0, Color(1, 0.85, 0.4, 0.22 + 0.08 * sin(_t * 6.0)))
		draw_arc(q, 9.0, 0, TAU, 20, Color(1, 0.9, 0.55, 0.8), 1.0)
		if def.item == "金块":
			draw_colored_polygon(PackedVector2Array([q + Vector2(-5, 3), q + Vector2(-3, -3), q + Vector2(3, -3), q + Vector2(5, 3)]), Color(1, 0.8, 0.25))
			draw_line(q + Vector2(-2, -2), q + Vector2(1, -2), Color(1, 1, 0.85), 1.0)
		elif def.item == "鬼火":
			var fl := sin(_t * 11.0 + q.x) * 1.2
			draw_circle(q + Vector2(0, 1), 4.0, Color(0.35, 0.7, 1.0))
			draw_colored_polygon(PackedVector2Array([q + Vector2(-3.6, 0), q + Vector2(fl, -8), q + Vector2(3.6, 0)]), Color(0.35, 0.7, 1.0))
			draw_circle(q + Vector2(0, 1.5), 2.0, Color(0.9, 1.0, 1.0))
		elif def.item == "盘子":
			draw_set_transform(q, sin(_t * 4.0 + q.x) * 0.3, Vector2(1.0, 0.6))
			draw_circle(Vector2.ZERO, 7.0, Color(0.95, 0.98, 1.0))
			draw_arc(Vector2.ZERO, 4.6, 0, TAU, 16, Color(0.3, 0.5, 0.9), 1.4)
			draw_set_transform(Vector2.ZERO)
		else:   # 四叶草
			for i in 4:
				draw_circle(q + Vector2.from_angle(TAU * i / 4.0 + PI / 4.0) * 3.0, 2.6, Color(0.4, 0.95, 0.45))
			draw_line(q, q + Vector2(2, 7), Color(0.3, 0.75, 0.35), 1.0)
