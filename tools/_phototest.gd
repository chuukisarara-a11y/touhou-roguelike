extends Node
## 文花帖：--phototest 截图（/tmp/photo/）；--phototest --bench=N [--page=3] --human：不截图，每张让机器人拍 N 次，看成功率和被弹
var bad := 0

func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout

func snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/photo/%s.png" % n)

func _arg(k: String, d: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % k):
			return a.get_slice("=", 1)
	return d

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/photo")
	await wait(0.5)
	process_mode = PROCESS_MODE_ALWAYS
	var n := int(_arg("bench", "0"))
	if n > 0:
		await _bench(n)
		return
	G.meta["photos"] = {}
	load("res://scripts/screens/chars.gd").tab = 1
	G.main.goto("chars"); await wait(1.4)
	G.main.screen._sc.content.position.y = -240.0; await wait(0.3); await snap("menu")
	G.main.goto("photos"); await wait(1.6); await snap("help")
	for x in [[0, 0], [0, 2], [6, 2], [11, 2]] if _arg("only", "") == "" else [[int(_arg("only", "")), 2]]:
		G.main.start_photo(x[0], x[1])
		G.bot = true
		G.dev_god = true
		Engine.time_scale = 2.5
		var b = G.main.screen
		var t := 0.0
		while is_instance_valid(b) and b.trial.shots.is_empty() and t < 40.0:
			await wait(0.1); t += 0.1
		Engine.time_scale = 1.0
		await snap("shot_%d%d" % x)
		Engine.time_scale = 2.5
		G.bot = false
		while is_instance_valid(b) and G.main.screen == b and t < 90.0:
			G.bot = b.state == "play"
			await wait(0.1); t += 0.1
		G.dev_god = false
		Engine.time_scale = 1.0
		if G.main.screen_name != "photos":
			bad += 1
			print("  没回到相册：", x)
		await wait(1.6); await snap("done_%d%d" % x)
	load("res://scripts/screens/photos.gd").page = 0
	G.main.goto("photos"); await wait(1.6); await snap("album")
	G.main.start_photo(0, 1); await wait(1.5)
	for i in PhotoShoot.HEARTS:
		G.main.screen.player.invuln = 0.0
		G.main.screen.player_hit()
	await wait(3.6); await snap("fail")
	if G.main.screen_name != "photos" or not G.practice.is_empty():
		bad += 1
		print("  失败后没回到相册")
	print("PHOTOTEST 失败 %d 条" % bad)
	get_tree().quit()

func _bench(n: int) -> void:
	G.bot = true
	for p in Photos.PAGES.size():
		if _arg("page", str(p + 1)) != str(p + 1):
			continue
		for i in 5:
			if _arg("only", Photos.key(p, i)) != Photos.key(p, i):
				continue
			var ok := 0; var t := 0.0; var h := 0.0; var s := 0.0; var got := 0.0
			for k in n:
				G.main.start_photo(p, i)
				var b = G.main.screen
				while b.state == "play":
					await get_tree().process_frame
				ok += 1 if b.state == "won" else 0
				t += b.trial._t; h += b.hits; s += b.trial.total; got += b.trial.shots.size()
			print("PHOTOBENCH 第%d页 %s %s 成功 %d/%d 张数 %.1f/%d 用时 %.0f 被弹 %.1f 分 %.0f" % [p + 1, Photos.who(p, i), Photos.key(p, i), ok, n, got / n, Photos.PAGES[p].need, t / n, h / n, s / n])
	get_tree().quit()
