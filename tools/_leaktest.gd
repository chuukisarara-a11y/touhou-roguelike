extends Node
## 开发用：反复进出各个界面和战斗，看内存、节点会不会越积越多，顺便量每个界面打开要多久（--leaktest [--rounds=6]）
const STOPS := [["title", {}], ["map", {}], ["battle", {"kind": "battle"}], ["reward", {"kind": "battle", "no_hit": false, "earned": 10}], ["shop", {}], ["event", {}], ["rest", {}], ["chest", {}],
	["battle", {"kind": "elite", "boss": "", "ch_elite": true}], ["talk", {"kind": "boss"}], ["battle", {"kind": "boss"}], ["codex", {}], ["chars", {}], ["gallery", {}], ["photos", {}], ["result", {"win": true}]]
var open_ms := {}

func _ready() -> void:
	run.call_deferred()

func snap(tag: String) -> void:
	print("LEAK %-8s 内存 %.1f MB  对象 %d  节点 %d  游离节点 %d  资源 %d" % [tag, Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, Performance.get_monitor(Performance.OBJECT_COUNT),
		Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)])

func run() -> void:
	var rounds := 6
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--rounds="):
			rounds = int(a.substr(9))
	var keep := G.export_code()   # 会走到结算，做完把本机存档放回去
	G.dev_god = true
	var chars := Db.CHARS.keys()
	for r in rounds:
		var ch: String = chars[r % chars.size()] if "--mix" in OS.get_cmdline_user_args() else "reimu"
		for c in 4:
			G.new_run(ch)
			while G.run.chapter < c + 1:
				G.next_chapter()
			G.run.pos = 0
			for st in STOPS:
				var arg: Dictionary = st[1].duplicate()
				if arg.has("boss"):
					arg.boss = G.chap(c + 1).elites[0]
				elif arg.get("kind", "") == "boss":
					arg["boss"] = G.boss_id() if G.has_method("boss_id") else Db.CHAPTERS[c + 1].boss
				if G.run.is_empty() and st[0] != "title":
					G.new_run(ch)
				var t0 := Time.get_ticks_usec()
				G.main.goto(st[0], arg)
				await get_tree().process_frame
				var ms := (Time.get_ticks_usec() - t0) / 1000.0
				var k: String = st[0] + (" " + arg.kind if arg.has("kind") else "")
				var o: Array = open_ms.get_or_add(k, [])
				o.append(ms)
				await get_tree().create_timer(4.0 if st[0] == "battle" else 0.4).timeout
				if st[0] == "result":
					G.run = {}
		G.main.goto("title")
		await get_tree().create_timer(1.5).timeout
		snap("第 %d 轮" % (r + 1))
	for k in open_ms:
		var o: Array = open_ms[k]
		var first: float = o[0]
		var rest := o.slice(o.size() / 2)
		print("OPEN %-16s 第一次 %.0f ms  之后平均 %.0f ms  最慢 %.0f ms" % [k, first, rest.reduce(func(a, b): return a + b, 0.0) / rest.size(), o.max()])
	G.import_code(keep)
	get_tree().quit()
