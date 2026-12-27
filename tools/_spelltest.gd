extends Node
## 开发用：依次进入每个 Boss 的每张符卡并截图（--spelltest），统计子弹数量与帧率
var queue := []
var t := 0.0
var cur := []
var maxb := 0
var fps_min := 999
var dn := []   # --dense：每半秒记一次 [弹数, 下半屏的弹数, 激光数]
var part := [0, 1]
var at := 5.0   # 第几秒截图：--at=9
var pats := []   # --pat=wak5,san5：只看这几张
func _ready() -> void:
	G.dev_god = true
	var ids: Array = Db.BOSSES.keys()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--at="):
			at = float(arg.trim_prefix("--at="))
		if arg.begins_with("--pat="):
			pats = Array(arg.trim_prefix("--pat=").split(","))
		if arg.begins_with("--only="):   # 例：--only=kaguya,sakuya
			ids = Array(arg.trim_prefix("--only=").split(","))
	for id in (["alice", "patchouli_b"] if OS.get_cmdline_user_args().has("--few") and pats.is_empty() and ids.size() == Db.BOSSES.size() else ids):
		for i in Db.BOSSES[id].phases.size():
			var ph: Dictionary = Db.BOSSES[id].phases[i]
			var args := OS.get_cmdline_user_args()
			if not pats.is_empty() and not pats.has(ph.pat):
				continue
			if (args.has("--alt") and not ph.has("alt")) or (args.has("--lw") and not ph.has("lw")):   # --alt：只看候补符卡；--lw：只看 Last Word
				continue
			queue.append([id, i])
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--part="):   # --part=0/4：分几份一起跑
			part = Array(arg.trim_prefix("--part=").split("/")).map(func(x): return int(x))
	queue = range(queue.size()).filter(func(i): return i % part[1] == part[0]).map(func(i): return queue[i])
	_next()
func _next() -> void:
	if queue.is_empty():
		get_tree().quit()
		return
	cur = queue.pop_front()
	var ch := 1
	var way := ""
	for c in Db.CHAPTERS:
		for r in G.routes(c, "reimu"):
			if r[1].boss == cur[0] or r[1].get("boss2", "") == cur[0] or r[1].elites.has(cur[0]):
				ch = c
				way = r[0]
	if Db.BOSSES[cur[0]].has("mid"):
		ch = Mids.chapter(cur[0])[0]
	G.new_run("reimu")
	G.run["way"] = way
	for i in range(1, ch):
		G.next_chapter()
	G.run.floor = 8
	G.main.goto("battle", {"kind": "boss", "boss": cur[0]})
	t = 0.0
	maxb = 0
	fps_min = 999
	dn.clear()
var hist := {}
var ov := [0, 0]
func _process(dt: float) -> void:
	t += dt
	if not OS.get_cmdline_user_args().has("--few"):   # 只画截图前后那几帧；配合 --fixed-fps 60 跑，快好几倍
		RenderingServer.render_loop_enabled = t > at - 0.12
	var b = G.main.screen
	if b == null or not b.has_method("pause") or b.boss == null:
		return
	if t > 0.3 and t < 0.4 and not b.boss.has_meta("t"):
		b.boss.set_meta("t", true)
		b.boss.phases = [Db.BOSSES[cur[0]].phases[cur[1]]]
		b.boss.phase_i = 0
		b.boss.load_phase()
		b.boss.pause = 0.0
	b.boss.hp = b.boss.max_hp
	if OS.get_cmdline_user_args().has("--few") and int(t * 2) != int((t - dt) * 2) and not b.bullets.lasers.is_empty():
		var l = b.bullets.lasers[0]
		print("  t=%.1f lasers=%d l.t=%.2f warn=%.1f w=%.1f" % [t, b.bullets.lasers.size(), l.t, l.warn, l.cur_w()])
	if t > 1.5:
		maxb = maxi(maxb, b.bullets.list.size())
		fps_min = mini(fps_min, Engine.get_frames_per_second())
	if OS.get_cmdline_user_args().has("--dense"):   # 不截图，只数弹：headless 就能跑
		if t > 4.0 and int(t * 2) != int((t - dt) * 2):
			var hh: float = b.field_h * 0.5
			for x in b.bullets.list:   # 哪种形状、哪种颜色各有多少（给 skins.gd 用）
				hist[x.shape * 8 + x.col] = hist.get(x.shape * 8 + x.col, 0) + 1
			var big: Array = b.bullets.list.filter(func(x): return x.shape >= 4 and x.shape != 6 and x.pos.distance_to(b.boss.pos) > 60.0)   # 有样子的弹叠在一起就看不清了
			for i in big.size():
				ov[0] += 1
				for j in big.size():
					if i != j and big[i].pos.distance_squared_to(big[j].pos) < 25.0:
						ov[1] += 1
						break
			dn.append([b.bullets.list.size(), b.bullets.list.filter(func(x): return x.pos.y > hh).size(), b.bullets.lasers.size()])
		if t > 18.0:
			var s := [0.0, 0.0, 0.0]
			for d in dn:
				for k in 3:
					s[k] += float(d[k]) / dn.size()
			print("HIST %s %s" % [b.boss.phases[0].pat, hist])
			hist = {}
			print("OVER %s %d %.0f%%" % [b.boss.phases[0].pat, ov[0] / 28, 100.0 * ov[1] / maxi(1, ov[0])])
			ov = [0, 0]
			print("DENSE %d %s %d %s 弹%.0f 下半%.0f 激光%.1f 最多%d %s" % [G.run.chapter, cur[0], cur[1], b.boss.phases[0].pat, s[0], s[1], s[2], maxb, b.boss.phases[0].name])
			_next()
		return
	for st in ([at] if not OS.get_cmdline_user_args().has("--few") or not pats.is_empty() else [4.0, 6.5]):
		if t > st and t < st + dt * 1.5:
			get_viewport().get_texture().get_image().save_png("/tmp/spx/sp_%s_%d%s.png" % [cur[0], cur[1], "" if st == at else "_%d" % int(st * 10)])
	if t > (at + 0.3 if not OS.get_cmdline_user_args().has("--few") or not pats.is_empty() else 7.3):
		print("SPELL %s %d %s | 最多子弹 %d" % [cur[0], cur[1], b.boss.phases[0].name, maxb])
		_next()
