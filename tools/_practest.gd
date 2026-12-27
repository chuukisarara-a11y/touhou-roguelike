extends Node
## 开发用：符卡练习与结算统计（--practest），截图到 /tmp/prac/；会检查练习不影响正在进行的一局
var t := 0.0
var step := 0
var steps := []
func shot(n: String) -> void:
	get_viewport().get_texture().get_image().save_png("/tmp/prac/%s.png" % n)
func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/prac")
	for k in Db.CHARS: G.meta.chars[k] = true
	for k in Db.BOSSES:
		for ph in Db.BOSSES[k].phases:
			if ph.name != "": G.meta.spells[k + ":" + ph.name] = {"try": 1, "cap": 0}
	steps = [
		[0.2, func(): G.main.start_run("mokou"); G.run.money = 777; G.main.goto("map")],
		[0.4, func(): G.main.goto("codex", {}); G.main.screen.tab = 3; G.main.goto("codex")],
		[0.5, func(): shot("list"); G.main.screen._practice("sanae", 2)],
		[0.5, func(): shot("pick"); G.main.start_practice("sanae", 2, "renko"); G.dev_god = true],
		[5.0, func(): shot("fight"); G.main.screen.pause()],
		[0.4, func(): pass],
		[0.1, func(): shot("pause"); G.main.screen.unpause(); G.main.screen.boss.hurt(1e9, G.main.screen)],
		[4.5, func(): shot("won"); print("PRAC 练习后 run 空=", G.run.is_empty(), " practice=", G.practice, " rec=", G.meta.spells["sanae:" + Db.BOSSES.sanae.phases[2].name]); print("PRAC 读档 ", G.load_run(), " 钱=", G.run.get("money"), " 角色=", G.run.get("char"))],
		[0.1, func(): G.dev_god = false; G.main.start_practice("rumia", 1, "reimu")],
		[2.6, func(): G.run.hearts = 1; G.main.screen._apply_hit()],
		[2.6, func(): shot("lost"); G.new_run("renko"); G.run["new_mobs"] = ["pill", "syringe", "mortar", "moonfly", "door"]; G.run["stats"] = {"dmg": {"twin_star": 5000.0, "star": 3000.0, "bomb": 1500.0, "burn": 400.0, "h_cross": 900.0, "meteor": 1200.0, "wall": 100.0, "orb": 60.0}, "hits": 7, "graze": 1234, "time": 1530.0}; G.main.goto("result", {"win": false})],
		[0.6, func(): shot("result"); G.run.stats["by"] = {"rumia": 4, "mouse": 2, "sakuya": 6, "kedama": 1}; G.main.screen._stats()],
		[0.6, func(): shot("stats"); get_tree().quit()]]
	process_mode = Node.PROCESS_MODE_ALWAYS
func _process(dt: float) -> void:
	t += dt
	if step < steps.size() and t >= steps[step][0]:
		t = 0.0
		step += 1
		steps[step - 1][1].call()
