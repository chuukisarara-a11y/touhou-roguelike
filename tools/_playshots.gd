extends Node
## 开发用：每章每种战斗用一套合理的构筑打几秒，截图看画面（--playshots --char=reimu [--ch=章] [--kit]）→ /tmp/ps_<角色>_<章>_<类型>.png
const SETS := [["amulet", "needle"], ["yinyang", "laser", "star"], ["knife", "ice", "pillar"], ["moon", "rift", "bat", "fire"]]
func _ready() -> void:
	var ch := "reimu"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--char="):
			ch = a.trim_prefix("--char=")
	G.bot = true
	G.dev_god = true
	await get_tree().create_timer(0.5).timeout
	for c in ([1, 2, 3, 4] if OS.get_cmdline_user_args().size() < 3 else [int(OS.get_cmdline_user_args()[2].trim_prefix("--ch="))]):
		for kd in ["battle", "elite", "boss"]:
			seed(c * 10 + 3)
			G.new_run(ch, 0, 1 if OS.get_cmdline_user_args().has("--kit") else 0)
			while G.run.chapter < c:
				G.next_chapter()
			G.run.floor = 5
			for w in SETS[c - 1]:
				if G.weapon(w) == null and G.run.weapons.size() < 4:
					G.run.weapons.append({"id": w, "lv": mini(3, c), "cd": 0.0, "br": 0})
			var cd: Dictionary = G.chap(c)
			var arg := {"kind": kd}
			if kd == "elite":
				arg["boss"] = cd.elites[0]
			G.main.goto("battle", arg)
			await get_tree().create_timer(9.0 if kd == "battle" else 11.0).timeout
			get_viewport().get_texture().get_image().save_png("/tmp/ps_%s_%d_%s.png" % [ch, c, kd])
	print("PLAYTEST 完成")
	get_tree().quit()
