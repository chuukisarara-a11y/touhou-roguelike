class_name WeatherLayer
extends Node2D
## 道中天气（名字取自《东方绯想天》）：画雨、雪、光线等，并处理需要每帧计算的效果。
## 数值类效果在各处用 G.wx("id") 判断；定义和说明在 Db.WEATHER。

var b
var t := 0.0
var ps := []          # 粒子：[位置, 速度, 大小]
var wind := 0.0       # 台风：现在的横风（像素 / 秒）
var kills := 0        # 浓雾：击破计数
var healed := false
var _cyc := 0.0       # 极光：离下次换天气还有几秒
const CYCLE := ["kaisei", "kirisame", "souten", "hyou", "fuuu", "taifuu", "tenkiame", "hizakari"]

func setup(battle) -> void:
	b = battle
	_seed_particles()

func _seed_particles() -> void:
	ps.clear()
	var n: int = {"kirisame": 46, "fuuu": 60, "tenkiame": 36, "hyou": 30, "taifuu": 50, "noumu": 9, "hanagumori": 26, "kaisei": 14, "souten": 10}.get(G.weather, 0)
	for i in n:
		ps.append([Vector2(randf() * G.FIELD_W, randf() * b.field_h), randf_range(0.7, 1.3)])

func tick(dt: float) -> void:
	t += dt
	if b.aurora:
		_cyc -= dt
		if _cyc <= 0.0:   # 极光：每 9 秒换一种天气
			_cyc = 9.0
			var last: String = G.weather
			while G.weather == last or G.weather == "kyokkou":
				G.weather = CYCLE[randi() % CYCLE.size()]
			_seed_particles()
			b.fx.text(Vector2(G.FIELD_W / 2.0, b.field_h * 0.3), "极光 → " + Db.WEATHER[G.weather][0], Color(0.7, 1.0, 0.9))
	wind = 26.0 * sin(t * 0.7) if G.weather == "taifuu" else 0.0
	if G.weather == "hizakari" and b.state == "play":
		b.dmg_src = "weather"
		for en: EnemyLayer.Enemy in b.enemies.list:
			if not en.dead:
				en.hurt(en.max_hp * 0.035 * dt, b)
	var v: Vector2 = {"kirisame": Vector2(-18, 210), "fuuu": Vector2(-120, 330), "tenkiame": Vector2(0, 170), "hyou": Vector2(-10, 130),
		"taifuu": Vector2(wind * 9.0, 60), "noumu": Vector2(9, 5), "hanagumori": Vector2(-14, 26), "kaisei": Vector2(4, -10), "souten": Vector2(12, 0)}.get(G.weather, Vector2.ZERO)
	for p in ps:
		p[0] += v * p[1] * dt
		p[0].x = fposmod(p[0].x + 20.0, G.FIELD_W + 40.0) - 20.0
		p[0].y = fposmod(p[0].y + 20.0, b.field_h + 40.0) - 20.0
	queue_redraw()

## 浓雾：每击破 25 个敌人回 1 心，一场最多一次
func on_kill() -> void:
	if G.weather != "noumu" or healed:
		return
	kills += 1
	if kills >= 25:
		healed = true
		G.heal(1)
		b.fx.text(b.player.position + Vector2(0, -14), "+1 心", Color(1, 0.5, 0.6))

func _draw() -> void:
	var w := G.FIELD_W
	var h: float = b.field_h
	var full := Rect2(0, 0, w, h)
	match G.weather:
		"kaisei":
			_rays(Color(1.0, 0.95, 0.7, 0.07))
			for p in ps: draw_circle(p[0], 1.0 * p[1], Color(1, 1, 0.8, 0.35))
		"kirisame", "tenkiame", "fuuu":
			draw_rect(full, Color(0.1, 0.14, 0.3, 0.14) if G.weather != "tenkiame" else Color(1.0, 0.85, 0.5, 0.07))
			var d := Vector2(-1, 9) if G.weather != "fuuu" else Vector2(-5, 13)
			for p in ps: draw_line(p[0], p[0] + d * p[1], Color(0.7, 0.85, 1.0, 0.30), 1.0)
			if G.weather == "tenkiame": _rays(Color(1.0, 0.9, 0.6, 0.06))
		"souten":
			draw_rect(full, Color(0.35, 0.65, 1.0, 0.10))
			for p in ps: draw_circle(p[0], 7.0 * p[1], Color(1, 1, 1, 0.05))
		"hyou":
			draw_rect(full, Color(0.6, 0.8, 1.0, 0.08))
			for p in ps: draw_rect(Rect2(p[0], Vector2(2, 2) * p[1]), Color(0.9, 0.97, 1.0, 0.5))
		"hanagumori":
			draw_rect(full, Color(1.0, 0.7, 0.85, 0.06))
			for p in ps:
				draw_set_transform(p[0], t * p[1] + p[0].x, Vector2(1.0, 0.6))
				draw_circle(Vector2.ZERO, 2.0, Color(1.0, 0.75, 0.86, 0.5))
			draw_set_transform(Vector2.ZERO)
		"noumu":
			var m := G.tex("mist")
			for p in ps: draw_texture_rect(m, Rect2(p[0].x * 1.6 - 120.0, p[0].y, 210, 56), false, Color(1, 1, 1, 0.55))
		"taifuu":
			draw_rect(full, Color(0.1, 0.2, 0.2, 0.12))
			for p in ps: draw_line(p[0], p[0] + Vector2(wind * 0.7, 2) * p[1], Color(0.85, 1.0, 0.95, 0.28), 1.0)
		"hizakari":
			draw_rect(full, Color(1.0, 0.45, 0.1, 0.07 + 0.03 * sin(t * 3.0)))
			_rays(Color(1.0, 0.7, 0.3, 0.08))
		"hisouten":
			draw_rect(full, Color(1.0, 0.15, 0.2, 0.09 + 0.03 * sin(t * 2.0)))
			_rays(Color(1.0, 0.3, 0.3, 0.07))
	if b.aurora:   # 天顶的光带
		for k in 3:
			var pts := PackedVector2Array()
			for i in 17:
				pts.append(Vector2(w * i / 16.0, 34.0 + k * 13.0 + sin(t * 0.8 + i * 0.5 + k * 1.7) * 9.0))
			draw_polyline(pts, Color.from_hsv(fposmod(0.36 + k * 0.13 + t * 0.03, 1.0), 0.55, 1.0, 0.13), 12.0)

func _rays(c: Color) -> void:
	for i in 4:
		var x := fposmod(i * 61.0 + sin(t * 0.25 + i) * 14.0, G.FIELD_W + 40.0) - 20.0
		draw_colored_polygon(PackedVector2Array([Vector2(x, 0), Vector2(x + 16, 0), Vector2(x + 66, b.field_h), Vector2(x + 10, b.field_h)]), c)
