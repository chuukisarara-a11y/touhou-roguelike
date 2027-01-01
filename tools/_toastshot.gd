extends Node
## 开发用：--toastshot 看提示条在地图上让不让开要选的格子 → /tmp/toast_N.png
func _ready() -> void:
	G.new_run("reimu")
	var n := 0
	for f in [-1, 5, 6]:
		for i in G.run.map.size():
			if f == -1 or G.run.map[i].f == f:
				G.run.pos = -1 if f == -1 else i
				break
		G.main.goto("map")
		await get_tree().create_timer(1.5).timeout
		G.main.toast("蝙蝠共鸣：伤害 +10%")
		await get_tree().create_timer(0.8).timeout
		get_viewport().get_texture().get_image().save_png("/tmp/toast_%d.png" % n)
		n += 1
		await get_tree().create_timer(3.0).timeout
	get_tree().quit()
