extends Node
## 开发用：看店的人（--shoptest）：七位老板 × 六个角色，招呼放得下、规矩真的生效、当铺能当 → /tmp/shop/*.png
var bad := 0
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("SHOPTEST 失败 ", s)
func snap(n: String) -> void:
	await get_tree().create_timer(0.6).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/shop/%s.png" % n)
func _ready() -> void:
	run.call_deferred()

func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/shop")
	for id in Keeper.LIST:
		var d: Dictionary = Keeper.LIST[id]
		ok(ResourceLoader.exists("res://assets/sprites/%s.png" % d.tex), "没有 %s 的图" % id)
		for ch in Db.CHARS:
			ok(d.by.has(ch), "%s 没有对 %s 的招呼" % [id, ch])
			for g in d.greet + d.by.get(ch, []):
				var h := UI.text_h("「%s」" % g, G.FIELD_W - 42.0, 10)
				ok(h <= 33.0, "%s 的招呼太长 %.0f：%s" % [id, h, g])
	for id in Keeper.LIST:
		ok(UI.text_h(Keeper.LIST[id].rule, G.FIELD_W, 10) <= 18.0, "%s 的规矩太长" % id)
	# 真的走到每一家：让挑人的随机一直换，直到遇见
	var met := {}
	for i in 200:
		if met.size() >= 7:
			break
		G.new_run(Db.CHARS.keys()[i % 6])
		G.run.money = 900
		G.run["keeper"] = "rinnosuke" if i > 0 else ""
		if i == 0:
			G.run.erase("keeper")
		G.add_relic(G.roll_relic(0, 0)); G.add_relic(G.roll_relic(1, 1))
		G.main.goto("shop")
		var sc = G.main.screen
		if i == 0:
			ok(sc.who == "rinnosuke", "第一家不是香霖堂")
		if met.has(sc.who):
			continue
		met[sc.who] = true
		await snap("%s_0" % sc.who)
		var n := func(t: int, k: String) -> int: return sc.items.filter(func(it): return it.tab == t and (k == "" or it.card[0] == k)).size()
		ok(sc.items.filter(func(it): return it.get("sale", false)).size() == 1, "特价不是一件")
		match sc.who:
			"nazrin": ok(n.call(1, "") == 5, "娜兹玲的宝具 %d 件" % n.call(1, ""))
			"kosuzu": ok(n.call(1, "") == 1, "小铃的宝具 %d 件" % n.call(1, ""))
			"chimata":
				ok(n.call(2, "acard") == 4, "千亦的能力卡 %d 张" % n.call(2, "acard"))
				sc.tab = 2; sc._show(); await snap("chimata_2")
			"mamizou":
				sc.tab = 2; sc._show(); await snap("mamizou_2")
				var p: Array = sc.items.filter(func(it): return it.price < 0)
				ok(not p.is_empty(), "当铺没有可以当的")
				if not p.is_empty():
					sc._detail(p[0]); await snap("mamizou_3")
					var m0: int = G.run.money
					var r0: int = G.run.relics.size()
					sc._buy(p[0])
					ok(G.run.money > m0 and G.run.relics.size() == r0 - 1 and not G.run.relics.has(p[0].card[1]), "当掉以后不对")
		var m1: int = G.run.money
		var buy: Array = sc.items.filter(func(it): return it.tab == 1 and it.price > 0)
		if not buy.is_empty():
			sc._buy(buy[0])
			ok(G.run.money == m1 - buy[0].price and G.run.relics.has(buy[0].card[1]), "买宝具不对")
		ok(sc.items.all(func(it): return it.price != 0), "有不要钱的")
		Keeper.bought(sc.who)
	ok(met.size() == 7, "只遇见 %s" % [met.keys()])
	ok(G.meta.ach.get("shop_all", false), "没有给成就")
	print("SHOPTEST 完成，失败 %d" % bad)
	get_tree().quit()
