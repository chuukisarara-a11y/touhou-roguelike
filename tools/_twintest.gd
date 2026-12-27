extends Node
## 开发用：成对的宝具逐对检查（--twintest；加 --snap 截图到 /tmp/twin/）
var bad := 0
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("TWINTEST 失败 ", s)

func _ready() -> void:
	run.call_deferred()

func val(key: String, b) -> float:
	match key:
		"dmg": return G.dmg_mult()
		"cd": return 1.0 / G.nuke_cd()
		"spell": return G.bomb_dmg()
		"charge": return b.graze_charge()
		"graze": return b.player.graze_radius()
	return Twins.total(key)

func run() -> void:
	var used := {}
	G.new_run("reimu")
	G.next_chapter()
	G.main.goto("battle", {"kind": "battle"})
	await get_tree().create_timer(0.5).timeout
	var b = G.main.screen
	for id in Twins.LIST:
		var t: Array = Twins.LIST[id]
		for r in [t[1], t[2]]:
			ok(Db.RELICS.has(r), id + " 没有这件宝具：" + r)
			ok(not used.has(r), r + " 出现在两对里")
			used[r] = true
		ok(Twins.KEYS.has(t[3]) and Twins.mate(t[1]) == t[2] and Twins.mate(t[2]) == t[1], id + " 配对不对")
		ok(not "%" in Twins.desc(id).replace("%d", "").trim_suffix("%"), id + " 说明没填好：" + Twins.desc(id))
		G.run.relics = [t[1]]
		ok(not Twins.active(id) and Twins.hint(t[2]) != "" and Twins.hint(t[1]) == "", id + " 只有一件时不对")
		G.run.relics = [t[1], t[2]]
		var full := val(t[3], b)
		ok(Twins.active(id) and is_equal_approx(Twins.total(t[3]), t[4]), id + " 没有凑成")
		ok(full > 0.0, id + " 加成是 0")
		print("%s　%s + %s　%s" % [t[0], Db.RELICS[t[1]].name, Db.RELICS[t[2]].name, Twins.desc(id)])
	# 能凑成一对的更容易出现
	var n := [0, 0]
	for k in 2:
		G.run.relics = ["saisen"] if k == 1 else ["dango"]
		for i in 20000:
			if G.roll_relic() == "gohei":
				n[k] += 1
	ok(n[1] > n[0] * 1.5, "没有更容易出现 %s" % [n])
	# 钱：打赢一场多给；直接通过的不给
	for sk in [false, true]:
		G.run.relics = ["saisen", "gohei"]
		G.run.money = 0
		G.main.battle_done({"kind": "battle", "no_hit": false, "earned": 0, "skipped": sk})
		ok(G.run.money == (0 if sk else 12), "钱不对 %d" % G.run.money)
	# 商店折扣
	G.main.goto("shop", {})
	await get_tree().process_frame
	G.run.relics = ["member"]
	var d0: float = G.main.screen._disc()
	G.run.relics = ["member", "interest"]
	ok(is_equal_approx(G.main.screen._disc(), d0 * 0.9), "折扣不对")
	if "--snap" in OS.get_cmdline_user_args():
		await snaps()
	print("TWINTEST 完成，失败 %d 条" % bad)
	get_tree().quit()

func snap(n: String) -> void:
	await get_tree().create_timer(0.7).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/twin/%s.png" % n)

func snaps() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/twin")
	G.run.relics = ["saisen", "dagger", "peach", "keystone", "redtea", "laevatein"]
	G.main.goto("chest")
	await get_tree().process_frame
	G.main.screen._open(["gohei", "bullet_time", "tea"], "")
	await snap("chest")
	G.main.goto("map")
	await get_tree().process_frame
	G.add_relic("gohei")
	await snap("toast")
	Bag.open(G.main.screen)
	await get_tree().process_frame
	await snap("bag")
	Bag.detail(G.main.screen, "relic", "gohei")
	await snap("detail")
	G.main.goto("title")
	UI.tutorial(G.main.screen, 5, Callable(), true)
	await snap("tut")
	G.run.relics = Twins.LIST.values().map(func(t): return t[1])
	G.main.goto("shop", {})
	await get_tree().process_frame
	G.main.screen.tab = 1
	G.main.screen._show()
	await snap("shop")
