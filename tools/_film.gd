extends Node
## 开发用：真人版机器人打一场，每隔一小段时间截一张，看画面和节奏（--film --char= --ch=章 --kind=battle/elite/boss --n=张数 --gap=秒 [--from=秒] [--seed=] [--way=moon] [--mid=lily]）→ /tmp/film/NN.png
func _ready() -> void:
	var o := {"char": "reimu", "ch": "1", "kind": "battle", "n": "24", "gap": "0.5", "from": "2", "seed": "5"}
	for a in OS.get_cmdline_user_args():
		if a.contains("="):
			o[a.trim_prefix("--").get_slice("=", 0)] = a.get_slice("=", 1)
	DirAccess.make_dir_recursive_absolute("/tmp/film")
	G.bot = true
	G.dev_god = true
	await get_tree().create_timer(0.4).timeout
	seed(int(o.seed))
	G.rng.seed = int(o.seed)
	G.new_run(o.char)
	while G.run.chapter < int(o.ch):
		G.next_chapter()
		G.run.weapons.append({"id": ["star", "needle", "yinyang"][G.run.chapter - 2], "lv": 2, "cd": 0.0})
	if o.has("way"):   # --way=moon：第三章走月都
		G.run["way"] = o.way
	G.run.floor = 5
	G.main.goto("battle", {"kind": o.kind, "boss": o.get("boss", G.chap(int(o.ch)).elites[0])} if o.kind == "elite" or o.has("boss") else {"kind": o.kind})
	await get_tree().create_timer(float(o.from)).timeout
	for i in int(o.n):
		await get_tree().create_timer(float(o.gap)).timeout
		get_viewport().get_texture().get_image().save_png("/tmp/film/%02d.png" % i)
	print("FILMTEST 完成 ", G.main.screen_name)
	get_tree().quit()
