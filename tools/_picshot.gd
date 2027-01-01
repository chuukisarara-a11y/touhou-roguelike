extends Node
## 开发用：--picshot 把符卡工房现成的小画排成一张图 → /tmp/pics.png
func _ready() -> void:
	var l := CanvasLayer.new()
	l.layer = 90
	add_child(l)
	var bg := ColorRect.new()
	bg.color = Color(0.1, 0.08, 0.2)
	bg.size = Vector2(200, 356)
	l.add_child(bg)
	for i in Forge.PICS.size():
		var p = load("res://scripts/screens/forge.gd").Pad.new()
		p.pic = Forge.PICS[i][1].replace("|", "")
		p.scale = Vector2(0.32, 0.32)
		p.position = Vector2(4 + i % 4 * 49, 8 + i / 4 * 66)
		l.add_child(p)
		UI.label(l, Forge.PICS[i][0], p.position.y + 48, 10, Color.WHITE, p.position.x, 46)
	await get_tree().create_timer(0.5).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/pics.png")
	get_tree().quit()
