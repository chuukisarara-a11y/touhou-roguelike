extends Node
## 开发用（--monkeytest --seed=1 [--secs=600]，配 --headless --fixed-fps 60）：不用机器人的捷径，像真人一样在每个界面上乱点
## （按钮、可以点的行、地图的房间、返回键、退出再继续），战斗里乱划几秒再打赢或倒下。
## 同一个界面点了很久都离不开，就打印「MONKEY 卡住」和当时能点的东西；报错看 SCRIPT ERROR 前最后一行 MONKEY。
var r := RandomNumberGenerator.new()
var left := 600.0
var cd := 0.5
var scr = null
var scr_t := 0.0
var n := {}
var acts := 0
var far := {}
var last := []
var die := false
var menus := false   # --menus：专门逛「其他玩法」、图鉴

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var sd := 1
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--seed="):
			sd = int(a.trim_prefix("--seed="))
		elif a.begins_with("--secs="):
			left = float(a.trim_prefix("--secs="))
	r.seed = sd
	seed(sd)
	G.rng.seed = sd
	G.bot = false
	G.fresh_rules = sd % 2 == 1   # 一半按第一次玩、一半按全开来点
	for c in Db.CHARS:
		G.meta.chars[c] = true
	if sd % 2 == 0:
		G.meta.runs = 9
		G.meta.wins = 3
	menus = "--menus" in OS.get_cmdline_user_args()
	if menus:   # 都开着，好每样点到
		G.meta.runs = 9
		G.meta.wins = 3
		for k in ["true_end", "first_win"]:
			G.meta.ach[k] = true
	if sd % 3 == 0 or menus:   # 三成从标题点起，其余直接从某一章开始，好走到后面
		G.main.goto("title")
		return
	G.new_run(Db.CHARS.keys()[r.randi() % Db.CHARS.size()], 0, r.randi() % 3)
	for i in r.randi_range(1, 3):
		var ways: Array = [""] + Db.WAYS.get(int(G.run.chapter) + 1, {}).keys()
		G.run["way"] = ways[r.randi() % ways.size()]
		G.next_chapter()
	G.run.money = 300
	G.main.goto("map")

func ovs() -> Array:
	return get_tree().get_nodes_in_group("overlay").filter(func(o): return not o.is_queued_for_deletion())

func say(b: Node) -> String:
	for l in b.find_children("*", "Label", true, false):
		if l.text != "":
			return l.text.replace("\n", " ").left(16)
	return "?"

func touch(p: Vector2) -> void:
	for down in [true, false]:
		var ev := InputEventScreenTouch.new()
		ev.pressed = down
		ev.position = get_viewport().get_final_transform() * p
		Input.parse_input_event(ev)

func note(s: String) -> void:
	last.append(s)
	if last.size() > 12:
		last.pop_front()
	acts += 1
	if "--verbose2" in OS.get_cmdline_user_args():
		print("MONKEY ", G.main.screen_name, " ", s)

func _process(dt: float) -> void:
	left -= dt
	cd -= dt
	if left <= 0.0:
		print("MONKEYTEST 完成 动作 %d，到过 %s 章节 %s" % [acts, n, far])
		get_tree().quit()
		return
	var m = G.main.screen
	if m == null or cd > 0.0:
		return
	if m != scr:
		scr = m
		scr_t = left
		var sn: String = G.main.screen_name
		if not G.run.is_empty():
			far["%d%s" % [G.run.chapter, G.run.get("way", "")]] = int(G.run.floor)
		n[sn] = int(n.get(sn, 0)) + 1
		die = r.randf() < 0.05
	cd = r.randf_range(0.05, 0.45)
	if scr_t - left > 150.0:
		print("MONKEY 卡住 %s run=%s 弹层=%s 最近=%s" % [G.main.screen_name, G.run.get("chapter", 0), ovs().map(func(o): return say(o)), last])
		G.main.goto("title")
		scr_t = left
		return
	var top = ovs()
	if G.main.screen_name == "battle" and top.is_empty() and not get_tree().paused:
		_fight(m)
		return
	if r.randf() < (0.1 if menus else 0.06) and G.main.screen_name != "title":
		note("返回键")
		G.main.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
		return
	var root: Node = m
	if not top.is_empty():
		top.sort_custom(func(a, b): return a.layer < b.layer)
		root = top[-1]
	var opt := []
	for b in root.find_children("*", "Button", true, false):
		if b.disabled or not b.is_visible_in_tree() or b.is_queued_for_deletion():
			continue
		var s := say(b)
		if s.contains("退出游戏") or s.contains("清空") or s.contains("重置"):
			continue
		if (s.contains("保存并退出") or s.contains("放弃") or s.contains("回标题")) and r.randf() < 0.8:
			continue
		var often: bool = s.contains("其他玩法") or s.contains("新游戏") or s.contains("图鉴") if menus else s.contains("继续游戏") or s.contains("出发")
		for k in (12 if often else 1):   # 多往前走，少在标题打转
			opt.append([s, func(): b.pressed.emit()])
	for sc in root.find_children("*", "Control", true, false):
		if sc is UI.Scroll and sc.is_visible_in_tree() and not sc._blocked():
			for t in sc.taps:
				opt.append(["行", t[1]])
	if G.main.screen_name == "map" and top.is_empty():
		for i in m.reachable():
			for k in 2:
				opt.append(["房间", func(): touch(m.node_pos(G.run.map[i]))])
	if G.main.screen_name in ["talk", "inter"] and top.is_empty():
		opt.append(["点一下", func(): touch(Vector2(100, 200))])
	if opt.is_empty() or r.randf() < 0.08:
		note("空点")
		touch(Vector2(r.randf_range(4, 196), r.randf_range(4, 350)))
		return
	var o = opt[r.randi() % opt.size()]
	note(o[0])
	o[1].call()

func _fight(b) -> void:
	for k in 2:
		var ev := InputEventScreenDrag.new()
		ev.relative = Vector2(r.randf_range(-60, 60), r.randf_range(-60, 60))
		ev.position = Vector2(100, 250)
		Input.parse_input_event(ev)
	G.dev_god = not die
	if menus and scr_t - left > 6.0 and G.practice.is_empty() and r.randf() < 0.1:   # 不把整局打完，回去继续逛
		get_tree().paused = false
		G.main.goto("title")
		return
	if r.randf() < 0.15:
		b.use_bomb()
	if r.randf() < 0.03:
		note("暂停")
		G.main.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
		return
	if b.state == "play" and scr_t - left > 2.0 and not die:
		for e in b.enemies.list.duplicate():
			if not e.dead:
				e.hurt(e.max_hp * 0.7 + 20.0, b)
