extends Node
## 开发用：把 8 种机制小怪一次放出来截图（--mobtest）
var t := 0.0
var n := 0
var tag := ""
func _ready() -> void:
	G.dev_god = true
	G.new_run()
	G.next_chapter()
	if OS.get_cmdline_user_args().has("--gap"):
		G.next_chapter(); G.next_chapter()
	G.run.floor = 3
	G.run.weapons = [{"id": "needle", "lv": 1, "cd": 0.0}]
	G.main.goto("battle", {"kind": "battle"})
	await get_tree().process_frame
	var b = G.main.screen
	b.waves = [[]]
	b.wave_i = 0
	b.pending = []
	var tt := 0.0
	var ids := ["m_gap", "m_gap", "m_gap"] if OS.get_cmdline_user_args().has("--gap") else ["m_shield", "m_split", "m_bomber", "m_mine", "m_sniper", "m_guard", "m_runner", "m_mirror"]
	for id in ids:
		for s in Waves._special(id, tt):
			b.pending.append(s)
		tt += 0.3
	for a in OS.get_cmdline_user_args():   # --set=renko:1：改放某条路线的普通小怪
		if a.begins_with("--set="):
			var p := a.trim_prefix("--set=").split(":")
			tag = p[0] + p[1]
			b.pending.clear()
			var i := 0
			var rt: Dictionary = Db.CHAPTERS[int(p[1])].merged(Db.CHARS[p[0]].route.get(int(p[1]), {}), true)   # 有第三、第二组就看靠后的那组
			var pick: Array = rt.get("mobs3", rt.get("mobs2", rt.mobs))
			if p.size() > 2:   # --set=reimu:3:way1：那一章另一条路的第几组
				var rs := G.routes(int(p[1]), p[0])
				rt = rs[mini(int(p[3]) if p.size() > 3 else 1, rs.size() - 1)][1]   # 第四段：第几条路
				tag += p[2]
				pick = rt[["mobs", "mobs2", "mobs3"][int(p[2].right(1)) - 1]]
			for m in pick:
				for k in 2:
					b.pending.append(Waves._hover(m, 0.1 * i, 35.0 + (i % 4) * 43.0, 60.0 + (i / 4) * 40.0, 20.0))
					i += 1
			b.bg.mode = rt.bg
		if a.begins_with("--ex="):   # --ex=extra5：放 Extra 关第一场的小怪
			tag = a.trim_prefix("--ex=")
			var f: Dictionary = {"extra": Db.EXTRA, "extra2": Db.EXTRA2, "extra3": Db.EXTRA3, "extra4": Db.EXTRA4, "extra5": Db.EXTRA5, "extra6": Mirage.STAGE}[tag][0]
			b.pending.clear()
			for k in 8:
				b.pending.append(Waves._hover(f.mobs[k % 4], 0.1 * k, 35.0 + (k % 4) * 43.0, 60.0 + (k / 4) * 40.0, 20.0))
			b.bg.mode = f.bg
		if a.begins_with("--mobs="):   # --mobs=wisp,snowman：指定哪几种普通小怪
			var ms := a.trim_prefix("--mobs=").split(",")
			tag = ms[0]
			b.pending.clear()
			for k in 8:
				b.pending.append(Waves._hover(ms[k % ms.size()], 0.1 * k, 35.0 + (k % 4) * 43.0, 60.0 + (k / 4) * 40.0, 20.0))
		if a.begins_with("--sp="):   # --sp=m_heal,m_twin：只放这几种机制小怪
			tag = a.trim_prefix("--sp=").replace(",", "_") + "_"
			b.pending = Waves._line(4, 0.0)
			for id in a.trim_prefix("--sp=").split(","):
				b.pending += Waves._special(id, 0.2)
				G.meta.tips.erase("all")
				G.meta.tips.erase(id)
				G.meta.get_or_add("mobs", {}).erase(id)
		if a.begins_with("--tpl="):   # --tpl=7：只放某一种编队
			tag = "t" + a.trim_prefix("--tpl=") + "_"
			b.pending = Waves._template(int(a.trim_prefix("--tpl=")), 4)
	b.pending.sort_custom(func(a, c): return a.t < c.t)
func _process(dt: float) -> void:
	t += dt
	var ks := [4.3, 5.4] if OS.get_cmdline_user_args().has("--gap") else [4.2, 7.0]
	for k in ks:
		if n == ks.find(k) and t > k:
			n += 1
			get_viewport().get_texture().get_image().save_png("/tmp/mob_%s%d.png" % [tag, n])
			print("MOB enemies=", G.main.screen.enemies.list.size(), " bullets=", G.main.screen.bullets.list.size(), " lasers=", G.main.screen.bullets.lasers.size())
	if t > 7.3:
		get_tree().quit()
