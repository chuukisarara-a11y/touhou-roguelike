extends Node
## 开发用：每个角色在每个界面存档、清空、读档，再继续；另外导出 / 导入存档码（--savetest）
func _ready() -> void:
	run.call_deferred()
func run() -> void:
	var bad := 0
	var n := 0
	for ch in Db.CHARS:
		for sc in [["map", {}], ["battle", {"kind": "battle"}], ["battle", {"kind": "boss", "boss": Db.CHARS[ch].route.get(1, {}).get("boss", Db.CHAPTERS[1].boss)}], ["talk", {"boss": Db.CHARS[ch].route.get(1, {}).get("boss", Db.CHAPTERS[1].boss), "kind": "boss"}], ["rest", {}], ["chest", {}], ["shop", {}], ["event", {}]]:
			G.new_run(ch, 3, 1 if n % 4 >= 2 else 0)   # 一半用第二套装备
			if n % 2 == 1:   # 一半的存档是每日异变
				G.new_daily({"date": G.today(), "char": ch, "rules": ["d_charge", "d_norest"]})
				G.run["omikuji"] = [100, 2]
			G.run.pos = 0
			G.run.money = 123
			for k in Db.SKILLS:   # 带上全部专属秘符
				if Db.SKILLS[k].get("chars", []).has(ch):
					G.run.max_skills = 20
					G.add_skill(k)
			G.main.goto(sc[0], sc[1])
			await get_tree().create_timer(0.25).timeout
			var code := G.export_code()
			var daily: bool = G.run.has("daily")
			var hearts: int = G.run.hearts
			var skills: Array = G.run.skills.duplicate()
			G.run = {}
			var err := G.import_code(code)
			var ok: bool = err == "" and G.load_run() and G.run.char == ch and G.run.hearts == hearts and G.run.skills == skills and G.resume.screen == sc[0] and G.run.has("daily") == daily and G.rule("d_norest") == daily
			n += 1
			if not ok:
				bad += 1
				print("SAVE 失败 ", ch, " ", sc[0], " ", err, " 心 ", G.run.get("hearts"), "/", hearts, " 秘符 ", G.run.get("skills", []).size(), "/", skills.size(), " 界面 ", G.resume)
			else:
				G.main.goto(G.resume.screen, G.resume.arg)
				await get_tree().create_timer(0.6).timeout
	for sc2 in [["shop", {}], ["reward", {"kind": "boss", "no_hit": false, "earned": 10}], ["event", {}], ["chest", {}], ["trial", {}], ["ally", {}]]:   # 退出重进，出现的东西要和第一次一样
		for k in 6:
			G.new_run("reimu")
			G.run.pos = 0
			G.main.goto(sc2[0], sc2[1])
			var a := _seen(sc2[0])
			G.load_run()
			G.main.goto(G.resume.screen, G.resume.arg)
			n += 1
			if a != _seen(sc2[0]):
				bad += 1
				print("重进后不一样 ", sc2[0], " ", a, " / ", _seen(sc2[0]))
			await get_tree().process_frame
	var olds: Array = Db.SPELL_OLD.keys()   # 改过译名的符卡，旧记录要并到新名字
	for old in olds:
		var key: String = old.get_slice(":", 0) + ":" + Db.SPELL_OLD[old]
		G.meta.spells = {old: {"try": 3, "cap": 1}, key: {"try": 2, "cap": 1, "p": 4}}
		var err2 := G.import_code(G.export_code())
		n += 1
		var boss: String = old.get_slice(":", 0)
		if err2 != "" or G.meta.spells.has(old) or G.meta.spells[key] != {"try": 5, "cap": 2, "p": 4} or not Db.BOSSES[boss].phases.any(func(p): return p.name == Db.SPELL_OLD[old]):
			bad += 1
			print("SAVE 失败 旧符卡名 ", old, " ", G.meta.spells)
	print("SAVETEST 共 %d 次，失败 %d 次" % [n, bad])
	get_tree().quit()

func _seen(name: String) -> String:
	var s = G.main.screen
	match name:
		"shop": return str(s.items.map(func(it): return [it.name, it.price]))
		"event": return s.ev.title
	var out := []
	for l in s.find_children("*", "Label", true, false):
		out.append(l.text)
	return "|".join(out)
