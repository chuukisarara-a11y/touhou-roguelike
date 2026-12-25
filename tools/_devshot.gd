extends Node
## 开发用：开发者菜单里「直接打 Boss」的列表截图（--devshot）→ /tmp/devshot.png
func _ready() -> void:
	await get_tree().create_timer(0.8).timeout
	Dev._pick_route_boss(G.main.screen, "remilia")
	await get_tree().create_timer(0.5).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/devshot.png")
	get_tree().quit()
