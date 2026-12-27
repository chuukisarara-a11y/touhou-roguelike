extends Node
## 开发用：开发者菜单的「新内容一览」（--devtest）：每一样都点开看一眼，试玩前的那一局能找回来 → /tmp/dev/*.png
var bad := 0
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("DEVTEST 失败 ", s)
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func snap(n: String) -> void:
	RenderingServer.render_loop_enabled = true
	for i in 4:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/dev/%s.png" % n)
	RenderingServer.render_loop_enabled = false
func _ready() -> void:
	RenderingServer.render_loop_enabled = false
	run.call_deferred()

func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/dev")
	if FileAccess.file_exists(Dev.KEEP):
		DirAccess.remove_absolute(Dev.KEEP)
	G.new_run("mokou")   # 玩家自己的那一局
	G.run.money = 777
	G.main.goto("map")
	await wait(0.3)
	G.main.goto("title")
	await wait(0.3)
	var i := 0
	for t in Dev.TOUR:
		Dev.play(t[2])
		await wait(1.0)
		var w: String = t[2]
		var want := {"open": w.get_slice(":", 1), "go": w.get_slice(":", 1), "die": "battle", "cards": "battle", "night": "night", "boss": "talk", "way": "map", "char": "map"}
		var k := w.get_slice(":", 0)
		ok(not want.has(k) or G.main.screen_name == want[k], "%s 打开的是 %s" % [t[0], G.main.screen_name])
		if i % 3 == 0 or k in ["go", "extra", "night"]:
			await snap("%02d_%s" % [i, G.main.screen_name])
		i += 1
	G.main.goto("title")
	await wait(0.3)
	Dev.open(G.main.screen)
	await wait(0.5); await snap("menu")
	get_tree().call_group("overlay", "queue_free")
	await wait(0.2)
	Dev.tour(G.main.screen)
	await wait(0.5); await snap("tour")
	get_tree().call_group("overlay", "queue_free")
	await wait(0.2)
	Dev.systems(G.main.screen)
	await wait(0.5); await snap("systems")
	# 全部关掉：走三章地图，不应该再出现这些东西
	G.meta.dev = true
	G.meta["sys_off"] = G.SYSTEMS.keys()
	for s in 30:
		G.new_run("reimu")
		for c in 3:
			if c > 0:
				G.next_chapter()
			for n in G.run.map:
				ok(not n.type in ["ally", "fair"] and n.get("wx", "") == "" and not n.has("rd") and not n.has("au"), "关掉以后还有 %s" % [n])
			ok(G.run.quest_offer.is_empty(), "关掉以后还有委托")
	G.run["keeper"] = "tewi"
	for s in 20:
		ok(Keeper.pick() == "rinnosuke", "关掉以后还换人看店")
	ok(Duo.offer("yukari") == "" and ACard.drop({"kind": "elite"}) == "", "关掉以后还有助阵或能力卡")
	G.run.pos = 0
	G.main.goto("rest"); await wait(0.5); await snap("rest_off")
	G.main.goto("shop"); await wait(0.5); await snap("shop_off")
	G.meta["sys_off"] = []
	G.clear_run()
	Dev.restore()
	ok(G.load_run() and G.run.char == "mokou" and G.run.money == 777, "试玩前的那一局没有找回来")
	ok(not FileAccess.file_exists(Dev.KEEP), "找回以后备份还在")
	print("DEVTEST 完成，试了 %d 样，失败 %d" % [Dev.TOUR.size(), bad])
	get_tree().quit()
