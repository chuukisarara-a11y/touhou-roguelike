extends Node
## 开发用：指定攻符/秘符直接开打并截图（--famtest --w=yinyang:3:0,pillar:2 --s=pl_quake --char=reimu）
var t := 0.0
var n := 0
var n2 := 0
var tag := "fam"
func _ready() -> void:
	G.dev_god = true
	var ch := "reimu"
	var ws := []
	var ss := []
	if OS.get_cmdline_user_args().has("--left"):   # 看左手布局
		G.meta.settings["left"] = true
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--char="): ch = a.trim_prefix("--char=")
		if a.begins_with("--w="): ws = Array(a.trim_prefix("--w=").split(","))
		if a.begins_with("--s="): ss = Array(a.trim_prefix("--s=").split(","))
		if a.begins_with("--tag="): tag = a.trim_prefix("--tag=")
	G.new_run(ch, 0, 1 if OS.get_cmdline_user_args().has("--kit") else 0)
	G.next_chapter()
	G.run.weapons = []
	for x in ws:
		var p: PackedStringArray = x.split(":")
		var w := {"id": p[0], "lv": int(p[1]) if p.size() > 1 else 1, "cd": 0.0}
		if p.size() > 2: w["br"] = int(p[2])
		if p.size() > 3: w["copy"] = p[3]
		G.run.weapons.append(w)
	G.run.skills = ss
	G.run.bomb = 2.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--bomb="):
			G.run.bomb = float(a.trim_prefix("--bomb="))
	if OS.get_cmdline_user_args().has("--boss"):   # 打 Boss，开打 2.6 秒后放符卡
		G.main.goto("battle", {"kind": "boss", "boss": "sakuya"})
	else:
		G.main.goto("battle", {"kind": "battle"})
func _process(dt: float) -> void:
	t += dt
	var b = G.main.screen
	if b != null and "fams" in b and b.fams != null:
		b.fams.yy_cnt = maxi(b.fams.yy_cnt, 0)
		if t > 2.0 and t < 2.1 and OS.get_cmdline_user_args().has("--skill"):
			b.fams.yy_cnt = 999; b.fams.rf_hits = 999
		if t > 2.6 and t < 5.0 and G.run.bomb >= 1.0 and OS.get_cmdline_user_args().has("--boss"):
			b.use_bomb()
			b._dmg = {}
		if t > 1.0 and OS.get_cmdline_user_args().has("--low"):   # 看只剩 1 心的红光
			G.run.hearts = 1
		if t > 3.0 and t < 3.05 and OS.get_cmdline_user_args().has("--toggle"):
			b.fams.toggle_familiars()
		if t > 3.2 and G.dev_god and OS.get_cmdline_user_args().has("--die"):   # 试复活类效果
			G.dev_god = false
			G.run.hearts = 1
			b._apply_hit()
			print("HEARTS ", G.run.hearts, " state ", b.state)
	if OS.get_cmdline_user_args().has("--strip") and t > 2.0 and Engine.get_process_frames() % 7 == 0 and n2 < 12:   # 连拍，看动作
		n2 += 1
		get_viewport().get_texture().get_image().save_png("/tmp/st_%s_%02d.png" % [tag, n2])
	for k in [3.4, 5.5]:
		if n == [3.4, 5.5].find(k) and t > k:
			n += 1
			if DisplayServer.get_name() != "headless":
				get_viewport().get_texture().get_image().save_png("/tmp/fam_%s_%d.png" % [tag, n])
	if t > (10.0 if OS.get_cmdline_user_args().has("--boss") else 5.8):
		if OS.get_cmdline_user_args().has("--boss"):   # 符卡伤害对比
			print("BOMBTEST %s 伤害 %d" % [tag, b._dmg.get("bomb", 0.0)])
		get_tree().quit()
