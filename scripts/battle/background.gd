class_name Background
extends Node2D
## 滚动背景：菜单是星空，战斗里是各个地方的图，上面再飘一层淡淡的东西（花瓣、火星、萤火虫……）。

var stars := []
var scroll := 0.0
var h := 356.0
var auto := false  # 菜单界面用：自己滚动
var mode := "stars"  # stars，或者 assets/sprites/bg_*.png 的名字

## 飘着的东西：[样子, 几个, 颜色, 速度, 大小]。都很淡，也不用敌弹那种实心的亮圆，不会看成子弹；「省电」时不画
const AMB := {
	"lake": [["glint", 14, Color(0.6, 0.8, 1.0, 0.4), Vector2(3, 22), 9.0], ["moon", 1, Color(0.8, 0.88, 1.0, 0.2), Vector2.ZERO, 20.0]],
	"forest": [["spore", 14, Color(0.7, 1.0, 0.75, 0.3), Vector2(4, -7), 1.0], ["mist", 2, Color(0.7, 1.0, 0.8, 0.35), Vector2(6, 26), 1.0]],
	"garden": [["petal", 13, Color(0.95, 0.35, 0.45, 0.45), Vector2(-9, 30), 2.4], ["fly", 5, Color(1.0, 0.9, 0.6, 0.3), Vector2(0, 14), 5.0]],
	"village": [["glowy", 5, Color(1.0, 0.7, 0.35, 0.09), Vector2(3, 22), 26.0], ["ember", 8, Color(1.0, 0.75, 0.4, 0.35), Vector2(5, -12), 1.0]],
	"rendaino": [["mist", 3, Color(0.75, 0.8, 1.0, 0.45), Vector2(7, 26), 1.0], ["petal", 9, Color(0.9, 0.2, 0.25, 0.4), Vector2(6, 26), 2.0]],
	"temple": [["mist", 2, Color(0.8, 1.0, 1.0, 0.35), Vector2(5, 26), 1.0], ["fly", 8, Color(0.75, 1.0, 0.7, 0.34), Vector2(0, 14), 5.0]],
	"yama": [["petal", 16, Color(0.95, 0.5, 0.2, 0.5), Vector2(-14, 34), 2.8]],
	"mansion": [["beam", 3, Color(1.0, 0.75, 0.6, 0.05), Vector2(0, 0), 30.0], ["spore", 12, Color(1.0, 0.85, 0.7, 0.24), Vector2(3, 8), 1.0]],
	"cellar": [["spore", 12, Color(0.9, 0.75, 1.0, 0.25), Vector2(2, 6), 1.0], ["glowy", 4, Color(0.7, 0.4, 1.0, 0.06), Vector2(-3, 22), 30.0]],
	"hakugyoku": [["petal", 20, Color(1.0, 0.75, 0.88, 0.5), Vector2(-11, 27), 2.4], ["mist", 2, Color(1.0, 0.85, 0.95, 0.3), Vector2(6, 26), 1.0]],
	"moriya": [["petal", 11, Color(0.9, 0.4, 0.25, 0.42), Vector2(15, 30), 2.4], ["streak", 5, Color(0.8, 1.0, 0.9, 0.13), Vector2(70, 40), 22.0]],
	"under": [["ember", 18, Color(1.0, 0.55, 0.25, 0.5), Vector2(3, -26), 1.3], ["mist", 2, Color(1.0, 0.7, 0.6, 0.28), Vector2(4, -10), 1.0]],
	"cave": [["glint", 8, Color(0.8, 0.95, 1.0, 0.45), Vector2(0, 22), 4.0], ["spore", 12, Color(0.8, 0.8, 0.9, 0.22), Vector2(2, 10), 1.0], ["glowy", 3, Color(1.0, 0.75, 0.4, 0.07), Vector2(0, 22), 30.0]],
	"bamboo": [["fly", 10, Color(0.8, 1.0, 0.5, 0.4), Vector2(0, 14), 5.0], ["beam", 3, Color(0.8, 0.95, 1.0, 0.045), Vector2.ZERO, 26.0]],
	"moon": [["spore", 16, Color(0.9, 0.92, 1.0, 0.3), Vector2(0, 5), 1.0], ["beam", 2, Color(0.7, 0.8, 1.0, 0.045), Vector2.ZERO, 44.0]],
	"beast": [["glowy", 5, Color(1.0, 0.3, 0.45, 0.075), Vector2(0, 22), 30.0], ["ember", 9, Color(1.0, 0.45, 0.35, 0.35), Vector2(4, -10), 1.0], ["mist", 2, Color(1.0, 0.6, 0.6, 0.22), Vector2(6, 26), 1.0]],
	"gap": [["streak", 9, Color(0.75, 0.4, 0.95, 0.17), Vector2(0, 90), 30.0], ["glowy", 3, Color(0.7, 0.25, 0.8, 0.07), Vector2(5, 14), 36.0]],
	"backdoor": [["petal", 5, Color(1.0, 0.7, 0.85, 0.45), Vector2(-9, 26), 2.3], ["petal", 5, Color(0.5, 0.9, 0.45, 0.4), Vector2(8, 24), 2.3], ["petal", 5, Color(1.0, 0.6, 0.25, 0.45), Vector2(-6, 30), 2.5], ["spore", 7, Color(0.9, 0.97, 1.0, 0.4), Vector2(5, 28), 1.3]],
	"castle": [["mist", 3, Color(0.7, 0.7, 1.0, 0.4), Vector2(8, -18), 1.0], ["ember", 7, Color(1.0, 0.7, 0.4, 0.35), Vector2(2, 18), 1.0]],
	"hell": [["ember", 20, Color(1.0, 0.45, 0.25, 0.5), Vector2(-3, -30), 1.4]],
	"heian": [["mist", 3, Color(0.8, 0.8, 1.0, 0.4), Vector2(7, 26), 1.0], ["fly", 6, Color(1.0, 0.85, 0.5, 0.28), Vector2(0, 14), 5.0]],
	"primate": [["spore", 14, Color(0.9, 0.8, 0.6, 0.26), Vector2(5, 12), 1.0], ["fly", 5, Color(0.7, 1.0, 0.6, 0.3), Vector2(0, 14), 5.0]],
	"senkai": [["mist", 3, Color(0.8, 0.95, 1.0, 0.45), Vector2(-7, 26), 1.0], ["petal", 7, Color(1.0, 0.8, 0.9, 0.4), Vector2(7, 24), 2.3]],
	"mirage": [["mist", 4, Color(0.75, 0.7, 1.0, 0.45), Vector2(9, 20), 1.0], ["glint", 9, Color(1.0, 0.9, 0.7, 0.35), Vector2(0, 22), 6.0]],
}

func setup(height: float) -> void:
	h = height
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 50:
		stars.append([rng.randf() * G.FIELD_W, rng.randf() * h, rng.randi_range(0, 2)])

func _process(dt: float) -> void:
	if auto:
		tick(dt * 0.5)

func tick(dt: float) -> void:
	scroll += dt
	if not auto:   # 战斗里：按设置压暗，子弹更显眼
		var k: float = G.meta.settings.get("bg", 10) / 10.0
		self_modulate = Color(k, k, k)
	queue_redraw()

func _draw() -> void:
	if mode != "stars":
		var t := G.tex("bg_" + mode)
		var off := fposmod(scroll * 22.0, 256.0)
		var y := off - 256.0
		while y < h:
			draw_texture(t, Vector2(0, roundf(y)))
			y += 256.0
		if AMB.has(mode) and not G.meta.settings.get("eco", false) and G.lite == 0:
			_ambient()
		var m := G.tex("mist")
		for i in (5 if mode == "lake" else (2 if mode == "bamboo" else 0)):
			var mx := fposmod(i * 71.0 + scroll * (5.0 + i * 2.0), G.FIELD_W + 192.0) - 192.0
			var my := fposmod(i * 97.0 + scroll * 30.0, h + 48.0) - 48.0
			draw_texture_rect(m, Rect2(roundf(mx), roundf(my), 192, 48), false)
		draw_rect(Rect2(0, 0, G.FIELD_W, 50), Color(0.04, 0.03, 0.1, 0.35))
		return
	var bands := 12
	for i in bands:
		var k := float(i) / bands
		draw_rect(Rect2(0, h * k, G.FIELD_W, h / bands + 1), Color(0.05, 0.04, 0.12).lerp(Color(0.13, 0.08, 0.25), k))
	for s in stars:
		var layer: int = s[2]
		var speed: float = [6.0, 14.0, 30.0][layer]
		var y := fposmod(s[1] + scroll * speed, h)
		var c: Color = [Color(0.35, 0.35, 0.6), Color(0.6, 0.6, 0.9), Color(1, 1, 0.9)][layer]
		draw_rect(Rect2(roundf(s[0]), roundf(y), 1, 1), c)

## 一个一个算位置，不存粒子：同一个时间总是同一个样子
func _ambient() -> void:
	var w := G.FIELD_W
	var t := scroll
	for a in AMB[mode]:
		var c: Color = a[2]
		var v: Vector2 = a[3]
		var s: float = a[4] * (1.35 if a[0] == "petal" else 1.0)
		for i in a[1]:
			var r1 := fposmod(sin(i * 12.9898 + a[1]) * 43758.5453, 1.0)
			var r2 := fposmod(sin(i * 78.233 + a[1]) * 12543.123, 1.0)
			var k := 0.7 + 0.6 * r2
			var p := Vector2(fposmod(r1 * w + v.x * k * t, w + 40.0) - 20.0, fposmod(r2 * h + v.y * k * t, h + 40.0) - 20.0)
			match a[0]:
				"petal":
					p.x += sin(t * 1.3 * k + i) * 9.0
					draw_set_transform(p, t * k + i, Vector2(1.0, 0.35 + 0.4 * absf(sin(t * 1.7 * k + i))))
					draw_colored_polygon(PackedVector2Array([Vector2(-s, 0), Vector2(-s * 0.2, -s * 0.8), Vector2(s, 0), Vector2(-s * 0.2, s * 0.8)]), Color(c, c.a * 0.6))   # 比「花瓣」敌弹淡得多
				"ember":
					p.x += sin(t * 2.0 * k + i * 2.0) * 5.0
					draw_rect(Rect2(p, Vector2(s, s)), Color(c, c.a * (0.4 + 0.6 * absf(sin(t * 3.0 * k + i)))))
				"spore":
					p.x += sin(t * 0.7 * k + i) * 7.0
					draw_rect(Rect2(p, Vector2(s, s)), Color(c, c.a * (0.55 + 0.45 * sin(t * 1.4 + i))))
				"fly":   # 萤火虫：一明一暗
					p += Vector2(sin(t * 0.9 * k + i) * 14.0, cos(t * 0.7 * k + i * 2.0) * 8.0)
					var g := maxf(0.0, sin(t * 1.6 * k + i * 1.7))
					draw_circle(p, s, Color(c, c.a * 0.25 * g))
					draw_rect(Rect2(p - Vector2(0.5, 0.5), Vector2(1, 1)), Color(c, c.a * 1.6 * g))
				"glint":
					var gk := maxf(0.0, sin(t * 2.2 * k + i * 2.4))
					draw_line(p - Vector2(s * gk, 0), p + Vector2(s * gk, 0), Color(c, c.a * gk), 1.0)
				"glowy":
					for j in 5:   # 五圈叠起来，边缘才柔和
						draw_circle(p, s * 1.25 * (1.0 - j * 0.18), Color(c, c.a * 0.36))
				"streak":
					draw_line(p, p + v.normalized() * s * k, c, 1.0)
				"mist":
					draw_texture_rect(G.tex("mist"), Rect2(fposmod(r1 * w + v.x * k * t, w + 192.0) - 192.0, fposmod(r2 * h + v.y * k * t, h + 48.0) - 48.0, 192, 48), false, c)
				"beam":
					var bx: float = w * (i + 0.5) / a[1] + sin(t * 0.3 + i * 2.0) * 16.0
					draw_colored_polygon(PackedVector2Array([Vector2(bx - s * 0.4, 0), Vector2(bx + s * 0.4, 0), Vector2(bx + s * 1.5, h), Vector2(bx - s * 0.3, h)]), Color(c, c.a * (0.8 + 0.2 * sin(t + i))))
				"moon":   # 湖心的月亮倒影：上半边还是圆的，往下碎成越来越细、越来越稀的几道波光
					var q := Vector2(w * 0.5, h * 0.42)
					var yy := -s
					while yy < s * 0.45:
						var hw := sqrt(maxf(0.0, s * s - (yy + 1.0) * (yy + 1.0)))
						var dx := sin(t * 1.3 + yy * 0.35) * clampf((yy + s * 0.4) / s, 0.0, 1.0) * 1.6
						draw_rect(Rect2(q.x - hw + dx, q.y + yy, hw * 2.0, 2.0), c)
						yy += 2.0
					for j in 8:
						yy += 2.0 + j * 0.8
						var hw2 := s * lerpf(0.92, 0.18, j / 7.0) * (1.0 if j % 2 == 0 else 0.72)
						draw_rect(Rect2(q.x - hw2 + sin(t * 1.5 + j * 1.3) * (1.5 + j * 0.8), q.y + yy, hw2 * 2.0, 2.0 if j < 4 else 1.0), Color(c, c.a * (0.95 - j * 0.07)))
						yy += 2.0 if j < 4 else 1.0
	draw_set_transform(Vector2.ZERO)
