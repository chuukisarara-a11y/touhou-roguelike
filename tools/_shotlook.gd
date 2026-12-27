extends Node
## 开发用：每张攻符单独打几秒，敌弹关掉，看它自己长什么样、会不会被当成敌弹（--shotlook [--w=fire,bat] [--part=0/2]）→ /tmp/look/<攻符>.png
func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/look")
	G.bot = true
	G.dev_god = true
	var ids: Array = Db.WEAPONS.keys()
	var part := [0, 1]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--w="):
			ids = Array(a.trim_prefix("--w=").split(","))
		elif a.begins_with("--part="):
			part = [int(a.get_slice("=", 1).get_slice("/", 0)), int(a.get_slice("/", 1))]
	await get_tree().create_timer(0.4).timeout
	for i in ids.size():
		if i % part[1] != part[0]:
			continue
		seed(7)
		G.new_run("renko" if ids[i] == "twin_star" else "reimu")
		G.next_chapter()
		G.run.weapons = [{"id": ids[i], "lv": 3 if ids[i].contains("_") == false else 2, "cd": 0.0}]
		G.run.floor = 5
		G.main.goto("battle", {"kind": "battle"})
		RenderingServer.render_loop_enabled = false
		var t := 0.0
		while t < 9.0:
			await get_tree().process_frame
			t += get_process_delta_time()
			if G.main.screen_name == "battle" and G.main.screen.get("bullets") != null:
				G.main.screen.bullets.list.clear()
		RenderingServer.render_loop_enabled = true
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/tmp/look/%s.png" % ids[i])
	print("SHOTLOOK 完成")
	get_tree().quit()
