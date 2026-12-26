class_name NightLayer
extends Node2D
## 自选规则「伸手不见五指」：只看得清身边一圈，外面还留一点轮廓。
const R := 112.0
const ALPHA := 0.86
var battle
var _hole: Texture2D
var _k := 0.0
var until := Callable()   # 某张符卡专用：返回 true 就散掉

func setup(b) -> void:
	battle = b
	var im := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var d := Vector2(x - 31.5, y - 31.5).length() / 31.5
			im.set_pixel(x, y, Color(0.02, 0.01, 0.06, clampf((d - 0.5) / 0.45, 0.0, 1.0) * ALPHA))
	_hole = ImageTexture.create_from_image(im)

func _process(dt: float) -> void:
	var off: bool = until.is_valid() and until.call()
	_k = move_toward(_k, 1.0 if battle.state == "play" and not off else 0.0, dt * 1.2)
	if off and _k <= 0.0:
		queue_free()
		return
	queue_redraw()

func _draw() -> void:
	if _k <= 0.0:
		return
	var p: Vector2 = battle.player.position
	var h: float = battle.field_h
	var c := Color(0.02, 0.01, 0.06, ALPHA * _k)
	draw_texture_rect(_hole, Rect2(p - Vector2(R, R), Vector2(R, R) * 2.0), false, Color(1, 1, 1, _k))
	draw_rect(Rect2(0, 0, G.FIELD_W, maxf(0.0, p.y - R)), c)
	draw_rect(Rect2(0, p.y + R, G.FIELD_W, maxf(0.0, h - p.y - R)), c)
	draw_rect(Rect2(0, p.y - R, maxf(0.0, p.x - R), R * 2.0), c)
	draw_rect(Rect2(p.x + R, p.y - R, maxf(0.0, G.FIELD_W - p.x - R), R * 2.0), c)
