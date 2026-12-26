extends Node
## 开发用：道中乱入的进场、打倒、时间到（--midtest [--only=lily]）→ /tmp/mid/*.png；顺便查名单和台词齐不齐
var bad := 0
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("MIDTEST 失败 ", s)
func snap(n: String) -> void:
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("/tmp/mid/%s.png" % n)
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func _ready() -> void:
	run.call_deferred()

func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/mid")
	G.dev_god = true
	var pool := []
	for k in Mids.POOL:
		pool += Mids.POOL[k]
	for id in Mids.LINES:
		ok(pool.has(id), "%s 没有出场的章" % id)
		ok(Db.BOSSES.has(id) and Db.BOSSES[id].has("mid"), "%s 不在 BOSSES 里" % id)
		ok(ResourceLoader.exists("res://assets/sprites/p_%s.png" % id), "%s 没有立绘" % id)
		for ph in Db.BOSSES[id].phases:
			ok(SpellsMid.IDS.has(ph.pat), "弹幕 %s 没登记" % ph.pat)
	for id in pool:
		ok(Mids.LINES.has(id), "%s 没有台词" % id)
	# 抽人：前两层不来，一局里不重复
	var cnt := 0
	for i in 200:
		G.new_run("reimu")
		for c in 4:
			for f in [1, 2, 3, 5, 6, 7]:
				G.run.floor = f
				var w := Mids.roll()
				ok(w == "" or f >= 3, "第 %d 层就来了" % f)
				cnt += int(w != "")
			if c < 3:
				G.next_chapter()
		var s: Array = G.run.get("mids", [])
		for x in s:
			ok(s.count(x) == 1, "同一局来了两次 " + x)
	print("MIDTEST 平均每局（每章 4 场）来 %.1f 次" % (cnt / 200.0))
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.trim_prefix("--only=")
	for id in Mids.LINES:
		if only != "" and id != only:
			continue
		G.new_run(Db.CHARS.keys()[Mids.LINES.keys().find(id) % 5])
		for i in range(1, Mids.chapter(id)[0]):
			G.next_chapter()
		G.run.floor = 5
		G.run.weapons = [{"id": "needle", "lv": 1, "cd": 0.0}]
		for way in ["win", "bye"]:
			G.main.goto("battle", {"kind": "battle"})
			var b = G.main.screen
			b.mid = id
			b.waves = [[{"t": 0.2, "boss": id}]]
			b.wave_i = -1
			b._next_wave()
			await wait(1.6)
			if way == "win": await snap(id + "_in")
			await wait(2.0)
			var m0: int = G.run.money
			if way == "win":
				b.boss.hp = 0.01
				b.boss.hurt(1.0, b)
				ok(G.run.money >= m0 + Mids.COINS * G.run.chapter, id + " 没给钱")
			else:
				b.boss.spell_t = 29.9
				await wait(0.5)
				ok(G.run.money < m0 + Mids.COINS * G.run.chapter, id + " 时间到也给了钱")
			await wait(0.6)
			ok(b.state == "won", id + " 没有结束：" + way)
			await snap(id + "_" + way)
			await wait(3.4)
			ok(G.main.screen != b, id + " 打完没有离开战斗")
	print("MIDTEST 完成，%d 处失败" % bad)
	get_tree().quit()
