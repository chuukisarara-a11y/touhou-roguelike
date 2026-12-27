extends Node
## 开发用：换装（--outfittest）：解锁条件、没解锁不能穿、存档里有、标题／选人／衣柜／对话／战斗截图 → /tmp/outfit/*.png
var bad := 0
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("OUTFITTEST 失败 ", s)
func snap(n: String) -> void:
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/outfit/%s.png" % n)
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func _ready() -> void:
	run.call_deferred()

func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/outfit")
	G.meta.dev = false
	for k in ["extra", "extra2", "extra3", "extra4", "extra5", "extra6", "night", "outfit", "easy_win"]:
		G.meta.erase(k)
	for ch in Db.CHARS:
		ok(Outfit.LIST.has(ch) and Outfit.LIST[ch].size() == 4, ch + " 没有四套")
		G.meta.chars[ch] = true
		G.meta.asc[ch] = 0
		for i in 4:
			for kind in ["c_", "p_"]:
				ok(ResourceLoader.exists("res://assets/sprites/%s.png" % Outfit.tex(kind, ch, i)), "没有图 " + Outfit.tex(kind, ch, i))
			ok(Outfit.open(ch, i) == (i == 0), "%s 第 %d 套一开始就开了" % [ch, i])
	Outfit.wear("reimu", 2)
	ok(Outfit.on("reimu") == 0 and Outfit.tex("c_", "reimu") == "c_reimu", "没解锁也能穿")
	G.meta.asc["reimu"] = 1
	ok(Outfit.open("reimu", 1) and not Outfit.open("reimu", 2), "通关一次")
	G.meta.asc["reimu"] = 3
	ok(Outfit.on("reimu") == 2, "异变 3")
	G.meta["extra2"] = {"marisa": {"i": 3, "time": 1.0, "hits": 0}, "reimu": {"i": 2, "time": 1.0, "hits": 0}}
	G.meta["night"] = {"mokou": 21, "renko": 14}
	ok(Outfit.open("marisa", 3) and not Outfit.open("reimu", 3) and Outfit.open("mokou", 3) and not Outfit.open("renko", 3), "第三套")
	ok(Outfit.total() == 4, "一共 %d 套" % Outfit.total())
	var said := 0
	for ch in Outfit.TALK:
		var can := []   # 这个角色一局里碰得到的对手
		for c in range(1, 5):
			for cc in [Db.CHARS[ch].get("route", {}).get(c, Db.CHAPTERS[c])] + Db.WAYS.get(c, {}).values():
				can.append_array(cc.get("elites", Db.CHAPTERS[c].elites) + [cc.get("boss", Db.CHAPTERS[c].boss), cc.get("boss2", Db.CHAPTERS[c].get("boss2", ""))])
		for i in Outfit.TALK[ch]:
			for bs in Outfit.TALK[ch][i]:
				said += 1
				ok(can.has(bs), "%s 碰不到 %s" % [ch, bs])
	print("OUTFITTEST 对话 %d 段" % said)
	G.main.goto("chars")
	await wait(1.0)
	await snap("chars")
	G.main.screen._wardrobe("reimu")
	await wait(0.6)
	await snap("locked")
	G.meta.dev = true
	for ch in Db.CHARS:
		for o in get_tree().get_nodes_in_group("overlay"):
			o.close()
		Outfit.wear(ch, 3)
		G.main.goto("chars")
		await wait(0.5)
		G.main.screen._wardrobe(ch)
		await wait(0.5)
		await snap("w_" + ch)
	var i := 0
	for ch in Db.CHARS:
		i += 1
		Outfit.wear(ch, 1 + i % 3)
		G.main.start_run(ch, 0, {}, 0)
		await wait(0.3)
		G.main.goto("talk", {"kind": "boss", "boss": Outfit.TALK[ch][1 + i % 3].keys()[0]})
		await wait(1.0)
		await snap("talk_" + ch)
		G.main.goto("battle", {"kind": "battle"})
		await wait(3.0)
		var pl: Sprite2D = G.main.screen.player._sprite
		ok(pl.texture == G.tex("c_%s_%d" % [ch, 1 + i % 3]), ch + " 局内没换")
		await snap("b_" + ch)
	G.main.goto("title")
	await wait(1.0)
	await snap("title")
	print("OUTFITTEST 完成，失败 %d 条" % bad)
	get_tree().quit()
