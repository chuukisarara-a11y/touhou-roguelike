class_name Checkup
extends Node
## 手机体检：自动跑四个弹最多的场面（一共约 30 秒，自己会躲来躲去，不会输），
## 量帧数和最长的一帧，最后给一段能复制的结果。不碰正在进行的那一局。

const SCENES := [
	["小怪潮", "battle", "", ["yinyang", "needle_wide", "amulet_fan", "star", "familiar"]],
	["八云紫", "boss", "yukari", ["star", "star_tail", "laser", "fire", "familiar"]],
	["四季映姬", "boss", "eiki", ["ice", "bat_swarm", "knife", "gungnir", "bolt"]],
	["琪露诺", "boss", "cirno", ["slash", "kekka", "moon_wave", "rift", "flower"]],
]
const WARM := 1.5   # 刚进场在读图，不算
const LEN := 7.0

var _i := -1
var _t := 0.0
var _last := 0
var _ms := []       # 这一场每帧的毫秒
var _peak := 0
var _god := false
var _out := []      # [名字, 平均帧数, 最慢的 1% 帧数, 最长一帧毫秒, 最多敌弹]
var _tip: Label

static func start() -> void:
	var n := Checkup.new()
	n.name = "Checkup"
	G.main.add_child(n)

func _ready() -> void:
	process_priority = -100
	_god = G.dev_god
	G.dev_god = true
	G.lite = 0
	var cl := CanvasLayer.new()
	cl.layer = 20
	add_child(cl)
	_tip = UI.label(cl, "", G.field_h() * 0.62, 12, Color(1, 0.95, 0.75), 10, G.FIELD_W - 20.0)
	_next()

func _next() -> void:
	if _i >= 0 and not _ms.is_empty():
		_ms.sort()
		var sum: float = _ms.reduce(func(a, b): return a + b, 0.0)
		var slow: Array = _ms.slice(int(_ms.size() * 0.99))
		_out.append([SCENES[_i][0], 1000.0 * _ms.size() / sum, 1000.0 * slow.size() / slow.reduce(func(a, b): return a + b, 0.0), _ms[-1], _peak])
	_i += 1
	if _i >= SCENES.size():
		_finish()
		return
	var s: Array = SCENES[_i]
	_t = 0.0
	_last = 0
	_ms = []
	_peak = 0
	G.practice = {"check": true, "char": "reimu", "phase": 0 if s[2] == "" else Db.BOSSES[s[2]].phases.size() - 1}
	G.new_run("reimu")
	while G.run.chapter < 4:
		G.next_chapter()
	G.run.weapons = []
	for w in s[3]:
		G.run.weapons.append({"id": w, "lv": 3, "cd": 0.0, "br": 0})
	G.main.goto("battle", {"kind": s[1], "boss": s[2]} if s[2] != "" else {"kind": s[1]})
	_tip.text = "手机体检 %d/%d：%s\n自动进行，请先别碰屏幕" % [_i + 1, SCENES.size(), s[0]]

func _process(dt: float) -> void:
	if _i >= SCENES.size():
		return
	var b = G.main.screen
	if G.main.screen_name != "battle":   # 中途退出了
		_quit()
		return
	var now := Time.get_ticks_usec()
	_t += dt
	if _t > WARM and _last > 0 and now - _last < 1000000:   # 停下来过（切出去、暂停）的那一帧不算
		_ms.append((now - _last) / 1000.0)
	_last = now
	_peak = maxi(_peak, b.bullets.list.size())
	b.player.touch_delta.x += cos(_t * 2.2) * 55.0 * dt
	if b.boss != null:   # 血一直是满的，打不完
		b.boss.hp = b.boss.max_hp
	else:   # 小怪不死，越积越多
		for e in b.enemies.list:
			e.hp = maxf(e.hp, e.max_hp * 0.5)
	if _t > WARM + LEN:
		_next()

func _quit() -> void:
	G.dev_god = _god
	G.practice = {}
	queue_free()

func text() -> String:
	var s: String = load("res://scripts/screens/codex.gd").head_line() + "\n【体检】"
	for o in _out:
		s += "\n%s：平均 %d 帧，最慢的时候 %d 帧，最长一帧 %d 毫秒，敌弹 %d" % [o[0], roundi(o[1]), roundi(o[2]), roundi(o[3]), o[4]]
	if G.lite > 0:
		s += "\n中途自动减了特效（%d 档）" % G.lite
	return s

## 一句话说清楚跑得怎么样
func verdict() -> String:
	var low: float = _out.map(func(o): return o[1]).min()
	if low >= 55.0:
		return "跑得很顺。"
	if low >= 40.0:
		return "弹最多的时候有点吃力，平时应该没问题。"
	return "这台手机跑不太动，请把结果发给开发者。"

func _finish() -> void:
	var s := text()
	var v := verdict()
	G.dev_god = _god
	G.practice = {}
	G.lite = 0
	G.main.goto("title")
	var ov := UI.Overlay.new("体检结果", 286.0)
	G.main.screen.add_child(ov)
	ov.add_label(v, Color(1, 0.9, 0.6))
	ov.add_label("每秒帧数（平均 / 最慢）\n" + "\n".join(_out.map(func(o): return "%s　%d / %d" % [o[0], roundi(o[1]), roundi(o[2])])))
	ov.add_label("觉得发烫，可以在设置里打开「锁 60 帧」。", Color(0.7, 0.7, 0.85))
	var box := []
	box.append(ov.add_button("复制结果", func():
		DisplayServer.clipboard_set(s)
		UI.set_text(box[0], "已复制，粘贴发给开发者就行")))
	ov.add_button("好了", func(): ov.close())
	print(s)
	queue_free()
