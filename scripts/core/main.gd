extends Node2D
## 场景管理：在标题、地图、战斗、奖励、商店、事件、神社、结算之间切换。

## 启动时一次编译好全部界面：多花不到一秒，换来之后每个界面第一次打开都不卡（加新界面时 allscreens.gd 也要加一行）
const ALL := preload("res://scripts/core/allscreens.gd")
const SCREENS := {
	"title": "res://scripts/screens/title.gd",
	"map": "res://scripts/screens/map.gd",
	"battle": "res://scripts/battle/battle.gd",
	"reward": "res://scripts/screens/reward.gd",
	"shop": "res://scripts/screens/shop.gd",
	"event": "res://scripts/screens/event.gd",
	"chest": "res://scripts/screens/chest.gd",
	"trial": "res://scripts/screens/trial.gd",
	"forge": "res://scripts/screens/forge.gd",
	"ally": "res://scripts/screens/ally.gd",
	"fair": "res://scripts/screens/fair.gd",
	"inter": "res://scripts/screens/inter.gd",
	"night": "res://scripts/screens/night.gd",
	"fork": "res://scripts/screens/fork.gd",
	"rest": "res://scripts/screens/rest.gd",
	"rush": "res://scripts/screens/rush.gd",
	"rules": "res://scripts/screens/rules.gd",
	"riddle": "res://scripts/screens/riddle.gd",
	"result": "res://scripts/screens/result.gd",
	"talk": "res://scripts/screens/talk.gd",
	"gallery": "res://scripts/screens/gallery.gd",
	"chars": "res://scripts/screens/chars.gd",
	"codex": "res://scripts/screens/codex.gd",
	"photos": "res://scripts/screens/photos.gd",
	"assets": "res://scripts/screens/assets.gd",
}

var screen: Node
var screen_name := ""
var _fade: ColorRect
var _shield: Tween
var _cl: CanvasLayer
var _toasts: Array[String] = []   # 顶上的小提示：一次一条，后面的排队
var _toast: ColorRect

var _card: Control
## 章节过场：屏幕中间渐显再渐隐「第二幕　红魔馆」
func chapter_card(n: int) -> void:
	var nm: String = G.chap(n).name
	var parts := nm.split(" ", false, 1)
	var big: String = parts[0].replace("章", "幕")
	var sub: String = parts[1] if parts.size() > 1 else ""
	if G.run.get("night", 1) > 1:
		sub = load(SCREENS.night).num(G.run.night) + "　" + sub
	var hh := G.field_h()
	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.size = Vector2(G.FIELD_W, hh)
	var bg := ColorRect.new()
	bg.color = Color(0.02, 0.0, 0.06, 0.6)
	bg.size = root.size
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bg)
	var cy := hh * 0.42
	var l1 := UI.label(root, big, cy - 26, 12, Color(1.0, 0.88, 0.62), 0, G.FIELD_W / 2.0)
	l1.scale = Vector2(2, 2)   # 像素字放大两倍，保持清晰
	var line := ColorRect.new()
	line.color = Color(1.0, 0.85, 0.6, 0.7)
	line.position = Vector2(G.FIELD_W * 0.2, cy + 9)
	line.size = Vector2(G.FIELD_W * 0.6, 1)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(line)
	UI.label(root, sub, cy + 15, 12, Color(0.92, 0.88, 1.0))
	_cl.add_child(root)
	_card = root
	root.modulate.a = 0.0
	var tw := root.create_tween()
	tw.tween_property(root, "modulate:a", 1.0, 0.8)
	tw.parallel().tween_property(line, "size:x", G.FIELD_W * 0.6, 0.8).from(0.0)
	tw.tween_interval(1.5)
	tw.tween_property(root, "modulate:a", 0.0, 1.0)
	tw.tween_callback(root.queue_free)

## 屏幕顶部的提示条（成就达成等）
var _fps: Label

## 设置里的「省电」（最多 60 帧，高刷新率的手机更省电、不容易发烫）和「显示帧率」
func apply_view() -> void:
	Engine.max_fps = 60 if G.meta.settings.get("eco", false) else 0
	var on: bool = G.meta.settings.get("fps", false)
	if on and _fps == null:
		_fps = UI.label(_cl, "", G.field_h() - 13.0, 10, Color(0.7, 1.0, 0.75, 0.8), 2, 60)
		_fps.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var tm := Timer.new()
		tm.wait_time = 0.5
		tm.autostart = true
		tm.process_mode = Node.PROCESS_MODE_ALWAYS
		tm.timeout.connect(func(): _fps.text = "%d 帧" % Engine.get_frames_per_second())
		_fps.add_child(tm)
	elif not on and _fps != null:
		_fps.queue_free()
		_fps = null

## 手机顶上有刘海或挖孔时，把整个画面往下挪，免得挡住心、波数和零钱。
## 用 global_canvas_transform：画面、弹出层、手指坐标一起挪，别的地方只要照旧用 G.field_h()。
var _strip: CanvasLayer

## 这台手机顶上被占掉多少（逻辑像素）
func notch_size() -> float:
	var want := 0.0
	if OS.has_feature("mobile"):
		var px := maxf(0.0, DisplayServer.get_display_safe_area().position.y - DisplayServer.window_get_position().y)
		want = ceilf(px * G.FIELD_W / maxf(1.0, DisplayServer.window_get_size().x))
	for a in OS.get_cmdline_user_args():   # --notch=22：电脑上试
		if a.begins_with("--notch="):
			want = float(a.trim_prefix("--notch="))
	return clampf(want, 0.0, maxf(0.0, minf(44.0, get_viewport().get_visible_rect().size.y - 356.0)))

## 只在标题画面（和刚启动时）改，免得打到一半画面忽然变高变矮
func apply_notch() -> void:
	if screen_name != "" and screen_name != "title":
		return
	var want := notch_size() if G.meta.settings.get("notch", true) else 0.0
	if want == G.notch:
		return
	G.notch = want
	get_viewport().global_canvas_transform = Transform2D(0.0, Vector2(0.0, want))
	if _strip == null:
		_strip = CanvasLayer.new()
		_strip.layer = 120
		add_child(_strip)
		var c := ColorRect.new()
		c.color = Color(0.03, 0.02, 0.07)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_strip.add_child(c)
	var cr: ColorRect = _strip.get_child(0)
	cr.position = Vector2(-2.0, -want - 2.0)
	cr.size = Vector2(G.FIELD_W + 4.0, want + 2.0)
	_strip.visible = want > 0.0
	if _fps != null:
		_fps.position.y = G.field_h() - 13.0
	if screen_name == "title":   # 刚打开时系统可能晚一点才报出刘海的大小：标题重新排一次
		goto("title")

func _late_notch() -> void:
	if get_tree().get_nodes_in_group("overlay").is_empty():
		apply_notch()

func toast(text: String) -> void:
	if text in _toasts or (_toast != null and _toast.get_meta("text") == text):   # 连点时不重复排队
		return
	_toasts.append(text)
	if _toast == null:
		_next_toast()

func _next_toast() -> void:
	if _toasts.is_empty():
		return
	var text: String = _toasts.pop_front()
	var bg := ColorRect.new()
	_toast = bg
	bg.set_meta("text", text)
	var fight: bool = screen_name == "battle" and screen.state == "play"   # 正在打：底色透一点，别把弹挡死
	bg.color = Color(0.2, 0.14, 0.34, 0.6 if fight else 0.95)
	bg.size = Vector2(G.FIELD_W - 20, UI.text_h(text, G.FIELD_W - 32.0, 12) + 6.0)
	bg.position = Vector2(10, -bg.size.y - 4.0)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cl.add_child(bg)
	UI.label(bg, text, 3, 12, Color(1, 0.9, 0.6), 6, G.FIELD_W - 32.0)
	var tw := bg.create_tween()
	tw.tween_method(func(k: float): bg.position.y = lerpf(-bg.size.y - 4.0, _toast_y(bg.size.y), k), 0.0, 1.0, 0.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.3 if not _toasts.is_empty() else 2.2)   # 后面还有就快一点
	tw.tween_property(bg, "modulate:a", 0.0, 0.25)
	tw.tween_callback(func():
		_toast = null
		bg.queue_free()
		_next_toast())

## 提示放哪：平时在上面；Boss 战让开血条；地图上，要选的那几格在上面时改到下面去
func _toast_y(h: float) -> float:
	if screen_name == "battle":
		return 62.0 if screen.state == "play" and screen.boss != null else 24.0
	if screen_name == "map" and screen.has_method("top_y") and screen.top_y() < 24.0 + h + 14.0:
		return G.field_h() - 62.0 - h
	if screen_name in ["codex", "gallery", "photos", "rules", "forge"]:   # 这几页上面是分页和标题，提示放下面
		return G.field_h() - 44.0 - h
	return 24.0

## 战斗里的教学提示：屏幕上方的小字，一次只出一条，后面的排队
var _hints := []
var _hint: ColorRect
func hint(text: String) -> void:
	_hints.append(text)
	if _hint == null:
		_next_hint()

func _next_hint() -> void:
	if _hints.is_empty() or screen_name != "battle":
		_hints.clear()
		return
	var text: String = _hints.pop_front()
	_hint = ColorRect.new()
	_hint.color = Color(0.08, 0.06, 0.2, 0.74)   # 小怪正好从这里进场，底色要压得住字
	_hint.size = Vector2(G.FIELD_W - 20, UI.text_h(text, G.FIELD_W - 36.0, 12) + 8.0)
	_hint.position = Vector2(10, 62 if screen.boss != null else 24)   # Boss 战里上面是血条和符卡名
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.modulate.a = 0.0
	_cl.add_child(_hint)
	UI.label(_hint, text, 4, 12, Color(0.85, 0.95, 1.0), 8, G.FIELD_W - 36)
	var tw := _hint.create_tween()
	tw.tween_property(_hint, "modulate:a", 1.0, 0.3)
	tw.tween_interval(4.5)
	tw.tween_property(_hint, "modulate:a", 0.0, 0.4)
	tw.tween_callback(func():
		_hint.queue_free()
		_hint = null
		_next_hint())

func _ready() -> void:
	if "--lowdraw" in OS.get_cmdline_user_args():   # 只给测试用：每 4 帧画 1 帧，没有显卡的机器上快很多
		get_tree().process_frame.connect(func(): RenderingServer.render_loop_enabled = Engine.get_process_frames() % 4 == 0)
	G.main = self
	UI.install_theme(get_tree().root)
	if G.bot:
		add_child(load("res://scripts/core/autotest.gd").new())
	var cl := CanvasLayer.new()
	cl.layer = 10
	add_child(cl)
	_fade = ColorRect.new()
	_fade.color = Color(0.05, 0.04, 0.1, 0.0)
	_fade.size = Vector2(G.FIELD_W, 2000)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(_fade)
	_cl = cl
	if not G.bot:
		Blackbox.boot(G.VER)
		if Blackbox.crashed != "" and OS.has_feature("mobile"):
			toast("上次好像是意外退出的。图鉴的「战绩」里可以复制出错记录，发给开发者")
	apply_view()
	apply_notch()
	goto("title")
	get_tree().root.size_changed.connect(_late_notch, CONNECT_DEFERRED)
	for w in [0.3, 1.5]:
		get_tree().create_timer(w).timeout.connect(_late_notch)
	for tn in ["uitest", "_scrolltest", "_spelltest", "_mobtest", "_bagtest", "_chartest", "_metatest", "_dbtest", "_famtest", "_dpstest", "_alltest", "_evtest", "_savetest", "_practest", "_cardtest", "_perftest", "_logictest", "_dailytest", "_rewardtest", "_wxtest", "_talktest", "_playshots", "_rushtest", "_devshot", "_questtest", "_spellbench", "_tiptest", "_film", "_trialtest", "_intertest", "_ruletest", "_allytest", "_midtest", "_sealtest", "_wayfxtest", "_auratest", "_bolttest", "_flowertest", "_claytest", "_phototest", "_waytest", "_endtest", "_fuzztest", "_nighttest", "_borrowtest", "_dueltest", "_encoretest", "_youmutest", "_sakutest", "_sanaetest", "_owntest", "_mechtest", "_feattest", "_engrtest", "_acardtest", "_firsttest", "_forgetest", "_followtest", "_tourtest", "_twintest", "_raidtest", "_groundtest", "_fairtest", "_hosttest", "_shoptest", "_rewtest", "_oldtest", "_devtest", "_reachtest", "_boxtest", "_checkup", "_leaktest", "_shotlook", "_notchtest", "_riddletest", "_duotest", "_againtest", "_outfittest", "_moodtest", "_stucktest", "_talltest", "_talkshot", "_backtest", "_monkeytest", "_toastshot", "_picshot"]:   # 开发用的自动测试脚本
		if OS.get_cmdline_user_args().has("--" + tn.trim_prefix("_")):
			G.meta.tips["all"] = true   # 自动测试不弹教学提示
			add_child(load("res://tools/%s.gd" % tn).new())

func goto(name: String, arg := {}) -> void:
	if screen != null:
		screen.queue_free()
	if name != "map" and is_instance_valid(_card):   # 过场还没淡完就进了房间：马上收掉，别盖在战斗上面
		_card.queue_free()
		_card = null
	_hints.clear()
	if _hint != null:   # 教学提示不带到下一个界面
		_hint.queue_free()
		_hint = null
	screen = Node2D.new()
	screen.set_script(load(SCREENS[name]))
	screen_name = name
	if not G.bot:
		Blackbox.at(_where(arg))
	if name in ["reward", "shop", "event", "chest", "trial", "ally", "fair", "rest"] and not G.bot:   # 记下随机种子：退出重进，出现的东西和第一次一样
		arg = arg.duplicate()
		if not arg.has("rs"):
			arg["rs"] = G.rng.randi()
		G.rng.seed = arg.rs
	if name in ["map", "battle", "reward", "shop", "event", "rest", "chest", "trial", "ally", "fair", "talk", "inter", "rush", "fork", "night"]:
		G.save_run(name, arg)
	elif name == "result":
		G.clear_run()
	if name in ["title", "codex", "chars", "photos", "forge"] and not G.practice.is_empty():   # 离开练习（临时局留着不要紧，「继续游戏」总是从存档读）
		G.practice = {}
	_pick_bgm(name, arg)
	if screen.has_method("setup"):
		screen.setup(arg)
	add_child(screen)
	if _toast != null and _toast.position.y > 0.0:
		_toast.position.y = _toast_y(_toast.size.y)
	# 切换界面时的淡入
	_fade.color.a = 1.0
	_fade.create_tween().tween_property(_fade, "color:a", 0.0, 0.28).set_trans(Tween.TRANS_SINE)
	if not G.bot:   # 刚换界面的 0.3 秒里不收点击：连点两下「离开」，第二下不会落到地图的房间上（战斗用 _input，不受影响）
		UI.overlay_closed_ms = Time.get_ticks_msec()
		_fade.mouse_filter = Control.MOUSE_FILTER_STOP
		if _shield != null:
			_shield.kill()
		_shield = _fade.create_tween()
		_shield.tween_interval(0.3)
		_shield.tween_callback(func(): _fade.mouse_filter = Control.MOUSE_FILTER_IGNORE)

## 现在在哪，写进出错记录用：「battle boss 第2章第9层 灵梦」
func _where(arg := {}) -> String:
	var s := screen_name
	for k in ["kind", "boss"]:
		if arg.get(k) is String:
			s += " " + arg[k]
	if screen_name != "title" and not G.run.is_empty():
		s += " 第%d章第%d层 %s" % [G.run.chapter, G.run.floor, G.cdef().short]
	return s

## 各界面对应的 BGM 槽位（文件放在 assets/music/ 下，缺文件则静音）
func _pick_bgm(name: String, arg: Dictionary) -> void:
	match name:
		"title", "gallery", "assets", "chars", "codex", "rules", "photos":
			Au.bgm("title")
		"talk", "inter":
			Au.bgm("")
		"battle":
			var ch: int = G.run.chapter
			Au.bgm(("boss%d" % ch) if arg.get("kind", "") == "boss" else ("battle%d" % ch))
		"result":
			Au.bgm("result" if arg.get("win", false) else "gameover")
		_:
			Au.bgm("map")

func start_run(ch := "reimu", asc_lv := 0, daily := {}, kit := 0) -> void:
	G.clear_run()
	G.meta.runs += 1   # 先记次数：开局要抽的委托、天气按「第几局」决定有没有
	if daily.is_empty():
		G.new_run(ch, asc_lv, kit)
	else:
		G.new_daily(daily)
	G.meta["last_char"] = ch   # 标题画面显示上次用的角色
	G.see(ch)
	if ch == "renko":
		G.see("merry")
	G.save_meta()
	var op := G.LATER.keys().filter(func(k): return G.LATER[k] == int(G.meta.runs))   # 第一次玩的人：这一局新开放的花样
	if int(G.meta.wins) == 0 and not G.meta.dev and not op.is_empty():
		G.run["opened"] = op
	if daily.is_empty() and G.way_open():   # 第一章也有三条路
		goto("fork", {"start": true})
	else:
		goto("map")
		chapter_card(1)

## 出发时选好了第一章的路
func begin() -> void:
	G.run["way1"] = G.run.get("way", "")
	G.run["quest_seen"] = []
	G.roll_alt()   # 换了路，Boss 和委托重新抽
	Quest.roll()
	var k1: int = {"temple": 11, "yama": 17}.get(G.run.way1, 0)
	if k1 > 0 and load(SCREENS.inter).fresh(k1):
		goto("inter", {"ch": k1})
		return
	goto("map")
	chapter_card(1)

## 符卡连战
func start_rush(ch: String, kit := 0, extra := "") -> void:
	G.clear_run()
	if extra != "":
		G.new_extra(ch, kit, extra)
	else:
		G.new_rush(ch, kit)
	G.meta["last_char"] = ch
	G.see(ch)
	G.meta.runs += 1
	G.save_meta()
	rush_next()

## 结算画面的「再来一局」：照刚才那局的打法重新开始。lv：换成别的难度（-1 是「轻松」）
func again(lv := 99) -> void:
	var r: Dictionary = G.run
	var kit: int = r.get("kit", 0)
	if r.has("rush"):
		start_rush(r.char, kit, r.rush.key if r.rush.get("ex", false) else "")
	elif G.is_custom():   # 自选规则、难题
		start_run(r.char, G.asc(), r.daily.duplicate(true))
	elif r.has("daily"):   # 过了零点就是新的一天的题目
		start_daily()
	else:
		if lv != 99:   # 选人画面也记住这个难度
			G.meta.get_or_add("asc_pick", {})[r.char] = lv
		start_run(r.char, G.asc() if lv == 99 else lv, {}, kit)

## 连战里做完一步，接着做下一步
func rush_next() -> void:
	var step: String = G.run.rush.todo.pop_front()
	if step == "reward":
		goto("reward", {"kind": "battle", "no_hit": false, "earned": 0, "rush": true})
	else:
		goto(step)

func rush_fight() -> void:
	var cur: Dictionary = G.run.rush.list[G.run.rush.i]
	G.run.chapter = cur.ch
	G.run.floor = 8 if cur.id != "" else 5
	if cur.id == "":   # Extra 关的第一场是道中
		goto("battle", {"kind": cur.kind})
	else:
		goto("talk" if cur.get("talk", false) else "battle", {"kind": cur.kind, "boss": cur.id})

## 每日异变
func start_daily() -> void:
	var info: Dictionary = G.daily_info(G.today())
	start_run(info.char, 0, info)

## 符卡练习：临时开一局，只打一张符卡。不影响正在进行的那一局。
func start_practice(boss_id: String, phase: int, who: String) -> void:
	var ch := 0
	var way := ""
	for cid in [who] + Db.CHARS.keys():   # 这个 Boss 出现在第几章：先看所选角色的路线，再看别人的
		for c in Db.CHAPTERS:
			for r in G.routes(c, cid):
				if ch == 0 and (r[1].boss == boss_id or r[1].get("boss2", "") == boss_id or r[1].elites.has(boss_id)):
					ch = c
					way = r[0]
	if Db.BOSSES[boss_id].has("mid"):
		ch = Mids.chapter(boss_id)[0]
		way = Mids.chapter(boss_id)[1]
	ch = maxi(3 if boss_id.ends_with("_ex") else 1, ch)
	G.practice = {"boss": boss_id, "phase": phase, "char": who}
	G.new_run(who)
	G.run["way"] = way
	for i in range(1, ch):
		G.next_chapter()
	var ids := [Db.CHARS[who].start, "amulet", "star", "needle"]   # 按章节给一套中等构筑
	G.run.weapons = []
	for id in ids:
		if G.run.weapons.size() <= ch and G.weapon(id) == null:
			G.run.weapons.append({"id": id, "lv": mini(3, ch + (1 if id == ids[0] else 0)), "cd": 0.0})
	G.run.power = ch - 1
	G.run.floor = 8
	var is_boss: bool = Db.BOSSES[boss_id].phases[0].name != "" and not Db.BOSSES[boss_id].has("mid")
	goto("battle", {"kind": "boss" if is_boss else "elite", "boss": boss_id})

## 试炼场：单独玩一种弹幕试炼，不影响正在进行的那一局
func start_trial(id: String, hard: bool, who: String) -> void:
	G.practice = {"trial": id, "hard": hard, "char": who}
	G.new_run(who)
	G.run.chapter = 2
	goto("battle", {"kind": "trial", "trial": id, "hard": hard})

## 符卡工房：试着躲一张自己拼的符卡。from：edit 自己拼的 / daily 今天的
func start_forge(card: Dictionary, who: String, from := "edit") -> void:
	G.practice = {"forge": card, "char": who, "from": from}
	G.new_run(who)
	G.run.chapter = 2
	goto("battle", {"kind": "trial", "forge": card})

## 文花帖：用射命丸文拍一张符卡，不影响正在进行的那一局
func start_photo(page: int, idx: int) -> void:
	G.practice = {"photo": [page, idx], "char": "reimu"}
	G.new_run("reimu")
	G.run.chapter = Photos.PAGES[page].ch
	G.run["way"] = Photos.PAGES[page].get("way", "")
	goto("battle", {"kind": "trial", "photo": [page, idx]})

func continue_run() -> void:
	if G.load_run():
		goto(G.resume.screen, G.resume.arg)
	else:
		goto("title")

## 开发者：从第 n 章开头开始，并给一套像样的构筑
func dev_start_chapter(n: int, way := "") -> void:
	Dev.keep()
	G.new_run(G.meta.get("dev_char", "reimu"))
	G.run["dev"] = true
	G.run["way"] = way
	var ids := ["amulet", "needle", "laser", "yinyang"]
	if not ids.has(G.cdef().start):
		ids[0] = G.cdef().start
	G.run.weapons = []
	for id in ids:
		G.run.weapons.append({"id": id, "lv": mini(3, n + 1), "cd": 0.0})
	G.run.money = 150 * n
	for i in range(1, n):
		G.next_chapter()
		G.give_shard(i)
	goto("map")

## 开发者：直接打某个 Boss / 精英
func dev_fight(boss_id: String) -> void:
	var ch := 1
	var way := ""
	if Db.BOSSES[boss_id].has("mid"):   # 道中乱入的人没有对话，直接打
		G.new_run(G.meta.get("dev_char", "reimu"))
		start_practice(boss_id, 0, G.run.char)
		return
	for who in [G.meta.get("dev_char", "reimu")] + Db.CHARS.keys():   # 当前角色的路线上没有这个 Boss，就换成有的角色
		var found := false
		for c in Db.CHAPTERS:
			for r in G.routes(c, who):
				if not found and (r[1].boss == boss_id or r[1].get("boss2", "") == boss_id or r[1].elites.has(boss_id)):
					found = true
					ch = c
					way = r[0]
		if found:
			G.meta["dev_char"] = who
			G.run["char"] = who
			break
	dev_start_chapter(ch, way)
	G.run["alt_boss"] = G.chap(ch).get("boss2", "") == boss_id
	G.run.floor = 8
	G.run.pos = G.run.map.size() - 1
	if true:
		goto("talk", {"boss": boss_id, "kind": "boss" if G.chap(ch).boss == boss_id else "elite"})
	else:
		goto("battle", {"kind": "elite", "boss": boss_id})

func enter_node(i: int) -> void:
	var run: Dictionary = G.run
	run.pos = i
	var node: Dictionary = run.map[i]
	run.floor = node.f + 1
	if G.has("interest"):
		run.money += mini(15, (run.money / 50) * 3)
	match node.type:
		"battle", "elite", "boss":
			if node.type == "battle" and run.chapter_first and G.has("bouyu"):
				run.chapter_first = false
				run.money += 25
				battle_done({"kind": "battle", "no_hit": false, "earned": 25, "skipped": true})
			elif node.type == "boss":
				goto("talk", {"boss": G.chap(run.chapter).boss})
				return
			elif node.type == "elite":
				var el: Array = G.chap(run.chapter).elites
				var seen: Array = run.get("elites_seen", [])   # 同一章里先打没打过的精英
				var left := el.filter(func(x): return not seen.has(x))
				if left.is_empty():
					left = el
				var pick: String = left[G.rng.randi_range(0, left.size() - 1)]
				seen.append(pick)
				run["elites_seen"] = seen
				goto("talk", {"boss": pick, "kind": "elite"})
			else:
				goto("battle", {"kind": node.type})
		_:
			goto(node.type)

func battle_done(info: Dictionary) -> void:
	var run: Dictionary = G.run
	run.battles += 1
	if info.kind == "boss":   # 章末 Boss 会留下一件自己的东西
		info["boss_id"] = run.rush.list[run.rush.i].id if run.has("rush") else G.chap(run.chapter).boss
		info["loot"] = Db.LOOT.get(info.boss_id, "")
	if run.char == "remilia" and info.kind == "elite" and run.hearts < run.max_hearts:   # 吸血：每打赢一个精英回复 1 心
		G.heal(1)
		info["vamp"] = true
	if G.has("l_box"):
		G.heal(1)
	if G.weather == "hisouten" and info.kind == "battle" and info.no_hit and not info.get("skipped", false):
		G.ach("hisouten")
	if run.has("rush"):
		run.rush.i += 1
		if run.rush.i >= run.rush.list.size():
			goto("result", {"win": true})
		else:
			run.rush.todo = ["reward", "reward", "shop", "rush"]
			goto("reward", info)
		return
	if info.kind in ["boss", "elite"] and not G.bot and not info.get("skipped", false):   # 「重逢」：记下这次是谁赢
		Again.note(info.get("boss_id", info.get("foe", "")), true)
	if info.kind == "boss" and run.chapter == 1 and G.unlock_char("marisa"):
		info["unlock"] = "雾雨魔理沙"
	if info.kind == "boss" and run.chapter == 3 and G.unlock_char("remilia"):
		info["unlock"] = "蕾米莉亚·斯卡蕾特"
	if info.kind == "boss" and G.youmu_ok() and G.unlock_char("youmu"):
		info["unlock"] = "魂魄妖梦"
	if info.kind == "boss" and G.sanae_ok() and G.unlock_char("sanae"):
		info["unlock"] = "东风谷早苗"
	if info.kind in ["boss", "elite"] and G.sakuya_ok() and G.unlock_char("sakuya"):
		info["unlock"] = "十六夜咲夜"
	if G.has("r_tea") and info.kind != "battle" and info.no_hit:
		G.heal(1)
	# 第一章的境界碎片：无伤击破精英
	var au := Aura.here() if info.kind == "elite" else ""   # 妖气散去，多一份奖励
	if au != "":
		info["aura"] = "妖气「%s」散去了　%s" % [Aura.LIST[au].name, "\n".join(Ops.apply(Aura.LIST[au].ops))]
	if info.kind == "elite":
		if run.chapter == 1 and not run.sh[0]:
			if info.no_hit and G.give_shard(1):
				info["shard"] = true
			else:
				info["shard_miss"] = true
		if run.chapter == 2 and not run.sh[1]:   # 第二章：打赢 2 场精英
			run["elites_ch"] = run.get("elites_ch", 0) + 1
			if run.elites_ch >= 2 and G.give_shard(2):
				info["shard"] = true
				info["shard_say"] = "紫：「两次都赢了呢。这片碎片，就当是给你的奖赏吧。」"
		if G.has("elite_hunter"):
			run.money += 40
			info.earned += 40
	if G.has("spork") and info.kind != "battle" and not info.get("skipped", false):   # 贪吃的叉勺
		run["spork_n"] = run.get("spork_n", 0) + 1
	if G.has("sprout") and info.get("no_hit", false) and not info.get("skipped", false):   # 竹林的嫩笋
		run["sprout_n"] = run.get("sprout_n", 0) + 1
	if G.has("l_lotus"):   # 聚宝的莲灯
		run.money += 28
		info.earned += 28
	var tc := int(Twins.total("coin"))
	if tc > 0 and not info.get("skipped", false):
		run.money += tc
		info.earned += tc
	if not info.get("skipped", false):
		Mids.gift_tick()
	run.chapter_first = false
	if run.has("bet") and info.has("hits"):   # 天狗的悬赏
		run.erase("bet")
		var rid := G.roll_relic(1, 2) if info.hits <= 1 else ""
		if rid != "":
			G.add_relic(rid)
			info["bet"] = "文的悬赏达成！" + G.relic_text(rid)
		elif info.hits <= 1:
			run.money += 60
			info["bet"] = "文的悬赏达成！获得 60 钱"
		else:
			info["bet"] = "文的悬赏没有达成（被弹 %d 次）" % info.hits
	Allies.after_battle()
	if G.has("onigiri"):
		run.onigiri += 1
		if run.onigiri >= 2:
			run.onigiri = 0
			G.heal(1)
	goto("reward", info)

func node_done() -> void:
	if G.run.has("rush"):
		rush_next()
		return
	var node: Dictionary = G.run.map[G.run.pos]
	if not node.type in ["battle", "elite", "boss"]:
		Quest.add("nodes", 1)
		G.run["quiet"] = int(G.run.get("quiet", 0)) + 1   # 小小的御柱用
	if G.pairs_on().size() > 0 and node.type in ["battle", "elite", "boss"]:
		G.ach("pair1")
	if node.type == "boss":
		var ch: int = G.run.chapter
		if not G.run.has("daily"):   # 岔路口上写着每条路打穿过几次
			var ws: Dictionary = G.meta.get_or_add("ways", {})
			var wk := "%d%s" % [ch, G.run.get("way", "")]
			ws[wk] = int(ws.get(wk, 0)) + 1
			G.save_meta()
		if G.run.get("way", "") == "under" and ch == 2:
			G.run["been_under"] = true
		elif G.run.get("way", "") == "moon" and ch == 3:
			G.run["been_moon"] = true
			if G.run.get("been_under", false):
				G.ach("twoways")
				if G.run.get("way1", "") == "temple":
					G.ach("threeways")
		if ch == 1 and ["1", "1temple", "1yama"].all(func(k): return int(G.meta.get("ways", {}).get(k, 0)) > 0):
			G.ach("ch1all")
		if ch == 2 and ["2", "2under", "2cave"].all(func(k): return int(G.meta.get("ways", {}).get(k, 0)) > 0):
			G.ach("ch2all")
		if ch == 3 and ["3", "3moon", "3beast"].all(func(k): return int(G.meta.get("ways", {}).get(k, 0)) > 0):
			G.ach("ch3all")
		if ch == 4 and ["4", "4back", "4castle"].all(func(k): return int(G.meta.get("ways", {}).get(k, 0)) > 0):
			G.ach("ch4all")
		if G.run.get("way", "") == "castle" and ch == 4:
			G.ach("castleway")
		if G.run.get("way", "") == "back" and ch == 4:
			G.ach("backway")
			if G.run.get("been_moon", false) and G.run.get("been_under", false) and G.run.get("way1", "") == "temple":
				G.ach("fourways")
		if (ch in [1, 2] and G.way_open()) or (ch == 3 and G.run.shards >= 3 and G.way4_open()):   # 后面每一章都有两条路
			goto("fork")
		elif ch < 3 or (ch == 3 and G.run.shards >= 3):
			go_next()
		elif ch == 4 and (G.run.get("night", 1) > 1 or OS.get_cmdline_user_args().has("--night")):   # 长夜：四章走完就是下一夜
			if Db.ACH.has("night%d" % G.run.get("night", 1)):
				G.ach("night%d" % G.run.night)
			next_night()
		else:
			goto("result", {"win": true, "true_end": ch == 4})
	else:
		goto("map")

## 长夜：先挑入夜帖，再从第一章重新走
func next_night() -> void:
	goto("night", {"cards": load(SCREENS.night).deal()})

## 进入下一章：有没看过的幕间就先放幕间
func go_next() -> void:
	G.next_chapter()
	if G.run.chapter == 1:
		G.run["way1"] = G.run.get("way", "")
	if G.run.get("night", 1) > 1:
		G.night_note()
	var key: int = {"moon": 13, "beast": 15}.get(G.run.get("way", ""), 3) if G.run.chapter == 3 else G.run.chapter
	if G.run.chapter == 2:
		key = {"under": 12, "cave": 16}.get(G.run.get("way", ""), 2)
	if G.run.chapter == 4:
		key = {"back": 14, "castle": 18}.get(G.run.get("way", ""), 4)
	if load(SCREENS.inter).fresh(key):
		goto("inter", {"ch": key})
		return
	goto("map")
	chapter_card(G.run.chapter)

func game_over() -> void:
	goto("result", {"win": false})

## Android 返回键 / 切到后台：存档已在进入界面时写好，这里只保存设置
func _exit_tree() -> void:
	if not G.bot:
		Blackbox.at("")

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		G.save_meta()
		if not G.bot:
			Blackbox.at("")   # 正常离开：之后被系统清掉也不算意外退出
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		if not G.bot and screen_name != "":
			Blackbox.at(_where())
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		var ovs := get_tree().get_nodes_in_group("overlay").filter(func(o): return not o.is_queued_for_deletion())
		ovs.sort_custom(func(a, b): return a.layer < b.layer)
		if ovs.size() > (1 if get_tree().paused else 0):   # 返回键先关最上面的弹出层；暂停时最底下那层是暂停菜单，交给战斗自己收
			ovs[-1].back()
			return
		if screen != null and screen.has_method("on_back"):
			screen.on_back()
