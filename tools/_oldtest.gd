extends Node
## 开发用：读旧版本的存档（--oldtest --dir=/tmp/olds）：目录里放 版本.meta 和 版本_编号_角色_画面.run，
## 逐个读进来，走一遍 原画面 → 地图 → 战斗 → 商店 → 神社 → 奖励 → 结算，看有没有脚本错误。旧存档用旧版本自己跑出来。
func _ready() -> void:
	RenderingServer.render_loop_enabled = false
	run.call_deferred()
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func run() -> void:
	var dir := "/tmp/olds"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--dir="):
			dir = a.substr(6)
	var n := 0
	var bad := 0
	for f in DirAccess.get_files_at(dir):
		if not f.ends_with(".run"):
			continue
		var ver: String = f.get_slice("_", 0)
		DirAccess.copy_absolute("%s/%s.meta" % [dir, ver], G.META_PATH)
		DirAccess.copy_absolute(dir + "/" + f, G.RUN_PATH)
		G.load_meta()
		if not G.load_run():
			bad += 1
			print("OLDTEST 失败 读不出来 ", f)
			continue
		n += 1
		print("OLDTEST > ", f, " ", G.resume.screen)
		G.main.goto(G.resume.screen, G.resume.arg)
		await wait(0.6)
		for s in [["map", {}], ["battle", {"kind": "battle"}], ["shop", {}], ["rest", {}], ["chest", {}], ["fair", {}], ["event", {}], ["reward", {"kind": "elite", "no_hit": false, "earned": 10}], ["battle", {"kind": "boss"}], ["result", {"win": n % 2 == 0}], ["codex", {}], ["title", {}]]:
			if not G.run.has("char"):
				break
			G.main.goto(s[0], s[1])
			await wait(1.2 if s[0] == "battle" else 0.15)
	print("OLDTEST 完成，读了 %d 份，读不出来 %d 份" % [n, bad])
	get_tree().quit()
