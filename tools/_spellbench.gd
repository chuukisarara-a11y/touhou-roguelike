extends Node
## 开发用：逐张量符卡难度（--headless --fixed-fps 30 -- --spellbench [--human] [--part=0/4] [--only=boss,boss] [--char=reimu] [--still]）
## Boss 打不死、不看构筑，每张符卡打 SEC 秒，输出每 30 秒被弹几次。比整局跑出来的稳定得多。用 tools/spellbench.py 并行跑、排表。
var SEC := 120.0
## --still：人站着一动不动，换五个位置各站 24 秒，看有没有不用躲的死角。输出 SS 章 Boss 弹幕 五个位置各被弹几次 名字
const SPOTS := [0.12, 0.32, 0.5, 0.68, 0.88]
var still := false
var got := []
var queue := []
var cur := []
var t := 0.0
var who := "reimu"
var asc := 0

func _ready() -> void:
	G.bot = true
	process_priority = -100
	var ids: Array = Db.BOSSES.keys()
	var part := [0, 1]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			ids = Array(a.trim_prefix("--only=").split(","))
		if a.begins_with("--part="):
			part = [int(a.trim_prefix("--part=").get_slice("/", 0)), int(a.get_slice("/", 1))]
		if a.begins_with("--char="):
			who = a.trim_prefix("--char=")
		if a == "--still":
			still = true
			SEC = 24.0
			process_priority = 200   # 等角色动完，再摆回原位
		if a.begins_with("--asc="):
			asc = int(a.trim_prefix("--asc="))
	var n := 0
	for id in ids:
		for i in Db.BOSSES[id].phases.size():
			if n % part[1] == part[0]:
				queue.append([id, i])
			n += 1
	_next()

## 这个 Boss 最早在第几章出现（按各条路线）
func _chapter(id: String) -> Array:
	if Db.BOSSES[id].has("mid"):
		return [Mids.chapter(id)[0], "elite"]
	for c in Db.CHAPTERS:
		for ch in Db.CHARS:
			for r in G.routes(c, ch):
				var d: Dictionary = r[1]
				if d.boss == id or d.get("boss2", "") == id or d.elites.has(id):
					return [c, "elite" if d.elites.has(id) else "boss"]
	return [3, "boss"]   # Extra 关

func _next() -> void:
	if queue.is_empty() and (not still or got.size() >= SPOTS.size()):
		get_tree().quit()
		return
	if still and not cur.is_empty() and got.size() < SPOTS.size():
		pass   # 同一张换个位置再站
	else:
		cur = queue.pop_front()
		got = []
	var c := _chapter(cur[0])
	seed(cur[1] * 7 + 11)
	G.new_run(who, asc)
	G.run.weapons = [{"id": "needle", "lv": 1, "cd": 0.0}]
	while G.run.chapter < c[0]:
		G.next_chapter()
	G.run.floor = 8
	G.bot_pat.clear()
	G.main.goto("battle", {"kind": c[1], "boss": cur[0]})
	t = 0.0

func _process(dt: float) -> void:
	var b = G.main.screen
	if b == null or not b.has_method("bot_step") or not ("boss" in b) or b.boss == null:
		return
	if not b.boss.has_meta("sb"):
		b.boss.set_meta("sb", true)
		b.boss.phases = [Db.BOSSES[cur[0]].phases[cur[1]]]
		b.boss.phase_i = 0
		b.boss.load_phase()
		b.boss.pause = 1.0
	b.boss.hp = b.boss.max_hp * (0.7 if t < SEC * 0.6 else 0.3)   # 后四成时间看残血时的样子
	b.boss.spell_t = 0.0
	G.run.bomb = 0.0
	t += dt
	if still:
		b.player.position = Vector2(G.FIELD_W * SPOTS[got.size()], b.field_h * 0.86)
	if t >= SEC:
		var ph: Dictionary = b.boss.phases[0]
		if still:
			got.append(G.bot_pat.get(ph.pat, [1.0, 0])[1])
			if got.size() >= SPOTS.size():
				print("SS %d %s %s %s %s" % [_chapter(cur[0])[0], cur[0], ph.pat, " ".join(got), ph.name.replace(" ", "") if ph.name != "" else "（通常）"])
			_next()
			return
		var r: Array = G.bot_pat.get(ph.pat, [1.0, 0])
		print("SB %d %s %s %.2f %s %s" % [_chapter(cur[0])[0], cur[0], ph.pat, 30.0 * r[1] / maxf(r[0], 1.0), Db.BOSSES[cur[0]].name.replace(" ", ""), (ph.name if ph.name != "" else "（通常）").replace(" ", "")])
		_next()
