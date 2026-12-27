extends Node
## 开发用：偶遇界面、每位同行者的战斗表现、道别（--allytest [--only=cirno]）→ /tmp/ally/*.png
var bad := 0
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("ALLYTEST 失败 ", s)
func snap(n: String) -> void:
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("/tmp/ally/%s.png" % n)
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func _ready() -> void:
	run.call_deferred()
func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/ally")
	G.dev_god = true
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.trim_prefix("--only=")
	for ch in Db.CHARS:
		for c in [1, 2, 3, 4]:
			G.new_run(ch)
			while G.run.chapter < c:
				G.next_chapter()
			ok(Allies.pool().size() >= 4, "%s 第 %d 章能遇到的人太少 %s" % [ch, c, Allies.pool()])
			ok(not Allies.pool().has(ch), "%s 遇到了自己" % ch)
	for id in Allies.LIST:
		if only != "" and not id in only.split(","):
			continue
		G.new_run("renko" if id in ["marisa", "mokou"] else "marisa")
		G.next_chapter()
		G.run.pos = 0
		G.run.weapons = [{"id": "star", "lv": 1, "cd": 0.0}]
		Allies.take(id)
		G.main.goto("battle", {"kind": "battle"})
		var b = G.main.screen
		b.ally.sk = 5.0
		await wait(1.2); await snap(id + "_0")
		var t := 0.0
		b.ally.sk = minf(b.ally.sk, 2.2)
		var got := false
		while t < 11.0 and not got:   # 等她使出本事的那一下
			await get_tree().process_frame
			t += get_process_delta_time()
			b.player.position.x = 100.0 + 50.0 * sin(t)
			got = b.ally.pulse > 0.15 and t > 2.0
		await wait(0.12 if id != "marisa" else 0.6); await snap(id + "_1")
		ok(id in ["tewi", "sanae", "mokou"] or got, "%s 没有使出本事" % id)
		var more := 0.0
		while b._dmg.get("ally", 0.0) <= 0.0 and more < 5.0 and is_instance_valid(b):   # 敌人刚好都不在正上方：跟到敌人下面再等一会儿
			await get_tree().process_frame
			more += get_process_delta_time()
			if not b.enemies.list.is_empty():
				b.player.position.x = clampf(b.enemies.list[0].pos.x, 10.0, G.FIELD_W - 10.0)
		ok(b._dmg.get("ally", 0.0) > 0.0, "%s 没有造成伤害" % id)
		b.state = "play"
		b.ally.say_t = 0.0
		var n0: int = b.shots.list.size()
		b.ally.assist(2)
		ok(b.ally.say != "" and b.ally.say_t > 1.0, "%s 没有报合作符卡" % id)
		print("  合作符卡 ", b.ally.say)
		await wait(0.25); await snap(id + "_2")
		ok(id != "sanae" or G.run.shield == 1, "早苗没有给护身结界")
		print("ALLYTEST ", id, " 伤害 ", int(b._dmg.get("ally", 0.0)), " / ", t)
	G.new_run("reimu")
	G.run.pos = 0
	G.main.goto("ally"); await wait(1.6); await snap("ui")
	G.main.screen._take("aya"); await wait(1.6); await snap("ui_join")
	G.main.screen._go(); await wait(1.6); await snap("gift"); G.main.goto("map"); await wait(1.6); await snap("map")
	ok(G.main.screen_name == "map" and G.run.ally.n == 3, "同行后没有回到地图")
	G.main.goto("battle", {"kind": "elite", "boss": "aya"})
	ok(G.main.screen.ally == null and G.run.ally.get("rest", false), "对手是她自己时应该旁观")
	Allies.after_battle()
	ok(G.run.ally.n == 3, "旁观的那场不算")
	for i in 3:
		Allies.after_battle()
	ok(not G.run.has("ally") and G.run.ally_bye == "aya", "三场后道别")
	G.main.goto("map"); await wait(1.6); await snap("bye")
	for x in [["mokou", "kaguya"], ["aya", "suika"], ["sanae", "okina"]]:
		G.new_run("reimu")
		Allies.take(x[0])
		G.main.goto("talk", {"boss": x[1], "kind": "boss"})
		var s = G.main.screen
		while s.idx < s.lines.size() - (Allies.CHAT[x[0]][x[1]].size() - (0 if Allies.CHAT[x[0]][x[1]][0][0] == "ally" else 1)):
			s._text.visible_ratio = 1.0
			s._advance()
			await get_tree().process_frame
		await wait(1.0); await snap("talk_" + x[0])
	print("ALLYTEST 失败 %d 条" % bad)
	get_tree().quit()
