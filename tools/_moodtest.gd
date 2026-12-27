extends Node
## 开发用：把所有对话过一遍，数每种表情各有多少，抽样打印（--moodtest [--show=angry] [--n=40]）；没有参数时另拍几张 /tmp/mood_*.png
func _ready() -> void:
	await get_tree().create_timer(0.5).timeout
	var show := ""
	var n := 40
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--show="): show = a.trim_prefix("--show=")
		if a.begins_with("--n="): n = int(a.trim_prefix("--n="))
	if "--dump" in OS.get_cmdline_user_args():   # 章末 Boss 和幕间的台词：谁|表情|句子（加 --elite 换成精英的，--again 换成重逢的）
		for src in [Db.DEFEAT, Db.DEFEAT_ANY] + Db.DEFEAT_BY.values():
			for b in src:
				print("输|%s|%s" % [Mood.of(src[b]), src[b]])
		for id in Mids.LINES:
			for k in Mids.LINES[id]:
				if k != "gift":
					print("乱|%s|%s" % [Mood.of(str(Mids.LINES[id][k]), id if not k in ["win", "bye"] else ""), Mids.LINES[id][k]])
		if "--again" in OS.get_cmdline_user_args():   # 重逢的台词
			for b in Again.LINES:
				for l in Again.LINES[b]:
					print("逢|%s|%s" % [Mood.of(l, Db.BOSSES[b].tex.trim_prefix("c_") if Db.BOSSES.has(b) else ""), l])
			get_tree().quit()
			return
		for c in Db.CHARS:
			for b in Db.BOSSES:
				var t: Dictionary = {}
				for src in [Castle.TALKS, Yama.TALKS, Cave.TALKS, Beast.TALKS, Moon.TALKS, Under.TALKS, Temple.TALKS, Back.TALKS]:
					if src.get(c, {}).has(b):
						t = src[c][b]
				if t.is_empty():
					t = Db.TALKS_BY.get(c, {}).get(b, Db.TALKS.get(b, {}) if c == "reimu" else {})
				if t.is_empty() or (Db.BOSSES[b].get("phases", []).size() >= 5) == ("--elite" in OS.get_cmdline_user_args()):
					continue
				print("# %s vs %s" % [c, b])
				for l in t.lines:
					var id: String = c if l[0] == "me" or l[0] == "reimu" else Db.BOSSES[b].tex.trim_prefix("c_")
					print("%s|%s|%s" % ["我" if id == c else "她", Mood.of(l[1], id), l[1]])
		for c in Db.INTER:
			for k in Db.INTER[c]:
				print("# 幕间 %s %d" % [c, k])
				for l in Db.INTER[c][k].lines:
					var id: String = c if l[0] == "me" else Db.INTER[c][k].who
					print("%s|%s|%s" % ["我" if id == c else "她", Mood.of(l[1], id), l[1]])
		get_tree().quit()
		return
	var re := RegEx.create_from_string("\\[\"(me|boss|it|ally|reimu)\", \"([^\"]+)\"")
	var by := {}
	for src in [Db.DEFEAT, Db.DEFEAT_ANY] + Db.DEFEAT_BY.values():
		for b in src:
			by.get_or_add(Mood.of(src[b]), []).append(src[b])
	for id in Mids.LINES:
		for k in Mids.LINES[id]:
			by.get_or_add("mid", []).append(str(Mids.LINES[id][k]))
	for b in Again.LINES:
		for l in Again.LINES[b]:
			by.get_or_add("again", []).append(l)
	for dir in ["res://scripts/core/", "res://scripts/battle/"]:
		for f in DirAccess.get_files_at(dir):
			if f.ends_with(".gd"):
				for m in re.search_all(FileAccess.get_file_as_string(dir + f)):
					by.get_or_add(Mood.of(m.get_string(2)), []).append(m.get_string(2))
	var all := {}
	for k in by:
		for t in by[k]:
			all[t] = 1
	for k in MoodFix.BY:
		for t in MoodFix.BY[k]:
			if not all.has(t):
				print("MOODTEST 失败 指定表情的台词对不上了 " + t)
	for k in Mood.TEMPER:
		for id in Mood.TEMPER[k]:
			if not ResourceLoader.exists("res://assets/sprites/p_%s.png" % id):
				print("MOODTEST 失败 没有这个人 " + id)
	for k in by:
		print("MOODTEST %s %d" % [k if k != "" else "平常", by[k].size()])
	if show != "":
		var l: Array = by.get("" if show == "none" else show, [])
		seed(7)
		l.shuffle()
		for t in l.slice(0, n):
			print("  ", t)
		get_tree().quit()
		return
	# 每张脸图的大小要对
	for f in DirAccess.get_files_at("res://assets/sprites/"):
		var g := f.trim_suffix(".import")
		if g.begins_with("pf_") and g.ends_with(".png") and (load("res://assets/sprites/" + g) as Texture2D).get_size() != Vector2(112 * Mood.LIST.size(), 88):
			print("MOODTEST 失败 尺寸不对 " + g)
	var i := 0
	for m in ["smile", "angry", "shock", "trouble", "smug", "blink"]:
		G.new_run(["reimu", "marisa", "remilia", "mokou", "renko", "youmu"][i])
		G.main.goto("talk", {"boss": ["cirno", "nazrin", "sakuya", "meiling", "reisen", "yuyuko"][i], "kind": "elite"})
		var s = G.main.screen
		await get_tree().create_timer(0.5).timeout
		s._say("me", "这是「%s」的脸。" % m, m)
		s._rf.show_mood(m)
		await get_tree().create_timer(0.35).timeout
		get_viewport().get_texture().get_image().save_png("/tmp/mood_%d.png" % i)
		i += 1
	G.main.goto("gallery")
	await get_tree().create_timer(0.3).timeout
	G.main.screen._show("yuyuko")
	await get_tree().create_timer(0.4).timeout
	var hit := 0
	for b in G.main.screen.find_children("*", "Button", true, false):
		if b.text == "换个表情" or b.find_children("*", "Label", true, false).any(func(l): return l.text == "换个表情"):
			b.pressed.emit()
			hit += 1
	if hit != 1:
		print("MOODTEST 失败 没有换表情的按钮")
	await get_tree().process_frame
	for f in G.main.screen.find_children("*", "Sprite2D", true, false):
		if f is Mood and f.mood != "smile":
			print("MOODTEST 失败 换了没变")
	await get_tree().create_timer(0.4).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/mood_6.png")
	G.new_run("mokou")
	G.main.goto("battle", {"kind": "boss", "boss": "keine"})
	for k in 3:
		await get_tree().create_timer(0.8).timeout
		G.main.screen.hud.cutin(["p_keine", "p_remilia", "p_aya"][k])
		await get_tree().create_timer(0.5).timeout
		get_viewport().get_texture().get_image().save_png("/tmp/mood_%d.png" % (7 + k))
	for x in [["sakuya", "sanae"], ["reimu", "cirno"], ["youmu", "yuyuko"]]:   # 打赢以后的那句话
		G.new_run(x[0])
		G.main.goto("battle", {"kind": "boss", "boss": x[1]})
		await get_tree().create_timer(0.5).timeout
		var b = G.main.screen
		b.boss.phase_i = b.boss.phases.size() - 1
		b.boss.hp = 1.0
		b.boss.pause = 0.0
		b.boss.hurt(99999.0, b)
		await get_tree().create_timer(0.9).timeout
		get_viewport().get_texture().get_image().save_png("/tmp/mood_win_%s.png" % x[1])
	G.main.goto("title")
	await get_tree().create_timer(0.8).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/mood_10.png")
	print("MOODTEST 完成")
	get_tree().quit()
