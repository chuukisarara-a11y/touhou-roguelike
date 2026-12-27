extends "res://scripts/screens/talk.gd"
## 幕间：两章之间的一小段对话。arg：ch = 要进入的那一章（11 = 走命莲寺的第一章，12 = 走旧地狱的第二章，13 = 走月都的第三章，15 = 走畜生界的第三章，16 = 走虹龙洞的第二章，17 = 走妖怪之山的第一章，18 = 走辉针城的终章）；char 不为空 = 从「幕间回顾」来的，看完回去。

var _char := ""
var _ch := 2
var _replay := false

func setup(arg: Dictionary) -> void:
	_replay = arg.has("char")
	_char = arg.get("char", G.run.get("char", "reimu"))
	_ch = arg.ch
	lines = Db.INTER[_char][_ch].lines.duplicate()
	if not _replay and _ch == 2 and G.run.get("way1", "") == "temple":   # 没去过湖边
		lines = lines.map(func(l): return [l[0], l[1].replace("湖上的妖精都闹成这样", "寺里的人都睡不着")])
	elif not _replay and _ch == 2 and G.run.get("way1", "") == "yama":
		lines = lines.map(func(l): return [l[0], l[1].replace("湖上的妖精都闹成这样", "山上的神明都不肯睡")])

## 编号对应的是第几章
static func chapter(n: int) -> int:
	return {15: 3, 16: 2, 17: 1, 18: 4}.get(n, n % 10)

static func key(c: String, ch: int) -> String:
	return "%s%d" % [c, ch]

## 这一章之前有没有还没看过的幕间
static func fresh(ch: int) -> bool:
	if G.bot or not Db.INTER.get(G.run.char, {}).has(ch):
		return false
	return not G.meta.get("inter", {}).get(key(G.run.char, ch), false)

func _me() -> String:
	return _char

func _right_id() -> String:
	return Db.INTER[_char][_ch].who

func _right_name() -> String:
	return Db.INTER[_char][_ch].name

func _bg() -> String:   # 还在上一章的地方
	var to := chapter(_ch)
	if _ch == 11 or (to == 2 and not _replay and G.run.get("way1", "") == "temple"):
		return "temple"
	if _ch == 17 or (to == 2 and not _replay and G.run.get("way1", "") == "yama"):
		return "yama"
	var cd: Dictionary = Db.CHAPTERS[to - 1].duplicate()
	cd.merge(Db.CHARS[_char].route.get(to - 1, {}), true)
	return cd.bg

func _ready() -> void:
	super()
	UI.label(self, "幕间", 10, 12, Color(1.0, 0.88, 0.62))
	UI.button(self, "跳过", 4, _finish, 20.0, false, {}, G.FIELD_W - 46.0, 42.0)

func _finish() -> void:
	G.meta.get_or_add("inter", {})[key(_char, _ch)] = true
	G.save_meta()
	if _replay:
		G.main.goto("chars", {"inter": true})
	else:
		G.main.goto("map")
		G.main.chapter_card(chapter(_ch))
