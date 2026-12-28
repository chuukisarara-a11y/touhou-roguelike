extends Node
## 自动测试机器人：自动点选项、自动打完一整局并截图。带 --autotest 启动时加载。
## 战斗中机器人不扣血，但会统计被弹次数，用来粗略衡量难度。

var out_dir := "/tmp/shots"
var t := 0.0
var step_t := 0.0
var last_screen := ""
var shot_n := 0
var snap_in := -1.0
var runs_left := 1
var log := []
var fast := false        # --fast：配合引擎参数 --fixed-fps 30，全速模拟、不画画面（一局约半分钟）
var dmg := {}            # 本局各攻符造成的伤害
var picks := {}          # 被抽到（出现在奖励里）的次数
const DT_CAP := 6000.0

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
		if a.begins_with("--runs="):
			runs_left = int(a.substr(7))
		if a.begins_with("--seed="):
			G.rng.seed = int(a.substr(7))
	fast = OS.get_cmdline_user_args().has("--fast")
	G.bot_mortal = OS.get_cmdline_user_args().has("--mortal")
	DirAccess.make_dir_recursive_absolute(out_dir)
	Engine.time_scale = 1.0 if fast else (6.0 if DisplayServer.get_name() == "headless" else 3.0)

func _process(dt: float) -> void:
	var real := dt / Engine.time_scale
	for a in OS.get_cmdline_user_args():   # --give=攻符,秘符,宝具：开局就带上，专门试某几张
		if a.begins_with("--give=") and G.run.has("skills") and not G.run.has("_given"):
			G.run["_given"] = true
			for id in a.substr(7).split(","):
				if Db.SKILLS.has(id):
					G.run.max_skills = maxi(G.run.max_skills, G.run.skills.size() + 2)
					G.add_skill(id)
				elif Db.WEAPONS.has(id):
					G.run.max_weapons += 1
					G.run.weapons.append({"id": id, "lv": 1, "cd": 0.0})
				elif Db.RELICS.has(id):
					G.add_relic(id)
	if OS.get_cmdline_user_args().has("--ch4") and G.run.has("shards"):   # 直接给齐碎片，好测终章
		G.run.shards = 3
		G.run.sh = [true, true, true]
	t += real
	var m = get_parent()
	if m.screen_name != last_screen:
		last_screen = m.screen_name
		snap_in = 0.5 if m.screen_name != "battle" else 6.5
		if fast:
			snap_in = 0.0
			m.screen.hide()   # 不画战斗画面，省时间
	if snap_in > 0.0:
		snap_in -= real
		if snap_in <= 0.0 and shot_n < 90:
			shot_n += 1
			var img := get_viewport().get_texture().get_image()
			if img != null:
				img.save_png("%s/%02d_%s.png" % [out_dir, shot_n, m.screen_name])
	step_t += real
	if step_t > (0.1 if fast else (0.8 if Engine.time_scale < 5.0 else 0.15)) and snap_in <= 0.0:
		step_t = 0.0
		if m.screen != null and m.screen.has_method("bot_step"):
			m.screen.bot_step()
	if t > (DT_CAP if fast else 900.0):
		finish("TIMEOUT")

func note(s: String) -> void:
	log.append(s)

func add_dmg(d: Dictionary) -> void:
	for k in d:
		dmg[k] = dmg.get(k, 0.0) + d[k]

func finish(why: String) -> void:
	runs_left -= 1
	print("AUTOTEST %s | %s" % [why, " ; ".join(log)])
	var tot := 0.0
	for k in dmg:
		tot += dmg[k]
	var ks := dmg.keys()
	ks.sort_custom(func(a, c): return dmg[a] > dmg[c])
	print("DMG ", " ".join(ks.map(func(k): return "%s=%.0f%%" % [k, 100.0 * dmg[k] / maxf(tot, 1.0)])))
	print("PATS ", " ".join(G.bot_pat.keys().map(func(k): return "%s=%.0f/%d" % [k, G.bot_pat[k][0], G.bot_pat[k][1]])))
	print("BUILD ", G.run.get("char", ""), " ", " ".join(G.run.get("weapons", []).map(func(w): return "%s:%d:%d" % [w.id, w.lv, w.get("br", -1)]) + G.run.get("skills", []) + G.run.get("relics", []) + G.run.get("engr", []).map(func(x): return "eg_" + x)))
	G.bot_pat.clear()
	dmg.clear()
	t = 0.0
	log.clear()
	if runs_left <= 0 or why == "TIMEOUT":
		get_tree().quit()
