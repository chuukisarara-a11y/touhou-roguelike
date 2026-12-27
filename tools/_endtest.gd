extends Node
## 开发用：结局收集（--endtest）。检查每个角色每个结局的正文和插图、记录和成就，截图 /tmp/end/*.png
var bad := 0

func ok(c: bool, t: String) -> void:
	if not c:
		bad += 1
		print("ENDTEST 失败 ", t)

func snap(n: String) -> void:
	await get_tree().create_timer(0.7).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/end/%s.png" % n)

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/end")
	await get_tree().create_timer(0.6).timeout
	var texts := {}
	for c in Db.CHARS:
		for e in Endings.LIST:
			var s := Endings.text(c, e[0])
			ok(s.length() > 15 and not texts.has(s), "正文重复或太短 %s %s" % [c, e[0]])
			texts[s] = true
			ok(ResourceLoader.exists("res://assets/sprites/%s.png" % Endings.pic(c, e[0])), "没有插图 " + Endings.pic(c, e[0]))
	G.meta["ends"] = {}
	for k in ["ends10", "ends7"]:
		G.meta.ach.erase(k)
	var ways := [["", false, false], ["", true, false], ["moon", false, false], ["beast", false, false], ["", false, true], ["back", true, true], ["castle", false, true]]
	for i in 7:
		G.new_run("reimu")
		G.run.chapter = 4 if ways[i][2] else 3
		G.run["way"] = ways[i][0]
		G.run["alt_boss"] = ways[i][1]
		ok(Endings.of_run(ways[i][2]) == Endings.LIST[i][0], "应该是 %s，得到 %s" % [Endings.LIST[i][0], Endings.of_run(ways[i][2])])
		G.main.goto("result", {"win": true, "true_end": ways[i][2]})
		ok(G.main.screen.new_end and Endings.seen("reimu", Endings.LIST[i][0]), "没有记下 " + Endings.LIST[i][0])
		if i in [0, 6]:
			await snap("result_%d" % i)
	ok(G.meta.ach.has("ends7") and not G.meta.ach.has("ends10"), "七种结局的成就")
	G.main.goto("result", {"win": true, "true_end": true})
	ok(not G.main.screen.new_end and Endings.total() == 7, "同一个结局记了两次")
	G.main.goto("result", {"win": false})
	ok(Endings.total() == 7, "输了也记了结局")
	G.new_extra("marisa", 0, "extra4")
	G.run["stats"] = {"time": 312.0, "hits": 4}
	G.main.goto("result", {"win": true})
	ok(Endings.seen("marisa", "extra4"), "Extra 关没有记")
	G.new_rush("marisa", 0)
	G.run["stats"] = {"time": 312.0, "hits": 4}
	G.main.goto("result", {"win": true})
	ok(Endings.total() == 8, "普通连战不该有结局")
	await snap("rush")
	G.clear_run()
	G.main.goto("chars", {"tab": 1})
	G.main.screen._sc.scroll_by(-9999.0)
	await snap("tab")
	G.main.screen._pick_end()
	await snap("list")
	G.main.screen._show_end("reimu", Endings.LIST[6])
	await snap("one")
	print("ENDTEST 完成，失败 %d 条" % bad)
	get_tree().quit()
