extends Node
## 开发用：真人版机器人打一场，每隔一小段时间截一张，看画面和节奏（--film --char= --ch=章 --kind=battle/elite/boss --n=张数 --gap=秒 [--from=秒] [--seed=] [--way=moon] [--mid=lily] [--w=攻符,攻符 --lv=3] [--left] [--wav=录音秒数]）→ /tmp/film/NN.png
func _ready() -> void:
	var o := {"char": "reimu", "ch": "1", "kind": "battle", "n": "24", "gap": "0.5", "from": "2", "seed": "5"}
	for a in OS.get_cmdline_user_args():
		if a.contains("="):
			o[a.trim_prefix("--").get_slice("=", 0)] = a.get_slice("=", 1)
	var dir: String = o.get("dir", "/tmp/film")   # --dir=别的目录：几个一起跑
	DirAccess.make_dir_recursive_absolute(dir)
	G.bot = true
	G.dev_god = true
	await get_tree().create_timer(0.4).timeout
	seed(int(o.seed))
	G.rng.seed = int(o.seed)
	G.new_run(o.char)
	while G.run.chapter < int(o.ch):
		G.next_chapter()
		G.run.weapons.append({"id": ["star", "needle", "yinyang"][G.run.chapter - 2], "lv": 2, "cd": 0.0})
	if o.has("w"):   # --w=fire,bat_swarm：换成这几张攻符
		G.run.weapons = []
		for w in o.w.split(","):
			G.run.weapons.append({"id": w, "lv": int(o.get("lv", "3")), "cd": 0.0})
	if o.has("way"):   # --way=moon：第三章走月都
		G.run["way"] = o.way
	if "--left" in OS.get_cmdline_user_args():   # 左手布局
		G.meta.settings["left"] = true
	G.run.floor = 5
	G.main.goto("battle", {"kind": o.kind, "boss": o.get("boss", G.chap(int(o.ch)).elites[0])} if o.kind == "elite" or o.has("boss") else {"kind": o.kind})
	RenderingServer.render_loop_enabled = false
	await get_tree().create_timer(float(o.from)).timeout
	if o.has("wav"):   # --wav=秒：把这段时间的声音录成 /tmp/film/out.wav，用来看音量
		G.meta.settings.bgm = 0; Au.apply_volume()
		var rec := AudioEffectRecord.new()
		AudioServer.add_bus_effect(0, rec)
		rec.set_recording_active(true)
		await get_tree().create_timer(float(o.wav)).timeout
		rec.set_recording_active(false)
		rec.get_recording().save_to_wav("/tmp/film/out.wav")
	for i in int(o.n):
		RenderingServer.render_loop_enabled = false   # 不截图的时候不画，快很多
		await get_tree().create_timer(float(o.gap)).timeout
		RenderingServer.render_loop_enabled = true
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(dir + "/%02d.png" % i)
	print("FILMTEST 完成 ", G.main.screen_name)
	get_tree().quit()
