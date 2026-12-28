class_name FxLayer
extends Node2D
## 轻量特效：火花、圆环、飘字。

var sparks := []  # [pos, vel, life, color]
var rings := []   # [pos, t, max_r, color]
var texts := []   # [pos, text, life, color, soft]
var told := {}    # 这一场里，同一句话在自机旁边冒过几次

func spark(pos: Vector2, color := Color(1, 0.9, 0.6)) -> void:
	if sparks.size() > (160 if G.lite == 0 else 50):
		return
	sparks.append([pos, Vector2.from_angle(randf() * TAU) * randf_range(20, 70), 0.18, color])

func burst(pos: Vector2, color := Color(0.6, 0.9, 1.0), n := 8, r := 18.0) -> void:
	rings.append([pos, 0.0, r, color])
	for i in (n if G.lite == 0 else ceili(n * 0.5)):
		if sparks.size() > (220 if G.lite == 0 else 80):
			break
		sparks.append([pos, Vector2.from_angle(randf() * TAU) * randf_range(30, 120), randf_range(0.2, 0.45), color])

func text(pos: Vector2, s: String, color := Color.WHITE) -> void:
	# 同时冒出来的字会叠在一起看不清：同类的（只差数字）换掉旧的，别的往上让一行
	var key := _bare(s)
	for x in texts:
		if key != "" and x[2] > 0.35 and x[0].distance_squared_to(pos) < 900.0 and _bare(x[1]) == key:
			x[1] = s
			x[2] = 0.9
			x[3] = color
			return
	for i in 4:
		var hit := false
		for x in texts:
			if x[2] > 0.25 and absf(x[0].y - pos.y) < 11.0 and absf(x[0].x - pos.x) < 6.0 * (s.length() + x[1].length()):
				hit = true
				pos.y = x[0].y - 12.0
				break
		if not hit:
			break
	# 「流星雨」这种一场里冒十几次的：看过三次就认得了，之后淡一点、短一点，不挡自机
	var soft := false
	if key != "" and pos.distance_squared_to(get_parent().player.position) < 1600.0:
		told[key] = told.get(key, 0) + 1
		soft = told[key] > 3 and not (key.contains("心") or key.contains("结界"))
	texts.append([pos, s, 0.6 if soft else 0.9, color, soft])

static func _bare(s: String) -> String:
	return s.rstrip("0123456789%×x+ .")

func tick(dt: float) -> void:
	for s in sparks:
		s[0] += s[1] * dt
		s[2] -= dt
	sparks = sparks.filter(func(s): return s[2] > 0.0)
	for r in rings:
		r[1] += dt
	rings = rings.filter(func(r): return r[1] < 0.3)
	for x in texts:
		x[0].y -= 14.0 * dt
		x[2] -= dt
	texts = texts.filter(func(x): return x[2] > 0.0)
	queue_redraw()

func _draw() -> void:
	for s in sparks:
		draw_rect(Rect2(s[0], Vector2(2, 2)), s[3])
	for r in rings:
		var k: float = r[1] / 0.3
		var c: Color = r[3]
		c.a = 1.0 - k
		draw_arc(r[0], r[2] * k + 2.0, 0, TAU, 20, c, 2.0)
	for x in texts:
		var c2: Color = x[3]
		c2.a = minf(1.0, x[2] * 2.0) * (0.4 if x[4] else 1.0)
		var tw := G.font.get_string_size(x[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x   # 长的字不截断，靠边时往里挪
		draw_string(G.font, Vector2(clampf(x[0].x - tw / 2.0, 2.0, maxf(2.0, G.FIELD_W - tw - 2.0)), x[0].y), x[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, c2)
