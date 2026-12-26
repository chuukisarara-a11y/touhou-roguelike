extends Node
## 开发用：教学提示逐条截图（--tiptest）。输出 /tmp/tip_*.png
func _ready() -> void:
	await get_tree().create_timer(0.6).timeout
	G.meta.tips = {}
	G.meta.tut = false
	G.new_run("reimu")
	G.main.goto("chars")
	await get_tree().create_timer(0.4).timeout
	G.main.screen._go("reimu")
	await snap("tut", 0.6)
	G.main.start_run("reimu", 0, {}, 0)
	await snap("map", 4.0)
	G.run.pos = 0
	G.main.goto("battle", {"kind": "battle"})
	await snap("move", 1.2)
	for id in ["graze", "bomb", "hit", "spell"]:
		G.tip(id)
	await snap("graze", 5.0)
	await snap("bomb", 5.2)
	G.main.goto("reward", {"kind": "battle", "no_hit": false, "earned": 10})
	await snap("reward", 0.8)
	G.run.floor = 1
	for sc in [["map", "quest"], ["shop", "shop"], ["rest", "rest"], ["map", "shard"]]:
		G.main.goto(sc[0])
		await snap(sc[1], 1.4)
	var left := Db.TIPS.keys().filter(func(k): return not G.meta.tips.has(k))
	print("TIPTEST 完成，没弹到的：", left)
	get_tree().quit()

func snap(n: String, wait: float) -> void:
	await get_tree().create_timer(wait).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/tip_%s.png" % n)
