extends Node
## 开发用：天气和宝箱截图（--wxtest）→ /tmp/wx_*.png
func snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/wx_%s.png" % n)
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func _ready() -> void:
	G.dev_god = true
	await wait(0.6)
	seed(5); G.rng.seed = 33
	G.new_run("reimu")
	G.run.money = 80
	G.main.goto("map"); await wait(0.8); await snap("map")
	G.main.screen._shard_info(); await wait(0.5); await snap("info")
	G.main.goto("chest"); await wait(0.9); await snap("chest")
	G.main.screen._choices[1].call(); await wait(0.9); await snap("chest_pick")
	G.main.goto("chest"); await wait(0.3); G.main.screen._choices[2].call(); await wait(0.9); await snap("chest_one")
	var node := -1
	for i in G.run.map.size():
		if G.run.map[i].type == "battle": node = i
	G.run.pos = node
	G.run.weapons.append({"id": "needle", "lv": 2, "cd": 0.0})
	G.run.floor = 4
	for w in ["taifuu", "hisouten"]:
		G.run.map[node]["wx"] = w
		G.main.goto("battle", {"kind": "battle"})
		await wait(1.2)
		if w == "taifuu": await snap("banner")
		await wait(5.0)
		await snap(w)
	G.main.screen.pause(); await wait(0.5); await snap("pause")
	print("WXTEST 完成")
	get_tree().quit()
