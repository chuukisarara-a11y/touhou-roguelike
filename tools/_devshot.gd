extends Node
## 开发用：开发者菜单、直接打 Boss 的列表、试玩调参、试玩记录（--devshot）→ /tmp/dev_*.png
func snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/dev_%s.png" % n)
func wait(s: float) -> void:
	await get_tree().create_timer(s, true).timeout
func close() -> void:
	for o in get_tree().get_nodes_in_group("overlay"):
		o.close()
func _ready() -> void:
	G.meta.dev = true
	G.meta["log"] = []
	await wait(0.8)
	Dev._pick_route_boss(G.main.screen, "remilia"); await wait(0.6); await snap("boss"); close()
	Dev.open(G.main.screen); await wait(0.6); await snap("menu")
	G.meta["dev_spd"] = 8; G.meta["dev_hp"] = 5
	Dev.tune(G.main.screen); await wait(0.6); await snap("tune"); close()
	G.dev_god = true
	G.new_run("reimu", 3)
	G.main.goto("battle", {"kind": "boss", "boss": "wakasagi"})
	await wait(3.0)
	var b = G.main.screen
	b.pause(); await wait(0.6); await snap("pause"); b.unpause()
	b.hits = 1
	while is_instance_valid(b) and G.main.screen == b:
		if b.boss != null and not b.boss.dead and b.boss.pause <= 0.0:
			b.boss.hurt(300.0, b)
		await wait(0.05)
	print("LOG\n", "\n".join(G.meta.log))
	G.main.goto("codex"); G.main.screen.tab = 4; G.main.goto("codex"); await wait(0.6); await snap("log")
	get_tree().quit()
