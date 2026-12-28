extends Node2D
## 弹幕试炼节点：先看题目、选难度；打完回来看成绩、领奖励。
## arg 为空是出题，有 rank 是结算。

const MEDAL := ["铜牌", "银牌", "金牌"]
const MCOL := [Color(0.85, 0.55, 0.35), Color(0.8, 0.85, 0.95), Color(1.0, 0.82, 0.35)]

var arg := {}
var _choices := []
var _card := {}   # 考的是符卡工房里自己写的符卡

func setup(a: Dictionary) -> void:
	arg = a

## 出题人：不和这一章的精英、Boss 重复，也不是自己；一局里尽量不重样
static func pick() -> String:
	var run: Dictionary = G.run
	var ch: Dictionary = G.chap(run.chapter)
	var here: Array = [ch.boss, ch.get("boss2", ""), run.char] + ch.elites
	var seen: Array = run.get_or_add("trial_seen", [])
	var pool := Db.TRIALS.keys().filter(func(k): return not here.has(Db.TRIALS[k].id))
	var fresh := pool.filter(func(k): return not seen.has(k))
	if not fresh.is_empty():
		pool = fresh
	var id: String = pool[G.rng.randi_range(0, pool.size() - 1)]
	seen.append(id)
	return id

## 奖励说明和内容：rank 0 铜、1 银、2 金
static func ops(rank: int, hard: bool) -> Array:
	match rank:
		2: return [["relic", 1], ["upgrade"]] if hard else [["relic", 0]]
		1: return [["upgrade"]] if hard else [["money", 40]]
	return []   # 不管什么牌子，最后都能照常抽一次奖励：试炼占了一场战斗的位置，不抽的话构筑会慢一截

func _ready() -> void:
	UI.backdrop(self)
	UI.status(self)
	UI.low(self)
	if arg.has("rank"):
		_result()
	else:
		_ask()

func _head(d: Dictionary) -> void:
	UI.picture(self, d.art, 22)
	if d.has("pt"):
		var s := Sprite2D.new()
		s.texture = G.tex(d.pt)
		var k := 62.0 / s.texture.get_height()
		s.scale = Vector2(k, k)
		s.position = Vector2(G.FIELD_W / 2.0, 22 + 64 - 31)
		add_child(s)
	if FileAccess.file_exists("res://assets/sprites/p_%s.png.import" % d.id) or ResourceLoader.exists("res://assets/sprites/p_%s.png" % d.id):
		G.see(d.id)

func _ask() -> void:
	var id := pick()
	if arg.has("id"):   # 测试用
		id = arg.id
	var card := {}
	if arg.has("forge"):   # 测试用
		card = arg.forge
	elif not arg.has("id") and G.rng.randf() < 0.3:   # 在符卡工房存过符卡的人，偶尔会被自己的符卡考
		card = Forge.for_node(G.rng)
	var d: Dictionary = Db.TRIALS[id] if card.is_empty() else Forge.trial_def(card)
	if not card.is_empty():
		_card = card
	G.tip.call_deferred("trial")
	_head(d)
	var hd := UI.label(self, "弹幕试炼「%s」" % d.name if card.is_empty() else "你写的符卡\n" + d.name, 90, 12 if card.is_empty() else 10, Color(0.75, 0.95, 1.0))
	var l := UI.label(self, "%s：「%s」" % [d.short, d.say], 108.0 if card.is_empty() else 90.0 + hd.size.y + 2.0, 12, Color(0.92, 0.92, 1.0), 10)
	var y := l.position.y + l.size.y + 3.0
	var t := Trial.new()
	t.id = id; t.def = d
	var rule := ""
	match d.goal:
		"dodge": rule = "撑 %d 秒。\n金：不被弹　银：被弹 2 次以内" % int(Trial.TIME)
		"graze": rule = "%d 秒里尽量擦弹，被弹一次扣 3 次。\n金：%d 次　银：%d 次" % [int(Trial.TIME), t.need(), int(ceilf(t.need() * 0.6))]
		"collect": rule = "接住掉下来的%s，被弹一次扣 1 个。\n金：%d 个　银：%d 个（共 %d 个）" % [d.item, t.need(), int(ceilf(t.need() * 0.6)), Trial.DROPS]
		"zone": rule = "待在会动的%s里，被弹扣 4%%。\n金：%d%% 的时间　银：%d%%" % [d.item, t.need(), int(ceilf(t.need() * 0.6))]
	t.free()
	l = UI.label(self, rule + "\n只躲不打，被弹不扣心。打完照样抽奖励。", y, 10, Color(1, 0.85, 0.55), 5)
	y = maxf(y + l.size.y + 5.0, minf(UI.room() - 112.0, 224.0))
	y = _opt("接受\n金：加一件宝具　银：40 钱", y, func(): _go(id, false))
	y = _opt("加难：弹幕更密\n金：稀有宝具＋强化　银：强化", y, func(): _go(id, true))
	_opt("不玩了，继续赶路", y, func(): G.main.node_done())

func _opt(txt: String, y: float, cb: Callable) -> float:
	var b := UI.button(self, txt, y, cb, 28.0)
	_choices.append(cb)
	return y + b.size.y + 4.0

func _go(id: String, hard: bool) -> void:
	if not _card.is_empty():
		G.main.goto("battle", {"kind": "trial", "forge": _card, "hard": hard})
		return
	G.main.goto("battle", {"kind": "trial", "trial": id, "hard": hard})

func _result() -> void:
	var own: bool = arg.has("forge")
	var d: Dictionary = Forge.trial_def(arg.forge) if own else Db.TRIALS[arg.id]
	_head(d)
	var r: int = arg.rank
	UI.label(self, d.name if own else "弹幕试炼「%s」" % d.name, 90, 10 if own and d.name.length() > 15 else 12, Color(0.75, 0.95, 1.0))
	UI.label(self, MEDAL[r] + ("（加难）" if arg.hard else ""), 106, 18, MCOL[r])
	UI.label(self, arg.text, 130, 12, Color(0.85, 0.85, 0.95))
	var l := UI.label(self, "%s：「%s」" % [d.short, d.win if r == 2 else d.ok if r == 1 else d.bad], 150, 12, Color(0.92, 0.92, 1.0), 10)
	var y := 150.0 + l.size.y + 8.0
	Au.sfx("win" if r > 0 else "click", -4.0)
	G.run["trials"] = G.run.get("trials", 0) + 1
	if not own:
		G.trial_note(arg.id, arg.hard, r)
	var gl := Ops.apply(ops(r, arg.hard))
	var got := UI.label(self, "\n".join(gl) if not gl.is_empty() else "去挑一张符札吧。", y, 12, Color(1, 0.9, 0.55), 10)
	y += got.size.y + 10.0
	_opt("继续", minf(y, UI.room() - 34.0), func(): G.main.goto("reward", {"kind": "trial", "no_hit": false, "earned": 0, "rush": true}))

func bot_step() -> void:
	if _choices.size() == 3:
		_choices[1 if OS.get_cmdline_user_args().has("--trialhard") else 0].call()
	else:
		_choices[0].call()
