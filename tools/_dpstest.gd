extends Node
## 开发用（--dpstest，配合 --headless --fixed-fps 30）：逐张攻符测单独输出。
## 靶子：第一章 Boss（不会死，正常移动），和第一章道中一场（看清怪时间）。每项 20 秒，输出每秒伤害。
var queue := []
var cur := {}
var t := 0.0
var T := 20.0
var acc := {}
func _ready() -> void:
	G.bot = true
	G.dev_god = true
	var only := []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--w="):
			only = Array(a.substr(4).split(","))
	for id in Db.WEAPONS:
		if not only.is_empty() and not only.has(id):
			continue
		for v in [[1, -1], [2, -1], [3, 0], [3, 1]]:
			for m in ["boss", "mob"]:
				queue.append({"id": id, "lv": v[0], "br": v[1], "mode": m})
	_next()
func _next() -> void:
	if queue.is_empty():
		var by := {}
		for k in acc:
			print("DPS %-15s %s" % [k, acc[k]])
		get_tree().quit()
		return
	cur = queue.pop_front()
	G.new_run("reimu")
	G.run.weapons = [{"id": cur.id, "lv": cur.lv, "cd": 0.0}]
	if OS.get_cmdline_user_args().has("--awake"):
		G.run.weapons[0]["awake"] = true
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mod="):
			G.run.weapons[0]["mods"] = [a.substr(6)]
	if cur.br >= 0:
		G.run.weapons[0]["br"] = cur.br
		if cur.id == "familiar" and cur.br == 1:
			G.run.weapons[0]["copy"] = "amulet"
	G.run.floor = 4
	seed(7)
	G.rng.seed = 7
	G.main.goto("battle", {"kind": "boss", "boss": "cirno"} if cur.mode == "boss" else {"kind": "battle"})
	G.main.screen.hide()
	t = 0.0
func _process(dt: float) -> void:
	t += dt
	var b = G.main.screen
	if b == null or not b.has_method("pause"):
		return
	if cur.mode == "boss":
		if b.boss != null:
			b.boss.hp = b.boss.max_hp
			b.boss.pt = fmod(b.boss.pt, 20.0)
		G.run.bomb = 0.0
		if t >= T + 2.0:
			_done(b, T)
	else:
		G.run.bomb = 0.0
		if t >= 90.0 or b.state != "play":
			_done(b, t)
func _done(b, tt: float) -> void:
	var tot := 0.0
	for k in b._dmg:
		tot += b._dmg[k]
	var s := "%5.0f" % (tot / T) if cur.mode == "boss" else "%3.0fs/%d" % [tt, b.kills]
	acc[cur.id] = acc.get(cur.id, "") + "  %s%s:%s" % ["L%d" % cur.lv, "" if cur.br < 0 else "ab"[cur.br], s]
	_next()
