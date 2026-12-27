extends Node
## 开发用：普通战斗会不会打不完（--stucktest，配 --headless --fixed-fps 60）。
## 一、「双子」只反复打倒其中一只，另一只也得走；二、有打不到也不走的小怪时，拖够时间它们会自己离开。
var bad := 0

func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("STUCKTEST 失败 " + s)

func note(_s: String) -> void:
	pass

func add_dmg(_d: Dictionary) -> void:
	pass

func _ready() -> void:
	await get_tree().create_timer(0.4).timeout
	G.bot = true
	G.dev_god = true
	seed(3)
	G.new_run("reimu")
	G.run.weapons = []
	for part in ["twin", "idle"]:
		G.run.pos = 0
		G.main.goto("battle", {"kind": "battle"})
		var b = G.main.screen
		b.mid = ""
		b.raid.id = ""
		b.waves = [[]]
		b.wave_i = 0
		b.wave_t = 0.0
		b.pending = []
		var a = null
		if part == "twin":
			a = b.enemies.spawn("m_twin", {"type": "hover", "tx": 50.0, "ty": 60.0, "stay": 8.0}, 1.0)
			b.enemies.spawn("m_twin", {"type": "hover", "tx": 130.0, "ty": 60.0, "stay": 8.0}, 1.0)
		else:
			a = b.enemies.spawn("m_twin", {"type": "raid", "x0": 60.0}, 1.0)   # 位置没人管，永远不走
			a.pos = Vector2(60, 60)
			a.max_hp = 1e9
			a.hp = 1e9
		var t := 0.0
		var kills := 0
		while t < 150.0 and G.main.screen == b and b.state == "play":
			await get_tree().process_frame
			t += get_process_delta_time()
			if part == "twin":
				for e in b.enemies.list.duplicate():
					if e != a and e.mphase == 1 and not e.dead:
						e.hurt(9999.0, b)
						kills += 1
		print("STUCKTEST %s 用了 %.0f 秒，打倒 %d 次，剩 %s" % [part, t, kills, "0" if G.main.screen != b else str(b.enemies.alive())])
		ok(t < 100.0, part + " 打不完")
	print("STUCKTEST 完成，失败 %d 条" % bad)
	get_tree().quit()
